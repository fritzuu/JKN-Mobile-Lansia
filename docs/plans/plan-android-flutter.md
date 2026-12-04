# Plan: Mobile JKN "Mode Lansia" — Native Android App (Flutter / Dart)

## Goal
Menulis ulang seluruh prototipe fungsional **Mobile JKN Mode Lansia** ke dalam aplikasi **Native Android berbasis Flutter (Dart)** pada folder `mobile/`, agar siap dikembangkan berkelanjutan untuk fitur native Android (notifikasi alarm obat terjadwal, dialer telepon darurat, TTS bahasa Indonesia native, biometrik perangkat, dan penyimpanan persisten lokal).

## Arsitektur Kode (`mobile/lib/`)
- `models/jkn_models.dart` — Immutable model classes dengan JSON serialization (`Patient`, `EmergencyContact`, `MedicationItem`, `VisitHistoryItem`, `ScreeningResult`, `QueueTicket`, `ElderPrefs`, `AccountState`).
- `data/mock_patient_data.dart` — Data awal pasien keluarga (`Budi Santoso` & `Siti Rahayu`), pilihan klinik FKTP & RS rujukan, riwayat kunjungan, daftar obat BPJS, generator tanggal minggu depan (`WideDatePicker`), dan FAQ suara.
- `services/` — `StorageService` (`SharedPreferences`), `VoiceService` (`flutter_tts` `id-ID` aman fallback test), dan `TactileService` (`HapticFeedback` & `SystemSound`).
- `state/jkn_controller.dart` — State controller terpusat (`ChangeNotifier`) untuk Login, Registrasi 4 langkah, Pengingat Obat (+ Undo 6 detik), Kontak Darurat CRUD, Skrining 4 pertanyaan, Pemesanan Antrean 2 langkah, Kartu KIS + Ubah FKTP, Ganti Anggota Keluarga, dan 4 Preset Kondisi Khusus (`Mata Buram`, `Silau / Katarak`, `Sulit Warna`, `Tangan Gemetar`).
- `theme/jkn_theme.dart` — Sistem tema **60-30-10** (`#F2F6FC`, `#0A56B3`, `#03543F`, `#92400E`, `#B91C1C`) dengan penyesuaian otomatis *Warm Anti-Glare* (`#FAF6EE`), *High-Contrast Borders*, *Tremor Touch Spacing* (`64dp+`), dan skala huruf **Besar / Ekstra / Jumbo**.
- `widgets/` & `screens/` — Komponen & 10 layar lengkap (*AuthScreen*, *RegisterWizardScreen*, *HomeScreen* dengan 4 ikon 3D & hero gelombang biru, *MenuLainnyaScreen* dengan pencarian fitur, *NotificationsScreen*, *ProfileScreen* dengan switcher keluarga, *CardScreen* dengan Mode Loket & Ubah Klinik, *QueueWizardScreen* + *WideDatePicker*, *TicketScreen*, dan *HelpSosScreen*).

## Tasks
- [x] Task 1: Tata ulang struktur monorepo (`docs/`, `web/`, `mobile/`) dan scaffold proyek Flutter Android + salin aset ilustrasi & ikon.
- [x] Task 2: Implementasikan `models/`, `data/`, `services/`, `state/`, dan `theme/` dengan dukungan lengkap `SharedPreferences`, `flutter_tts`, `url_launcher`, serta 4 preset Kondisi Khusus.
- [x] Task 3: Bangun komponen UI aksesibel (`AccessibleButton`, `ConfirmDialog`, `StatusBadge`, `ElderSettingsSheet`) dan seluruh layar utama + sub-fitur di `screens/`.
- [x] Task 4: Tulis widget & unit test di `mobile/test/widget_test.dart`, lalu verifikasi dengan `flutter analyze`, `flutter test`, dan `flutter build apk --debug`.
