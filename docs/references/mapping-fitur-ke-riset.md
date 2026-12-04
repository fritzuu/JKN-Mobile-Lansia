# Matriks Pemetaan Fitur Aplikasi ke 47 Paper Referensi

Dokumen ini memetakan setiap keputusan desain dan fitur pada **Mobile JKN Mode Lansia** (aplikasi Flutter Android [`mobile/`](../../mobile/) & prototipe Web [`web/`](../../web/)) langsung ke 47 publikasi ilmiah pada [`README.md`](./README.md) (24 di antaranya memiliki PDF *open-access* lokal di [`papers/`](./papers/)), sekaligus merumuskan arah pengembangan fitur lanjutan di Android.

---

## 1. Pemetaan Fitur Eksisting ke Bukti Riset

| Komponen / Fitur Aplikasi | Masalah di Mobile JKN Standar | Keputusan Desain di Proyek Ini | Rujukan Paper (Nomor di `README.md`) |
|---|---|---|---|
| **Beranda 4 Kartu Inti + Hero Wave** | 12–15+ ikon berdesakan, label terpotong, promo banner | Membatasi layar awal tepat **4 fungsi esensial** (Kartu Digital, Antrean Dokter, Pengingat Obat, Telepon Keluarga) dengan ikon 3D besar & nol sub-judul kecil berlebih | `#1` Hawini (2022), `#9` Handasari (2024), `#10` JLISS (2024), `#40` Liu et al. (2021), `#43` Gomez-Hernandez (2023) |
| **Mode Lansia (4 Preset Kondisi Khusus)** | Opsi ukuran huruf & aksesibilitas tidak tersedia atau tersembunyi | Satu tombol mencolok `Mode Lansia >` dengan **4 preset langsung**: *Mata Buram* (Jumbo + Suara), *Silau / Katarak* (Krem Anti-Silau + Animasi Mati), *Susah Bedakan Warna* (Garis Tegas), & *Tangan Gemetar* (`66dp+`) | `#26` Rosliani (2026), `#34` Chen et al. (2013), `#38` Heliyon (2020), `#44` Yeh (2025) |
| **Registrasi 4 Langkah Dibantu Keluarga & Via Anak** | Alur daftar wajib *Captcha*, SMS OTP cepat habis, dan kata sandi rumit | Opsi daftar dibantu **Keluarga / Petugas / Mandiri** dengan *auto-fill demo*, PIN 6 angka besar (opsional sidik jari), dan alur persetujuan *Via Anak* tanpa *Captcha* | `#7` Damanik (2024), `#19` Tamami (2025), `#23` Fauzianto (2025/2026), `#36` Latupite (2018), `#37` Quinn (2019), `#41` Wolff (2022) |
| **Antrean Online 2 Langkah + WideDatePicker** | Navigasi dalam (4–6 layar), jargon FKTP/FKRTL, dan kalender 7 kolom sempit | Wizard **2 langkah**, istilah bahasa Indonesia lugas, chip keluhan sekali ketuk, serta pemilih tanggal **1 kolom lebar per minggu** (*WideDatePicker*) | `#6` Rohmah (2024), `#15` Wicaksono (2025), `#21` Pratama & Suhartanto (2025), `#25` Yusri (2026), `#27` Tandigau (2026), `#29` JKT RS Ciremai (2026) |
| **Kartu KIS Portrait + Mode Loket** | Kartu rotasi landscape otomatis & tertutup *watermark* | Kartu KIS terkunci vertikal (**Portrait**), barcode tegas hitam-putih, tombol **Mode Loket (Kasir)** layar penuh, salin nomor, dan baca suara | `#1` Hawini (2022), `#3` Parera (2023), `#8` Qahar (2024), `#35` Hsieh (2018), `#42` BMC Scoping Review (2022) |
| **Pengingat Obat Harian + Undo 6 Detik** | Tidak terintegrasi jelas atau mudah salah centang pada jari tremor | Daftar obat terbagi jadwal *Pagi / Siang / Malam*, aturan makan, tombol konfirmasi besar, **tombol Batalkan (Undo)** jika salah sentuh, dan tombol hapus `56x56dp` berjarak | `#34` Chen et al. (2013), `#40` Liu et al. (2021), `#45` Selçuk et al. (2025), `#47` Wiecek et al. (2026) |
| **Telepon Keluarga, SOS (165/119) & Konfirmasi Pemaaf** | Nomor darurat keluarga belum dikelola; risiko salah pencet menelepon | Manajemen Kontak Darurat CRUD lengkap (`Utama`, `Ubah`, `Hapus`), pemicu `tel:` dialer native Android, selalu didahului dialog konfirmasi pemaaf | `#4` Aziza (2023), `#32` Harahap (2026), `#41` Wolff (2022), `#43` Gomez-Hernandez (2023) |
| **Panduan Suara (`flutter_tts` `id-ID`) & Getar Taktil** | Instruksi hanya teks pasif; pengguna ragu apakah sentuhan sudah masuk | Pembaca suara Bahasa Indonesia di Hero, Kartu, Tiket, Notifikasi, & FAQ + getar lembut `HapticFeedback` dan bunyi klik rendah (`TactileService`) | `#13` Ulum (2024), `#24` Hidayat (2026), `#33` Jin (2007), `#39` Li et al. (2020/2021), `#46` ACER Review (2025) |

---

## 2. Roadmap Pengembangan Native Android Lanjutan (Berbasis Literatur)
Karena codebase Android sekarang sudah berdiri di Flutter ([`mobile/`](../../mobile/)), fitur berikut sangat direkomendasikan sebagai iterasi berikutnya berdasarkan temuan riset:

1. **Alarm Latar Terjadwal & Latensi Obat (`#45` Selçuk et al., 2025; `#47` Wiecek et al., 2026):**
   - Menggunakan `flutter_local_notifications` + `android_alarm_manager_plus` agar pengingat minum obat berbunyi dengan suara lantang + tombol *"Sudah Diminum"* langsung dari layar kunci.
2. **Biometrik Perangkat Asli (`#23` Fauzianto; `#26` Rosliani, 2026):**
   - Mengganti simulasi sidik jari dengan plugin `local_auth` Android (*BiometricPrompt* sidik jari / wajah) sehingga lansia tidak perlu mengingat kata sandi sama sekali.
3. **Sinkronisasi Portal Keluarga Real-Time (*Dyad Caregiver* — `#37` Quinn, 2019; `#41` Wolff, 2022):**
   - Mengirim notifikasi ke HP anak/pendamping jika obat malam belum ditandai diminum setelah 1 jam atau saat antrean RS berubah menjadi `Menuju RS`.
4. **Filter Tremor Dinamis / *Swabbing Gesture* (`#34` Chen et al., 2013; `#44` Yeh, 2025):**
   - Menambahkan opsi penahanan sentuhan singkat (*touch-hold threshold* 120ms) khusus pada preset *Tangan Gemetar* agar sentuhan goyang sepintas tidak langsung memicu aksi.
5. **Pengujian SUS & UEQ Berpasangan (*Pre/Post Redesign* — `#3`, `#7`, `#14`, `#22`, `#28`, `#29`):**
   - Mengukur skor **System Usability Scale (SUS)**, **UEQ**, dan waktu penyelesaian tugas (`T1–T4`) pada responden lansia (`≥ 60 tahun`) untuk memvalidasi kenaikan skor dari baseline Mobile JKN (`54–69`) menuju target **`≥ 75` (Good/Acceptable)**.
