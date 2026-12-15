# PACE — Rencana Phase 0 (Fondasi)

Status: **dikerjakan**. Lihat bagian 10 untuk hasil dan penyimpangan dari rencana.
Tanggal: 15 Desember 2026.

Phase 0 bukan fitur. Tujuannya: repo, toolchain, CI, backend, dan aturan dasar siap, sehingga Phase 1 (MVP di `CLAUDE.md`) bisa langsung mengerjakan fitur.

---

## 1. Hasil asesmen

### Repository

| Item | Kondisi |
| --- | --- |
| Isi | `README.md` (2 baris) dan `CLAUDE.md` (spesifikasi produk). Belum ada kode. |
| Branch | `main` (hanya initial commit), `claude/pace-repo-architecture-assessment-j62dcp` |
| Konfigurasi | Tidak ada: belum ada `.gitignore`, CI, lint, atau file env. |

Kesimpulan: repo kosong, tidak ada kode yang perlu dipertahankan atau dimigrasi.

### Environment cloud (PACE-Development)

| Alat | Kondisi |
| --- | --- |
| OS | Ubuntu 24.04, 4 CPU, 15 GB RAM |
| Node.js / npm / pnpm | 22.23 / 10.9 / 12.29 (tidak dipakai lagi; lihat catatan setup script) |
| Docker | Ada (dibutuhkan untuk Supabase lokal) |
| Flutter / Dart | **Belum terpasang**. SDK bisa diunduh (storage.googleapis.com dan pub.dev bisa diakses). Stable saat ini: Flutter 3.50.3 / Dart 3.14.3. |
| Android SDK | **Belum terpasang**. Host `dl.google.com` baru diizinkan di environment ini. |
| Supabase CLI | Belum terpasang. Bisa lewat npm (`supabase` 3.6.0). |
| Image Docker Supabase | `public.ecr.aws` bisa diakses. |

Catatan setup script environment: script yang tersimpan sekarang menyiapkan Node/pnpm dan memanggil `.claude/setup.sh` yang tidak ada di repo. Setelah Flutter berhasil dipasang di Phase 0, setup script akan diganti agar memasang Flutter, Android SDK, dan Supabase CLI (perlu persetujuan Anda saat diusulkan).

### Keputusan stack

Diputuskan: **Flutter + Supabase**. Alasan: laptop tidak bisa menjalankan toolchain; semua dikerjakan di cloud, dan Supabase menghapus kebutuhan VPS untuk Laravel/MySQL/Redis. Rencana awal dengan Next.js, Expo, dan pnpm monorepo **dibatalkan**. `CLAUDE.md` sudah diperbarui (tech stack, struktur repo, aturan backend, skema `profiles`, uang `bigint`).

---

## 2. Arsitektur

```
 HP Android (Flutter)                                    Supabase (cloud)
 ┌───────────────────────────────┐                      ┌─────────────────────────────┐
 │ presentation (screen, widget) │                      │ Auth (email, Google)        │
 │        │ Riverpod             │                      │ Postgres + RLS              │
 │ domain (fungsi murni + test)  │                      │   tabel data pengguna       │
 │        │                      │   sync_push/pull     │   RPC sync_push / sync_pull │
 │ data (repository) ── Drift ───┼──── (HTTPS, JWT) ───▶│ Storage (struk, lampiran)   │
 │        (SQLite lokal)         │                      │ Edge Functions (FCM, AI,    │
 │ secure storage: sesi, PIN hash│                      │   ekspor, OCR)  + pg_cron   │
 └───────────────────────────────┘                      └─────────────────────────────┘
          ▲
          │ APK dari GitHub Actions
```

Prinsip:

