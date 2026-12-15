# Arsitektur PACE

```
 HP Android (Flutter)                                    Supabase (cloud)
 ┌───────────────────────────────┐                      ┌─────────────────────────────┐
 │ presentation (screen, widget) │                      │ Auth (email, Google)        │
 │        │ Riverpod             │                      │ Postgres + RLS              │
 │ domain (fungsi murni + test)  │                      │   tabel data pengguna       │
 │        │                      │   sync_push/pull     │   RPC sync_push / sync_pull │
 │ data (repository) ── Drift ───┼──── (HTTPS, JWT) ───▶│ Storage (struk, lampiran)   │
 │        (SQLite lokal)         │                      │ Edge Functions + pg_cron    │
 │ secure storage: sesi, PIN hash│                      │                             │
 └───────────────────────────────┘                      └─────────────────────────────┘
```

## Aturan lapisan

1. **UI tidak membaca Supabase langsung.** UI → provider → repository → Drift. Supabase hanya disentuh oleh `core/sync` dan auth, sehingga aplikasi tetap jalan saat offline.
2. **Logika uang di `domain/`** sebagai fungsi murni tanpa Flutter/DB, wajib unit test.
3. **Skema sumber kebenaran ada di `supabase/migrations/`.** Tabel Drift mencerminkannya.
4. **Konfigurasi** lewat `--dart-define-from-file`. Tanpa konfigurasi, aplikasi berjalan offline.

## Isi saat ini (Phase 0)

| Bagian | Lokasi |
| --- | --- |
| Entry point, inisialisasi | `mobile/lib/main.dart` |
| App, router, provider, tema | `mobile/lib/app/` |
| Format Rupiah, tanggal | `mobile/lib/core/utils/` |
| Logger (diam di release) | `mobile/lib/core/logging/` |
| Database lokal (schemaVersion 1, tabel `sync_state`) | `mobile/lib/core/db/` |
| Klien Supabase + sesi di secure storage | `mobile/lib/core/supabase/` |
| Migration fondasi: `profiles`, `user_settings`, `categories` + RLS | `supabase/migrations/` |
| Tes RLS | `supabase/tests/` |

## Sinkron (dirancang di Phase 1)

- Setiap baris: `id` UUID dari perangkat, `updated_at`, `deleted_at` (soft delete).
- `sync_pull(since)` mengembalikan baris yang berubah sejak cursor; cursor disimpan di tabel lokal `sync_state`.
- `sync_push(changes)` meng-upsert dengan *last-write-wins* berdasarkan `updated_at`. Trigger `private.set_updated_at` mempertahankan `updated_at` kiriman klien, dan hanya mengisi `now()` jika klien tidak mengubahnya.
- Keduanya berjalan sebagai pengguna yang login; RLS tetap berlaku.
