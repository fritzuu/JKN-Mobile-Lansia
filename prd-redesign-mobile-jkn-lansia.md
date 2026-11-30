# PRD Redesign: Mobile JKN "Mode Lansia" (Inclusive Elderly Healthcare Prototype)

**Versi:** 1.0  
**Basis Dokumen:** `ppt/IMK - Progress Update.pdf` (18 Riset Empiris Mobile JKN 2020–2026), Observasi Langsung 11 Screenshot Aplikasi Mobile JKN (`v4.18.0` — Persona `BUDI SANTOSO`), serta Standar Internasional W3C WAI-AGE / WCAG 2.2, Nielsen Norman Group (*UX Design for Seniors*), ISO 9241-11, dan ISO 25010.

---

## 1. Latar Belakang & Rumusan Masalah Empiris

Transformasi digital BPJS Kesehatan mewajibkan antrean online melalui **Mobile JKN**, padahal mayoritas pasien kontrol rutin penyakit kronis (diabetes, hipertensi, jantung, saraf) adalah **lanjut usia (lansia)** yang mencakup 12%+ populasi pengguna rentan. Riset empiris dalam materi acuan membuktikan adanya **Paradoks Digitalisasi**:

- **Skor Usability Di Bawah Standar Kelayakan:** Skor *System Usability Scale* (SUS) Mobile JKN berada di rentang **54,75 – 65,2** (Fauzi, 2023: `54,75`; Fattahaq, 2023: `60,0`; Nizam dkk., 2026: `65,2`), di bawah ambang layak industri **68,0**.
- **Sentimen Publik Masif (Fauzianto & Rahardi, 2026):** Analisis IndoBERT berbasis ISO 9241-11 pada **4.769 ulasan Google Play Store** (4.025 valid) menunjukkan keluhan terpusat pada **kegagalan autentikasi (SMS OTP, ubah no HP, reset akun)** dan **ketidakjelasan status tiket antrean**.
- **Tinggi Manfaat, Rendah Adopsi Mandiri (Ilyas & Iswati, 2026):** Menggunakan *Technology Acceptance Model* (TAM), lansia memahami manfaat antrean online (*perceived usefulness* tinggi), tetapi *perceived ease-of-use* rendah akibat hambatan fisik & kognitif.
- **Fenomena *Caregiver Proxy* & Hilangnya Otonomi (Rosliani & Hakim, 2026; Slide 7):** Ketakutan salah tekan (*techno-anxiety*: khawatir membatalkan rujukan/kepesertaan), kegagalan OTP karena nomor HP terdaftar di ponsel anak, dan antarmuka *zero-tolerance* memaksa lansia menyerahkan ponsel ke anak/cucu atau satpam RS.

---

## 2. Analisis Aplikasi yang Baik untuk Lansia (PPT + Literatur Internet)

Sintesis dari **Hawini, Restyandito & Sebastian (2022)**, **Zhang (2025)**, **W3C WAI-AGE / WCAG 2.2**, dan **Nielsen Norman Group (NN/g — UX Design for Seniors)**:

| Aspek | Prinsip Ilmiah untuk Lansia | Standar Target pada Redesign |
| :--- | :--- | :--- |
| **Penglihatan (Presbiopia & Katarak)** | Lensa mata menua menguning sehingga sensitivitas kontras turun dan warna biru-abu pudar sulit dibedakan. Hindari dark-mode transparan/glassmorphism atau teks abu-abu di atas putih. | **Warm Daylight High-Contrast** (`#FAF9F2` / `#FFFFFF` + tinta `#0F172A`, rasio kontras **≥ 7:1 WCAG AAA**). Font sans-serif tegas (`Plus Jakarta Sans` / `Inter`), teks utama **18–22pt tebal**, tidak ada teks < 14pt. |
| **Motorik Halus & Tremor** | Penurunan ketangkasan jari memicu *fat-finger error* pada tombol < 48dp dan gestur presisi (pinch, swipe carousel, dropdown sempit). | Target sentuh **56–64 dp minimum** dengan **margin jeda aman 12–16 dp**. Interaksi **single-tap murni** (tanpa carousel geser cepat, tanpa rotasi paksa). |
| **Kognisi & Memori Kerja** | Kapasitas memori kerja menurun; navigasi dalam (4–6 layar) dan >15 ikon memicu disorientasi (*feature bloat*). | **Beranda maksimal 3–4 kartu esensial**. Alur antrean **linear bertahap (maksimal 2 tahap aksi)** dengan progressive disclosure & default cerdas. |
| **Bahasa & Model Mental** | Jargon birokrasi/medis (`FKTP`, `FKRTL`, `Poli Subspesialis`, `PBPU`) tidak dipahami orang tua (Siregar, 2026). | Bahasa Indonesia sehari-hari yang lugas dan instruktif: *Dokter/Klinik Saya*, *Rumah Sakit Rujukan*, *Tiket Antrean Saya*, *Bantuan & Darurat*. |
| **Psikologi & *Error Tolerance*** | Lansia takut "merusak sistem". Tombol harus tampak jelas seperti tombol (*affordance* kuat) dengan konfirmasi yang menenangkan. | Banner jaminan aman (*"Rujukan & kartu Anda aman"*), modal konfirmasi 2-langkah sebelum pembatalan, umpan balik visual + suara (*Text-to-Speech* `id-ID`). |

