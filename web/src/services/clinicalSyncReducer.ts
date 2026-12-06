import { z } from 'zod';
import {
  FollowUpScheduleSchema,
  QueueStatusStepSchema,
  QueueTicketSchema,
  ReferralRecordSchema,
  VisitHistoryItemSchema,
  optionalNullableString,
  type FollowUpSchedule,
  type QueueTicket,
  type ReferralRecord,
  type VisitHistoryItem,
} from '../schemas/jknSchemas.ts';

export const SyncClinicalStateSchema = z.object({
  version: z.number().int().nonnegative(),
  activeTicket: QueueTicketSchema.nullable(),
  referrals: z.array(ReferralRecordSchema),
  followUpSchedules: z.array(FollowUpScheduleSchema),
  visitHistory: z.array(VisitHistoryItemSchema),
  lastEventMessage: z.string().nullable(),
  updatedAtIso: z.string(),
});
export type SyncClinicalState = z.infer<typeof SyncClinicalStateSchema>;

export const SyncActionSchema = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('patient:book_ticket'),
    ticket: QueueTicketSchema,
    consumeFollowUpId: optionalNullableString(),
  }),
  z.object({
    type: z.literal('patient:checkin_stage'),
    nextStage: QueueStatusStepSchema,
  }),
  z.object({
    type: z.literal('patient:cancel_ticket'),
  }),
  z.object({
    type: z.literal('doctor:call_patient'),
  }),
  z.object({
    type: z.literal('doctor:fktp_finish'),
    historyItem: VisitHistoryItemSchema,
  }),
  z.object({
    type: z.literal('doctor:fktp_refer'),
    referral: ReferralRecordSchema,
    historyItem: VisitHistoryItemSchema,
  }),
  z.object({
    type: z.literal('doctor:fkrtl_finish'),
    historyItem: VisitHistoryItemSchema,
  }),
  z.object({
    type: z.literal('doctor:fkrtl_followup'),
    followUp: FollowUpScheduleSchema,
    historyItem: VisitHistoryItemSchema,
  }),
  z.object({
    type: z.literal('doctor:branch_finish'),
    historyItem: VisitHistoryItemSchema.optional(),
  }),
  z.object({
    type: z.literal('sync:reset'),
  }),
]);
export type SyncAction = z.infer<typeof SyncActionSchema>;

export function createEmptySyncState(
  initialHistory: readonly VisitHistoryItem[] = [],
): SyncClinicalState {
  return {
    version: 0,
    activeTicket: null,
    referrals: [],
    followUpSchedules: [],
    visitHistory: [...initialHistory],
    lastEventMessage: null,
    updatedAtIso: new Date().toISOString(),
  };
}

