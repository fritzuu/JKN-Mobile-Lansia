# JKN-Mobile-Lansia

Prototipe web mobile interaktif **Mobile JKN "Mode Lansia"** berbasis React + TypeScript + Tailwind CSS v4 untuk proyek akhir Interaksi Manusia & Komputer (IMK). Redesign ini disusun berdasarkan sintesis **18 riset empiris Mobile JKN (2020–2026)** di `ppt/IMK - Progress Update.pdf` serta standar aksesibilitas **W3C WAI-AGE / WCAG 2.2** dan **Nielsen Norman Group (*UX Design for Seniors*)**.

## Fitur Utama Mode Lansia
- **Aksesibilitas Permanen (WCAG AAA):** Palet terang hangat kontras tinggi (`#FAF9F2` / `#FFFFFF` + `#0F172A` / `#03543F`), font *Atkinson Hyperlegible Next*, target sentuh `56–64 px`, tombol ubah ukuran huruf (`Aa Besar / Ekstra`), dan panduan suara (`27` klip MP3 Bahasa Indonesia bebas letupan di akhir kalimat).
- **Beranda 4 Kartu Esensial:** Menghilangkan *feature bloat* (15+ ikon) menjadi 4 kartu utama (*Daftar Antrean*, *Kartu BPJS Digital*, *Tiket & Jadwal Kontrol*, *Bantuan & Darurat SOS*) + *banner* Tiket Aktif.
- **Wizard Antrean 2 Langkah + Progressive Date Picker:** Pemilih tanggal berbasis daftar kartu lebar multi-minggu (tanpa kalender 7 kolom sempit), saran otomatis hari berikutnya bila hari ini tutup, dan konfirmasi pemaaf (*forgiving UI*).
- **Kartu BPJS Digital Portrait & Mode Loket:** Tanpa rotasi paksa *landscape* dan bebas *watermark* yang menutupi teks biodata, dilengkapi fitur salin nomor kartu dan *Mode Loket*.
- **Autentikasi Ramah Lansia & Bantuan SOS:** Simulasi masuk via Sidik Jari/Wajah, Keypad PIN besar, atau Persetujuan Keluarga (tanpa hambatan gagal SMS OTP), serta tombol panggil pendamping/BPJS 165/IGD 119.

## Dokumen Terkait
- [PRD Redesign Mobile JKN Lansia](./prd-redesign-mobile-jkn-lansia.md)
- [Plan Implementasi](./plan-mobile-jkn-lansia.md)
- [Presentasi Riset IMK](./ppt/IMK%20-%20Progress%20Update.pdf)

## Menjalankan Proyek

```bash
npm install
npm run dev
```

## Verifikasi Kualitas

```bash
npx tsc --noEmit
npm run lint
npm run test
npm run build
```
