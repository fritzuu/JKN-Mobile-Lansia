import { useCallback, useEffect, useState } from 'react';
import {
  SYMPTOM_CHIPS,
  buildDayOptions,
  findDayOptionById,
} from '../data/mockPatientData.ts';
import {
  QueueTicketSchema,
  type BranchOfficeOption,
  type DayOption,
  type FacilityOption,
  type FollowUpSchedule,
  type Patient,
  type QueueStatusStep,
  type QueueTicket,
  type ReferralRecord,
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

function createInitialDraft(
  activeProfile: Patient,
  facilities: readonly FacilityOption[],
): BookingDraft {
  const defaultFacility = facilities[0];
  const dayOptions = buildDayOptions(defaultFacility?.hariIniTutup ?? false);
  const firstAvailableDay = dayOptions.find((d) => d.tersedia) ?? dayOptions[1];
  return {
    pasienId: activeProfile.id,
    facilityId: defaultFacility?.id ?? `fktp-${activeProfile.id}`,
    dayId: firstAvailableDay?.id ?? 'besok',
    sesiJam: defaultFacility?.jamBuka[0] ?? 'Pagi (08:00 - 11:00)',
    keluhan: SYMPTOM_CHIPS[0] ?? 'Tremor di tangan / kesemutan',
  };
}

export function useQueueBooking(
  activeProfile: Patient,
  familyMembers: readonly Patient[],
  facilityOptions: readonly FacilityOption[],
) {
  const [activeTicket, setActiveTicket] = useState<QueueTicket | null>(() => loadActiveTicket());
  const [draft, setDraft] = useState<BookingDraft>(() =>
    createInitialDraft(activeProfile, facilityOptions),
  );

  useEffect(() => {
    saveActiveTicket(activeTicket);
  }, [activeTicket]);

  const selectedPatient =
    familyMembers.find((member) => member.id === draft.pasienId) ?? activeProfile;
  const selectedFacility: FacilityOption | undefined =
    facilityOptions.find((fac) => fac.id === draft.facilityId) ?? facilityOptions[0];
  const dayOptions = buildDayOptions(selectedFacility?.hariIniTutup ?? false);
  const selectedDay = findDayOptionById(draft.dayId, selectedFacility?.hariIniTutup ?? false);

  const selectPatient = useCallback((pasienId: string) => {
    setDraft((prev) => ({ ...prev, pasienId }));
  }, []);

  const selectFacility = useCallback(
    (facilityId: string) => {
      const fac = facilityOptions.find((item) => item.id === facilityId);
      if (!fac) return;
      const days = buildDayOptions(fac.hariIniTutup);
      const validDay = days.find((day) => day.tersedia) ?? days[1];
      setDraft((prev) => ({
        ...prev,
        facilityId,
        dayId: validDay?.id ?? 'besok',
        sesiJam: fac.jamBuka[0] ?? prev.sesiJam,
      }));
    },
    [facilityOptions],
  );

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
    if (!selectedFacility) {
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

  const setTicketFromSync = useCallback((ticket: QueueTicket | null) => {
    setActiveTicket(ticket);
  }, []);

  const resetDraft = useCallback(() => {
    setDraft(createInitialDraft(activeProfile, facilityOptions));
  }, [activeProfile, facilityOptions]);

  const bookFktpQueue = useCallback(
    (payload: {
      targetPatient: Patient;
      poli: string;
      day: DayOption;
      sesiJam: string;
      tenagaMedis: string;
      keluhan: string;
    }): QueueTicket => {
      const ticket = QueueTicketSchema.parse({
        kodeBooking: `FKTP-${String(Date.now() % 9000 + 1000)}`,
        nomorAntrean: 'P-009',
        pasienId: payload.targetPatient.id,
        namaPasien: payload.targetPatient.nama,
        facilityId: `fktp-${payload.targetPatient.id}`,
        jenis: 'fktp',
        namaFasilitas: payload.targetPatient.faskesPertama,
        namaPoli: payload.poli,
        alamat: `${payload.targetPatient.alamatFaskes} • Telp: ${payload.targetPatient.teleponFaskes}`,
        hariLabel: payload.day.label.replace(' (Disarankan)', ''),
        tanggalLengkap: payload.day.tanggalLengkap,
        sesiJam: payload.sesiJam,
        perkiraanDipanggil: estimateArrivalTime(payload.sesiJam),
        sisaAntrean: 2,
        keluhan: payload.keluhan.trim(),
        statusTahap: 'terdaftar',
        dibuatPadaIso: new Date().toISOString(),
        tenagaMedis: payload.tenagaMedis,
      });
      setActiveTicket(ticket);
      return ticket;
    },
    [],
  );

  const bookFkrtlQueue = useCallback(
    (payload: {
      targetPatient: Patient;
      referral: ReferralRecord;
      day: DayOption;
      sesiJam: string;
      followUp?: FollowUpSchedule | null;
    }): QueueTicket => {
      const ticket = QueueTicketSchema.parse({
        kodeBooking: `FKRTL-${String(Date.now() % 9000 + 1000)}`,
        nomorAntrean: 'A-014',
        pasienId: payload.targetPatient.id,
        namaPasien: payload.targetPatient.nama,
        facilityId: payload.referral.hospitalId,
        jenis: 'fkrtl',
        namaFasilitas: payload.referral.rumahSakitTujuan,
        namaPoli: `${payload.referral.poliSpesialis} — ${payload.referral.dokterSpesialis}`,
        alamat: payload.referral.alamatRs,
        hariLabel: payload.day.label.replace(' (Disarankan)', ''),
        tanggalLengkap: payload.day.tanggalLengkap,
        sesiJam: payload.sesiJam,
        perkiraanDipanggil: estimateArrivalTime(payload.sesiJam),
        sisaAntrean: 3,
        keluhan: payload.followUp
          ? `Kontrol Ulang: ${payload.followUp.catatanDokter}`
          : `Rujukan Faskes 1 (${payload.referral.keluhanAsal})`,
        statusTahap: 'terdaftar',
        dibuatPadaIso: new Date().toISOString(),
        tenagaMedis: payload.referral.dokterSpesialis,
        nomorRujukan: payload.referral.nomorRujukan,
        berlakuSampai: `Berlaku s/d ${payload.referral.tanggalKedaluwarsaLabel} (3 bulan)`,
        referralId: payload.referral.id,
        followUpId: payload.followUp?.id,
      });
      setActiveTicket(ticket);
      return ticket;
    },
    [],
  );

  const bookBranchQueue = useCallback(
    (payload: {
      targetPatient: Patient;
      office: BranchOfficeOption;
      layanan: string;
      day: DayOption;
      sesiJam: string;
    }): QueueTicket => {
      const ticket = QueueTicketSchema.parse({
        kodeBooking: `KC-${String(Date.now() % 9000 + 1000)}`,
        nomorAntrean: 'C-021',
        pasienId: payload.targetPatient.id,
        namaPasien: payload.targetPatient.nama,
        facilityId: payload.office.id,
        jenis: 'kantorCabang',
        namaFasilitas: payload.office.nama,
        namaPoli: payload.layanan,
        alamat: payload.office.alamat,
        hariLabel: payload.day.label.replace(' (Disarankan)', ''),
        tanggalLengkap: payload.day.tanggalLengkap,
        sesiJam: payload.sesiJam,
        perkiraanDipanggil: estimateArrivalTime(payload.sesiJam),
        sisaAntrean: 4,
        keluhan: payload.layanan,
        statusTahap: 'terdaftar',
        dibuatPadaIso: new Date().toISOString(),
        tenagaMedis: 'Petugas Layanan BPJS',
      });
      setActiveTicket(ticket);
      return ticket;
    },
    [],
  );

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
    bookFktpQueue,
    bookFkrtlQueue,
    bookBranchQueue,
    advanceTicketStage,
    cancelActiveTicket,
    setTicketFromSync,
    resetDraft,
  };
}
