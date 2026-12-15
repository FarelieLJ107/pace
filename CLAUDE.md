# PACE — Personal Asset & Cash Envoy

Aplikasi mobile pencatat keuangan pribadi dan perencana anggaran. Satu tempat untuk dompet, transaksi, budget, tabungan, hutang/piutang, investasi, kartu kredit/PayLater, dan laporan. Target pengguna: mahasiswa dan pekerja muda.

Prinsip produk:
- **Cepat dicatat**: satu transaksi selesai dalam ≤ 3 ketukan.
- **Proaktif**: peringatan sebelum budget jebol (ambang 50/80/100%), bukan hanya laporan sesudahnya.
- **Privat**: angka bisa disembunyikan di layar dan widget, kunci PIN/biometrik, data bisa diekspor kapan saja.

## Struktur repo (monorepo)

```
pace/
├── CLAUDE.md
├── mobile/              # Flutter app (Android dulu, iOS menyusul)
├── supabase/            # Backend: config.toml, migrations/, seed.sql, functions/ (Edge Functions), tests/ (pgTAP)
├── docs/                # Arsitektur, setup, keamanan, ADR
└── .github/workflows/   # CI: analyze, test, build APK, tes database
```

Pengembangan dilakukan di cloud (Claude Code / GitHub Actions), bukan di laptop. APK dibuat oleh CI lalu dipasang di HP Android untuk dicoba.

## Tech stack

| Lapisan | Pilihan |
| --- | --- |
| Mobile | Flutter 3.50 (Dart 3.14), material_ui, Riverpod (state), go_router, Drift (SQLite lokal), supabase_flutter, fl_chart, font dibundel di `assets/fonts` (Orbitron, Rajdhani, Inter), home_widget, flutter_secure_storage, local_auth |
| Backend | Supabase: Postgres, Auth (email + Google), Row Level Security, Storage (lampiran/struk), Edge Functions (Deno/TypeScript), pg_cron (tugas terjadwal) |
| Notifikasi | Firebase Cloud Messaging (dikirim dari Edge Function) |
| Tes | `flutter test` (unit + widget), pgTAP via `supabase test db` (RLS & fungsi database) |

Arsitektur: **offline-first**. Semua tulis ke SQLite lokal (Drift) dulu, lalu disinkronkan ke Supabase lewat fungsi RPC Postgres `sync_push` / `sync_pull`. Setiap baris punya `id` UUID yang dibuat di perangkat; konflik diselesaikan dengan *last-write-wins* berdasarkan `updated_at`. Hapus = soft delete (`deleted_at`).

Aturan backend:
- **RLS wajib aktif di setiap tabel `public`**; kebijakan default `user_id = auth.uid()`. Setiap tabel baru wajib punya tes pgTAP untuk RLS-nya.
- Aplikasi hanya memakai *publishable/anon key*. `service_role` key hanya boleh dipakai di Edge Function, tidak pernah di aplikasi atau repo.
- Perubahan skema hanya lewat file di `supabase/migrations/`; jangan ubah skema langsung di dashboard.
- Logika yang butuh rahasia (API pihak ketiga, FCM, AI) dijalankan di Edge Function, bukan di aplikasi.

## Struktur kode mobile

Feature-first, tiap fitur punya `data/` (repository, DAO, DTO), `domain/` (model, logika murni), `presentation/` (screen, widget, provider).

```
mobile/lib/
├── main.dart
├── app/            # router, theme, DI
├── core/           # db (Drift), supabase client, sync, utils (format Rupiah), widgets HUD bersama
└── features/
    ├── auth/  accounts/  transactions/  categories/  budgets/
    ├── savings/  debts/  credit/  investments/  recurring/
    ├── reports/  home/  settings/  widgets_home/
```

## Aturan kode

