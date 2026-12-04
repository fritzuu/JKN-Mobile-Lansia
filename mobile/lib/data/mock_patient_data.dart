import '../models/jkn_models.dart';

const Patient defaultPatientData = Patient(
  id: 'pasien-utama',
  nama: 'BUDI SANTOSO',
  sapaan: 'Bapak Budi Santoso',
  nomorKartu: '0001234567890',
  nik: '3311011208540001',
  tanggalLahir: '12-08-1954',
  usiaTahun: 72,
  alamat: 'JL. MERDEKA NO. 14, BAKI, KABUPATEN SUKOHARJO',
  faskesPertama: 'DR. SALMAN AL FARIS',
  alamatFaskes: 'TANGKIL BARU',
  teleponFaskes: '0812-29040202',
  statusAktif: true,
  kelasRawat: 'Kelas I — Semua Keluarga Terlindungi',
  namaPendamping: 'Ibu Sari (Anak)',
  teleponPendamping: '0812-3456-7890',
);

const List<Patient> defaultFamilyMembers = [
  defaultPatientData,
  Patient(
    id: 'pasien-istri',
    nama: 'SITI RAHAYU',
    sapaan: 'Ibu Siti Rahayu',
    nomorKartu: '0001234567891',
    nik: '3311015405570002',
    tanggalLahir: '14-05-1957',
    usiaTahun: 69,
    alamat: 'JL. MERDEKA NO. 14, BAKI, KABUPATEN SUKOHARJO',
    faskesPertama: 'DR. SALMAN AL FARIS',
    alamatFaskes: 'TANGKIL BARU',
    teleponFaskes: '0812-29040202',
    statusAktif: true,
    kelasRawat: 'Kelas I — Semua Keluarga Terlindungi',
    namaPendamping: 'Ibu Sari (Anak)',
    teleponPendamping: '0812-3456-7890',
  ),
];

const List<FktpDirectoryItem> fktpChoices = [
  FktpDirectoryItem(
    id: 'fktp-salman',
    nama: 'DR. SALMAN AL FARIS',
    alamat: 'TANGKIL BARU',
    telepon: '0812-29040202',
  ),
  FktpDirectoryItem(
    id: 'fktp-puskesmas-baki',
    nama: 'PUSKESMAS BAKI',
    alamat: 'JL. RAYA BAKI NO. 5, SUKOHARJO',
    telepon: '0271-621004',
  ),
  FktpDirectoryItem(
    id: 'fktp-klinik-sentosa',
    nama: 'KLINIK PRATAMA SEHAT SENTOSA',
    alamat: 'JL. SLAMET RIYADI NO. 88, SOLO BARU',
    telepon: '0271-672119',
  ),
];

List<FacilityOption> buildFacilitiesForPatient(Patient patient) {
  return [
    const FacilityOption(
      id: 'fac-rs-oen',
      jenis: FacilityType.fkrtl,
      judulSederhana: 'Kontrol Dokter Saraf (Rumah Sakit Rujukan)',
      subjudulJargonLama: 'Menggantikan: FKRTL / Poli Subspesialis',
      namaFasilitas: 'RS DR. OEN SOLO BARU',
      namaPoli: 'Poli Saraf — Kontrol Rutin',
      alamat: 'Jl. Kompleks Perumahan Solo Baru, Sukoharjo',
      nomorRujukan: '0151R0081126K000412',
      berlakuSampai: '23 Desember 2026',
      hariIniTutup: false,
      jamBuka: ['Pagi (08:00 - 11:00)', 'Siang (13:00 - 15:00)'],
    ),
    FacilityOption(
      id: 'fac-dr-salman',
      jenis: FacilityType.fktp,
      judulSederhana: 'Dokter Keluarga / Klinik Utama',
      subjudulJargonLama: 'Menggantikan: FKTP / Fasilitas Kesehatan Tingkat Pertama',
      namaFasilitas: patient.faskesPertama,
      namaPoli: 'Dokter Umum — Pemeriksaan & Resep',
      alamat: '${patient.alamatFaskes} • Telp: ${patient.teleponFaskes}',
      hariIniTutup: true,
      jamBuka: ['Pagi (08:00 - 11:30)', 'Sore (16:00 - 19:00)'],
    ),
  ];
}

