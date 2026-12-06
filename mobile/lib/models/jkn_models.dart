enum TextScale { besar, ekstra, jumbo }

enum AccessibilityPreset { standar, buram, silau, kontras, tremor }

enum HapticStrength { mati, lembut, kuat }

enum AuthMode { pin, biometrik, pendamping }

enum RegistrationHelper { keluarga, petugas, mandiri }

enum FacilityType { fkrtl, fktp, kantorCabang }

enum QueueFlowType { fktp, fkrtl, kantorCabang }

enum QueueStatusStep { terdaftar, menuju, dipanggil }

enum MedicationSchedule { pagi, siang, malam }

enum ScreeningRisk { rendah, sedang, tinggi }

enum TabRoute { beranda, menu, notifikasi, profil }

String medicationScheduleLabel(MedicationSchedule s) {
  return switch (s) {
    MedicationSchedule.pagi => 'Pagi',
    MedicationSchedule.siang => 'Siang',
    MedicationSchedule.malam => 'Malam',
  };
}

(int, int) defaultAlarmHourMinute(MedicationSchedule s) {
  return switch (s) {
    MedicationSchedule.pagi => (7, 0),
    MedicationSchedule.siang => (12, 30),
    MedicationSchedule.malam => (19, 30),
  };
}

String formatHourMinuteWib(int hour, int minute) {
  final String h = hour.clamp(0, 23).toString().padLeft(2, '0');
  final String m = minute.clamp(0, 59).toString().padLeft(2, '0');
  return '$h:$m WIB';
}

String screeningRiskLabel(ScreeningRisk r) {
  return switch (r) {
    ScreeningRisk.rendah => 'Rendah',
    ScreeningRisk.sedang => 'Sedang',
    ScreeningRisk.tinggi => 'Perlu Periksa Dokter',
  };
}

class Patient {
  const Patient({
    required this.id,
    required this.nama,
    required this.sapaan,
    required this.nomorKartu,
    required this.nik,
    required this.tanggalLahir,
    required this.usiaTahun,
    required this.alamat,
    required this.faskesPertama,
    required this.alamatFaskes,
    required this.teleponFaskes,
    required this.statusAktif,
    required this.kelasRawat,
    required this.namaPendamping,
    required this.teleponPendamping,
  });

  final String id;
  final String nama;
  final String sapaan;
  final String nomorKartu;
  final String nik;
  final String tanggalLahir;
  final int usiaTahun;
  final String alamat;
  final String faskesPertama;
  final String alamatFaskes;
  final String teleponFaskes;
  final bool statusAktif;
  final String kelasRawat;
  final String namaPendamping;
  final String teleponPendamping;

  Patient copyWith({
    String? alamat,
    String? faskesPertama,
    String? alamatFaskes,
    String? teleponFaskes,
    String? namaPendamping,
    String? teleponPendamping,
  }) {
    return Patient(
      id: id,
      nama: nama,
      sapaan: sapaan,
      nomorKartu: nomorKartu,
      nik: nik,
      tanggalLahir: tanggalLahir,
      usiaTahun: usiaTahun,
      alamat: alamat ?? this.alamat,
      faskesPertama: faskesPertama ?? this.faskesPertama,
      alamatFaskes: alamatFaskes ?? this.alamatFaskes,
      teleponFaskes: teleponFaskes ?? this.teleponFaskes,
      statusAktif: statusAktif,
      kelasRawat: kelasRawat,
      namaPendamping: namaPendamping ?? this.namaPendamping,
      teleponPendamping: teleponPendamping ?? this.teleponPendamping,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'sapaan': sapaan,
        'nomorKartu': nomorKartu,
        'nik': nik,
        'tanggalLahir': tanggalLahir,
        'usiaTahun': usiaTahun,
        'alamat': alamat,
        'faskesPertama': faskesPertama,
        'alamatFaskes': alamatFaskes,
        'teleponFaskes': teleponFaskes,
        'statusAktif': statusAktif,
        'kelasRawat': kelasRawat,
        'namaPendamping': namaPendamping,
        'teleponPendamping': teleponPendamping,
      };

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      nama: json['nama'] as String,
      sapaan: json['sapaan'] as String,
      nomorKartu: json['nomorKartu'] as String,
      nik: json['nik'] as String,
      tanggalLahir: json['tanggalLahir'] as String,
      usiaTahun: (json['usiaTahun'] as num).toInt(),
      alamat: json['alamat'] as String,
      faskesPertama: json['faskesPertama'] as String,
      alamatFaskes: json['alamatFaskes'] as String,
      teleponFaskes: json['teleponFaskes'] as String,
      statusAktif: json['statusAktif'] as bool,
      kelasRawat: json['kelasRawat'] as String,
      namaPendamping: json['namaPendamping'] as String,
      teleponPendamping: json['teleponPendamping'] as String,
    );
  }
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.nama,
    required this.hubungan,
    required this.nomorHp,
    required this.utama,
  });

  final String id;
  final String nama;
  final String hubungan;
  final String nomorHp;
  final bool utama;

  EmergencyContact copyWith({
    String? nama,
    String? hubungan,
    String? nomorHp,
    bool? utama,
  }) {
    return EmergencyContact(
      id: id,
      nama: nama ?? this.nama,
      hubungan: hubungan ?? this.hubungan,
      nomorHp: nomorHp ?? this.nomorHp,
      utama: utama ?? this.utama,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'hubungan': hubungan,
        'nomorHp': nomorHp,
        'utama': utama,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String,
      nama: json['nama'] as String,
      hubungan: json['hubungan'] as String,
      nomorHp: json['nomorHp'] as String,
      utama: json['utama'] as bool,
    );
  }
}

