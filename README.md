# PACE — Personal Asset & Cash Envoy

Aplikasi mobile pencatat keuangan pribadi dan perencana anggaran untuk mahasiswa dan pekerja muda.

**Status:** Phase 0 (fondasi). Belum ada fitur keuangan.

| Bagian | Teknologi | Folder |
| --- | --- | --- |
| Mobile | Flutter 3.50 (Android) | `mobile/` |
| Backend | Supabase (Postgres + RLS, Auth) | `supabase/` |
| CI | GitHub Actions (analyze, test, APK, tes RLS) | `.github/workflows/` |

## Dokumentasi

- [`CLAUDE.md`](CLAUDE.md): spesifikasi produk, aturan kode, desain
- [`docs/setup.md`](docs/setup.md): cara kerja tanpa laptop, mengunduh APK dari CI
- [`docs/architecture.md`](docs/architecture.md): lapisan aplikasi dan alur data
- [`docs/security.md`](docs/security.md): aturan keamanan
- [`docs/phase-0-plan.md`](docs/phase-0-plan.md): rencana Phase 0
- [`docs/adr/`](docs/adr/): catatan keputusan arsitektur