const List<EmergencyContact> defaultEmergencyContacts = [
  EmergencyContact(
    id: 'ec-ibu-sari',
    nama: 'Ibu Sari',
    hubungan: 'Anak',
    nomorHp: '0812-3456-7890',
    utama: true,
  ),
  EmergencyContact(
    id: 'ec-pak-rt',
    nama: 'Bapak Hendra',
    hubungan: 'Tetangga / Ketua RT',
    nomorHp: '0813-2244-5566',
    utama: false,
  ),
];

const List<MedicationItem> defaultMedications = [
  MedicationItem(
    id: 'med-amlodipine',
    namaObat: 'Amlodipine (Tekanan Darah)',
    dosis: '1 Tablet (5 mg) sesudah makan',
    jadwal: MedicationSchedule.pagi,
    sudahDiminum: false,
  ),
  MedicationItem(
    id: 'med-metformin',
    namaObat: 'Metformin (Gula Darah)',
    dosis: '1 Tablet (500 mg) bersama makan',
    jadwal: MedicationSchedule.siang,
    sudahDiminum: false,
  ),
  MedicationItem(
    id: 'med-vitb',
    namaObat: 'Vitamin B Kompleks Saraf',
    dosis: '1 Tablet sebelum tidur',
    jadwal: MedicationSchedule.malam,
    sudahDiminum: false,
  ),
];

const List<VisitHistoryItem> defaultVisitHistory = [
  VisitHistoryItem(
    id: 'visit-1',
    tanggal: '12 November 2026',
    namaFasilitas: 'RS DR. OEN SOLO BARU',
    poli: 'Poli Saraf',
    dokter: 'dr. Hendro Wijaya, Sp.N',
    diagnosaRingkas: 'Kontrol rutin saraf & tekanan darah stabil',
    resepObat: 'Amlodipine 5mg (30 tablet), Vitamin B1/B6/B12',
  ),
  VisitHistoryItem(
    id: 'visit-2',
    tanggal: '28 Oktober 2026',
    namaFasilitas: 'DR. SALMAN AL FARIS',
    poli: 'Dokter Umum',
    dokter: 'dr. Salman Al Faris',
    diagnosaRingkas: 'Perpanjangan surat rujukan kontrol RS & cek gula darah',
    resepObat: 'Metformin 500mg (30 tablet)',
  ),
];

const List<CoveredMedicineInfo> coveredMedicines = [
  CoveredMedicineInfo(
    id: 'cov-1',
    nama: 'Amlodipine 5 mg / 10 mg',
    kegunaan: 'Obat penurun tekanan darah tinggi (Hipertensi)',
    catatan: 'Ditanggung penuh BPJS (Program Rujuk Balik / PRB 30 hari)',
  ),
  CoveredMedicineInfo(
    id: 'cov-2',
    nama: 'Metformin 500 mg',
    kegunaan: 'Obat pengontrol gula darah (Diabetes Tipe 2)',
    catatan: 'Ditanggung penuh BPJS sesuai resep dokter',
  ),
  CoveredMedicineInfo(
    id: 'cov-3',
    nama: 'Simvastatin 10 mg / 20 mg',
    kegunaan: 'Obat penurun kolesterol darah',
    catatan: 'Diminum malam hari, ditanggung BPJS sesuai indikasi',
  ),
  CoveredMedicineInfo(
    id: 'cov-4',
    nama: 'Mecobalamin / Vitamin B12',
    kegunaan: 'Suplemen kesehatan saraf tepi (kesemutan/kebas)',
    catatan: 'Tersedia di Poli Saraf rumah sakit rujukan BPJS',
  ),
];

AccountState createDefaultAccountState() {
  return const AccountState(
    activeProfile: defaultPatientData,
    familyMembers: defaultFamilyMembers,
    pinCode: '120854',
    helperRole: RegistrationHelper.keluarga,
    isCustomAccount: false,
    emergencyContacts: defaultEmergencyContacts,
    medications: defaultMedications,
    visitHistory: defaultVisitHistory,
    lastScreening: null,
  );
}