---

## 3. Audit Kondisi Eksisting Mobile JKN (Berdasarkan 11 Screenshot `v4.18.0`)

Observasi langsung dari akun lansia pada skenario prototipe (**BUDI SANTOSO**, Lahir `12-08-1954` / usia 72 tahun, Kartu `0001234567890`, FKTP `dr. Salman Al Faris`, Rujukan `RS Dr. Oen Solo Baru - SARAF`):

| Layar di Screenshot | Temuan Masalah Empiris & Bug Nyata pada UI Eksisting | Solusi Redesign Mode Lansia |
| :--- | :--- | :--- |
| **Home** (`19.23.15`, `19.23.15 (1)`) | • **Feature bloat:** 12+ ikon kecil (4 kolom), carousel promo terpotong kanan-kiri, search bar terpotong (`Info Pese...`), 5 tab bawah + tombol `Kartu` mengambang.<br>• **Bug layout:** Versi terpotong (`v4.1` / `8.0`), label terpenggal (`Penambah / an Peserta`), ikon SOS terpotong (`SO`). | **Beranda Ultra-Bersih:** Sapaan + Status Aktif Hijau Besar, **Kartu Tiket Aktif** (jika ada), lalu **4 Kartu Aksi Besar**: *Daftar Antrean*, *Kartu BPJS*, *Tiket Saya*, *Bantuan/SOS*. Navigasi bawah cukup **3 tab jelas** tanpa tombol mengambang yang menutupi konten. |
| **Menu Lainnya** (`19.23.18 (2)`) | 15+ ikon tersebar di dua grup dengan label terpotong (`Pendaftara`, `Info Keters`, `Info Jadwal`). | Dihapus dari alur utama lansia; layanan non-esensial tidak membebani beranda. |
| **Kartu Digital** (`19.23.17`) | **Memaksa rotasi landscape!** Tombol kembali `<` kecil menyatu dengan header biru; watermark diagonal NIK & timestamp menimpa teks biodata; ukuran huruf biodata & NIK kecil saat ditunjukkan di loket. | **Tampilan Portrait High-Contrast:** Kartu KIS vertikal stabil tanpa rotasi paksa, Nomor Kartu & NIK ukuran ekstra besar + tombol **Salin** & **Mode Loket (Perbesar Barcode Full-Terang)**. |
| **Antrean FKTP** (`19.23.18 (1)`) | Judul terpotong (`Fasilitas Kesehatan Tingk...`), 5 dropdown bertumpuk, **bug kolom ekstrem** (`Jad / wal / Bel / um / Ters`), status `TUTUP` (`00:00 - 00:00`) menjadi jalan buntu tanpa solusi tanggal berikutnya. | Digabung dalam **Wizard 2-Tahap**: Kartu pilihan jelas *"Dokter Keluarga: dr. Salman Al Faris"*. Jika hari ini tutup, otomatis menyarankan pilihan tombol besar **`Besok`** atau **`Pilih Tanggal Lain`** tanpa dropdown sempit. |
| **Antrean FKRTL / Rujukan** (`19.23.18`) | Judul terpotong (`Faskes Rujukan Tingkat L...`), `No. Rujukan: 0151...` terpotong, tombol gradient ungu-biru besar di kiri bersebelahan dengan teks miring lemah `Dirujuk : 23 Desember 2026`. | Kartu rujukan penuh dengan bahasa lugas: *"Kontrol Dokter Saraf — RS Dr. Oen Solo Baru (Rujukan aktif s/d 23 Des 2026)"*, nomor rujukan utuh, masuk ke alur **Wizard 2-Tahap** yang sama. |
| **Berita & JAMKESNEWS** (`19.23.16 (2)`, `19.23.16 (1)`) | Ruang kosong putih besar, chip terpotong (`Te...`), layar **hitam total** saat membuka `JAMKESNEWS`. | Dikeluarkan dari menu utama Mode Lansia agar tidak memicu disorientasi atau error layar kosong. |
| **FAQ** (`19.23.16`, `19.23.17 (1)`) | Metrik views abu-abu kecil (`9.26M`), teks padat, salah ketik (`istrisuami`), tanpa jalur bantuan manusia. | Diganti **Pusat Bantuan Lugas**: 4 pertanyaan paling sering + tombol **Panggil Pendamping / Hubungi BPJS 165** + panduan suara. |
| **Profil** (`19.23.17 (2)`) | Avatar pria muda untuk pasien lansia 83 tahun; menu tidak relevan (`Kode Referral`, `Bugar`); **`Fitur aksesibilitas` tersembunyi di paling bawah dan terpotong oleh tombol `Kartu`!** | **Pengaturan Mode Lansia & Suara** diletakkan di bagian atas (`Bantuan / Pengaturan` di header). Menambahkan simulasi **Masuk Aman Tanpa Gagal OTP** (PIN Besar + Biometrik + Kode ke HP Pendamping). |

