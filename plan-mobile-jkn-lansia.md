# Plan: Mobile JKN "Mode Lansia" Fully Functional Prototype v2.0

## Goal
Meningkatkan prototipe menjadi aplikasi Mobile JKN khusus lansia yang fungsional penuh (registrasi dibantu pendamping, manajemen kontak darurat, layanan obat/riwayat/faskes/skrining, desain optik lansia `#FAF6EE`, dan kontrol taktil/audio) sesuai `DESIGN.md` dan `prd-redesign-mobile-jkn-lansia.md`.

## Tasks
- [x] Task 1: Perbarui token optik lansia (`#FAF6EE`, `#FFFDF9`, `#1C1917`, `#03543F`, `#92400E`) di `index.css` & komponen UI, serta buat layanan umpan balik taktil/nada rendah (`tactileFeedback.ts`) + hybrid speech (`speechService.ts`) → Verify: `tsc --noEmit` & `speechService.test.ts` lulus.
- [x] Task 2: Perluas skema Zod (`AccountProfile`, `EmergencyContact`, `MedicationItem`, `VisitHistoryItem`, `ScreeningResult`) dan `storageService.ts` untuk persistensi penuh akun hasil registrasi, kontak darurat, dan obat → Verify: Unit test skema & storage di `jknSchemas.test.ts` lulus.
- [x] Task 3: Bangun `RegisterWizardScreen.tsx` (4 langkah registrasi dibantu Anak/Petugas/Mandiri + tambah kontak darurat pertama + buat PIN 6 angka) dan perbarui `AuthScreen.tsx` agar mendukung akun terdaftar dinamis → Verify: Test registrasi akun baru berhasil login & muncul di Beranda.
- [x] Task 4: Implementasikan manajemen `EmergencyContactsManager` (tambah, set utama, ubah, hapus pemaaf, dan panggil) di tab Bantuan & integrasikan dengan data akun aktif → Verify: Test CRUD kontak darurat dan dialog konfirmasi panggilan lulus.
- [x] Task 5: Lengkapi fitur fungsional Mobile JKN ramah lansia: Pengingat Minum Obat (+Undo 6 detik & tambah obat), Riwayat Pelayanan & Info Obat Ditanggung di `TicketScreen.tsx`, Ubah Faskes/No HP di `CardScreen.tsx`, serta Skrining Kesehatan 4 pertanyaan di `HelpSosScreen.tsx` → Verify: Test interaktif seluruh fitur layanan baru lulus.
- [x] Task 6: Sinkronkan seluruh layar (`HomeScreen`, `WizardStepOne`, `WizardStepTwo`, `PhoneShell`, `App.tsx`) agar memakai profil akun dinamis hasil registrasi & desain optik `DESIGN.md` → Verify: Tidak ada lagi nama pasien hardcoded dan `EvidenceSidebar` tetap bersih.
- [x] Task 7: Jalankan verifikasi penuh (`npx tsc --noEmit`, `npm run lint`, `npm run test`, `npm run build`) dan jalankan kembali server Vite dev → Verify: Semua check 0 error, seluruh test lulus, dan `http://localhost:5173/` siap diuji.

## Done When
- [x] Alur dari Registrasi Akun Baru → Tambah Kontak Darurat → Pengingat Obat/Skrining → Antrean 2 Langkah → Kartu Portrait & Ubah Faskes berjalan utuh dan persisten.
- [x] Seluruh pemeriksaan statis, lint, unit/integration test, dan build produksi lulus tanpa error.
