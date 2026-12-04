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
  alamatFaskes: 'Jl. Tangkil Baru No. 12, Baki, Sukoharjo',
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
    alamatFaskes: 'Jl. Tangkil Baru No. 12, Baki, Sukoharjo',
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
    alamat: 'Jl. Tangkil Baru No. 12, Baki, Sukoharjo',
    telepon: '0812-29040202',
    patokan: 'Depan Masjid Al-Falah Tangkil Baru',
    jarakTempuh: '± 5 menit dari rumah (1,2 km)',
    jamPraktik: 'Senin–Sabtu: Pagi 08:00–11:30 • Sore 16:00–19:00 WIB',
    bukaHariIni: true,
    fasilitasLansia: <String>[
      'Lantai 1 tanpa tangga',
      'Tempat duduk tunggu empuk',
      'Parkir dekat pintu masuk',
    ],
  ),
  FktpDirectoryItem(
    id: 'fktp-puskesmas-baki',
    nama: 'PUSKESMAS BAKI',
    alamat: 'Jl. Raya Baki No. 5, Sukoharjo',
    telepon: '0271-621004',
    patokan: 'Sebelah Kantor Kecamatan Baki',
    jarakTempuh: '± 8 menit dari rumah (2,4 km)',
    jamPraktik: 'Senin–Kamis 07:30–12:00 • Jumat–Sabtu 07:30–11:00 WIB',
    bukaHariIni: true,
    fasilitasLansia: <String>[
      'Loket khusus lansia',
      'Tersedia kursi roda',
      'Jalur landai (ram)',
    ],
  ),
  FktpDirectoryItem(
    id: 'fktp-klinik-sentosa',
    nama: 'KLINIK PRATAMA SEHAT SENTOSA',
    alamat: 'Jl. Slamet Riyadi No. 88, Solo Baru',
    telepon: '0271-672119',
    patokan: 'Seberang SPBU Solo Baru',
    jarakTempuh: '± 14 menit dari rumah (4,8 km)',
    jamPraktik: 'Setiap hari (Senin–Minggu): 07:00–20:00 WIB',
    bukaHariIni: true,
    fasilitasLansia: <String>[
      'Apotek langsung di klinik',
      'Tersedia kursi roda',
      'Antar-jemput depan lobi',
    ],
  ),
];