/// Ensures at most one contact is marked primary and places it at index `0`.
List<EmergencyContact> normalizeEmergencyContacts(List<EmergencyContact> contacts) {
  if (contacts.isEmpty) return const <EmergencyContact>[];
  final int existingPrimaryIdx = contacts.indexWhere((EmergencyContact c) => c.utama);
  final int primaryIdx = existingPrimaryIdx >= 0 ? existingPrimaryIdx : 0;
  final EmergencyContact primary = contacts[primaryIdx].copyWith(utama: true);
  return <EmergencyContact>[
    primary,
    for (int i = 0; i < contacts.length; i++)
      if (i != primaryIdx) contacts[i].copyWith(utama: false),
  ];
}

class MedicationItem {
  const MedicationItem({
    required this.id,
    required this.namaObat,
    required this.dosis,
    required this.jadwal,
    required this.sudahDiminum,
    this.alarmHour,
    this.alarmMinute,
  });

  final String id;
  final String namaObat;
  final String dosis;
  final MedicationSchedule jadwal;
  final bool sudahDiminum;
  final int? alarmHour;
  final int? alarmMinute;

  int get effectiveHour => alarmHour ?? defaultAlarmHourMinute(jadwal).$1;
  int get effectiveMinute => alarmMinute ?? defaultAlarmHourMinute(jadwal).$2;
  String get formattedAlarmTime => formatHourMinuteWib(effectiveHour, effectiveMinute);

  MedicationItem copyWith({
    bool? sudahDiminum,
    int? alarmHour,
    int? alarmMinute,
  }) {
    return MedicationItem(
      id: id,
      namaObat: namaObat,
      dosis: dosis,
      jadwal: jadwal,
      sudahDiminum: sudahDiminum ?? this.sudahDiminum,
      alarmHour: alarmHour ?? this.alarmHour,
      alarmMinute: alarmMinute ?? this.alarmMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'namaObat': namaObat,
        'dosis': dosis,
        'jadwal': jadwal.name,
        'sudahDiminum': sudahDiminum,
        'alarmHour': alarmHour,
        'alarmMinute': alarmMinute,
      };

  factory MedicationItem.fromJson(Map<String, dynamic> json) {
    final rawJadwal = json['jadwal'] as String;
    return MedicationItem(
      id: json['id'] as String,
      namaObat: json['namaObat'] as String,
      dosis: json['dosis'] as String,
      jadwal: MedicationSchedule.values.byName(rawJadwal),
      sudahDiminum: json['sudahDiminum'] as bool,
      alarmHour: (json['alarmHour'] as num?)?.toInt(),
      alarmMinute: (json['alarmMinute'] as num?)?.toInt(),
    );
  }
}

class VisitHistoryItem {
  const VisitHistoryItem({
    required this.id,
    required this.tanggal,
    required this.namaFasilitas,
    required this.poli,
    required this.dokter,
    required this.diagnosaRingkas,
    required this.resepObat,
  });

  final String id;
  final String tanggal;
  final String namaFasilitas;
  final String poli;
  final String dokter;
  final String diagnosaRingkas;
  final String resepObat;

  Map<String, dynamic> toJson() => {
        'id': id,
        'tanggal': tanggal,
        'namaFasilitas': namaFasilitas,
        'poli': poli,
        'dokter': dokter,
        'diagnosaRingkas': diagnosaRingkas,
        'resepObat': resepObat,
      };

  factory VisitHistoryItem.fromJson(Map<String, dynamic> json) {
    return VisitHistoryItem(
      id: json['id'] as String,
      tanggal: json['tanggal'] as String,
      namaFasilitas: json['namaFasilitas'] as String,
      poli: json['poli'] as String,
      dokter: json['dokter'] as String,
      diagnosaRingkas: json['diagnosaRingkas'] as String,
      resepObat: json['resepObat'] as String,
    );
  }
}

class ScreeningResult {
  const ScreeningResult({
    required this.tanggalLabel,
    required this.kategori,
    required this.ringkasan,
    required this.saran,
  });