1. **UI tidak pernah membaca Supabase langsung.** UI → provider → repository → Drift. Supabase hanya disentuh oleh modul `core/sync` dan auth. Dengan begitu aplikasi tetap jalan saat offline.
2. **Logika uang di `domain/` sebagai fungsi murni** (tanpa Flutter, tanpa DB) dan wajib ada unit test.
3. **Satu sumber kebenaran skema ada di `supabase/migrations/`.** Tabel Drift mencerminkannya; Phase 0 menambahkan tes yang membandingkan daftar kolom keduanya agar tidak melenceng.
4. **Sinkron**: setiap baris membawa `id` UUID, `updated_at`, `deleted_at`. `sync_pull(since)` mengembalikan baris yang berubah; `sync_push(changes)` meng-upsert dengan aturan last-write-wins. Keduanya berjalan sebagai pengguna yang login (RLS tetap berlaku). Desain detail dan implementasinya di Phase 1; Phase 0 hanya menyiapkan kolom dan konvensinya.

---

## 3. Struktur repository final

```
pace/
├── CLAUDE.md
├── README.md
├── .gitignore
├── .github/
│   └── workflows/
│       ├── mobile.yml          # analyze, test, build APK debug (artifact)
│       └── supabase.yml        # supabase start, db lint, test db (pgTAP)
├── docs/
│   ├── phase-0-plan.md         # dokumen ini
│   ├── architecture.md
│   ├── setup.md                # cara kerja tanpa laptop: cloud + APK
│   ├── security.md
│   └── adr/                    # catatan keputusan (0001-flutter-supabase.md, ...)
├── mobile/
│   ├── pubspec.yaml
│   ├── analysis_options.yaml
│   ├── l10n.yaml
│   ├── env/
│   │   └── example.json        # contoh; dev.json/prod.json di-gitignore
│   ├── assets/fonts/           # Orbitron, Rajdhani, Inter (dibundel, tidak diunduh saat runtime)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/                # app.dart, router.dart, theme/ (PaceColors, typography), di
│   │   ├── core/
│   │   │   ├── config/         # baca dart-define
│   │   │   ├── db/             # Drift database, schemaVersion 1
│   │   │   ├── supabase/       # inisialisasi client
│   │   │   ├── sync/           # (kosong di Phase 0, diisi Phase 1)
│   │   │   ├── logging/        # logger yang diam di build release
│   │   │   ├── utils/          # money.dart (format Rupiah), dates.dart
│   │   │   └── widgets/hud/    # (diisi Phase 1)
│   │   ├── features/           # folder fitur dibuat saat fitur dikerjakan
│   │   └── l10n/               # app_id.arb, app_en.arb
│   └── test/
│       └── core/utils/         # tes format Rupiah, tanggal
└── supabase/
    ├── config.toml
    ├── migrations/
    │   └── <ts>_foundation.sql # extension, fungsi updated_at, profiles, user_settings, RLS
    ├── seed.sql                # kategori bawaan
    ├── functions/              # (kosong di Phase 0)
    └── tests/
        └── rls_foundation.test.sql
```

Hanya Android yang dibuat di Phase 0 (`flutter create --platforms android`). iOS ditambahkan di fase 4 sesuai roadmap.

---

## 4. Rencana dependency

Versi terbaru per 15 Desember 2026 (dicek di pub.dev / npm). Dikunci di `pubspec.lock` saat scaffold.

### Dipasang di Phase 0

| Paket | Versi | Untuk |
| --- | --- | --- |
| flutter_riverpod, riverpod_annotation | 3.5.0, 4.0.8 | State management |
| go_router | 18.2.1 | Navigasi |
| drift, drift_flutter | 2.36.0, 0.3.1 | SQLite lokal |
| supabase_flutter | 2.18.5 | Auth + koneksi backend |
| flutter_secure_storage | 11.2.0 | Sesi dan hash PIN |
| intl, flutter_localizations | 0.20.3, SDK | Format angka/tanggal, i18n ID/EN |
| uuid | 4.7.0 | ID baris di perangkat |
| google_fonts | 9.0.0 | Font, dengan file dibundel di `assets/` |
| **dev:** riverpod_generator, drift_dev, build_runner | 4.0.10, 2.36.0, 2.17.1 | Codegen |
| **dev:** very_good_analysis | 11.1.0 | Aturan lint ketat |
| **dev:** mocktail | 1.0.5 | Mock untuk tes |

Catatan: `sqlite3_flutter_libs` sudah berstatus EOL; `drift_flutter` dipakai sebagai gantinya.