/// Builds structured elder-friendly clinic & referral hospital location cards for [patient].
List<ClinicLocationInfo> buildClinicLocationsForPatient(
  Patient patient, {
  DateTime? now,
}) {
  final DateTime today = (now ?? DateTime.now()).toLocal();
  final bool isSunday = today.weekday == DateTime.sunday;

  final List<ClinicLocationInfo> locations = <ClinicLocationInfo>[
    ClinicLocationInfo(
      id: 'loc-rs-oen',
      nama: 'RS DR. OEN SOLO BARU',
      jenisLabel: 'Rumah Sakit Rujukan',
      isPrimaryClinic: false,
      isReferralHospital: true,
      alamatLengkap: 'Jl. Kompleks Perumahan Solo Baru, Grogol, Sukoharjo',
      patokan: 'Sebelah The Park Mall Solo Baru (masuk gerbang lobi utama)',
      jarakTempuh: '± 12 menit dari rumah (4,5 km)',
      jamPraktik: 'Poli Saraf: Senin–Sabtu, Pagi 08:00–11:00 • Siang 13:00–15:00 WIB',
      bukaHariIni: !isSunday,
      telepon: '0271-620220',
      fasilitasLansia: const <String>[
        'Lift pasien ke poli',
        'Petugas kursi roda di lobi',
        'Loket prioritas lansia BPJS',
      ],
      preselectedFacilityId: 'fac-rs-oen',
    ),
  ];

  FktpDirectoryItem? matchedFktp;
  for (final FktpDirectoryItem item in fktpChoices) {
    if (item.nama == patient.faskesPertama) {
      matchedFktp = item;
      break;
    }
  }

  locations.insert(
    0,
    ClinicLocationInfo(
      id: matchedFktp?.id ?? 'loc-primary-clinic',
      nama: patient.faskesPertama,
      jenisLabel: 'Klinik Utama Anda',
      isPrimaryClinic: true,
      isReferralHospital: false,
      alamatLengkap: matchedFktp?.alamat ?? patient.alamatFaskes,
      patokan: matchedFktp?.patokan.isNotEmpty == true
          ? matchedFktp!.patokan
          : 'Klinik terdaftar di kartu JKN Anda',
      jarakTempuh: matchedFktp?.jarakTempuh.isNotEmpty == true
          ? matchedFktp!.jarakTempuh
          : 'Klinik utama terdekat pilihan Anda',
      jamPraktik: matchedFktp?.jamPraktik ?? 'Senin–Sabtu: 08:00–11:30 & 16:00–19:00 WIB',
      bukaHariIni: !isSunday && (matchedFktp?.bukaHariIni ?? true),
      telepon: patient.teleponFaskes,
      fasilitasLansia: matchedFktp?.fasilitasLansia.isNotEmpty == true
          ? matchedFktp!.fasilitasLansia
          : const <String>['Lantai 1 tanpa tangga', 'Loket ramah lansia'],
      preselectedFacilityId: 'fac-dr-salman',
    ),
  );

  for (final FktpDirectoryItem item in fktpChoices) {
    if (item.nama == patient.faskesPertama) continue;
    locations.add(
      ClinicLocationInfo(
        id: item.id,
        nama: item.nama,
        jenisLabel: 'Klinik / Puskesmas Mitra BPJS',
        isPrimaryClinic: false,
        isReferralHospital: false,
        alamatLengkap: item.alamat,
        patokan: item.patokan,
        jarakTempuh: item.jarakTempuh,
        jamPraktik: item.jamPraktik,
        bukaHariIni: !isSunday || item.id == 'fktp-klinik-sentosa',
        telepon: item.telepon,
        fasilitasLansia: item.fasilitasLansia,
      ),
    );
  }

  return locations;
}