- Uang: simpan sebagai **integer rupiah** (`int`) di Dart dan `bigint` di Postgres. Jangan pakai `double` untuk uang. (Kurs dan kuantitas aset boleh `numeric`.)
- Format tampilan: `Rp 1.541.000` (titik ribuan, tanpa desimal); versi ringkas `Rp 2,17jt`, `Rp 610rb`.
- Tanggal disimpan UTC, ditampilkan di zona waktu perangkat (default Asia/Jakarta). Minggu mulai Senin.
- Bahasa UI default Indonesia, siapkan i18n (`intl`, file ARB) untuk EN.
- Logika bisnis (saldo, budget terpakai, Safe-to-Spend, Net Worth) ditulis sebagai fungsi murni di `domain/` dan **wajib ada unit test**.
- Saldo akun (`current_balance`) adalah cache; selalu bisa dihitung ulang dari transaksi.
- Jangan pernah log nominal atau data keuangan pengguna ke console di build release.
- Setiap perubahan skema Drift wajib menaikkan `schemaVersion` + migration. Perubahan tabel yang disinkronkan wajib diubah di dua tempat: migration Supabase dan tabel Drift.
- Konfigurasi (URL Supabase, publishable key) lewat `--dart-define-from-file`; file env asli tidak di-commit.
- Sebelum menyatakan selesai: jalankan `flutter analyze`, `flutter test`, dan (untuk backend) `supabase test db`. Laporkan hasilnya apa adanya.

## Desain visual: tema Neon HUD

Dashboard futuristik ala cyberpunk: latar hitam-ungu, panel bersudut terpotong (chamfer), garis neon magenta–cyan, glow tipis. Angka keuangan ditampilkan seperti indikator sistem (ring gauge, sparkline, bar level).

### Token warna (`ThemeExtension` `PaceColors`)

| Token | Hex | Pakai untuk |
| --- | --- | --- |
| bgBase | #07060F | Latar aplikasi |
| bgPanel | #0E0B1F | Isi panel |
| bgRaised | #1A1433 | Track ring, chip, isi kotak di dalam panel |
| borderPanel | #3B2A6B | Garis panel diam |
| neonMagenta | #E040FB | Primer: aksi utama, ring progres, tab aktif |
| neonCyan | #22D3EE | Sekunder: label panel, ikon, grafik kedua |
| neonViolet | #8B5CF6 | Gradasi, sorotan |
| textPrimary | #EDE9FE | Angka dan judul |
| textSecondary | #A1A1C2 | Label kecil |
| income | #34F5C5 | Pemasukan |
| expense | #FF4D6D | Pengeluaran |
| warning | #FFB020 | Budget ≥ 80%, jatuh tempo dekat |

Pemasukan/pengeluaran tidak boleh memakai magenta/cyan, supaya arti uang tidak tertukar dengan hiasan.

### Tipografi
- Label panel: **Orbitron** 11 px, bold, kapital, letter-spacing 1.5.
- Angka: **Rajdhani** 600–700, `FontFeature.tabularFigures()`.
- Teks isi: **Inter** 12–15 px.

### Komponen bersama (`core/widgets/hud/`)
- `HudPanel`: sudut terpotong 12 px (`ClipPath` + `CustomPainter`), border 1 px gradasi magenta → cyan, opsi `glow` (blur 12, opasitas 0.35) hanya untuk panel utama.
- `RingGauge(value, color, size, centerChild)`: progres melingkar, ujung bulat.
- `DualRing(assets, liabilities)`: ring Net Worth (magenta = aset, cyan = kewajiban).
- `NeonSparkline(points, color)`: garis tipis dengan glow (fl_chart).
- `LevelBar(value)`: bar horizontal gradasi magenta → cyan.
- `HudIconButton`, `QuickActionTile`, `HudChip`, `HudBottomNav` (tombol tengah (+) bulat bercahaya).
- `MaskedAmount(amount, hidden)`: tampilkan `Rp *****` saat mode sembunyikan angka aktif.

