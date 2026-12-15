# ADR-0001: Flutter + Supabase

Tanggal: 15 Desember 2026 · Status: diterima

## Konteks

Spesifikasi awal (`CLAUDE.md`) memakai Flutter + Laravel 11/MySQL/Redis. Permintaan lain menyebut Next.js + Expo + Supabase. Laptop pemilik proyek tidak mampu menjalankan toolchain, sehingga pengembangan dilakukan di environment cloud dan GitHub Actions.

## Keputusan

- Mobile: **Flutter** (Android dulu), sesuai `CLAUDE.md`.
- Backend: **Supabase** (Postgres, Auth, RLS, Storage, Edge Functions) menggantikan Laravel/MySQL/Redis.
- Tidak ada web app dan tidak ada pnpm monorepo untuk saat ini.

## Alasan

- Supabase tidak butuh VPS atau perawatan server; Laravel + MySQL + Redis + Horizon butuh.
- Sebagian besar `CLAUDE.md` (Riverpod, Drift, struktur feature-first, tema) tetap berlaku.
- Semua build dan tes bisa berjalan di cloud; APK diunduh dari GitHub Actions.

## Konsekuensi

- Mesin sinkron offline-first dibuat sendiri di atas RPC Postgres (risiko terbesar; dirancang di Phase 1).
- Skema ada di dua tempat (migration Postgres + Drift); dijaga dengan aturan dan tes.
- Siklus coba di HP lebih lambat (build APK ~5–10 menit) karena tanpa emulator.
- Primary key UUID dari perangkat; uang `bigint`; login via Supabase Auth (`profiles` menggantikan `users`).
