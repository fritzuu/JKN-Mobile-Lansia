import {
  AccountStateSchema,
  EmergencyContactSchema,
  FacilityOptionSchema,
  MedicationItemSchema,
  PatientSchema,
  VisitHistoryItemSchema,
  type AccountState,
  type BranchOfficeOption,
  type DayOption,
  type EmergencyContact,
  type FacilityOption,
  type MedicationItem,
  type Patient,
  type ReferralHospitalOption,
  type VisitHistoryItem,
  type VoiceClipId,
} from '../schemas/jknSchemas.ts';

export const PATIENT_DATA: Patient = PatientSchema.parse({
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
});

export const FAMILY_MEMBERS: readonly Patient[] = [
  PATIENT_DATA,
  PatientSchema.parse({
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
  }),
];

export interface FktpDirectoryItem {
  id: string;
  nama: string;
  alamat: string;
  telepon: string;
}

export const FKTP_CHOICES: readonly FktpDirectoryItem[] = [
  {
    id: 'fktp-salman',
    nama: 'DR. SALMAN AL FARIS',
    alamat: 'TANGKIL BARU',
    telepon: '0812-29040202',
  },
  {
    id: 'fktp-puskesmas-baki',
    nama: 'PUSKESMAS BAKI',
    alamat: 'JL. RAYA BAKI NO. 5, SUKOHARJO',
    telepon: '0271-621004',
  },
  {
    id: 'fktp-klinik-sentosa',
    nama: 'KLINIK PRATAMA SEHAT SENTOSA',
    alamat: 'JL. SLAMET RIYADI NO. 88, SOLO BARU',
    telepon: '0271-672119',
  },
];

export function buildFacilitiesForPatient(patient: Patient): readonly FacilityOption[] {
  return [
    FacilityOptionSchema.parse({
      id: 'fac-rs-oen',
      jenis: 'fkrtl',
      judulSederhana: 'Kontrol Dokter Saraf (Rumah Sakit Rujukan)',
      subjudulJargonLama: 'Menggantikan: FKRTL / Poli Subspesialis',
      namaFasilitas: 'RS DR. OEN SOLO BARU',
      namaPoli: 'Poli Saraf — Kontrol Rutin',
      alamat: 'Jl. Kompleks Perumahan Solo Baru, Sukoharjo',
      nomorRujukan: '0151R0081126K000412',
      berlakuSampai: '23 Desember 2026',
      hariIniTutup: false,
      jamBuka: ['Pagi (08:00 - 11:00)', 'Siang (13:00 - 15:00)'],
    }),
    FacilityOptionSchema.parse({
      id: 'fac-dr-salman',
      jenis: 'fktp',
      judulSederhana: 'Dokter Keluarga / Klinik Utama',
      subjudulJargonLama: 'Menggantikan: FKTP / Fasilitas Kesehatan Tingkat Pertama',
      namaFasilitas: patient.faskesPertama,
      namaPoli: 'Poli Umum — Pemeriksaan & Resep',
      alamat: `${patient.alamatFaskes} • Telp: ${patient.teleponFaskes}`,
      hariIniTutup: false,
      jamBuka: ['Pagi (08:00 - 11:30)', 'Siang (13:00 - 15:30)'],
    }),
  ];
}

export const FKTP_POLI_OPTIONS: readonly string[] = [
  'Poli Umum',
  'Poli Lansia & Penyakit Kronis (Prolanis)',
  'Poli Gigi',
];

export const FKTP_SCHEDULE_OPTIONS: readonly string[] = [
  'Pagi (08:00 - 11:30 WIB)',
  'Siang (13:00 - 15:30 WIB)',
];

export function getFktpDoctorsFor(faskesName: string, poli: string): readonly string[] {
  const normalized = faskesName.toUpperCase();
  if (poli === 'Poli Gigi') {
    return normalized.includes('PUSKESMAS BAKI')
      ? ['drg. Kartika Sari', 'drg. Bima Pratama']
      : ['drg. Nindita Putri', 'drg. Hendra Wijaya'];
  }
  if (normalized.includes('PUSKESMAS BAKI')) {
    return ['dr. Wahyu Nugroho', 'dr. Dewi Anggraini'];
  }
  if (normalized.includes('SENTOSA')) {
    return ['dr. Bambang Sutrisno', 'dr. Anisa Rahma'];
  }
  return ['dr. Salman Al Faris', 'dr. Ratna Dewi'];
}