### Ditunda sampai fiturnya dikerjakan

| Paket | Fase | Untuk |
| --- | --- | --- |
| fl_chart 1.3.2 | 1 | Sparkline, ring, bar |
| local_auth 3.0.3 | 1 | Kunci biometrik |
| connectivity_plus 7.3.2 | 1 | Status sinkron |
| home_widget 0.11.0 | 2 | Widget home screen |
| firebase_messaging 17.2.0 | 2 | Push notification |
| freezed / json_serializable | Jika perlu | Model data; tidak dipasang dulu agar codegen tetap sedikit |

### Toolchain

| Alat | Versi | Catatan |
| --- | --- | --- |
| Flutter / Dart | 3.50.3 / 3.14.3 | Dikunci di CI (`subosito/flutter-action` dengan versi eksplisit) |
| Android SDK | platform & build-tools terbaru yang didukung Flutter | Java 17 |
| Supabase CLI | 3.6.0 | Migrasi, Supabase lokal, pgTAP |

---

## 5. Keamanan

| Area | Aturan |
| --- | --- |
| Akses data | RLS aktif di **setiap** tabel `public`. Kebijakan default `user_id = auth.uid()`. Tidak ada tabel tanpa kebijakan. Tes pgTAP membuktikan pengguna A tidak bisa membaca atau mengubah data pengguna B. |
| Kunci API | Aplikasi hanya membawa URL + publishable key (memang publik, aman karena RLS). `service_role` key hanya di secret Edge Function / GitHub Actions, tidak pernah di repo atau APK. |
| Rahasia di repo | `.gitignore` untuk `env/*.json` (kecuali example), `.env`, keystore. Tambah secret scanning GitHub (push protection). |
| PIN | Hash PIN (dengan salt, algoritma lambat) disimpan hanya di `flutter_secure_storage`; tidak dikirim ke server. Biometrik lewat `local_auth`. |
| Sesi | Token Supabase disimpan di secure storage, bukan SharedPreferences. |
| Log | Logger internal mati di build release; nominal dan data keuangan tidak pernah dicetak. Ada tes/lint sederhana yang melarang `print` langsung. |
| Storage | Bucket privat; path `{user_id}/...`; kebijakan Storage membatasi ke pemilik. Akses lewat signed URL. |
| AI / pihak ketiga | Kunci API AI dan OCR hanya di Edge Function. Data yang dikirim ke AI diminimalkan; dijelaskan di kebijakan privasi. (Fase 3–4) |
| Data pribadi | Sesuai UU PDP No. 27/2022: fitur ekspor data dan hapus akun (termasuk data di Supabase) masuk roadmap sebelum rilis publik. |
| Database lokal | SQLite di HP tidak terenkripsi secara default. Diputuskan di Phase 1 apakah memakai SQLCipher (lebih aman, build lebih berat) atau mengandalkan enkripsi perangkat Android + kunci PIN. |
| Rilis | Keystore rilis disimpan sebagai GitHub secret (base64), tidak di repo. |

---

## 6. Risiko teknis

| Risiko | Dampak | Mitigasi |
| --- | --- | --- |
| Mesin sinkron dibuat sendiri | Tinggi: bug bisa menghilangkan/menggandakan transaksi | Desain tertulis sebelum kode, `sync_push/pull` di Postgres dengan tes pgTAP, tes unit sisi Dart. Alternatif PowerSync dievaluasi di awal Phase 1. |
| Skema di dua tempat (Postgres + Drift) | Sedang: kolom melenceng | Tes otomatis membandingkan kolom; aturan di `CLAUDE.md`. |
| Siklus coba lambat (tanpa emulator) | Sedang: tiap percobaan = build APK 5–10 menit | Logika di fungsi murni + widget test supaya sebagian besar bisa dicek tanpa HP; APK hanya untuk cek visual. |
| Supabase free tier | Proyek dijeda setelah 1 minggu tanpa aktivitas; tidak ada backup harian | Cukup untuk pengembangan; naik ke Pro sebelum ada pengguna nyata. |
| Deteksi notifikasi bank (fase 3) | Tinggi: Google Play membatasi izin NotificationListener | Riset kebijakan Play sebelum fase 3; mungkin hanya untuk distribusi di luar Play atau butuh deklarasi khusus. |
| Widget home screen (fase 2) | Sedang: butuh kode native Kotlin | `home_widget` + layout native; dikerjakan terpisah. |
| Rilis iOS (fase 4) | Butuh macOS untuk build | Runner macOS di GitHub Actions atau Codemagic. |
| Multi-mata uang | Sedang: aturan "integer rupiah" tidak cukup untuk USD | MVP hanya IDR; desain mata uang lain diputuskan di fase 3. |