  final String tanggalLabel;
  final ScreeningRisk kategori;
  final String ringkasan;
  final String saran;

  Map<String, dynamic> toJson() => {
        'tanggalLabel': tanggalLabel,
        'kategori': kategori.name,
        'ringkasan': ringkasan,
        'saran': saran,
      };

  factory ScreeningResult.fromJson(Map<String, dynamic> json) {
    return ScreeningResult(
      tanggalLabel: json['tanggalLabel'] as String,
      kategori: ScreeningRisk.values.byName(json['kategori'] as String),
      ringkasan: json['ringkasan'] as String,
      saran: json['saran'] as String,
    );
  }
}

class FacilityOption {
  const FacilityOption({
    required this.id,
    required this.jenis,
    required this.judulSederhana,
    required this.subjudulJargonLama,
    required this.namaFasilitas,
    required this.namaPoli,
    required this.alamat,
    this.nomorRujukan,
    this.berlakuSampai,
    required this.hariIniTutup,
    required this.jamBuka,
  });

  final String id;
  final FacilityType jenis;
  final String judulSederhana;
  final String subjudulJargonLama;
  final String namaFasilitas;
  final String namaPoli;
  final String alamat;
  final String? nomorRujukan;
  final String? berlakuSampai;
  final bool hariIniTutup;
  final List<String> jamBuka;
}

class DayOption {
  const DayOption({
    required this.id,
    required this.label,
    required this.tanggalLengkap,
    required this.tersedia,
    this.alasanTutup,
  });

  final String id;
  final String label;
  final String tanggalLengkap;
  final bool tersedia;
  final String? alasanTutup;
}

class QueueTicket {
  const QueueTicket({
    required this.kodeBooking,
    required this.nomorAntrean,
    required this.pasienId,
    required this.namaPasien,
    required this.facilityId,
    required this.jenis,
    required this.namaFasilitas,
    required this.namaPoli,
    required this.alamat,
    required this.hariLabel,
    required this.tanggalLengkap,
    required this.sesiJam,
    required this.perkiraanDipanggil,
    required this.sisaAntrean,
    required this.keluhan,
    required this.statusTahap,
    required this.dibuatPadaIso,
    this.tenagaMedis = '',
    this.nomorRujukan,
    this.berlakuSampai,
    this.referralId,
    this.followUpId,
    this.tanggalIso,
  });

  final String kodeBooking;
  final String nomorAntrean;
  final String pasienId;
  final String namaPasien;
  final String facilityId;
  final FacilityType jenis;
  final String namaFasilitas;
  final String namaPoli;
  final String alamat;
  final String hariLabel;
  final String tanggalLengkap;
  final String sesiJam;
  final String perkiraanDipanggil;
  final int sisaAntrean;
  final String keluhan;
  final QueueStatusStep statusTahap;
  final String dibuatPadaIso;
  final String tenagaMedis;
  final String? nomorRujukan;
  final String? berlakuSampai;
  final String? referralId;
  final String? followUpId;
  final String? tanggalIso;

  QueueTicket copyWith({QueueStatusStep? statusTahap, int? sisaAntrean}) {
    return QueueTicket(
      kodeBooking: kodeBooking,
      nomorAntrean: nomorAntrean,
      pasienId: pasienId,
      namaPasien: namaPasien,
      facilityId: facilityId,
      jenis: jenis,
      namaFasilitas: namaFasilitas,
      namaPoli: namaPoli,
      alamat: alamat,
      hariLabel: hariLabel,
      tanggalLengkap: tanggalLengkap,
      sesiJam: sesiJam,
      perkiraanDipanggil: perkiraanDipanggil,
      sisaAntrean: sisaAntrean ?? this.sisaAntrean,
      keluhan: keluhan,
      statusTahap: statusTahap ?? this.statusTahap,
      dibuatPadaIso: dibuatPadaIso,
      tenagaMedis: tenagaMedis,
      nomorRujukan: nomorRujukan,
      berlakuSampai: berlakuSampai,
      referralId: referralId,
      followUpId: followUpId,
      tanggalIso: tanggalIso,
    );
  }

  Map<String, dynamic> toJson() => {
        'kodeBooking': kodeBooking,
        'nomorAntrean': nomorAntrean,
        'pasienId': pasienId,
        'namaPasien': namaPasien,
        'facilityId': facilityId,
        'jenis': jenis.name,
        'namaFasilitas': namaFasilitas,
        'namaPoli': namaPoli,
        'alamat': alamat,
        'hariLabel': hariLabel,
        'tanggalLengkap': tanggalLengkap,
        'sesiJam': sesiJam,
        'perkiraanDipanggil': perkiraanDipanggil,
        'sisaAntrean': sisaAntrean,
        'keluhan': keluhan,
        'statusTahap': statusTahap.name,
        'dibuatPadaIso': dibuatPadaIso,
        'tenagaMedis': tenagaMedis,
        'nomorRujukan': nomorRujukan,
        'berlakuSampai': berlakuSampai,
        'referralId': referralId,
        'followUpId': followUpId,
        'tanggalIso': tanggalIso,
      };

