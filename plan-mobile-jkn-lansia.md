# Plan: Prototipe Redesign Mobile JKN "Mode Lansia"

## Goal
Membangun prototipe web mobile interaktif Mobile JKN khusus lansia berbasis React + TypeScript sesuai `prd-redesign-mobile-jkn-lansia.md` dan matriks bukti ilmiah di `ppt/IMK - Progress Update.pdf`.

## Tech Stack
- React 19 + TypeScript (strict) + Vite + Tailwind CSS v4 + Lucide Icons + Zod
- Verifikasi: `tsc --noEmit`, `eslint`, `vitest` + `@testing-library/react` (user menguji UI langsung di browser)

## Tasks
- [x] Task 1: Inisialisasi proyek Vite React TypeScript, Tailwind CSS v4, Lucide Icons, Zod, dan Vitest di root proyek → Verify: `npm run build` dan `npx tsc --noEmit` sukses tanpa error.
- [x] Task 2: Buat token aksesibilitas lansia WCAG AAA (warna `#FAF9F2`/`#03543F`/`#0F172A`, skala teks Besar & Ekstra Besar, kelas target sentuh `56–64px`) serta tipe & skema Zod data pasien `BUDI SANTOSO` → Verify: Type-check lulus dan unit test skema validasi data pasien/rujukan lulus.
- [x] Task 3: Bangun shell mobile viewport (`max-w-[430px]`), header aksesibilitas permanen (ukuran teks & suara), 4-tab navigasi bawah bebas overlap, serta panel perbandingan ilmiah desktop (tersembunyi di layar HP) → Verify: Render shell & toggle ukuran teks mengubah ukuran font global di test DOM.
- [x] Task 4: Implementasikan Beranda Mode Lansia (maksimal 4 kartu esensial + banner tiket aktif) dan alur masuk ramah lansia (PIN besar, simulasi biometrik, opsi OTP pendamping) → Verify: Test memastikan maksimal 4 kartu utama di beranda dan status login/pendamping berfungsi.
- [x] Task 5: Implementasikan Wizard Antrean Berobat maksimal 2 tahap (Tahap 1: pilih FKTP/FKRTL, hari cerdas anti-dead-end tutup, jam, chip keluhan; Tahap 2: ringkasan aman + konfirmasi) → Verify: Alur end-to-end FKTP & FKRTL menghasilkan tiket aktif dalam 2 langkah tanpa dropdown bertingkat.
- [x] Task 6: Implementasikan Layar Tiket Antrean Aktif (nomor besar, progres 3 tahap, pembatalan pemaaf 2-langkah, Web Speech TTS `id-ID`) dan Kartu KIS Digital Portrait anti-rotasi + Mode Loket → Verify: Test alur batal tiket, salin nomor kartu, dan mode perbesar barcode lulus.
- [x] Task 7: Implementasikan Layar Bantuan & Darurat SOS (panggil keluarga/165/119, 4 FAQ bahasa sederhana, pengaturan suara) → Verify: Semua tombol bantuan tampil dengan konfirmasi aman.
- [x] Task 8: Jalankan full verification loop (`npx tsc --noEmit`, `npm run lint`, `npm run test`, `npm run build`) dan serahkan URL lokal ke user untuk pengujian langsung di browser → Verify: Seluruh check lolos 0 error dan 0 test gagal.

## Done When
- [x] Semua 8 task terverifikasi hijau (`tsc`, `lint`, `vitest`, `build`) tanpa membuka Chrome otomatis.
- [x] Prototipe menjawab seluruh 5 parameter matriks Slide 6 PPT dan masalah nyata di 11 screenshot Mobile JKN.