---

## 7. Tugas Phase 0

Urutan dikerjakan dari atas. Setiap tugas = satu commit atau lebih, semuanya di branch ini.

| # | Tugas | Hasil | Cek selesai |
| --- | --- | --- | --- |
| 0.1 | Pasang Flutter, Android SDK, Supabase CLI di environment | Toolchain jalan di cloud | `flutter doctor` tanpa error Android |
| 0.2 | Perbarui setup script environment | Sesi baru langsung siap | Diusulkan ke Anda untuk disetujui |
| 0.3 | `.gitignore`, rapikan `README.md` | Repo bersih | — |
| 0.4 | `flutter create` di `mobile/` (Android saja), pasang dependency Phase 0, `very_good_analysis` | Proyek Flutter kosong | `flutter analyze` bersih, `flutter test` hijau |
| 0.5 | Kerangka folder `app/`, `core/`, `features/`; router + layar placeholder | Struktur sesuai `CLAUDE.md` | Aplikasi terbuka di APK |
| 0.6 | Tema: `PaceColors` (dark + light), tipografi dengan font dibundel | Token desain siap dipakai | Widget test tema |
| 0.7 | `core/utils/money.dart` (format `Rp 1.541.000`, `Rp 2,17jt`, `Rp 610rb`) dan `dates.dart` (UTC ↔ Asia/Jakarta, minggu mulai Senin) | Utilitas dasar | Unit test termasuk angka negatif, 0, batas jt/rb |
| 0.8 | i18n: `l10n.yaml`, ARB `id` (default) dan `en` | Teks UI siap diterjemahkan | Build sukses |
| 0.9 | Logger yang diam di release | Aturan "jangan log data keuangan" terjaga | Unit test |
| 0.10 | Drift: database `schemaVersion 1` dengan tabel meta sinkron saja | Pipeline codegen jalan | `build_runner` + tes buka DB in-memory |
| 0.11 | Config: `--dart-define-from-file`, `env/example.json`, inisialisasi Supabase client | Aplikasi tahu URL/key tanpa hardcode | Aplikasi tetap jalan tanpa env (mode offline) |
| 0.12 | `supabase init`; migration fondasi: fungsi `set_updated_at`, `profiles` + trigger buat profil saat sign-up, `user_settings`, RLS; `seed.sql` kategori bawaan | Backend dasar | `supabase db reset` sukses, `supabase db lint` bersih |
| 0.13 | Tes pgTAP RLS untuk `profiles` & `user_settings` | Bukti isolasi antar pengguna | `supabase test db` hijau |
| 0.14 | GitHub Actions `mobile.yml` (analyze, test, build APK debug sebagai artifact) dan `supabase.yml` (db reset + lint + test) | CI aktif di setiap push | Workflow hijau, APK bisa diunduh |
| 0.15 | Dokumentasi (bagian 8) + ADR-0001 | Keputusan tercatat | — |
| 0.16 | (Butuh persetujuan) Buat proyek Supabase cloud, region Singapura, lalu terapkan migration | Backend online untuk APK | Login uji dari APK |

Di luar cakupan Phase 0: semua fitur MVP (akun, transaksi, budget, Home, laporan, sinkron), komponen HUD, auth UI.

---

## 8. Rencana dokumentasi

