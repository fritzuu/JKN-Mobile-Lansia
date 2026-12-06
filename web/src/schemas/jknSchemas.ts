import { z } from 'zod';

export const TextScaleSchema = z.enum(['besar', 'ekstra', 'jumbo']);
export type TextScale = z.infer<typeof TextScaleSchema>;

export const AccessibilityPresetSchema = z.enum([
  'standar',
  'buram',
  'silau',
  'kontras',
  'tremor',
]);
export type AccessibilityPreset = z.infer<typeof AccessibilityPresetSchema>;

export const HapticStrengthSchema = z.enum(['mati', 'lembut', 'kuat']);
export type HapticStrength = z.infer<typeof HapticStrengthSchema>;

export const TabRouteSchema = z.enum(['beranda', 'menu', 'notifikasi', 'profil']);
export type TabRoute = z.infer<typeof TabRouteSchema>;

export const AuthModeSchema = z.enum(['pin', 'biometrik', 'pendamping']);
export type AuthMode = z.infer<typeof AuthModeSchema>;

export const RegistrationHelperSchema = z.enum(['keluarga', 'petugas', 'mandiri']);
export type RegistrationHelper = z.infer<typeof RegistrationHelperSchema>;

export const VoiceClipIdSchema = z.enum([
  'voice-enabled',
  'auth-pin-success',
  'auth-biometric-success',
  'auth-caregiver-sent',
  'home-no-ticket',
  'home-ticket-rs',
  'home-ticket-klinik',
  'ticket-cancelled',
  'card-copied',
  'faq-1',
  'faq-2',
  'faq-3',
  'faq-4',
  'sos-call-caregiver',
  'sos-call-bpjs',
  'sos-call-emergency',
]);
export type VoiceClipId = z.infer<typeof VoiceClipIdSchema>;

export interface VoicePrompt {
  clipId?: VoiceClipId;
  text: string;
  forceDynamicTts?: boolean;
}

export const PatientSchema = z.object({
  id: z.string().min(1),
  nama: z.string().min(2),
  sapaan: z.string().min(2),
  nomorKartu: z.string().regex(/^\d{13}$/, 'Nomor kartu BPJS harus 13 angka'),
  nik: z.string().regex(/^\d{16}$/, 'NIK harus 16 angka'),
  tanggalLahir: z.string().min(1),
  usiaTahun: z.number().int().min(1).max(120),
  alamat: z.string().min(3),
  faskesPertama: z.string().min(2),
  alamatFaskes: z.string().min(2),
  teleponFaskes: z.string().min(6),
  statusAktif: z.boolean(),
  kelasRawat: z.string().min(1),
  namaPendamping: z.string().min(2),
  teleponPendamping: z.string().min(6),
});
export type Patient = z.infer<typeof PatientSchema>;

export const EmergencyContactSchema = z.object({
  id: z.string().min(1),
  nama: z.string().min(2, 'Nama kontak minimal 2 huruf'),
  hubungan: z.string().min(2, 'Pilih atau isi hubungan keluarga'),
  nomorHp: z.string().regex(/^[0-9+\-\s]{8,16}$/, 'Masukkan nomor HP yang valid (8–16 angka)'),
  utama: z.boolean(),
});
export type EmergencyContact = z.infer<typeof EmergencyContactSchema>;

/** Ensures at most one contact is marked primary (`utama`) and places it at index `0`. */
export function normalizeEmergencyContacts(
  contacts: readonly EmergencyContact[],
): EmergencyContact[] {
  if (contacts.length === 0) return [];
  const existingPrimaryIdx = contacts.findIndex((c) => c.utama);
  const primaryIdx = existingPrimaryIdx >= 0 ? existingPrimaryIdx : 0;
  const primary = contacts[primaryIdx];
  if (!primary) return [];
  return [
    { ...primary, utama: true },
    ...contacts.flatMap((c, idx) => (idx === primaryIdx ? [] : [{ ...c, utama: false }])),
  ];
}

export const MedicationItemSchema = z.object({
  id: z.string().min(1),
  namaObat: z.string().min(2, 'Nama obat wajib diisi'),
  dosis: z.string().min(1, 'Dosis wajib diisi'),
  jadwal: z.enum(['Pagi', 'Siang', 'Malam']),
  sudahDiminum: z.boolean(),
});
export type MedicationItem = z.infer<typeof MedicationItemSchema>;

