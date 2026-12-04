# PRD Redesign v2.0: Mobile JKN "Mode Lansia" (Fully Functional Prototype)

**Versi:** 2.0 (End-to-End Functional Prototype)  
**Basis Ilmiah:** `ppt/IMK - Progress Update.pdf` (18 Riset Empiris Mobile JKN 2020–2026), Observasi Langsung 11 Screenshot Mobile JKN (`v4.18.0`), serta Standar W3C WAI-AGE / WCAG 2.2 AAA, Nielsen Norman Group (*UX Design for Seniors*), dan Gerontechnology.  
**Panduan Visual:** [DESIGN.md](./DESIGN.md)

---

## 1. Tujuan Produk v2.0
Mengembangkan prototipe **Mobile JKN Mode Lansia** menjadi aplikasi fungsional lengkap dari **hulu ke hilir**—mulai dari **registrasi akun baru yang ramah pendamping/petugas**, pengelolaan **multi-kontak darurat**, layanan inti Mobile JKN (antrean FKTP/FKRTL, kartu KIS portrait, riwayat pelayanan, daftar obat ditanggung, info & ubah faskes, skrining kesehatan), hingga **pengingat obat harian & detail kenyamanan taktil** bagi pasien lanjut usia.

---

## 2. Arsitektur Alur & Fitur Fungsional Lengkap

### A. Onboarding & Registrasi Akun Baru (`Caregiver-Assisted & Mandiri`)
Menjawab temuan **Fauzianto (2026)** & **Slide 7 (*Caregiver Proxy*)** dimana proses daftar Mobile JKN eksisting (NIK + Captcha + SMS OTP + Password rumit) sering gagal:
1. **Layar Selamat Datang / Masuk:**
   - Pilihan langsung:
     - **Daftar Akun Baru** (wizard bertahap untuk pasien baru yang dibantu Anak/Petugas atau Mandiri).
     - **Masuk ke Akun Terdaftar** (Sidik Jari/Wajah, Keypad PIN 6 Angka besar, atau Kirim Izin ke HP Pendamping).
     - **Coba Cepat Akun Contoh (Bapak Budi Santoso)** untuk demo instan dosen/penguji.
2. **Wizard Registrasi 4 Langkah Ramah Lansia:**
   - **Langkah 1 — Siapa yang Membantu Daftar?** Pilihan 3 kartu besar: *Anak / Keluarga*, *Petugas Klinik / RS*, atau *Saya Sendiri (Lansia)*.
   - **Langkah 2 — Data Peserta BPJS:** Input besar NIK (16 digit) atau Nomor Kartu BPJS (13 digit), Nama Lengkap, Tanggal Lahir, dan pilihan Faskes Utama (*Klinik / Dokter Keluarga*), dengan validasi Zod real-time berbahasa lugas + tombol **"Isi Contoh Data"** untuk simulasi cepat.
   - **Langkah 3 — Tambah Kontak Darurat Pertama (Wajib/Disarankan):** Nama Pendamping, Hubungan (`Anak` / `Pasangan` / `Kerabat` / `Petugas`), dan Nomor HP aktif (sekaligus alternatif penerima kode verifikasi selain nomor HP lansia).
   - **Langkah 4 — Buat PIN 6 Angka & Kenyamanan Layar:** Keypad angka besar (`56px+`), pilih ukuran huruf (`Besar` / `Ekstra Besar`) dan panduan suara, lalu akun otomatis tersimpan di `localStorage` dan masuk ke Beranda sesuai nama pasien baru tersebut.

### B. Manajemen Kontak Darurat & Pendamping (CRUD Penuh)
- Lansia atau pendamping dapat melihat daftar seluruh kontak darurat di tab **Bantuan** maupun **Profil/Kartu**.
- Fitur fungsional penuh:
  - **Tambah Kontak Darurat Baru** (Nama, Hubungan, Nomor HP dengan validasi Zod).
  - **Jadikan Kontak Utama** (tampil paling atas dengan lencana `UTAMA`).
  - **Ubah / Hapus Kontak** (hapus memakai dialog konfirmasi pemaaf).
  - **1-Ketuk Hubungi Kontak** (konfirmasi pemaaf + simulasi tersambung + dukungan tautan `tel:` untuk HP asli).