const RS_OEN_SOLO_BARU: ReferralHospitalOption = {
  id: 'rs-oen-solo-baru',
  nama: 'RS DR. OEN SOLO BARU',
  alamat: 'Jl. Kompleks Perumahan Solo Baru, Grogol, Sukoharjo',
  spesialis: [
    {
      id: 'sp-oen-saraf',
      poli: 'Poli Saraf',
      dokter: 'dr. Hendro Wijaya, Sp.N',
      jamPraktik: ['Pagi (08:00 - 11:00 WIB)', 'Siang (13:00 - 15:00 WIB)'],
    },
    {
      id: 'sp-oen-dalam',
      poli: 'Poli Penyakit Dalam',
      dokter: 'dr. Arif Wibowo, Sp.PD',
      jamPraktik: ['Pagi (08:30 - 11:30 WIB)', 'Siang (13:30 - 15:30 WIB)'],
    },
    {
      id: 'sp-oen-jantung',
      poli: 'Poli Jantung',
      dokter: 'dr. Maya Kusuma, Sp.JP',
      jamPraktik: ['Pagi (09:00 - 12:00 WIB)', 'Siang (14:00 - 16:00 WIB)'],
    },
  ],
};

const RSU_INDRIATI: ReferralHospitalOption = {
  id: 'rs-indriati',
  nama: 'RSU INDRIATI SOLO BARU',
  alamat: 'Jl. Palem Raya, Langenharjo, Grogol, Sukoharjo',
  spesialis: [
    {
      id: 'sp-ind-saraf',
      poli: 'Poli Saraf',
      dokter: 'dr. Bagus Santoso, Sp.N',
      jamPraktik: ['Pagi (08:00 - 11:00 WIB)', 'Siang (13:00 - 15:00 WIB)'],
    },
    {
      id: 'sp-ind-orthopedi',
      poli: 'Poli Bedah Tulang / Ortopedi',
      dokter: 'dr. Adi Nugraha, Sp.OT',
      jamPraktik: ['Pagi (09:00 - 12:00 WIB)', 'Siang (13:30 - 15:30 WIB)'],
    },
  ],
};

const RSUD_SUKOHARJO: ReferralHospitalOption = {
  id: 'rsud-sukoharjo',
  nama: 'RSUD IR. SOEKARNO SUKOHARJO',
  alamat: 'Jl. Dr. Muwardi No. 71, Gayam, Sukoharjo',
  spesialis: [
    {
      id: 'sp-skh-dalam',
      poli: 'Poli Penyakit Dalam',
      dokter: 'dr. Sri Mulyani, Sp.PD',
      jamPraktik: ['Pagi (08:00 - 11:00 WIB)', 'Siang (12:30 - 14:30 WIB)'],
    },
    {
      id: 'sp-skh-saraf',
      poli: 'Poli Saraf',
      dokter: 'dr. Yudha Pratama, Sp.N',
      jamPraktik: ['Pagi (08:30 - 11:30 WIB)', 'Siang (13:00 - 15:00 WIB)'],
    },
  ],
};

const RS_KASIH_IBU: ReferralHospitalOption = {
  id: 'rs-kasih-ibu',
  nama: 'RS KASIH IBU SURAKARTA',
  alamat: 'Jl. Brigjen Slamet Riyadi No. 404, Surakarta',
  spesialis: [
    {
      id: 'sp-ki-mata',
      poli: 'Poli Mata',
      dokter: 'dr. Lina Hartono, Sp.M',
      jamPraktik: ['Pagi (08:00 - 11:30 WIB)', 'Siang (13:00 - 15:00 WIB)'],
    },
    {
      id: 'sp-ki-saraf',
      poli: 'Poli Saraf',
      dokter: 'dr. Fajar Prasetyo, Sp.N',
      jamPraktik: ['Pagi (08:30 - 11:30 WIB)', 'Siang (13:30 - 15:30 WIB)'],
    },
  ],
};

