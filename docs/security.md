# Keamanan PACE

Aturan tetap. Perubahan pada aturan ini dicatat sebagai ADR.

## Data di server

- **RLS aktif di setiap tabel `public`.** Kebijakan memakai `(select auth.uid())` (dievaluasi sekali per query, bukan per baris).
- Setiap tabel baru wajib punya tes pgTAP yang membuktikan pengguna A tidak bisa membaca/mengubah data pengguna B, dan `anon` tidak melihat apa pun.
- Klien tidak boleh hard-delete; hapus = `deleted_at`.
- Kolom yang dikontrol server (mis. `profiles.plan`) tidak diberi hak `UPDATE` ke klien. Diuji di `supabase/tests/rls_foundation.test.sql`.
- Fungsi `security definer` hanya di schema `private`, dengan `search_path = ''` dan `EXECUTE` dicabut dari `anon`/`authenticated`.
- Kategori bawaan (`user_id` null) hanya bisa dibaca.

## Kunci dan rahasia

- Aplikasi hanya membawa URL proyek + **publishable key** (publik; aman karena RLS).
- `service_role` / secret key hanya di secret Edge Function atau GitHub Actions. Tidak pernah di repo, APK, atau `env/*.json`.
- `mobile/env/*.json` (kecuali `example.json`), `.env*`, keystore, dan `key.properties` ada di `.gitignore`.
- Aktifkan *secret scanning + push protection* di pengaturan repo GitHub.

## Di perangkat

- Sesi Supabase disimpan di `flutter_secure_storage` (Android Keystore), bukan SharedPreferences.
- Hash PIN hanya di perangkat (secure storage), tidak dikirim ke server. Biometrik lewat `local_auth` (Phase 1).
- Logger (`core/logging`) diam di build release. `print` dilarang oleh lint (`avoid_print: error`). Nominal dan saldo tidak boleh di-log, bahkan di debug.
- Font dibundel di APK; tidak ada unduhan font saat runtime.
- Enkripsi SQLite lokal (SQLCipher atau tidak) diputuskan di Phase 1.

## Auth

- Panjang password minimum 8 (`supabase/config.jsonc`). Samakan di dashboard proyek cloud.
- Login anonim nonaktif.

## Rilis dan data pribadi

- Keystore rilis disimpan sebagai GitHub secret (base64).
- Sebelum rilis publik: ekspor data dan hapus akun (UU PDP No. 27/2022), kebijakan privasi, dan Supabase Pro (backup harian).