List<FacilityOption> buildFacilitiesForPatient(Patient patient) {
  return [
    const FacilityOption(
      id: 'fac-rs-oen',
      jenis: FacilityType.fkrtl,
      judulSederhana: 'Kontrol Dokter Saraf (Rumah Sakit Rujukan)',
      subjudulJargonLama: 'Rumah sakit rujukan spesialis dengan surat rujukan',
      namaFasilitas: 'RS DR. OEN SOLO BARU',
      namaPoli: 'Poli Saraf — Kontrol Rutin',
      alamat: 'Jl. Kompleks Perumahan Solo Baru, Sukoharjo',
      nomorRujukan: '0151R0081126K000412',
      berlakuSampai: 'Berlaku 90 hari (Rujukan Aktif)',
      hariIniTutup: false,
      jamBuka: ['Pagi (08:00 - 11:00)', 'Siang (13:00 - 15:00)'],
    ),
    FacilityOption(
      id: 'fac-dr-salman',
      jenis: FacilityType.fktp,
      judulSederhana: 'Dokter Keluarga / Klinik Utama',
      subjudulJargonLama: 'Klinik utama atau dokter keluarga untuk periksa rutin',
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

const List<String> _shortMonthNamesId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Formats a [DateTime] into readable Indonesian date format (e.g. `Senin, 4 Desember 2026`).
String formatIndonesianDate(DateTime date) {
  final int dayIdx = date.weekday == 7 ? 0 : date.weekday;
  final String dayName = _weekdayNames[dayIdx];
  final String monthName = _monthNamesId[date.month - 1];
  return '$dayName, ${date.day} $monthName ${date.year}';
}

String _formatShortRange(DateTime start, DateTime end) {
  final String startMonth = _shortMonthNamesId[start.month - 1];
  final String endMonth = _shortMonthNamesId[end.month - 1];
  if (start.month == end.month) {
    return '${start.day}–${end.day} $endMonth';
  }
  return '${start.day} $startMonth–${end.day} $endMonth';
}

List<DayOption> buildDayOptions(bool hariIniTutup, {DateTime? now}) {
  final DateTime today = (now ?? DateTime.now()).toLocal();
  final DateTime d0 = DateTime(today.year, today.month, today.day);
  final DateTime d1 = d0.add(const Duration(days: 1));
  final DateTime d2 = d0.add(const Duration(days: 2));

  final bool d0Sunday = d0.weekday == DateTime.sunday;
  final bool todayClosed = hariIniTutup || d0Sunday;

  return [
    DayOption(
      id: 'hari-ini',
      label: todayClosed ? 'Hari Ini (Tutup)' : 'Hari Ini',
      tanggalLengkap: formatIndonesianDate(d0),
      tersedia: !todayClosed,
      alasanTutup: todayClosed
          ? 'Klinik sudah tutup jam ini. Pilih Besok agar langsung dapat antrean.'
          : null,
    ),
    DayOption(
      id: 'besok',
      label: 'Besok (Disarankan)',
      tanggalLengkap: formatIndonesianDate(d1),
      tersedia: d1.weekday != DateTime.sunday,
      alasanTutup: d1.weekday == DateTime.sunday
          ? 'Besok hari Minggu (klinik tutup). Pilih Lusa atau Pilih Tanggal Lain.'
          : null,
    ),
    DayOption(
      id: 'lusa',
      label: 'Lusa',
      tanggalLengkap: formatIndonesianDate(d2),
      tersedia: d2.weekday != DateTime.sunday,
      alasanTutup: d2.weekday == DateTime.sunday
          ? 'Lusa hari Minggu (klinik tutup). Pilih tanggal lain yang buka.'
          : null,
    ),
  ];
}

const int maxWeekOffset = 3;

List<String> buildWeekLabels({DateTime? now}) {
  final DateTime today = (now ?? DateTime.now()).toLocal();
  final DateTime base = DateTime(today.year, today.month, today.day);
  const List<String> prefixes = <String>[
    '7 Hari Ini',
    'Minggu Depan',
    '2 Minggu Lagi',
    '3 Minggu Lagi',
  ];
  return List<String>.generate(maxWeekOffset + 1, (int offset) {
    final DateTime start = base.add(Duration(days: offset * 7));
    final DateTime end = start.add(const Duration(days: 6));
    return '${prefixes[offset]} (${_formatShortRange(start, end)})';
  });
}

List<String> get weekLabels => buildWeekLabels();

List<DayOption> buildWeekDateOptions(int weekOffset, {DateTime? now}) {
  final int safeOffset = weekOffset.clamp(0, maxWeekOffset);
  final DateTime today = (now ?? DateTime.now()).toLocal();
  final DateTime baseDate = DateTime(today.year, today.month, today.day)
      .add(Duration(days: safeOffset * 7));
  final List<DayOption> options = <DayOption>[];

  for (int i = 0; i < 7; i++) {
    final DateTime current = baseDate.add(Duration(days: i));
    final int dayIdx = current.weekday == 7 ? 0 : current.weekday;
    final String dayName = _weekdayNames[dayIdx];
    final bool isSunday = dayIdx == 0;
    final String tanggalLengkap = formatIndonesianDate(current);
    final String monthPadded = current.month.toString().padLeft(2, '0');
    final String datePadded = current.day.toString().padLeft(2, '0');

    options.add(
      DayOption(
        id: 'tgl-${current.year}-$monthPadded-$datePadded',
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

DayOption findDayOptionById(String dayId, bool hariIniTutup, {DateTime? now}) {
  final List<DayOption> quick = buildDayOptions(hariIniTutup, now: now);
  for (final DayOption d in quick) {
    if (d.id == dayId) return d;
  }
  for (int week = 0; week <= maxWeekOffset; week++) {
    for (final DayOption d in buildWeekDateOptions(week, now: now)) {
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