export function getReferralHospitalsForFktp(faskesName: string): readonly ReferralHospitalOption[] {
  const normalized = faskesName.toUpperCase();
  if (normalized.includes('PUSKESMAS BAKI')) {
    return [RSUD_SUKOHARJO, RS_OEN_SOLO_BARU];
  }
  if (normalized.includes('SENTOSA')) {
    return [RS_KASIH_IBU, RS_OEN_SOLO_BARU];
  }
  return [RS_OEN_SOLO_BARU, RSU_INDRIATI];
}

export const BRANCH_OFFICE_CHOICES: readonly BranchOfficeOption[] = [
  {
    id: 'kc-surakarta',
    nama: 'KANTOR CABANG SURAKARTA',
    alamat: 'Jl. LU Adisucipto No. 129, Jajar, Laweyan, Surakarta',
    layanan: [
      'Perubahan Data & Pindah Faskes',
      'Aktivasi / Cetak Ulang Kartu JKN',
      'Informasi & Pengaduan Kepesertaan',
    ],
    jamBuka: ['Pagi (08:00 - 11:30 WIB)', 'Siang (13:00 - 15:00 WIB)'],
  },
  {
    id: 'kc-sukoharjo',
    nama: 'KANTOR LAYANAN SUKOHARJO',
    alamat: 'Jl. Jenderal Sudirman No. 199, Sukoharjo',
    layanan: [
      'Perubahan Data & Pindah Faskes',
      'Informasi & Pengaduan Kepesertaan',
      'Pendaftaran Peserta Baru',
    ],
    jamBuka: ['Pagi (08:00 - 11:30 WIB)', 'Siang (13:00 - 15:00 WIB)'],
  },
];

export const FACILITY_OPTIONS: readonly FacilityOption[] = buildFacilitiesForPatient(PATIENT_DATA);

export const DEFAULT_EMERGENCY_CONTACTS: readonly EmergencyContact[] = [
  EmergencyContactSchema.parse({
    id: 'ec-ibu-sari',
    nama: 'Ibu Sari',
    hubungan: 'Anak',
    nomorHp: '0812-3456-7890',
    utama: true,
  }),
  EmergencyContactSchema.parse({
    id: 'ec-pak-rt',
    nama: 'Bapak Hendra',
    hubungan: 'Tetangga / Ketua RT',
    nomorHp: '0813-2244-5566',
    utama: false,
  }),
];

export const DEFAULT_MEDICATIONS: readonly MedicationItem[] = [
  MedicationItemSchema.parse({
    id: 'med-amlodipine',
    namaObat: 'Amlodipine (Tekanan Darah)',
    dosis: '1 Tablet (5 mg) sesudah makan',
    jadwal: 'Pagi',
    sudahDiminum: false,
  }),
  MedicationItemSchema.parse({
    id: 'med-metformin',
    namaObat: 'Metformin (Gula Darah)',
    dosis: '1 Tablet (500 mg) bersama makan',
    jadwal: 'Siang',
    sudahDiminum: false,
  }),
  MedicationItemSchema.parse({
    id: 'med-vitb',
    namaObat: 'Vitamin B Kompleks Saraf',
    dosis: '1 Tablet sebelum tidur',
    jadwal: 'Malam',
    sudahDiminum: false,
  }),
];

export const DEFAULT_VISIT_HISTORY: readonly VisitHistoryItem[] = [
  VisitHistoryItemSchema.parse({
    id: 'visit-1',
    tanggal: '12 November 2026',
    namaFasilitas: 'RS DR. OEN SOLO BARU',
    poli: 'Poli Saraf',
    dokter: 'dr. Hendro Wijaya, Sp.N',
    diagnosaRingkas: 'Kontrol rutin saraf & tekanan darah stabil',
    resepObat: 'Amlodipine 5mg (30 tablet), Vitamin B1/B6/B12',
  }),
  VisitHistoryItemSchema.parse({
    id: 'visit-2',
    tanggal: '28 Oktober 2026',
    namaFasilitas: 'DR. SALMAN AL FARIS',
    poli: 'Dokter Umum',
    dokter: 'dr. Salman Al Faris',
    diagnosaRingkas: 'Perpanjangan surat rujukan kontrol RS & cek gula darah',
    resepObat: 'Metformin 500mg (30 tablet)',
  }),
];