---

## 4. Lingkup Fitur & Alur Produk (PRD)

### 4.1 Target Metrik Keberhasilan (Slide 8)
- Menjawab secara presisi **22–33 masalah antarmuka** dari 18 riset empiris.
- Target peningkatan skor **SUS dari < 65 menjadi > 75 (*Good / Acceptable*)** pada pengujian pengguna lansia.
- **100% elemen interaktif** memenuhi target sentuh `≥ 56px` (utama `64px`), gap `≥ 12px`, dan kontras teks `≥ 7:1` (WCAG AAA).

### 4.2 Arsitektur Informasi (IA) & Layar Utama Prototipe
Prototipe dibangun sebagai aplikasi web interaktif **berbingkai ponsel (`430px` max-width)** yang responsif penuh di ponsel asli, dilengkapi **Panel Evaluasi Ilmiah (hanya tampil di desktop sebelah bingkai ponsel)** agar dosen/penguji dapat melihat pemetaan masalah PPT & screenshot tanpa mengotori antarmuka lansia:

1. **Layar Masuk / Autentikasi Ramah Lansia (Opsional Demo Flow + Quick Masuk):**
   - Solusi Fauzianto (2026): Login dengan **Nomor HP / Kartu BPJS + PIN 6 Digit tombol besar**, atau **1-Tap Simulasi Sidik Jari/Wajah**, serta tombol **"Kirim Kode ke HP Anak/Pendamping"** (mengatasi OTP gagal pada nomor HP keluarga).
   - Default demo bisa langsung masuk sebagai **Bapak Budi Santoso** atau menguji alur masuk dari menu Profil/Kunci.
2. **Beranda Mode Lansia (Max 4 Kartu Esensial):**
   - **Header:** Sapaan personal + lencana status **`BPJS AKTIF & AMAN`** + tombol **`Ukuran Teks (Besar / Ekstra Besar)`** & **`Suara`** (selalu terlihat, tidak disembunyikan di Profil!).
   - **Banner Tiket Aktif (Dinamis):** Jika sudah mengambil antrean, tampil di paling atas dengan Nomor Antrean raksasa (`A-014`) + estimasi jam.
   - **4 Kartu Utama (Single Column, min-height 88px):**
     1. **`Daftar Antrean Berobat`** (Ikon Stetoskop/Kalender + subjudul lugas)
     2. **`Kartu BPJS Digital`** (Ikon Kartu + Nomor `0001234567890`)
     3. **`Tiket & Riwayat Kontrol`** (Ikon Tiket + status rujukan aktif)
     4. **`Bantuan & Darurat (SOS)`** (Ikon Telepon/Bantuan + panggil Pendamping/BPJS 165/IGD)