/** Pure state transition shared by both the Vite SSE relay server and browser clients. */
export function reduceClinicalSyncState(
  state: SyncClinicalState,
  action: SyncAction,
): SyncClinicalState {
  const nowIso = new Date().toISOString();
  const nextVersion = state.version + 1;

  switch (action.type) {
    case 'patient:book_ticket': {
      const followUps: FollowUpSchedule[] = action.consumeFollowUpId
        ? state.followUpSchedules.map((f) =>
            f.id === action.consumeFollowUpId ? { ...f, aktif: false } : f,
          )
        : state.followUpSchedules;
      return {
        ...state,
        version: nextVersion,
        activeTicket: action.ticket,
        followUpSchedules: followUps,
        lastEventMessage: `Pasien ${action.ticket.namaPasien} mengambil nomor antrean ${action.ticket.nomorAntrean} di ${action.ticket.namaFasilitas}.`,
        updatedAtIso: nowIso,
      };
    }

    case 'patient:checkin_stage': {
      if (!state.activeTicket) return state;
      const nextRemaining =
        action.nextStage === 'dipanggil'
          ? 0
          : action.nextStage === 'menuju'
            ? 1
            : state.activeTicket.sisaAntrean;
      const updatedTicket: QueueTicket = {
        ...state.activeTicket,
        statusTahap: action.nextStage,
        sisaAntrean: nextRemaining,
      };
      return {
        ...state,
        version: nextVersion,
        activeTicket: updatedTicket,
        lastEventMessage:
          action.nextStage === 'menuju'
            ? `Pasien ${updatedTicket.namaPasien} (${updatedTicket.nomorAntrean}) sudah tiba di lokasi.`
            : `Giliran antrean ${updatedTicket.nomorAntrean} masuk ruang periksa.`,
        updatedAtIso: nowIso,
      };
    }

    case 'patient:cancel_ticket': {
      if (!state.activeTicket) return state;
      const cancelledNum = state.activeTicket.nomorAntrean;
      return {
        ...state,
        version: nextVersion,
        activeTicket: null,
        lastEventMessage: `Antrean ${cancelledNum} dibatalkan oleh pasien.`,
        updatedAtIso: nowIso,
      };
    }

    case 'doctor:call_patient': {
      if (!state.activeTicket) return state;
      const updatedTicket: QueueTicket = {
        ...state.activeTicket,
        statusTahap: 'dipanggil',
        sisaAntrean: 0,
      };
      return {
        ...state,
        version: nextVersion,
        activeTicket: updatedTicket,
        lastEventMessage: `Dokter memanggil nomor antrean ${updatedTicket.nomorAntrean} ke ruang periksa ${updatedTicket.namaPoli}!`,
        updatedAtIso: nowIso,
      };
    }

    case 'doctor:fktp_finish': {
      return {
        ...state,
        version: nextVersion,
        activeTicket: null,
        visitHistory: [action.historyItem, ...state.visitHistory],
        lastEventMessage: 'Pemeriksaan Faskes 1 selesai (tanpa rujukan). Kunjungan ditutup.',
        updatedAtIso: nowIso,
      };
    }

    case 'doctor:fktp_refer': {
      const deactivated: ReferralRecord[] = state.referrals.map((r) =>
        r.pasienId === action.referral.pasienId ? { ...r, aktif: false } : r,
      );
      return {
        ...state,
        version: nextVersion,
        activeTicket: null,
        referrals: [action.referral, ...deactivated],
        visitHistory: [action.historyItem, ...state.visitHistory],
        lastEventMessage: `Rujukan ke ${action.referral.rumahSakitTujuan} diterbitkan dokter (berlaku 3 bulan s/d ${action.referral.tanggalKedaluwarsaLabel}).`,
        updatedAtIso: nowIso,
      };
    }

    case 'doctor:fkrtl_finish': {
      const ticket = state.activeTicket;
      const nextReferrals: ReferralRecord[] = state.referrals.map((r) =>
        ticket?.referralId && r.id === ticket.referralId ? { ...r, aktif: false } : r,
      );
      const nextFollowUps: FollowUpSchedule[] = state.followUpSchedules.map((f) =>
        ticket && f.pasienId === ticket.pasienId ? { ...f, aktif: false } : f,
      );
      return {
        ...state,
        version: nextVersion,
        activeTicket: null,
        referrals: nextReferrals,
        followUpSchedules: nextFollowUps,
        visitHistory: [action.historyItem, ...state.visitHistory],
        lastEventMessage: 'Kunjungan Faskes Lanjutan selesai. Tidak ada tiket lanjutan.',
        updatedAtIso: nowIso,
      };
    }

    case 'doctor:fkrtl_followup': {
      const deactivated: FollowUpSchedule[] = state.followUpSchedules.map((f) =>
        f.pasienId === action.followUp.pasienId ? { ...f, aktif: false } : f,
      );
      return {
        ...state,
        version: nextVersion,
        activeTicket: null,
        followUpSchedules: [action.followUp, ...deactivated],
        visitHistory: [action.historyItem, ...state.visitHistory],
        lastEventMessage: `Jadwal kontrol ulang ${action.followUp.tanggalKontrolLabel} diterbitkan dokter spesialis.`,
        updatedAtIso: nowIso,
      };
    }

    case 'doctor:branch_finish': {
      return {
        ...state,
        version: nextVersion,
        activeTicket: null,
        visitHistory: action.historyItem
          ? [action.historyItem, ...state.visitHistory]
          : state.visitHistory,
        lastEventMessage: 'Layanan Kantor Cabang BPJS telah diselesaikan.',
        updatedAtIso: nowIso,
      };
    }

    case 'sync:reset': {
      return {
        ...createEmptySyncState([]),
        version: nextVersion,
        lastEventMessage: 'Simulasi Faskes & antrean direset.',
      };
    }
  }
}