  factory QueueTicket.fromJson(Map<String, dynamic> json) {
    return QueueTicket(
      kodeBooking: json['kodeBooking'] as String,
      nomorAntrean: json['nomorAntrean'] as String,
      pasienId: json['pasienId'] as String,
      namaPasien: json['namaPasien'] as String,
      facilityId: json['facilityId'] as String,
      jenis: FacilityType.values.byName(json['jenis'] as String),
      namaFasilitas: json['namaFasilitas'] as String,
      namaPoli: json['namaPoli'] as String,
      alamat: json['alamat'] as String,
      hariLabel: json['hariLabel'] as String,
      tanggalLengkap: json['tanggalLengkap'] as String,
      sesiJam: json['sesiJam'] as String,
      perkiraanDipanggil: json['perkiraanDipanggil'] as String,
      sisaAntrean: (json['sisaAntrean'] as num).toInt(),
      keluhan: json['keluhan'] as String,
      statusTahap: QueueStatusStep.values.byName(json['statusTahap'] as String),
      dibuatPadaIso: json['dibuatPadaIso'] as String,
      tenagaMedis: (json['tenagaMedis'] as String?) ?? '',
      nomorRujukan: json['nomorRujukan'] as String?,
      berlakuSampai: json['berlakuSampai'] as String?,
      referralId: json['referralId'] as String?,
      followUpId: json['followUpId'] as String?,
      tanggalIso: json['tanggalIso'] as String?,
    );
  }
}

class ComplaintValidationResult {
  const ComplaintValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  final bool isValid;
  final String? errorMessage;
}

/// Validates FKTP complaint text so patients enter real medical symptoms instead
/// of writing only a referral-letter request ("surat rujukan").
ComplaintValidationResult validateFktpComplaint(String raw) {
  final String cleaned = raw.trim().toLowerCase();
  if (cleaned.length < 5) {
    return const ComplaintValidationResult(
      isValid: false,
      errorMessage:
          'Mohon tuliskan keluhan medis yang dirasakan (minimal 5 huruf), misalnya: tremor, tangan kiri lemah, atau sakit perut.',
    );
  }

  final bool mentionsReferral = RegExp(
    r'\b(rujukan|rujuk|dirujuk)\b',
    caseSensitive: false,
  ).hasMatch(cleaned);

  if (mentionsReferral) {
    final String withoutFiller = cleaned
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(
          RegExp(
            r'\b(saya|aku|kami|mau|ingin|minta|meminta|tolong|butuh|perlu|buat|buatkan|bikin|bikinkan|ambil|ambilkan|perpanjang|minta surat|surat|rujukan|rujuk|dirujuk|ke|rs|rumah|sakit|faskes|dok|dokter|pak|bu|hanya|cuma|saja|aja|untuk|yang|baru|lanjutan|kontrol)\b',
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (withoutFiller.length < 4) {
      return const ComplaintValidationResult(
        isValid: false,
        errorMessage:
            'Tidak bisa hanya menuliskan permintaan surat rujukan. Tuliskan keluhan medis nyata yang dirasakan, misalnya: tremor, tangan kiri lemah, atau sakit perut.',
      );
    }
  }

  return const ComplaintValidationResult(isValid: true);
}

class ReferralRecord {
  const ReferralRecord({
    required this.id,
    required this.nomorRujukan,
    required this.pasienId,
    required this.namaPasien,
    required this.faskesPerujuk,
    required this.hospitalId,
    required this.rumahSakitTujuan,
    required this.alamatRs,
    required this.poliSpesialis,
    required this.dokterSpesialis,
    required this.rencanaTanggalLabel,
    required this.rencanaTanggalIso,
    required this.rencanaJam,
    required this.tanggalTerbitIso,
    required this.tanggalKedaluwarsaIso,
    required this.tanggalKedaluwarsaLabel,
    required this.keluhanAsal,
    required this.diagnosaAwal,
    this.aktif = true,
  });

  final String id;
  final String nomorRujukan;
  final String pasienId;
  final String namaPasien;
  final String faskesPerujuk;
  final String hospitalId;
  final String rumahSakitTujuan;
  final String alamatRs;
  final String poliSpesialis;
  final String dokterSpesialis;
  final String rencanaTanggalLabel;
  final String rencanaTanggalIso;
  final String rencanaJam;
  final String tanggalTerbitIso;
  final String tanggalKedaluwarsaIso;
  final String tanggalKedaluwarsaLabel;
  final String keluhanAsal;
  final String diagnosaAwal;
  final bool aktif;

  bool isExpiredAt(DateTime now) {
    final DateTime? exp = DateTime.tryParse(tanggalKedaluwarsaIso);
    if (exp == null) return false;
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime expDate = DateTime(exp.year, exp.month, exp.day);
    return today.isAfter(expDate);
  }

  int remainingDaysAt(DateTime now) {
    final DateTime? exp = DateTime.tryParse(tanggalKedaluwarsaIso);
    if (exp == null) return 90;
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime expDate = DateTime(exp.year, exp.month, exp.day);
    final int diff = expDate.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  ReferralRecord copyWith({bool? aktif}) {
    return ReferralRecord(
      id: id,
      nomorRujukan: nomorRujukan,
      pasienId: pasienId,
      namaPasien: namaPasien,
      faskesPerujuk: faskesPerujuk,
      hospitalId: hospitalId,
      rumahSakitTujuan: rumahSakitTujuan,
      alamatRs: alamatRs,
      poliSpesialis: poliSpesialis,
      dokterSpesialis: dokterSpesialis,
      rencanaTanggalLabel: rencanaTanggalLabel,
      rencanaTanggalIso: rencanaTanggalIso,
      rencanaJam: rencanaJam,
      tanggalTerbitIso: tanggalTerbitIso,
      tanggalKedaluwarsaIso: tanggalKedaluwarsaIso,
      tanggalKedaluwarsaLabel: tanggalKedaluwarsaLabel,
      keluhanAsal: keluhanAsal,
      diagnosaAwal: diagnosaAwal,
      aktif: aktif ?? this.aktif,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nomorRujukan': nomorRujukan,
        'pasienId': pasienId,
        'namaPasien': namaPasien,
        'faskesPerujuk': faskesPerujuk,
        'hospitalId': hospitalId,
        'rumahSakitTujuan': rumahSakitTujuan,
        'alamatRs': alamatRs,
        'poliSpesialis': poliSpesialis,
        'dokterSpesialis': dokterSpesialis,
        'rencanaTanggalLabel': rencanaTanggalLabel,
        'rencanaTanggalIso': rencanaTanggalIso,
        'rencanaJam': rencanaJam,
        'tanggalTerbitIso': tanggalTerbitIso,
        'tanggalKedaluwarsaIso': tanggalKedaluwarsaIso,
        'tanggalKedaluwarsaLabel': tanggalKedaluwarsaLabel,
        'keluhanAsal': keluhanAsal,
        'diagnosaAwal': diagnosaAwal,
        'aktif': aktif,
      };

  factory ReferralRecord.fromJson(Map<String, dynamic> json) {
    return ReferralRecord(
      id: json['id'] as String,
      nomorRujukan: json['nomorRujukan'] as String,
      pasienId: json['pasienId'] as String,
      namaPasien: json['namaPasien'] as String,
      faskesPerujuk: json['faskesPerujuk'] as String,
      hospitalId: json['hospitalId'] as String,
      rumahSakitTujuan: json['rumahSakitTujuan'] as String,
      alamatRs: json['alamatRs'] as String,
      poliSpesialis: json['poliSpesialis'] as String,
      dokterSpesialis: json['dokterSpesialis'] as String,
      rencanaTanggalLabel: json['rencanaTanggalLabel'] as String,
      rencanaTanggalIso: json['rencanaTanggalIso'] as String,
      rencanaJam: json['rencanaJam'] as String,
      tanggalTerbitIso: json['tanggalTerbitIso'] as String,
      tanggalKedaluwarsaIso: json['tanggalKedaluwarsaIso'] as String,
      tanggalKedaluwarsaLabel: json['tanggalKedaluwarsaLabel'] as String,
      keluhanAsal: (json['keluhanAsal'] as String?) ?? '',
      diagnosaAwal: (json['diagnosaAwal'] as String?) ?? '',
      aktif: (json['aktif'] as bool?) ?? true,
    );
  }
}

class FollowUpSchedule {
  const FollowUpSchedule({
    required this.id,
    required this.referralId,
    required this.pasienId,
    required this.namaPasien,
    required this.rumahSakitTujuan,
    required this.poliSpesialis,
    required this.dokterSpesialis,
    required this.tanggalKontrolLabel,
    required this.tanggalKontrolIso,
    required this.jamKontrol,
    required this.catatanDokter,
    this.aktif = true,
  });

  final String id;
  final String referralId;
  final String pasienId;
  final String namaPasien;
  final String rumahSakitTujuan;
  final String poliSpesialis;
  final String dokterSpesialis;
  final String tanggalKontrolLabel;
  final String tanggalKontrolIso;
  final String jamKontrol;
  final String catatanDokter;
  final bool aktif;

  FollowUpSchedule copyWith({bool? aktif}) {
    return FollowUpSchedule(
      id: id,
      referralId: referralId,
      pasienId: pasienId,
      namaPasien: namaPasien,
      rumahSakitTujuan: rumahSakitTujuan,
      poliSpesialis: poliSpesialis,
      dokterSpesialis: dokterSpesialis,
      tanggalKontrolLabel: tanggalKontrolLabel,
      tanggalKontrolIso: tanggalKontrolIso,
      jamKontrol: jamKontrol,
      catatanDokter: catatanDokter,
      aktif: aktif ?? this.aktif,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'referralId': referralId,
        'pasienId': pasienId,
        'namaPasien': namaPasien,
        'rumahSakitTujuan': rumahSakitTujuan,
        'poliSpesialis': poliSpesialis,
        'dokterSpesialis': dokterSpesialis,
        'tanggalKontrolLabel': tanggalKontrolLabel,
        'tanggalKontrolIso': tanggalKontrolIso,
        'jamKontrol': jamKontrol,
        'catatanDokter': catatanDokter,
        'aktif': aktif,
      };

  factory FollowUpSchedule.fromJson(Map<String, dynamic> json) {
    return FollowUpSchedule(
      id: json['id'] as String,
      referralId: json['referralId'] as String,
      pasienId: json['pasienId'] as String,
      namaPasien: json['namaPasien'] as String,
      rumahSakitTujuan: json['rumahSakitTujuan'] as String,
      poliSpesialis: json['poliSpesialis'] as String,
      dokterSpesialis: json['dokterSpesialis'] as String,
      tanggalKontrolLabel: json['tanggalKontrolLabel'] as String,
      tanggalKontrolIso: json['tanggalKontrolIso'] as String,
      jamKontrol: json['jamKontrol'] as String,
      catatanDokter: (json['catatanDokter'] as String?) ?? '',
      aktif: (json['aktif'] as bool?) ?? true,
    );
  }
}

class SpecialistDoctorOption {
  const SpecialistDoctorOption({
    required this.id,
    required this.poli,
    required this.dokter,
    required this.jamPraktik,
  });

  final String id;
  final String poli;
  final String dokter;
  final List<String> jamPraktik;
}

class ReferralHospitalOption {
  const ReferralHospitalOption({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.spesialis,
  });

  final String id;
  final String nama;
  final String alamat;
  final List<SpecialistDoctorOption> spesialis;
}

class BranchOfficeOption {
  const BranchOfficeOption({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.layanan,
    required this.jamBuka,
  });

  final String id;
  final String nama;
  final String alamat;
  final List<String> layanan;
  final List<String> jamBuka;
}

class ElderPrefs {
  const ElderPrefs({
    this.textScale = TextScale.besar,
    this.activePreset = AccessibilityPreset.standar,
    this.warmAntiGlare = false,
    this.highContrastBorders = false,
    this.largeTouchSpacing = false,
    this.reduceMotion = false,
    this.autoVoice = false,
    this.tactileFeedback = true,
    this.hapticStrength = HapticStrength.lembut,
    this.medicationAlarmsEnabled = true,
    this.isAuthenticated = false,
    this.lastAuthMode = AuthMode.pin,
    this.syncEnabled = true,
    this.syncServerUrl = 'http://127.0.0.1:5173',
    this.offlineDoctorSim = false,
  });

  final TextScale textScale;
  final AccessibilityPreset activePreset;
  final bool warmAntiGlare;
  final bool highContrastBorders;
  final bool largeTouchSpacing;
  final bool reduceMotion;
  final bool autoVoice;
  final bool tactileFeedback;
  final HapticStrength hapticStrength;
  final bool medicationAlarmsEnabled;
  final bool isAuthenticated;
  final AuthMode lastAuthMode;
  final bool syncEnabled;
  final String syncServerUrl;
  final bool offlineDoctorSim;

  bool get isEkstra => textScale == TextScale.ekstra || textScale == TextScale.jumbo;
  bool get isJumbo => textScale == TextScale.jumbo;

  bool get hasCustomAdjustments =>
      activePreset != AccessibilityPreset.standar ||
      textScale != TextScale.besar ||
      warmAntiGlare ||
      highContrastBorders ||
      largeTouchSpacing ||
      reduceMotion ||
      hapticStrength != HapticStrength.lembut ||
      !medicationAlarmsEnabled;

  ElderPrefs copyWith({
    TextScale? textScale,
    AccessibilityPreset? activePreset,
    bool? warmAntiGlare,
    bool? highContrastBorders,
    bool? largeTouchSpacing,
    bool? reduceMotion,
    bool? autoVoice,
    bool? tactileFeedback,
    HapticStrength? hapticStrength,
    bool? medicationAlarmsEnabled,
    bool? isAuthenticated,
    AuthMode? lastAuthMode,
    bool? syncEnabled,
    String? syncServerUrl,
    bool? offlineDoctorSim,
  }) {
    return ElderPrefs(
      textScale: textScale ?? this.textScale,
      activePreset: activePreset ?? this.activePreset,
      warmAntiGlare: warmAntiGlare ?? this.warmAntiGlare,
      highContrastBorders: highContrastBorders ?? this.highContrastBorders,
      largeTouchSpacing: largeTouchSpacing ?? this.largeTouchSpacing,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      autoVoice: autoVoice ?? this.autoVoice,
      tactileFeedback: tactileFeedback ?? this.tactileFeedback,
      hapticStrength: hapticStrength ?? this.hapticStrength,
      medicationAlarmsEnabled:
          medicationAlarmsEnabled ?? this.medicationAlarmsEnabled,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      lastAuthMode: lastAuthMode ?? this.lastAuthMode,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      syncServerUrl: syncServerUrl ?? this.syncServerUrl,
      offlineDoctorSim: offlineDoctorSim ?? this.offlineDoctorSim,
    );
  }

  Map<String, dynamic> toJson() => {
        'textScale': textScale.name,
        'activePreset': activePreset.name,
        'warmAntiGlare': warmAntiGlare,
        'highContrastBorders': highContrastBorders,
        'largeTouchSpacing': largeTouchSpacing,
        'reduceMotion': reduceMotion,
        'autoVoice': autoVoice,
        'tactileFeedback': tactileFeedback,
        'hapticStrength': hapticStrength.name,
        'medicationAlarmsEnabled': medicationAlarmsEnabled,
        'isAuthenticated': isAuthenticated,
        'lastAuthMode': lastAuthMode.name,
        'syncEnabled': syncEnabled,
        'syncServerUrl': syncServerUrl,
        'offlineDoctorSim': offlineDoctorSim,
      };

  factory ElderPrefs.fromJson(Map<String, dynamic> json) {
    return ElderPrefs(
      textScale: TextScale.values.byName(json['textScale'] as String),
      activePreset: json['activePreset'] != null
          ? AccessibilityPreset.values.byName(json['activePreset'] as String)
          : AccessibilityPreset.standar,
      warmAntiGlare: (json['warmAntiGlare'] as bool?) ?? false,
      highContrastBorders: (json['highContrastBorders'] as bool?) ?? false,
      largeTouchSpacing: (json['largeTouchSpacing'] as bool?) ?? false,
      reduceMotion: (json['reduceMotion'] as bool?) ?? false,
      autoVoice: (json['autoVoice'] as bool?) ?? false,
      tactileFeedback: (json['tactileFeedback'] as bool?) ?? true,
      hapticStrength: json['hapticStrength'] != null
          ? HapticStrength.values.byName(json['hapticStrength'] as String)
          : (((json['tactileFeedback'] as bool?) ?? true)
              ? HapticStrength.lembut
              : HapticStrength.mati),
      medicationAlarmsEnabled:
          (json['medicationAlarmsEnabled'] as bool?) ?? true,
      isAuthenticated: (json['isAuthenticated'] as bool?) ?? false,
      lastAuthMode: json['lastAuthMode'] != null
          ? AuthMode.values.byName(json['lastAuthMode'] as String)
          : AuthMode.pin,
      syncEnabled: (json['syncEnabled'] as bool?) ?? true,
      syncServerUrl: (json['syncServerUrl'] as String?) ?? 'http://127.0.0.1:5173',
      offlineDoctorSim: (json['offlineDoctorSim'] as bool?) ?? false,
    );
  }
}

class AccountState {
  const AccountState({
    required this.activeProfile,
    required this.familyMembers,
    required this.pinCode,
    required this.helperRole,
    required this.isCustomAccount,
    required this.emergencyContacts,
    required this.medications,
    required this.visitHistory,
    this.lastScreening,
    this.referrals = const <ReferralRecord>[],
    this.followUpSchedules = const <FollowUpSchedule>[],
  });

  final Patient activeProfile;
  final List<Patient> familyMembers;
  final String pinCode;
  final RegistrationHelper helperRole;
  final bool isCustomAccount;
  final List<EmergencyContact> emergencyContacts;
  final List<MedicationItem> medications;
  final List<VisitHistoryItem> visitHistory;
  final ScreeningResult? lastScreening;
  final List<ReferralRecord> referrals;
  final List<FollowUpSchedule> followUpSchedules;

  AccountState copyWith({
    Patient? activeProfile,
    List<Patient>? familyMembers,
    String? pinCode,
    RegistrationHelper? helperRole,
    bool? isCustomAccount,
    List<EmergencyContact>? emergencyContacts,
    List<MedicationItem>? medications,
    List<VisitHistoryItem>? visitHistory,
    ScreeningResult? lastScreening,
    bool clearScreening = false,
    List<ReferralRecord>? referrals,
    List<FollowUpSchedule>? followUpSchedules,
  }) {
    return AccountState(
      activeProfile: activeProfile ?? this.activeProfile,
      familyMembers: familyMembers ?? this.familyMembers,
      pinCode: pinCode ?? this.pinCode,
      helperRole: helperRole ?? this.helperRole,
      isCustomAccount: isCustomAccount ?? this.isCustomAccount,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      medications: medications ?? this.medications,
      visitHistory: visitHistory ?? this.visitHistory,
      lastScreening: clearScreening ? null : (lastScreening ?? this.lastScreening),
      referrals: referrals ?? this.referrals,
      followUpSchedules: followUpSchedules ?? this.followUpSchedules,
    );
  }

  Map<String, dynamic> toJson() => {
        'activeProfile': activeProfile.toJson(),
        'familyMembers': familyMembers.map((e) => e.toJson()).toList(),
        'pinCode': pinCode,
        'helperRole': helperRole.name,
        'isCustomAccount': isCustomAccount,
        'emergencyContacts': emergencyContacts.map((e) => e.toJson()).toList(),
        'medications': medications.map((e) => e.toJson()).toList(),
        'visitHistory': visitHistory.map((e) => e.toJson()).toList(),
        'lastScreening': lastScreening?.toJson(),
        'referrals': referrals.map((e) => e.toJson()).toList(),
        'followUpSchedules': followUpSchedules.map((e) => e.toJson()).toList(),
      };

  factory AccountState.fromJson(Map<String, dynamic> json) {
    return AccountState(
      activeProfile: Patient.fromJson(json['activeProfile'] as Map<String, dynamic>),
      familyMembers: (json['familyMembers'] as List<dynamic>)
          .map((e) => Patient.fromJson(e as Map<String, dynamic>))
          .toList(),
      pinCode: json['pinCode'] as String,
      helperRole: RegistrationHelper.values.byName(json['helperRole'] as String),
      isCustomAccount: json['isCustomAccount'] as bool,
      emergencyContacts: (json['emergencyContacts'] as List<dynamic>)
          .map((e) => EmergencyContact.fromJson(e as Map<String, dynamic>))
          .toList(),
      medications: (json['medications'] as List<dynamic>)
          .map((e) => MedicationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      visitHistory: (json['visitHistory'] as List<dynamic>)
          .map((e) => VisitHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastScreening: json['lastScreening'] != null
          ? ScreeningResult.fromJson(json['lastScreening'] as Map<String, dynamic>)
          : null,
      referrals: (json['referrals'] as List<dynamic>?)
              ?.map((e) => ReferralRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReferralRecord>[],
      followUpSchedules: (json['followUpSchedules'] as List<dynamic>?)
              ?.map((e) => FollowUpSchedule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FollowUpSchedule>[],
    );
  }
}

class FktpDirectoryItem {
  const FktpDirectoryItem({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.telepon,
    this.patokan = '',
    this.jarakTempuh = '',
    this.jamPraktik = 'Senin–Sabtu: 08:00–12:00 WIB',
    this.bukaHariIni = true,
    this.fasilitasLansia = const <String>[],
  });

  final String id;
  final String nama;
  final String alamat;
  final String telepon;
  final String patokan;
  final String jarakTempuh;
  final String jamPraktik;
  final bool bukaHariIni;
  final List<String> fasilitasLansia;
}

class ClinicLocationInfo {
  const ClinicLocationInfo({
    required this.id,
    required this.nama,
    required this.jenisLabel,
    required this.isPrimaryClinic,
    required this.isReferralHospital,
    required this.alamatLengkap,
    required this.patokan,
    required this.jarakTempuh,
    required this.jamPraktik,
    required this.bukaHariIni,
    required this.telepon,
    required this.fasilitasLansia,
    this.preselectedFacilityId,
  });

  final String id;
  final String nama;
  final String jenisLabel;
  final bool isPrimaryClinic;
  final bool isReferralHospital;
  final String alamatLengkap;
  final String patokan;
  final String jarakTempuh;
  final String jamPraktik;
  final bool bukaHariIni;
  final String telepon;
  final List<String> fasilitasLansia;
  final String? preselectedFacilityId;
}

class CoveredMedicineInfo {
  const CoveredMedicineInfo({
    required this.id,
    required this.nama,
    required this.kegunaan,
    required this.catatan,
  });

  final String id;
  final String nama;
  final String kegunaan;
  final String catatan;
}

class FaqItem {
  const FaqItem({
    required this.id,
    required this.pertanyaan,
    required this.jawaban,
  });

  final String id;
  final String pertanyaan;
  final String jawaban;
}
