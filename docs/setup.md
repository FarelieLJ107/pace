# Setup pengembangan (tanpa laptop)

Semua pekerjaan berat berjalan di cloud. Laptop cukup untuk membuka browser; HP Android untuk mencoba aplikasi.

## Mencoba aplikasi di HP

1. Buka tab **Actions** di GitHub → workflow **mobile** → run terbaru yang hijau.
2. Di bagian **Artifacts**, unduh `pace-debug-apk` (zip berisi `app-debug.apk`).
3. Pindahkan APK ke HP, izinkan "instal dari sumber tidak dikenal", lalu pasang.

APK debug tanpa konfigurasi server berjalan dalam **mode offline**.

## Toolchain (environment cloud / CI)

| Alat | Versi |
| --- | --- |
| Flutter / Dart | 3.50.3 / 3.14.3 |
| Java | 17 (CI), 21 (environment cloud) |
| Android SDK | platform 36, build-tools 36 (dipasang Gradle bila perlu) |
| Supabase CLI | 3.6.0 (via npm `supabase`) |
| Docker | untuk Supabase lokal |

Di environment cloud, Flutter ada di `/opt/flutter` dan Android SDK di `/opt/android-sdk`:

```bash
export PATH=/opt/flutter/bin:$PATH ANDROID_HOME=/opt/android-sdk
```

## Perintah harian

```bash
# Mobile
cd mobile
flutter pub get
dart run build_runner build      # setelah mengubah tabel Drift
flutter gen-l10n                 # setelah mengubah file .arb
flutter analyze
flutter test
flutter build apk --debug

# Backend (butuh Docker berjalan)
supabase start -x realtime,storage-api,imgproxy,kong,mailpit,postgrest,postgres-meta,studio,edge-runtime,logflare,vector,supavisor
supabase db reset                # terapkan ulang semua migration
supabase db lint --level warning --fail-on warning
supabase test db                 # tes RLS (pgTAP)
```

File hasil generate (`*.g.dart`, `lib/l10n/app_localizations*.dart`) ikut di-commit. CI gagal jika file tersebut tidak sesuai dengan sumbernya.

## Menghubungkan ke Supabase

Salin `mobile/env/example.json` menjadi `mobile/env/dev.json` (tidak di-commit), isi URL dan **publishable key** proyek, lalu:

```bash
flutter build apk --debug --dart-define-from-file=env/dev.json
```

Jangan pernah menaruh `service_role` / secret key di file ini.