### C. Beranda Mode Lansia (Tetap Maksimal 4 Kartu Esensial)
Menjaga kepatuhan mutlak terhadap **Slide 6 PPT** (*feature bloat prevention*):
- Sapaan dinamis nama pasien yang sedang login + lencana **`BPJS AKTIF & AMAN`**.
- **Banner Pengingat Hari Ini (Ringkas):** Menampilkan jumlah obat yang belum diminum hari ini atau jadwal tiket aktif.
- **4 Kartu Utama:**
  1. **`1. Daftar Antrean Berobat`** → Wizard 2 langkah (FKTP / FKRTL + *Progressive Week-List Date Picker* bebas kalender 7 kolom sempit + sesi Pagi/Siang/Sore + chip keluhan).
  2. **`2. Tiket, Obat & Riwayat`** → Tiket aktif (Check-in tiba di lokasi, perkiraan jam akurat, pembatalan aman terpisah), **Pengingat Minum Obat Harian** (tambah obat + centang taktil dengan fitur **Undo 6 detik**), **Info Obat Ditanggung BPJS**, dan **Riwayat Pelayanan**.
  3. **`3. Kartu BPJS & Info Peserta`** → Kartu Indonesia Sehat **Portrait** (anti-rotasi, bebas watermark menutupi huruf), **Mode Loket**, Salin Nomor Kartu, Pengalih Anggota Keluarga, serta **Ubah Faskes Utama / Nomor HP** ala Mobile JKN versi sederhana.
  4. **`4. Bantuan, Darurat & Skrining`** → Daftar **Kontak Darurat CRUD**, BPJS 165, IGD 119, **Skrining Kesehatan Mandiri Lansia** (4 pertanyaan kronis interaktif dengan hasil bahasa lugas), 4 FAQ, serta Pengaturan Kenyamanan (Ukuran Huruf, Panduan Suara, Efek Ketuk/Getar, Ganti/Daftar Akun).

### D. Detail Kenyamanan Kecil (*Tactile & Sensory Comfort Details*)
- **Sistem Warna Bebas Silau & Bebas Bias Biru:** Pergeseran penuh ke palet *Warm Parchment* (`#FAF6EE`), kartu *Warm Ivory* (`#FFFDF9`), tinta *Espresso Charcoal* (`#1C1917`), aksen *Deep Medical Forest* (`#03543F`) & *Warm Amber* (`#92400E`).
- **Umpan Balik Multi-Sensori:** Nada konfirmasi rendah lembut (*presbycusis-safe*, 320–440 Hz lewat Web Audio API) + getar taktil halus (`navigator.vibrate(20)`) yang bisa dinyalakan/dimatikan.
- **Panduan Suara Cerdas (Hybrid Audio Engine):** Memakai 27 klip MP3 studio untuk prompt standar demo dan otomatis memakai `SpeechSynthesis` lokal bersih ketika membacakan nama akun/kontak darurat/obat baru yang didaftarkan pengguna!
- **Auto Scroll-to-Top & Label Permanen:** Setiap perpindahan tab/langkah otomatis menggulir ke atas, dan label teks tombol `Aa Besar/Ekstra` & `Suara` selalu tampil jelas di header atas.

---

## 3. Batasan Rekayasa & Verifikasi
- Seluruh state akun, kontak darurat, daftar obat, hasil skrining, tiket antrean, dan riwayat tersimpan persisten di `localStorage` dengan validasi **Zod** (zero `any`).
- Verifikasi wajib lulus: `npx tsc --noEmit`, `npm run lint`, `npm run test` (unit + integrasi end-to-end registrasi, kontak darurat, obat, skrining, antrean, dan kartu), serta `npm run build`.