3. **Alur Pendaftaran Antrean Online — Wizard Maksimal 2 Tahap Aksi:**
   - **Tahap 1 dari 2 (Pilih Layanan, Hari & Jam):**
     - Pilih Pasien (Default terisi: `Bapak Budi Santoso`, tombol besar `Ganti` untuk memilih `Ibu Siti Rahayu`).
     - Pilih Tujuan Berobat (2 Kartu Besar):
       - **Rumah Sakit Rujukan (`RS Dr. Oen Solo Baru — Kontrol Saraf`)**
       - **Dokter / Klinik Utama (`dr. Salman Al Faris — Poli Umum`)**
     - Pilih Hari (*Progressive Week-List Date Picker* bebas kalender kotak 7 kolom sempit): tombol besar `Hari Ini`, `Besok`, `Lusa` (jika hari ini `TUTUP`, otomatis menyarankan `Besok`), plus tombol `Pilih Tanggal Lain (Minggu Depan)` untuk memilih hari kontrol hingga 2–3 minggu ke depan dalam daftar kartu lebar penuh (`min-h-[60px]`).
     - Pilih Jam Praktik (`Pagi 08:45`, `Siang 13:30`, `Sore 16:25`) & Keluhan Cepat (Chip tap seperti *Kontrol Rutin*, *Ambil Obat*, *Pusing/Nyeri* — tanpa wajib mengetik keyboard kecil).
   - **Tahap 2 dari 2 (Periksa & Konfirmasi Aman):**
     - Ringkasan besar & jelas (Tujuan, Dokter/Poli, Hari, Jam, Perkiraan Giliran).
     - Kotak penenang (*Psychological Safety*): *"Menekan tombol ini aman dan tidak mengubah status kepesertaan/rujukan Anda."*
     - Tombol `YA, AMBIL TIKET ANTREAN` (64px) & `Kembali Ubah`.
4. **Layar Tiket Antrean Terkonfirmasi & Pelacakan (Menjawab Santis 2025 & Tandigau 2026):**
   - Nomor Antrean ekstra besar (**48px+ bold**), status 3 tahap (`Tiket Terdaftar` → `Menuju Lokasi` → `Giliran Dipanggil`), estimasi waktu tunggu, tombol **`Bacakan Tiket (Suara)`** (Web Speech API `id-ID`), tombol **`Lihat Rute/Alamat`**, dan **`Batalkan Antrean`** dengan dialog konfirmasi pemaaf (*forgiving UI*).
5. **Layar Kartu BPJS Digital Portrait (Menjawab Masalah Screenshot `19.23.17`):**
   - Tampilan portrait tanpa rotasi paksa, bebas watermark yang menutupi huruf, biodata lengkap `BUDI SANTOSO` (`12-08-1954`, NIK, FKTP `dr. Salman Al Faris`), tombol **`Salin Nomor Kartu`** (dengan feedback banner hijau jelas) dan **`Mode Loket (Perbesar Barcode)`**.
6. **Layar Bantuan, Darurat SOS & Akses Pendamping:**
   - Tombol panggil cepat **`Hubungi Keluarga (Pendamping)`**, **`BPJS Care Center 165`**, **`Panggil Ambulans / IGD 119`**, ditambah 4 FAQ bahasa sederhana dan pengaturan **`Mode Suara Otomatis`** + **`Ukuran Teks`**.

---

## 5. Spesifikasi Design System & Aksesibilitas (Non-Negotiable)

- **Palet Warna (WCAG AAA Daylight Medical):**
  - Latar Utama: `#FAF9F2` (Warm Paper — mengurangi silau pada mata lansia)
  - Permukaan Kartu: `#FFFFFF` dengan border solid tegas `#CBD5E1` (1.5px–2px, bukan blur transparan)
  - Teks Utama: `#0F172A` (Kontras > 15:1)
  - Teks Sekunder: `#334155` (Kontras > 9.5:1 — dilarang keras memakai abu-abu pudar!)
  - Aksen Primer (BPJS Medical Teal/Emerald): `#046C4E` dengan teks `#FFFFFF` (Kontras ~6.6:1; untuk teks besar 18pt+ memenuhi AAA, atau `#03543F` = **8.9:1** untuk teks normal AAA!)
  - Aksen Sekunder (Deep Navy): `#0A4D8C` dengan teks `#FFFFFF` (Kontras **8.5:1**)
  - Peringatan / SOS: `#B91C1C` (Kontras **6.5:1**; `#991B1B` = **8.3:1** AAA)
- **Tipografi & Dimensi:**
  - Skala font normal: Body `18px` (`1.125rem`), Label tombol `20px` bold, Heading `24–28px` bold, Nomor Antrean `48–56px` extrabold.
  - Skala font Ekstra Besar (+20%): Body `22px`, Label tombol `24px`, Heading `30px`.
  - Target sentuh minimum semua elemen interaktif: `min-h-[56px]` (primer `min-h-[64px]`), jarak antar tombol `gap-3` / `gap-4` (`12px–16px`).
- **Kualitas Rekayasa Perangkat Lunak:**
  - Strict TypeScript (`no any`), validasi state/form dengan **Zod**, komponen terfokus (SRP), loading/empty/error states eksplisit, dan verifikasi otomatis via `tsc --noEmit`, `eslint`, dan `vitest` (pengujian browser dilakukan langsung oleh pengguna).
