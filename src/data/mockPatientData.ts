import {
  FacilityOptionSchema,
  PatientSchema,
  type DayOption,
  type FacilityOption,
  type Patient,
  type VoiceClipId,
} from '../schemas/jknSchemas.ts';

export const PATIENT_DATA: Patient = PatientSchema.parse({
  id: 'pasien-budi-santoso',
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

export const FACILITY_OPTIONS: readonly FacilityOption[] = [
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
    namaFasilitas: 'DR. SALMAN AL FARIS',
    namaPoli: 'Dokter Umum — Pemeriksaan & Resep',
    alamat: 'Tangkil Baru • Telp: 0812-29040202',
    hariIniTutup: true,
    jamBuka: ['Pagi (08:00 - 11:30)', 'Sore (16:00 - 19:00)'],
  }),
];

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

export const SYMPTOM_CHIPS: readonly string[] = [
  'Kontrol Rutin & Ambil Obat',
  'Pemeriksaan Tekanan Darah / Gula',
  'Pusing / Nyeri Sendi',
  'Minta Surat Rujukan Baru',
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
    solusiPrototipe: 'Maksimal 4 kartu esensial + Banner Tiket Aktif di atas.',
    rujukan: 'Hawini (2022), Laila (2026)',
  },
  {
    parameter: 'Target Sentuh',
    masalahEksisting: 'Tombol < 40×40 dp rapat memicu fat-finger error.',
    solusiPrototipe: 'Tombol minimum 56–64 px dengan jarak aman ≥ 12 px.',
    rujukan: 'Rosliani (2026), Zhang (2025)',
  },
  {
    parameter: 'Tipografi & Kontras',
    masalahEksisting: 'Teks 10–13pt abu-abu pudar, bug kolom (Jad/wal/Bel/um), watermark menutupi KIS.',
    solusiPrototipe: 'Font Atkinson Hyperlegible 18–22pt+ tebal, rasio WCAG AAA ≥ 7:1.',
    rujukan: 'Santis (2025), Fauzi (2023), W3C WAI',
  },
  {
    parameter: 'Kedalaman Alur',
    masalahEksisting: '4–6 lapis layar & 5 dropdown bertumpuk; jalan buntu saat TUTUP.',
    solusiPrototipe: 'Wizard linear maksimal 2 tahap aksi + saran hari otomatis.',
    rujukan: 'Tandigau (2026), Fattahaq (2023)',
  },
  {
    parameter: 'Bahasa & Kemandirian',
    masalahEksisting: 'Jargon FKTP/FKRTL, gagal SMS OTP, Fitur aksesibilitas tersembunyi di bawah Profil.',
    solusiPrototipe: 'Bahasa sehari-hari, konfirmasi pemaaf, suara TTS id-ID, & Mode Pendamping.',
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
    judul: 'Ambil Antrean Kontrol RS / Klinik',
    skenario: 'Mendaftar antrean kontrol saraf untuk besok atau minggu depan tanpa salah tekan.',
    kriteriaLolos: 'Selesai dalam ≤ 2 tahap aksi & tahu perkiraan jam dipanggil.',
  },
  {
    kode: 'T2',
    judul: 'Tunjukkan Kartu KIS di Loket',
    skenario: 'Buka Kartu BPJS Digital, perbesar mode kasir, dan salin nomor kartu.',
    kriteriaLolos: 'Tanpa rotasi paksa layar & nomor kartu terbaca jelas.',
  },
  {
    kode: 'T3',
    judul: 'Batalkan Tiket dengan Aman',
    skenario: 'Batalkan antrean aktif saat berhalangan hadir tanpa rasa cemas merusak rujukan.',
    kriteriaLolos: 'Dialog konfirmasi meyakinkan status rujukan tetap aktif.',
  },
  {
    kode: 'T4',
    judul: 'Akses Bantuan & Ukuran Teks',
    skenario: 'Perbesar huruf ke Ekstra Besar, nyalakan suara, atau hubungi pendamping keluarga.',
    kriteriaLolos: 'Pengaturan langsung ditemukan di header tanpa mencari di Profil.',
  },
];