export const VisitHistoryItemSchema = z.object({
  id: z.string().min(1),
  tanggal: z.string().min(1),
  namaFasilitas: z.string().min(1),
  poli: z.string().min(1),
  dokter: z.string().min(1),
  diagnosaRingkas: z.string().min(1),
  resepObat: z.string().min(1),
});
export type VisitHistoryItem = z.infer<typeof VisitHistoryItemSchema>;

export const ScreeningResultSchema = z.object({
  tanggalLabel: z.string().min(1),
  kategori: z.enum(['Rendah', 'Sedang', 'Perlu Periksa Dokter']),
  ringkasan: z.string().min(1),
  saran: z.string().min(1),
});
export type ScreeningResult = z.infer<typeof ScreeningResultSchema>;

export const FacilityTypeSchema = z.enum(['fkrtl', 'fktp', 'kantorCabang']);
export type FacilityType = z.infer<typeof FacilityTypeSchema>;

export const QueueFlowTypeSchema = z.enum(['fktp', 'fkrtl', 'kantorCabang']);
export type QueueFlowType = z.infer<typeof QueueFlowTypeSchema>;

export const optionalNullableString = () =>
  z.preprocess((v) => (v === null ? undefined : v), z.string().optional());

export const FacilityOptionSchema = z.object({
  id: z.string().min(1),
  jenis: FacilityTypeSchema,
  judulSederhana: z.string().min(1),
  subjudulJargonLama: z.string().min(1),
  namaFasilitas: z.string().min(1),
  namaPoli: z.string().min(1),
  alamat: z.string().min(1),
  nomorRujukan: optionalNullableString(),
  berlakuSampai: optionalNullableString(),
  hariIniTutup: z.boolean(),
  jamBuka: z.array(z.string().min(1)).min(1),
});
export type FacilityOption = z.infer<typeof FacilityOptionSchema>;

export const DayOptionSchema = z.object({
  id: z.string().min(1),
  label: z.string().min(1),
  tanggalLengkap: z.string().min(1),
  tersedia: z.boolean(),
  alasanTutup: optionalNullableString(),
});
export type DayOption = z.infer<typeof DayOptionSchema>;

export const QueueStatusStepSchema = z.enum(['terdaftar', 'menuju', 'dipanggil']);
export type QueueStatusStep = z.infer<typeof QueueStatusStepSchema>;

export const QueueTicketSchema = z.object({
  kodeBooking: z.string().min(1),
  nomorAntrean: z.string().min(1),
  pasienId: z.string().min(1),
  namaPasien: z.string().min(1),
  facilityId: z.string().min(1),
  jenis: FacilityTypeSchema,
  namaFasilitas: z.string().min(1),
  namaPoli: z.string().min(1),
  alamat: z.string().min(1),
  hariLabel: z.string().min(1),
  tanggalLengkap: z.string().min(1),
  sesiJam: z.string().min(1),
  perkiraanDipanggil: z.string().min(1),
  sisaAntrean: z.number().int().nonnegative(),
  keluhan: z.string().min(1),
  statusTahap: QueueStatusStepSchema,
  dibuatPadaIso: z.string().min(1),
  tenagaMedis: z.preprocess(
    (v) => (v === null || v === undefined ? '' : v),
    z.string(),
  ),
  nomorRujukan: optionalNullableString(),
  berlakuSampai: optionalNullableString(),
  referralId: optionalNullableString(),
  followUpId: optionalNullableString(),
  tanggalIso: optionalNullableString(),
});
export type QueueTicket = z.infer<typeof QueueTicketSchema>;

export interface ComplaintValidationResult {
  isValid: boolean;
  errorMessage?: string;
}

/** Validates FKTP complaint text so patients enter real medical symptoms instead of referral-letter-only requests. */
export function validateFktpComplaint(raw: string): ComplaintValidationResult {
  const cleaned = raw.trim().toLowerCase();
  if (cleaned.length < 5) {
    return {
      isValid: false,
      errorMessage:
        'Mohon tuliskan keluhan medis yang dirasakan (minimal 5 huruf), misalnya: tremor, tangan kiri lemah, atau sakit perut.',
    };
  }
  const mentionsReferral = /\b(rujukan|rujuk|dirujuk)\b/i.test(cleaned);
  if (mentionsReferral) {
    const withoutFiller = cleaned
      .replaceAll(/[^a-z0-9\s]/g, ' ')
      .replaceAll(
        /\b(saya|aku|kami|mau|ingin|minta|meminta|tolong|butuh|perlu|buat|buatkan|bikin|bikinkan|ambil|ambilkan|perpanjang|surat|rujukan|rujuk|dirujuk|ke|rs|rumah|sakit|faskes|dok|dokter|pak|bu|hanya|cuma|saja|aja|untuk|yang|baru|lanjutan|kontrol)\b/g,
        ' ',
      )
      .replaceAll(/\s+/g, ' ')
      .trim();
    if (withoutFiller.length < 4) {
      return {
        isValid: false,
        errorMessage:
          'Tidak bisa hanya menuliskan permintaan surat rujukan. Tuliskan keluhan medis nyata yang dirasakan, misalnya: tremor, tangan kiri lemah, atau sakit perut.',
      };
    }
  }
  return { isValid: true };
}