| Dokumen | Isi | Kapan |
| --- | --- | --- |
| `CLAUDE.md` | Spesifikasi produk + aturan kode (sudah diperbarui ke Supabase) | Diperbarui tiap keputusan besar |
| `README.md` | Ringkasan proyek, status, tautan ke docs | Phase 0 |
| `docs/setup.md` | Cara kerja tanpa laptop: environment cloud, menjalankan tes, mengunduh APK dari Actions, memasang di HP | Phase 0 |
| `docs/architecture.md` | Lapisan aplikasi, alur data, desain sinkron | Phase 0 (kerangka), Phase 1 (sinkron) |
| `docs/security.md` | Isi bagian 5 dalam bentuk aturan tetap | Phase 0 |
| `docs/adr/` | ADR-0001 Flutter + Supabase; berikutnya: strategi sinkron, enkripsi DB lokal | Saat keputusan dibuat |

---

## 9. Pertanyaan terbuka (perlu jawaban Anda)

1. **Desain**: permintaan awal menyebut gambar referensi bertema turquoise/cyan/teal/navy/ungu, tetapi `CLAUDE.md` memakai tema Neon HUD magenta–cyan. Gambarnya belum saya terima. Ikuti `CLAUDE.md`, atau kirim gambarnya?
2. **Application ID** Android (misalnya `id.pace.app`) dan nama yang tampil di HP (`PACE`?). Application ID tidak bisa diubah setelah rilis di Play Store.
3. **Proyek Supabase**: boleh saya buat proyek baru di akun Supabase Anda (region Singapura, free tier) di tugas 0.16? Atau Anda sudah punya proyek?
4. **Login MVP**: email + password saja dulu, atau langsung Google? Google butuh OAuth client di Google Cloud Console yang harus Anda buat.
5. **Versi Android minimum**: usul Android 8.0 (API 26) agar menjangkau HP murah yang umum dipakai mahasiswa.
6. **Distribusi awal**: APK langsung dari GitHub (cukup untuk sekarang) atau Play Store internal testing (butuh akun Google Play Developer, US$25)?

---

## 10. Hasil pelaksanaan (15 Desember 2026)

Pertanyaan terbuka belum dijawab, jadi dipakai nilai usulan: tema Neon HUD dari `CLAUDE.md`, Application ID `id.pace.app`, nama `PACE`, login email dulu, Android minimum 8.0 (API 26), distribusi APK dari GitHub. Proyek Supabase cloud (0.16) **belum dibuat**, menunggu izin.

| # | Status | Catatan |
| --- | --- | --- |
| 0.1 | Selesai | Flutter 3.50.3, Android SDK (platform 36), Supabase CLI 3.6.0 di environment cloud |
| 0.2 | Belum | Setup script environment diusulkan terpisah |
| 0.3 | Selesai | `.gitignore` root dan `mobile/`, README |
| 0.4–0.11 | Selesai | Lihat penyimpangan di bawah |
| 0.12–0.13 | Selesai | `supabase db lint` bersih, `supabase test db` 20/20 |
| 0.14 | Selesai | `mobile.yml`, `supabase.yml` |
| 0.15 | Selesai | `docs/setup.md`, `architecture.md`, `security.md`, ADR-0001 |
| 0.16 | Menunggu izin | — |

Penyimpangan dari rencana:

- **`google_fonts` tidak dipakai.** Font dideklarasikan langsung di `pubspec.yaml` dari `assets/fonts/` (lebih sederhana, tetap offline). Lisensi OFL didaftarkan di `LicenseRegistry`.
- **`flutter_localizations` tidak dipakai.** Flutter 3.50 memindahkan Material ke paket `material_ui`, yang sudah menyediakan `GlobalMaterialLocalizations`.
- **Kategori bawaan ada di migration, bukan `seed.sql`.** `seed.sql` hanya jalan di lokal; kategori bawaan juga dibutuhkan di proyek cloud. ID-nya tetap (UUID tetap) agar semua perangkat merujuk baris yang sama.
- **Tabel `categories` sudah dibuat di Phase 0** karena kategori bawaan termasuk tugas 0.12.
- **Trigger `updated_at` mempertahankan nilai dari klien**, sesuai kebutuhan last-write-wins.
- **`profiles.plan` tidak bisa diubah klien** (hak `UPDATE` per kolom), supaya pengguna tidak bisa menjadikan dirinya Premium sendiri.