export interface CoveredMedicineInfo {
  id: string;
  nama: string;
  kegunaan: string;
  catatan: string;
}

export const COVERED_MEDICINES: readonly CoveredMedicineInfo[] = [
  {
    id: 'cov-1',
    nama: 'Amlodipine 5 mg / 10 mg',
    kegunaan: 'Obat penurun tekanan darah tinggi (Hipertensi)',
    catatan: 'Ditanggung penuh BPJS (Program Rujuk Balik / PRB 30 hari)',
  },
  {
    id: 'cov-2',
    nama: 'Metformin 500 mg',
    kegunaan: 'Obat pengontrol gula darah (Diabetes Tipe 2)',
    catatan: 'Ditanggung penuh BPJS sesuai resep dokter',
  },
  {
    id: 'cov-3',
    nama: 'Simvastatin 10 mg / 20 mg',
    kegunaan: 'Obat penurun kolesterol darah',
    catatan: 'Diminum malam hari, ditanggung BPJS sesuai indikasi',
  },
  {
    id: 'cov-4',
    nama: 'Mecobalamin / Vitamin B12',
    kegunaan: 'Suplemen kesehatan saraf tepi (kesemutan/kebas)',
    catatan: 'Tersedia di Poli Saraf rumah sakit rujukan BPJS',
  },
];

export function createDefaultAccountState(): AccountState {
  return AccountStateSchema.parse({
    activeProfile: PATIENT_DATA,
    familyMembers: [...FAMILY_MEMBERS],
    pinCode: '120854',
    helperRole: 'keluarga',
    isCustomAccount: false,
    emergencyContacts: [...DEFAULT_EMERGENCY_CONTACTS],
    medications: [...DEFAULT_MEDICATIONS],
    visitHistory: [...DEFAULT_VISIT_HISTORY],
    lastScreening: null,
    referrals: [],
    followUpSchedules: [],
  });
}

export function buildDayOptions(hariIniTutup: boolean): readonly DayOption[] {
  return [
    {
      id: 'hari-ini',
      label: hariIniTutup ? 'Hari Ini (Tutup)' : 'Hari Ini',
      tanggalLengkap: 'Minggu, 29 November 2026',
      tersedia: !hariIniTutup,
      alasanTutup: hariIniTutup
        ? 'Klinik sudah tutup jam ini. Pilih Besok agar langsung dapat antrean.'
        : undefined,
    },
    {
      id: 'besok',
      label: 'Besok (Disarankan)',
      tanggalLengkap: 'Senin, 30 November 2026',
      tersedia: true,
    },
    {
      id: 'lusa',
      label: 'Lusa',
      tanggalLengkap: 'Selasa, 1 Desember 2026',
      tersedia: true,
    },
  ];
}

const WEEKDAY_NAMES = [
  'Minggu',
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
] as const;

const MONTH_NAMES_ID = [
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
] as const;

export const MAX_WEEK_OFFSET = 2;

export const WEEK_LABELS: readonly string[] = [
  'Minggu Ini (30 Nov – 6 Des)',
  'Minggu Depan (7 – 13 Des)',
  '2 Minggu Lagi (14 – 20 Des)',
];

/**
 * Generates wide full-row date options for elderly users (zero cramped 7-column grids).
 */
export function buildWeekDateOptions(weekOffset: number): readonly DayOption[] {
  const safeOffset = Math.max(0, Math.min(MAX_WEEK_OFFSET, weekOffset));
  const baseDate = new Date(Date.UTC(2026, 10, 30 + safeOffset * 7));
  const options: DayOption[] = [];

  for (let i = 0; i < 7; i += 1) {
    const current = new Date(baseDate.getTime() + i * 86_400_000);
    const dayIdx = current.getUTCDay();
    const dayName = WEEKDAY_NAMES[dayIdx] ?? 'Senin';
    const dateNum = current.getUTCDate();
    const monthName = MONTH_NAMES_ID[current.getUTCMonth()] ?? 'Desember';
    const year = current.getUTCFullYear();
    const isSunday = dayIdx === 0;
    const tanggalLengkap = `${dayName}, ${String(dateNum)} ${monthName} ${String(year)}`;

    options.push({
      id: `tgl-${String(year)}-${String(current.getUTCMonth() + 1).padStart(2, '0')}-${String(dateNum).padStart(2, '0')}`,
      label: isSunday ? `${dayName} (Libur / Tutup)` : tanggalLengkap,
      tanggalLengkap,
      tersedia: !isSunday,
      alasanTutup: isSunday ? 'Layanan rawat jalan reguler libur hari Minggu.' : undefined,
    });
  }

  return options;
}