Aturan aksesibilitas: kontras teks ≥ 4,5:1, target sentuh ≥ 44 px, `Semantics` label untuk tombol ikon. Sediakan setelan **Kurangi glow & animasi** (animasi maks 200 ms) dan mode terang (latar #F4F2FF, glow mati).

### Layar Home (urutan dari atas)
1. Header: logo PACE, status sinkron, tombol notifikasi & profil.
2. Tanggal + sapaan "Halo, {nama}".
3. **Net Worth Core**: `DualRing` 220 px, Net Worth di tengah, selisih bulan ini, lalu Aset vs Kewajiban.
4. Grid 2 kolom: **Budget** (ring % terpakai, terpakai/limit, hari tersisa) dan **Saving Jar** (ring % target utama).
5. **Cuaca Keuangan**: Cerah (< 70% laju budget), Berawan (70–100%), Hujan (> 100%), plus Safe-to-Spend hari ini.
6. **Arus Kas** bulan ini: pemasukan & pengeluaran + sparkline 30 hari.
7. **Aksi Cepat** grid 3×2: Pemasukan, Pengeluaran, Transfer, Scan Struk, Budget, Tabungan.
8. **Tagihan Berikutnya**: tagihan/langganan terdekat, hitung mundur, tombol Bayar/Lewati.
9. **Log Sistem**: transaksi terdeteksi (Konfirmasi/Abaikan), peringatan budget, pengingat hutang.
10. **Tren Mingguan**: bar Senin–Minggu, hari ini ditandai.
11. Bottom nav: Home · Transaksi · (+) · Rencana · Laporan.

Panel yang datanya kosong menampilkan ajakan isi (empty state), bukan angka nol. Urutan panel bisa diatur pengguna.

## Rumus domain

- **Saldo akun** = `initial_balance` + Σ pemasukan − Σ pengeluaran + Σ transfer masuk − Σ transfer keluar.
- **Net Worth** = Σ saldo akun aset (`include_in_networth`) − Σ kewajiban (saldo CC/PayLater + sisa hutang).
- **Budget terpakai** = Σ pengeluaran kategori budget dalam periode (termasuk `transaction_splits`); rollover menambah sisa periode lalu.
- **Safe-to-Spend hari ini** = (limit budget bulan ini − terpakai) ÷ sisa hari termasuk hari ini; minimum 0.
- **Progres tabungan** = Σ setoran ke `saving_goal_id` ÷ `target_amount`; proyeksi tanggal tercapai dari rata-rata setoran 30 hari.
- **Sisa hutang** = `principal` − Σ pembayaran dengan `debt_id`.

## Skema database (31 tabel)

Semua tabel: `id` (PK, `uuid`, dibuat perangkat), `created_at`, `updated_at` (`timestamptz`); tabel milik pengguna punya `deleted_at`.

Akun login (email, password, Google) dikelola Supabase Auth di `auth.users`; data profil ada di `public.profiles` dengan `id` = `auth.users.id`. PIN aplikasi **tidak** dikirim ke server: hash PIN hanya disimpan di perangkat (`flutter_secure_storage`).

| Tabel | Kolom utama |
| --- | --- |
| profiles | id (= auth.users.id), name, base_currency, locale, biometric_enabled, plan (free/premium) |
| user_settings | user_id (unik), theme_mode (light/dark/system), style (hud/bold/glossy/cozy), color_palette (neon/pastel/ocean/forest/graphite/sand/custom), custom_color_hex, reduce_motion, sound_effect, persistent_notification, notification_content (today_spend/safe_to_spend/budget_left), home_layout_json |
| user_subscriptions | user_id, plan, provider, started_at, expires_at, status |
| accounts | user_id, name, type (cash/bank/ewallet/saving/investment/credit_card/paylater), currency_code, initial_balance, current_balance, credit_limit, billing_day, due_day, icon, color, cover_image, is_hidden, include_in_networth, is_archived, sort_order |
| account_members | account_id, user_id, role (owner/editor/viewer) |
| categories | user_id (NULL = bawaan), parent_id, name, kind (income/expense), icon, color, sort_order |
| user_category_settings | user_id, category_id, is_hidden, sort_order, custom_name |
| transactions | user_id, account_id, to_account_id, category_id, type (income/expense/transfer), amount, currency_code, fx_rate, amount_base, occurred_at, note, location, source (manual/notification/receipt/recurring/import), status (confirmed/pending), saving_goal_id, debt_id, recurring_rule_id |
| transaction_splits | transaction_id, category_id, amount, note |
| tags / transaction_tags | user_id, name / transaction_id, tag_id |
| attachments | transaction_id, file_url, mime_type, size |
| receipt_scans | attachment_id, merchant, total, items_json, confidence, status |
| budgets | user_id, name, period (weekly/monthly/custom), start_date, end_date, amount_limit, rollover, alert_thresholds (json, default [50,80,100]) |
| budget_categories | budget_id, category_id |
| challenges | user_id, title, rule_type (max_amount/no_spend), category_id, target_amount, start_date, end_date, status, current_streak, best_streak |
| saving_goals | user_id, account_id, name, target_amount, target_date, icon, cover_image, auto_amount, auto_frequency, status |
| debts | user_id, account_id, direction (payable/receivable), counterparty_name, counterparty_phone, principal, interest_rate, due_date, installment_count, status |
| credit_statements | account_id, period_start, period_end, statement_amount, min_payment, due_date, paid_amount, status |
| installment_plans | account_id, transaction_id, months, monthly_amount, interest_rate, paid_count |
| holdings | account_id, asset_type (stock/mutual_fund/gold/crypto/bond), symbol, name, quantity, avg_cost, currency_code |
| asset_prices | symbol, price, currency_code, price_date |
| exchange_rates | base_currency, quote_currency, rate, rate_date |
| recurring_rules | user_id, account_id, category_id, type, amount, frequency (daily/weekly/monthly/yearly), interval, next_run_at, end_date, is_subscription, remind_days_before |
| notification_rules | user_id, app_package, pattern, account_id, default_category_id |
| detected_notifications | user_id, notification_rule_id, raw_text, parsed_amount, parsed_type, received_at, status (new/confirmed/ignored), transaction_id |
| widgets | user_id, widget_type, title, config_json, shape (square/circle/cloud), background, hide_numbers, mindful_mode |
| net_worth_snapshots | user_id, snapshot_date, total_assets, total_liabilities |
| reminders | user_id, ref_type, ref_id, remind_at, channel (push/wa), sent_at |
| stickers / user_screen_stickers | pack_name, name, image_url, is_premium / user_id, screen_key, sticker_id, custom_image_url |

Kategori bawaan (seed): Pengeluaran — Makan & Minum, Transport, Hiburan, Belanja, Tagihan, Kesehatan, Pendidikan, Lainnya. Pemasukan — Gaji, Freelance, Investasi, Hadiah, Lainnya.

## Batas paket

Free: 5 akun, 3 budget aktif, 2 Saving Jar, 5 scan struk/bulan, 2 jenis widget, ekspor CSV, backup & sinkron. Premium: semuanya tanpa batas + deteksi notifikasi, laporan lanjutan, ekspor Excel/PDF, dompet bersama. Batas dicek di server dan di aplikasi.

## Roadmap

1. **MVP**: auth, akun keuangan, transaksi + kategori, budget dasar, Home, laporan bulanan, sinkron offline.
2. **Rencana**: Saving Jar, challenge, hutang/piutang, CC/PayLater, transaksi berulang, widget home screen.
3. **Otomasi**: scan struk OCR, deteksi notifikasi, kurs & investasi, insight, ekspor PDF, paket Premium.
4. **Lanjutan**: dompet bersama, asisten PACE, rilis iOS.

Kerjakan fase demi fase. Jangan membangun fitur fase berikutnya sebelum diminta.
