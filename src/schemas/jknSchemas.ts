import { z } from 'zod';

export const TextScaleSchema = z.enum(['besar', 'ekstra']);
export type TextScale = z.infer<typeof TextScaleSchema>;

export const TabRouteSchema = z.enum(['beranda', 'tiket', 'kartu', 'bantuan']);
export type TabRoute = z.infer<typeof TabRouteSchema>;

export const AuthModeSchema = z.enum(['pin', 'biometrik', 'pendamping']);
export type AuthMode = z.infer<typeof AuthModeSchema>;

export const VoiceClipIdSchema = z.enum([
  'voice-enabled',
  'auth-pin-success',
  'auth-biometric-success',
  'auth-caregiver-sent',
  'home-no-ticket',
  'home-ticket-rs',
  'home-ticket-klinik',
  'wizard-step-1',
  'wizard-step-2-rs',
  'wizard-step-2-klinik',
  'ticket-created-rs',
  'ticket-created-klinik',
  'ticket-read-rs',
  'ticket-read-rs-siang',
  'ticket-read-klinik',
  'tab-kartu',
  'tab-bantuan',
  'tab-tiket-kosong',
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
  clipId: VoiceClipId;
  text: string;
}

export const PatientSchema = z.object({
  id: z.string().min(1),
  nama: z.string().min(1),
  sapaan: z.string().min(1),
  nomorKartu: z.string().min(10),
  nik: z.string().length(16),
  tanggalLahir: z.string().min(1),
  usiaTahun: z.number().int().positive(),
  alamat: z.string().min(1),
  faskesPertama: z.string().min(1),
  alamatFaskes: z.string().min(1),
  teleponFaskes: z.string().min(1),
  statusAktif: z.boolean(),
  kelasRawat: z.string().min(1),
  namaPendamping: z.string().min(1),
  teleponPendamping: z.string().min(1),
});
export type Patient = z.infer<typeof PatientSchema>;

export const FacilityTypeSchema = z.enum(['fkrtl', 'fktp']);
export type FacilityType = z.infer<typeof FacilityTypeSchema>;

export const FacilityOptionSchema = z.object({
  id: z.string().min(1),
  jenis: FacilityTypeSchema,
  judulSederhana: z.string().min(1),
  subjudulJargonLama: z.string().min(1),
  namaFasilitas: z.string().min(1),
  namaPoli: z.string().min(1),
  alamat: z.string().min(1),
  nomorRujukan: z.string().optional(),
  berlakuSampai: z.string().optional(),
  hariIniTutup: z.boolean(),
  jamBuka: z.array(z.string().min(1)).min(1),
});
export type FacilityOption = z.infer<typeof FacilityOptionSchema>;

export const DayOptionSchema = z.object({
  id: z.string().min(1),
  label: z.string().min(1),
  tanggalLengkap: z.string().min(1),
  tersedia: z.boolean(),
  alasanTutup: z.string().optional(),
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
});
export type QueueTicket = z.infer<typeof QueueTicketSchema>;

export const ElderPrefsSchema = z.object({
  textScale: TextScaleSchema,
  autoVoice: z.boolean(),
  isAuthenticated: z.boolean(),
  lastAuthMode: AuthModeSchema,
  preferredVoiceURI: z.string().optional(),
});
export type ElderPrefs = z.infer<typeof ElderPrefsSchema>;