export function findDayOptionById(dayId: string, hariIniTutup: boolean): DayOption {
  const quick = buildDayOptions(hariIniTutup);
  const foundQuick = quick.find((day) => day.id === dayId);
  if (foundQuick) return foundQuick;

  for (let week = 0; week <= MAX_WEEK_OFFSET; week += 1) {
    const foundWeek = buildWeekDateOptions(week).find((day) => day.id === dayId);
    if (foundWeek) return foundWeek;
  }

  return (
    quick[1] ?? {
      id: 'besok',
      label: 'Besok (Disarankan)',
      tanggalLengkap: 'Senin, 30 November 2026',
      tersedia: true,
    }
  );
}

export function formatIndonesianDateShort(date: Date): string {
  const monthName = MONTH_NAMES_ID[date.getUTCMonth()] ?? 'Desember';
  return `${String(date.getUTCDate())} ${monthName} ${String(date.getUTCFullYear())}`;
}

export function toIsoDateOnly(date: Date): string {
  const month = String(date.getUTCMonth() + 1).padStart(2, '0');
  const day = String(date.getUTCDate()).padStart(2, '0');
  return `${String(date.getUTCFullYear())}-${month}-${day}`;
}

export function resolveDateFromDayId(dayId: string): Date {
  const base = new Date(Date.UTC(2026, 10, 29));
  if (dayId === 'hari-ini') return base;
  if (dayId === 'besok') return new Date(base.getTime() + 86_400_000);
  if (dayId === 'lusa') return new Date(base.getTime() + 2 * 86_400_000);
  if (dayId.startsWith('tgl-')) {
    const parsed = new Date(`${dayId.slice(4)}T00:00:00Z`);
    if (!Number.isNaN(parsed.getTime())) return parsed;
  }
  return new Date(base.getTime() + 86_400_000);
}

export function dayIdFromIsoDate(isoDate: string): string {
  return `tgl-${isoDate}`;
}

export function remainingReferralDays(referral: { tanggalKedaluwarsaIso: string }): number {
  const exp = new Date(`${referral.tanggalKedaluwarsaIso}T00:00:00Z`);
  const refToday = new Date(Date.UTC(2026, 10, 29));
  if (Number.isNaN(exp.getTime())) return 90;
  const diff = Math.round((exp.getTime() - refToday.getTime()) / 86_400_000);
  return Math.max(0, diff);
}

export const SYMPTOM_CHIPS: readonly string[] = [
  'Tremor di tangan / kesemutan',
  'Tangan kiri terasa lemah',
  'Sakit perut / nyeri ulu hati',
  'Pusing / tekanan darah tinggi',
  'Kontrol gula darah & obat rutin',
];

export interface FaqItem {
  id: VoiceClipId;
  pertanyaan: string;
  jawaban: string;
}

export const SIMPLE_FAQS: readonly FaqItem[] = [
  {
    id: 'faq-1',
    pertanyaan: 'Apakah daftar antrean di sini bisa membatalkan rujukan atau kartu BPJS saya?',
    jawaban:
      'Tidak. Mendaftar antrean hanya memesan nomor giliran periksa. Status kartu BPJS dan surat rujukan Anda tetap aman.',
  },
  {
    id: 'faq-2',
    pertanyaan: 'Bagaimana jika saya berhalangan hadir setelah ambil nomor?',
    jawaban:
      'Buka menu Tiket Saya lalu tekan tombol Batalkan Tiket Antrean. Anda bisa mendaftar ulang kapan saja di hari lain.',
  },
  {
    id: 'faq-3',
    pertanyaan: 'Apa yang harus dibawa saat datang ke klinik atau rumah sakit?',
    jawaban:
      'Cukup bawa KTP asli dan tunjukkan layar Kartu BPJS atau nomor Tiket Antrean di aplikasi ini kepada petugas.',
  },
  {
    id: 'faq-4',
    pertanyaan: 'Bagaimana jika nomor HP terdaftar di HP anak saya?',
    jawaban:
      'Gunakan tombol PIN 6 Angka atau fitur Kirim Kode ke Pendamping saat masuk, agar tidak terhambat SMS OTP.',
  },
];

