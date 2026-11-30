import { useCallback, useEffect, useState } from 'react';
import {
  FACILITY_OPTIONS,
  FAMILY_MEMBERS,
  SYMPTOM_CHIPS,
  buildDayOptions,
  findDayOptionById,
} from '../data/mockPatientData.ts';
import {
  QueueTicketSchema,
  type FacilityOption,
  type QueueStatusStep,
  type QueueTicket,
} from '../schemas/jknSchemas.ts';
import { loadActiveTicket, saveActiveTicket } from '../services/storageService.ts';

export interface BookingDraft {
  pasienId: string;
  facilityId: string;
  dayId: string;
  sesiJam: string;
  keluhan: string;
}

function estimateArrivalTime(sesiJam: string): string {
  if (sesiJam.startsWith('Pagi')) return '08:45 WIB';
  if (sesiJam.startsWith('Siang')) return '13:30 WIB';
  return '16:25 WIB';
}

function createInitialDraft(): BookingDraft {
  const defaultFacility = FACILITY_OPTIONS[0];
  const defaultPatient = FAMILY_MEMBERS[0];
  if (!defaultFacility || !defaultPatient) {
    throw new Error('Data awal pasien atau fasilitas tidak tersedia.');
  }
  const dayOptions = buildDayOptions(defaultFacility.hariIniTutup);
  const firstAvailableDay = dayOptions.find((d) => d.tersedia) ?? dayOptions[1];
  return {
    pasienId: defaultPatient.id,
    facilityId: defaultFacility.id,
    dayId: firstAvailableDay?.id ?? 'besok',
    sesiJam: defaultFacility.jamBuka[0] ?? 'Pagi (08:00 - 11:00)',
    keluhan: SYMPTOM_CHIPS[0] ?? 'Kontrol Rutin & Ambil Obat',
  };
}

export function useQueueBooking() {
  const [activeTicket, setActiveTicket] = useState<QueueTicket | null>(() => loadActiveTicket());
  const [draft, setDraft] = useState<BookingDraft>(() => createInitialDraft());

  useEffect(() => {
    saveActiveTicket(activeTicket);
  }, [activeTicket]);

  const selectedPatient =
    FAMILY_MEMBERS.find((member) => member.id === draft.pasienId) ?? FAMILY_MEMBERS[0];
  const selectedFacility: FacilityOption | undefined =
    FACILITY_OPTIONS.find((fac) => fac.id === draft.facilityId) ?? FACILITY_OPTIONS[0];
  const dayOptions = buildDayOptions(selectedFacility?.hariIniTutup ?? false);
  const selectedDay = findDayOptionById(draft.dayId, selectedFacility?.hariIniTutup ?? false);

  const selectPatient = useCallback((pasienId: string) => {
    setDraft((prev) => ({ ...prev, pasienId }));
  }, []);

  const selectFacility = useCallback((facilityId: string) => {
    const fac = FACILITY_OPTIONS.find((item) => item.id === facilityId);
    if (!fac) return;
    const days = buildDayOptions(fac.hariIniTutup);
    const validDay = days.find((day) => day.tersedia) ?? days[1];
    setDraft((prev) => ({
      ...prev,
      facilityId,
      dayId: validDay?.id ?? 'besok',
      sesiJam: fac.jamBuka[0] ?? prev.sesiJam,
    }));
  }, []);

  const selectDay = useCallback((dayId: string) => {
    setDraft((prev) => ({ ...prev, dayId }));
  }, []);

  const selectSession = useCallback((sesiJam: string) => {
    setDraft((prev) => ({ ...prev, sesiJam }));
  }, []);

  const selectSymptom = useCallback((keluhan: string) => {
    setDraft((prev) => ({ ...prev, keluhan }));
  }, []);

  const confirmBooking = useCallback((): QueueTicket => {
    if (!selectedPatient || !selectedFacility) {
      throw new Error('Data pendaftaran belum lengkap.');
    }
    const isHospital = selectedFacility.jenis === 'fkrtl';
    const ticket = QueueTicketSchema.parse({
      kodeBooking: isHospital ? 'JKN-OEN-261130' : 'JKN-SLM-261130',
      nomorAntrean: isHospital ? 'A-014' : 'U-006',
      pasienId: selectedPatient.id,
      namaPasien: selectedPatient.sapaan,
      facilityId: selectedFacility.id,
      jenis: selectedFacility.jenis,
      namaFasilitas: selectedFacility.namaFasilitas,
      namaPoli: selectedFacility.namaPoli,
      alamat: selectedFacility.alamat,
      hariLabel: selectedDay.label.replace(' (Disarankan)', ''),
      tanggalLengkap: selectedDay.tanggalLengkap,
      sesiJam: draft.sesiJam,
      perkiraanDipanggil: estimateArrivalTime(draft.sesiJam),
      sisaAntrean: isHospital ? 3 : 2,
      keluhan: draft.keluhan,
      statusTahap: 'terdaftar',
      dibuatPadaIso: new Date().toISOString(),
    });
    setActiveTicket(ticket);
    return ticket;
  }, [draft.keluhan, draft.sesiJam, selectedDay, selectedFacility, selectedPatient]);

  const advanceTicketStage = useCallback((nextStage: QueueStatusStep) => {
    setActiveTicket((prev) => {
      if (!prev) return null;
      const nextRemaining =
        nextStage === 'dipanggil' ? 0 : nextStage === 'menuju' ? 1 : prev.sisaAntrean;
      return { ...prev, statusTahap: nextStage, sisaAntrean: nextRemaining };
    });
  }, []);

  const cancelActiveTicket = useCallback(() => {
    setActiveTicket(null);
  }, []);

  const resetDraft = useCallback(() => {
    setDraft(createInitialDraft());
  }, []);

  return {
    activeTicket,
    draft,
    selectedPatient,
    selectedFacility,
    dayOptions,
    selectedDay,
    selectPatient,
    selectFacility,
    selectDay,
    selectSession,
    selectSymptom,
    confirmBooking,
    advanceTicketStage,
    cancelActiveTicket,
    resetDraft,
  };
}