export const ReferralRecordSchema = z.object({
  id: z.string().min(1),
  nomorRujukan: z.string().min(1),
  pasienId: z.string().min(1),
  namaPasien: z.string().min(1),
  faskesPerujuk: z.string().min(1),
  hospitalId: z.string().min(1),
  rumahSakitTujuan: z.string().min(1),
  alamatRs: z.string().min(1),
  poliSpesialis: z.string().min(1),
  dokterSpesialis: z.string().min(1),
  rencanaTanggalLabel: z.string().min(1),
  rencanaTanggalIso: z.string().min(1),
  rencanaJam: z.string().min(1),
  tanggalTerbitIso: z.string().min(1),
  tanggalKedaluwarsaIso: z.string().min(1),
  tanggalKedaluwarsaLabel: z.string().min(1),
  keluhanAsal: z.string().default(''),
  diagnosaAwal: z.string().default(''),
  aktif: z.boolean().default(true),
});
export type ReferralRecord = z.infer<typeof ReferralRecordSchema>;

export const FollowUpScheduleSchema = z.object({
  id: z.string().min(1),
  referralId: z.string(),
  pasienId: z.string().min(1),
  namaPasien: z.string().min(1),
  rumahSakitTujuan: z.string().min(1),
  poliSpesialis: z.string().min(1),
  dokterSpesialis: z.string().min(1),
  tanggalKontrolLabel: z.string().min(1),
  tanggalKontrolIso: z.string().min(1),
  jamKontrol: z.string().min(1),
  catatanDokter: z.string().default(''),
  aktif: z.boolean().default(true),
});
export type FollowUpSchedule = z.infer<typeof FollowUpScheduleSchema>;

export interface SpecialistDoctorOption {
  id: string;
  poli: string;
  dokter: string;
  jamPraktik: readonly string[];
}

export interface ReferralHospitalOption {
  id: string;
  nama: string;
  alamat: string;
  spesialis: readonly SpecialistDoctorOption[];
}

export interface BranchOfficeOption {
  id: string;
  nama: string;
  alamat: string;
  layanan: readonly string[];
  jamBuka: readonly string[];
}

export const ElderPrefsSchema = z.object({
  textScale: TextScaleSchema,
  activePreset: AccessibilityPresetSchema.default('standar'),
  warmAntiGlare: z.boolean().default(false),
  highContrastBorders: z.boolean().default(false),
  largeTouchSpacing: z.boolean().default(false),
  reduceMotion: z.boolean().default(false),
  autoVoice: z.boolean(),
  tactileFeedback: z.boolean().default(true),
  hapticStrength: HapticStrengthSchema.default('lembut'),
  isAuthenticated: z.boolean(),
  lastAuthMode: AuthModeSchema,
  preferredVoiceURI: z.string().optional(),
});
export type ElderPrefs = z.infer<typeof ElderPrefsSchema>;

export const AccountStateSchema = z.object({
  activeProfile: PatientSchema,
  familyMembers: z.array(PatientSchema).min(1),
  pinCode: z.string().regex(/^\d{6}$/, 'PIN harus 6 angka'),
  helperRole: RegistrationHelperSchema,
  isCustomAccount: z.boolean(),
  emergencyContacts: z.array(EmergencyContactSchema),
  medications: z.array(MedicationItemSchema),
  visitHistory: z.array(VisitHistoryItemSchema),
  lastScreening: ScreeningResultSchema.nullable(),
  referrals: z.array(ReferralRecordSchema).default([]),
  followUpSchedules: z.array(FollowUpScheduleSchema).default([]),
});
export type AccountState = z.infer<typeof AccountStateSchema>;