export interface EvidenceRow {
  parameter: string;
  masalahEksisting: string;
  solusiPrototipe: string;
  rujukan: string;
}

export const EVIDENCE_MATRIX: readonly EvidenceRow[] = [
  {
    parameter: 'Menu Beranda',
    masalahEksisting: '12–15+ ikon berdesakan, label terpotong (Penambah an, SO), promo carousel.',
    solusiPrototipe: '4 kartu fungsi esensial (Kartu JKN, Antrean, Obat, Keluarga SOS) + Menu Lainnya.',
    rujukan: 'Hawini (2022), Laila (2026)',
  },
  {
    parameter: 'Target Sentuh',
    masalahEksisting: 'Tombol < 40×40 dp rapat memicu fat-finger error.',
    solusiPrototipe: 'Tombol minimum 56–64 px dengan jarak aman ≥ 12 px + feedback taktil.',
    rujukan: 'Rosliani (2026), Zhang (2025)',
  },
  {
    parameter: 'Tipografi & Optik Lansia',
    masalahEksisting: 'Teks 10–13pt abu-abu pudar, silau putih penuh, label kecil sulit dibaca.',
    solusiPrototipe: 'Font Atkinson Hyperlegible + skala Mode Lansia Ekstra di latar lembut #F2F6FC (kontras ≥7:1).',
    rujukan: 'Santis (2025), Fauzi (2023), W3C WAI',
  },
  {
    parameter: 'Kedalaman Alur',
    masalahEksisting: '4–6 lapis layar, registrasi Captcha+OTP rumit, & kalender 7 kolom sempit.',
    solusiPrototipe: 'Registrasi pendamping 4 langkah, wizard antrean 2 langkah, & date picker lebar.',
    rujukan: 'Tandigau (2026), Fattahaq (2023)',
  },
  {
    parameter: 'Bahasa & Kemandirian',
    masalahEksisting: 'Jargon FKTP/FKRTL, gagal SMS OTP, Fitur aksesibilitas tersembunyi di bawah Profil.',
    solusiPrototipe: 'Kontak darurat CRUD, pengingat obat + Undo, skrining lansia, & hybrid suara id-ID.',
    rujukan: 'Ilyas (2026), Siregar (2026), Fauzianto (2026)',
  },
];

export interface UsabilityTestTask {
  kode: string;
  judul: string;
  skenario: string;
  kriteriaLolos: string;
}

export const SUS_USABILITY_TASKS: readonly UsabilityTestTask[] = [
  {
    kode: 'T1',
    judul: 'Registrasi Dibantu Pendamping & Kontak Darurat',
    skenario: 'Daftarkan akun lansia baru (dibantu anak/petugas) lalu tambah 1 kontak darurat.',
    kriteriaLolos: 'Selesai tanpa gagal OTP dan kontak baru tampil di daftar darurat.',
  },
  {
    kode: 'T2',
    judul: 'Ambil Antrean Kontrol RS / Klinik',
    skenario: 'Mendaftar antrean kontrol saraf untuk besok atau minggu depan tanpa salah tekan.',
    kriteriaLolos: 'Selesai dalam ≤ 2 tahap aksi & tahu perkiraan jam dipanggil.',
  },
  {
    kode: 'T3',
    judul: 'Cek Obat Harian & Batalkan Tiket dengan Aman',
    skenario: 'Tandai obat pagi sudah diminum, lalu batalkan antrean aktif saat berhalangan hadir.',
    kriteriaLolos: 'Tersedia Undo obat dan dialog konfirmasi meyakinkan rujukan tetap aman.',
  },
  {
    kode: 'T4',
    judul: 'Kartu KIS di Loket & Skrining Kesehatan',
    skenario: 'Buka Mode Loket kartu portrait dan selesaikan Skrining Kesehatan Mandiri.',
    kriteriaLolos: 'Tanpa rotasi paksa layar & hasil skrining berbahasa sederhana.',
  },
];
