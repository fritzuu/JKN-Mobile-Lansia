# Mobile JKN "Mode Lansia" — Monorepo Web & Android Native (Flutter)

Proyek ini berisi redesain antarmuka aplikasi **Mobile JKN** berbasis bukti riset IMK (**18 Studi Empiris 2020–2026 & WCAG AAA**) untuk memulihkan kemandirian pasien lanjut usia, dalam dua platform:

## Struktur Folder
- [`docs/`](./docs/) — Dokumen spesifikasi, riset, dan rencana kerja:
  - [`DESIGN.md`](./docs/DESIGN.md) — Sistem visual *60-30-10* (`#0A56B3` Royal JKN Blue + status semantik + penyesuaian kondisi khusus).
  - [`prd-redesign-mobile-jkn-lansia.md`](./docs/prd-redesign-mobile-jkn-lansia.md) — Product Requirements Document.
  - [`plans/plan-website.md`](./docs/plans/plan-website.md) — Rencana & arsitektur versi Web Komparasi.
  - [`plans/plan-android-flutter.md`](./docs/plans/plan-android-flutter.md) — Rencana & arsitektur aplikasi Android Native Flutter.
  - [`references/`](./docs/references/) — **31 Paper Referensi Ilmiah** (Mobile JKN, ergonomi lansia, tremor, kepatuhan obat, *voice UI*, & *caregiver proxy*) beserta matriks pemetaan fiturnya.
  - [`ppt/IMK - Progress Update.pdf`](./docs/ppt/IMK%20-%20Progress%20Update.pdf) — Slide riset & matriks usability IMK.
- [`web/`](./web/) — Prototipe Web & Studi Komparasi *Side-by-Side* (React 19, TypeScript, Vite 8, Tailwind CSS v4, Vitest).
  - Jalankan: `cd web && npm install && npm run dev`
  - Verifikasi: `cd web && npx tsc -b && npm run lint && npm run test && npm run build`
- [`mobile/`](./mobile/) — Aplikasi **Native Android** ditulis ulang dalam **Dart / Flutter 3.47+**:
  - Jalankan: `cd mobile && flutter pub get && flutter run`
  - Verifikasi: `cd mobile && flutter analyze && flutter test && flutter build apk --debug`