List<DayOption> buildDayOptions(bool hariIniTutup) {
  return [
    DayOption(
      id: 'hari-ini',
      label: hariIniTutup ? 'Hari Ini (Tutup)' : 'Hari Ini',
      tanggalLengkap: 'Minggu, 29 November 2026',
      tersedia: !hariIniTutup,
      alasanTutup: hariIniTutup
          ? 'Klinik sudah tutup jam ini. Pilih Besok agar langsung dapat antrean.'
          : null,
    ),
    const DayOption(
      id: 'besok',
      label: 'Besok (Disarankan)',
      tanggalLengkap: 'Senin, 30 November 2026',
      tersedia: true,
    ),
    const DayOption(
      id: 'lusa',
      label: 'Lusa',
      tanggalLengkap: 'Selasa, 1 Desember 2026',
      tersedia: true,
    ),
  ];
}

const List<String> _weekdayNames = [
  'Minggu',
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
];

const List<String> _monthNamesId = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const int maxWeekOffset = 3;

const List<String> weekLabels = [
  'Minggu Ini (30 Nov – 6 Des)',
  'Minggu Depan (7 – 13 Des)',
  '2 Minggu Lagi (14 – 20 Des)',
  '3 Minggu Lagi (21 – 27 Des)',
];

List<DayOption> buildWeekDateOptions(int weekOffset) {
  final safeOffset = weekOffset.clamp(0, maxWeekOffset);
  final baseDate = DateTime.utc(2026, 11, 30 + safeOffset * 7);
  final options = <DayOption>[];

  for (var i = 0; i < 7; i++) {
    final current = baseDate.add(Duration(days: i));
    final dayIdx = current.weekday == 7 ? 0 : current.weekday;
    final dayName = _weekdayNames[dayIdx];
    final dateNum = current.day;
    final monthName = _monthNamesId[current.month - 1];
    final year = current.year;
    final isSunday = dayIdx == 0;
    final tanggalLengkap = '$dayName, $dateNum $monthName $year';
    final monthPadded = current.month.toString().padLeft(2, '0');
    final datePadded = dateNum.toString().padLeft(2, '0');

    options.add(
      DayOption(
        id: 'tgl-$year-$monthPadded-$datePadded',
        label: isSunday ? '$dayName (Libur / Tutup)' : tanggalLengkap,
        tanggalLengkap: tanggalLengkap,
        tersedia: !isSunday,
        alasanTutup:
            isSunday ? 'Layanan rawat jalan reguler libur hari Minggu.' : null,
      ),
    );
  }
  return options;
}

DayOption findDayOptionById(String dayId, bool hariIniTutup) {
  final quick = buildDayOptions(hariIniTutup);
  for (final d in quick) {
    if (d.id == dayId) return d;
  }
  for (var week = 0; week <= maxWeekOffset; week++) {
    for (final d in buildWeekDateOptions(week)) {
      if (d.id == dayId) return d;
    }
  }
  return quick[1];
}

const List<String> symptomChips = [
  'Kontrol Rutin & Ambil Obat',
  'Pemeriksaan Tekanan Darah / Gula',
  'Pusing / Nyeri Sendi',
  'Minta Surat Rujukan Baru',
];

const List<FaqItem> simpleFaqs = [
  FaqItem(
    id: 'faq-1',
    pertanyaan:
        'Apakah daftar antrean di sini bisa membatalkan rujukan atau kartu BPJS saya?',
    jawaban:
        'Tidak. Mendaftar antrean hanya memesan nomor giliran periksa. Status kartu BPJS dan surat rujukan Anda tetap aman.',
  ),
  FaqItem(
    id: 'faq-2',
    pertanyaan: 'Bagaimana jika saya berhalangan hadir setelah ambil nomor?',
    jawaban:
        'Buka menu Tiket Saya lalu tekan tombol Batalkan Tiket Antrean. Anda bisa mendaftar ulang kapan saja di hari lain.',
  ),
  FaqItem(
    id: 'faq-3',
    pertanyaan: 'Apa yang harus dibawa saat datang ke klinik atau rumah sakit?',
    jawaban:
        'Cukup bawa KTP asli dan tunjukkan layar Kartu BPJS atau nomor Tiket Antrean di aplikasi ini kepada petugas.',
  ),
  FaqItem(
    id: 'faq-4',
    pertanyaan: 'Bagaimana jika nomor HP terdaftar di HP anak saya?',
    jawaban:
        'Gunakan tombol PIN 6 Angka atau fitur Kirim Izin Masuk ke Keluarga saat login agar tidak terhambat SMS OTP.',
  ),
];
