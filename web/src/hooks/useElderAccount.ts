import { useCallback, useEffect, useState } from 'react';
import {
  DEFAULT_MEDICATIONS,
  DEFAULT_VISIT_HISTORY,
  FKTP_CHOICES,
  buildFacilitiesForPatient,
  createDefaultAccountState,
} from '../data/mockPatientData.ts';
import {
  AccountStateSchema,
  EmergencyContactSchema,
  FollowUpScheduleSchema,
  MedicationItemSchema,
  PatientSchema,
  ReferralRecordSchema,
  ScreeningResultSchema,
  VisitHistoryItemSchema,
  normalizeEmergencyContacts,
  type AccountState,
  type BranchOfficeOption,
  type DayOption,
  type EmergencyContact,
  type FollowUpSchedule,
  type MedicationItem,
  type QueueTicket,
  type ReferralHospitalOption,
  type ReferralRecord,
  type RegistrationHelper,
  type ScreeningResult,
  type SpecialistDoctorOption,
} from '../schemas/jknSchemas.ts';
import {
  formatIndonesianDateShort,
  remainingReferralDays,
  resolveDateFromDayId,
  toIsoDateOnly,
} from '../data/mockPatientData.ts';
import { loadAccountState, saveAccountState } from '../services/storageService.ts';

export interface RegisterAccountInput {
  helperRole: RegistrationHelper;
  nama: string;
  nik: string;
  nomorKartu: string;
  tanggalLahir: string;
  usiaTahun: number;
  alamat: string;
  fktpId: string;
  pendampingNama: string;
  pendampingHubungan: string;
  pendampingHp: string;
  pinCode: string;
}

export function useElderAccount() {
  const [account, setAccount] = useState<AccountState>(() => loadAccountState());

  useEffect(() => {
    saveAccountState(account);
  }, [account]);

  const primaryContact =
    account.emergencyContacts.find((c) => c.utama) ?? account.emergencyContacts[0] ?? null;

  const facilityOptions = buildFacilitiesForPatient(account.activeProfile);

  const registerNewAccount = useCallback((input: RegisterAccountInput): AccountState => {
    const fktp = FKTP_CHOICES.find((item) => item.id === input.fktpId) ??
      FKTP_CHOICES[0] ?? {
        id: input.fktpId,
        nama: 'Klinik Pratama Keluarga',
        alamat: input.alamat,
        telepon: '0271-621004',
      };
    const cleanName = input.nama.trim().toUpperCase();
    const firstWordTitle = input.nama
      .trim()
      .split(/\s+/)
      .map((part) => part.charAt(0).toUpperCase() + part.slice(1).toLowerCase())
      .join(' ');
    const sapaan = `Bapak/Ibu ${firstWordTitle}`;

    const timestamp = String(Date.now());
    const newProfile = PatientSchema.parse({
      id: `pasien-${timestamp}`,
      nama: cleanName,
      sapaan,
      nomorKartu: input.nomorKartu.trim(),
      nik: input.nik.trim(),
      tanggalLahir: input.tanggalLahir.trim(),
      usiaTahun: input.usiaTahun,
      alamat: input.alamat.trim().toUpperCase(),
      faskesPertama: fktp.nama,
      alamatFaskes: fktp.alamat,
      teleponFaskes: fktp.telepon,
      statusAktif: true,
      kelasRawat: 'Kelas I — Kepesertaan Aktif',
      namaPendamping: `${input.pendampingNama.trim()} (${input.pendampingHubungan.trim()})`,
      teleponPendamping: input.pendampingHp.trim(),
    });

    const firstContact = EmergencyContactSchema.parse({
      id: `ec-${timestamp}`,
      nama: input.pendampingNama.trim(),
      hubungan: input.pendampingHubungan.trim(),
      nomorHp: input.pendampingHp.trim(),
      utama: true,
    });

    const nextState = AccountStateSchema.parse({
      activeProfile: newProfile,
      familyMembers: [newProfile],
      pinCode: input.pinCode,
      helperRole: input.helperRole,
      isCustomAccount: true,
      emergencyContacts: [firstContact],
      medications: [...DEFAULT_MEDICATIONS],
      visitHistory: [...DEFAULT_VISIT_HISTORY],
      lastScreening: null,
    });

    setAccount(nextState);
    return nextState;
  }, []);

  const commitEmergencyContacts = useCallback(
    (prev: AccountState, rawContacts: readonly EmergencyContact[]): AccountState => {
      const normalized = normalizeEmergencyContacts(rawContacts);
      const topContact = normalized[0];
      const nextProfile = topContact
        ? {
            ...prev.activeProfile,
            namaPendamping: `${topContact.nama} (${topContact.hubungan})`,
            teleponPendamping: topContact.nomorHp,
          }
        : prev.activeProfile;
      const nextMembers = prev.familyMembers.map((member) =>
        member.id === nextProfile.id ? nextProfile : member,
      );
      return {
        ...prev,
        emergencyContacts: normalized,
        activeProfile: nextProfile,
        familyMembers: nextMembers,
      };
    },
    [],
  );

  const addEmergencyContact = useCallback(
    (payload: { nama: string; hubungan: string; nomorHp: string; utama?: boolean }) => {
      setAccount((prev) => {
        const makePrimary = Boolean(payload.utama) || prev.emergencyContacts.length === 0;
        const created = EmergencyContactSchema.parse({
          id: `ec-${String(Date.now())}`,
          nama: payload.nama.trim(),
          hubungan: payload.hubungan.trim(),
          nomorHp: payload.nomorHp.trim(),
          utama: makePrimary,
        });
        const existing = makePrimary
          ? prev.emergencyContacts.map((item) => ({ ...item, utama: false }))
          : prev.emergencyContacts;
        const nextContacts = makePrimary ? [created, ...existing] : [...existing, created];
        return commitEmergencyContacts(prev, nextContacts);
      });
    },
    [commitEmergencyContacts],
  );

  const updateEmergencyContact = useCallback(
    (updated: EmergencyContact) => {
      const valid = EmergencyContactSchema.parse({
        ...updated,
        nama: updated.nama.trim(),
        hubungan: updated.hubungan.trim(),
        nomorHp: updated.nomorHp.trim(),
      });
      setAccount((prev) => {
        const prevPrimary = prev.emergencyContacts.find((item) => item.id === valid.id)?.utama ?? false;
        const mapped = prev.emergencyContacts.map((item) => {
          if (item.id === valid.id) return valid;
          return valid.utama ? { ...item, utama: false } : item;
        });
        if (prevPrimary && !valid.utama && mapped.length > 1) {
          const fallbackIdx = mapped.findIndex((item) => item.id !== valid.id);
          const fallback = fallbackIdx >= 0 ? mapped[fallbackIdx] : undefined;
          if (fallback) {
            mapped[fallbackIdx] = { ...fallback, utama: true };
          }
        }
        return commitEmergencyContacts(prev, mapped);
      });
    },
    [commitEmergencyContacts],
  );

  const setPrimaryEmergencyContact = useCallback(
    (id: string) => {
      setAccount((prev) => {
        const mapped = prev.emergencyContacts.map((item) => ({
          ...item,
          utama: item.id === id,
        }));
        return commitEmergencyContacts(prev, mapped);
      });
    },
    [commitEmergencyContacts],
  );

  const removeEmergencyContact = useCallback(
    (id: string) => {
      setAccount((prev) => {
        const remaining = prev.emergencyContacts.filter((item) => item.id !== id);
        return commitEmergencyContacts(prev, remaining);
      });
    },
    [commitEmergencyContacts],
  );

  const setMedicationTaken = useCallback((id: string, taken: boolean) => {
    setAccount((prev) => ({
      ...prev,
      medications: prev.medications.map((med) =>
        med.id === id ? { ...med, sudahDiminum: taken } : med,
      ),
    }));
  }, []);

  const addMedication = useCallback(
    (payload: { namaObat: string; dosis: string; jadwal: MedicationItem['jadwal'] }) => {
      const newMed = MedicationItemSchema.parse({
        id: `med-${String(Date.now())}`,
        namaObat: payload.namaObat.trim(),
        dosis: payload.dosis.trim(),
        jadwal: payload.jadwal,
        sudahDiminum: false,
      });
      setAccount((prev) => ({
        ...prev,
        medications: [newMed, ...prev.medications],
      }));
    },
    [],
  );

  const removeMedication = useCallback((id: string) => {
    setAccount((prev) => ({
      ...prev,
      medications: prev.medications.filter((med) => med.id !== id),
    }));
  }, []);

  const updateFktpOrAddress = useCallback((fktpId: string, alamatBaru: string) => {
    const fktp = FKTP_CHOICES.find((item) => item.id === fktpId);
    if (!fktp) return;
    const cleanAddress = alamatBaru.trim().toUpperCase();
    setAccount((prev) => ({
      ...prev,
      activeProfile: {
        ...prev.activeProfile,
        faskesPertama: fktp.nama,
        alamatFaskes: fktp.alamat,
        teleponFaskes: fktp.telepon,
        alamat: cleanAddress || prev.activeProfile.alamat,
      },
      familyMembers: prev.familyMembers.map((member) => ({
        ...member,
        faskesPertama: fktp.nama,
        alamatFaskes: fktp.alamat,
        teleponFaskes: fktp.telepon,
        alamat: cleanAddress || member.alamat,
      })),
    }));
  }, []);

  const saveScreeningResult = useCallback((result: ScreeningResult) => {
    const valid = ScreeningResultSchema.parse(result);
    setAccount((prev) => ({ ...prev, lastScreening: valid }));
  }, []);

  const resetToDemoAccount = useCallback(() => {
    const demo = createDefaultAccountState();
    setAccount(demo);
    return demo;
  }, []);

  const switchActiveProfile = useCallback((memberId: string) => {
    setAccount((prev) => {
      const target = prev.familyMembers.find((m) => m.id === memberId);
      if (!target) return prev;
      return {
        ...prev,
        activeProfile: target,
      };
    });
  }, []);

  const matchesFamilyMember = useCallback(
    (targetPatientId: string, recordPatientId: string, recordPatientName: string): boolean => {
      if (recordPatientId === targetPatientId) return true;
      const targetMember = account.familyMembers.find((m) => m.id === targetPatientId);
      if (!targetMember) return false;
      const normalizedTarget = targetMember.nama.trim().toUpperCase();
      const normalizedRecord = recordPatientName.trim().toUpperCase();
      return normalizedTarget.length > 0 && normalizedTarget === normalizedRecord;
    },
    [account.familyMembers],
  );

  const activeReferralFor = useCallback(
    (patientId: string): ReferralRecord | null => {
      return (
        account.referrals.find(
          (r) =>
            matchesFamilyMember(patientId, r.pasienId, r.namaPasien) &&
            r.aktif &&
            remainingReferralDays(r) > 0,
        ) ?? null
      );
    },
    [account.referrals, matchesFamilyMember],
  );

  const activeFollowUpFor = useCallback(
    (patientId: string): FollowUpSchedule | null => {
      return (
        account.followUpSchedules.find(
          (f) => matchesFamilyMember(patientId, f.pasienId, f.namaPasien) && f.aktif,
        ) ?? null
      );
    },
    [account.followUpSchedules, matchesFamilyMember],
  );

  const completeFktpWithoutReferral = useCallback(
    (ticket: QueueTicket, diagnosaRingkas: string, resepObat: string) => {
      const historyEntry = VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: ticket.tenagaMedis || 'Dokter Faskes 1',
        diagnosaRingkas:
          diagnosaRingkas.trim() || `Selesai ditangani di Faskes 1 (${ticket.keluhan})`,
        resepObat: resepObat.trim() || 'Resep obat rawat jalan Faskes 1',
      });
      setAccount((prev) => ({
        ...prev,
        visitHistory: [historyEntry, ...prev.visitHistory],
      }));
    },
    [],
  );

  const issueFktpReferral = useCallback(
    (payload: {
      ticket: QueueTicket;
      hospital: ReferralHospitalOption;
      specialist: SpecialistDoctorOption;
      plannedDay: DayOption;
      plannedJam: string;
      diagnosaAwal: string;
    }): ReferralRecord => {
      const issuedDate = new Date(Date.UTC(2026, 10, 29));
      const expiryDate = new Date(issuedDate.getTime() + 90 * 86_400_000);
      const plannedDate = resolveDateFromDayId(payload.plannedDay.id);
      const referralNumber = `0151R0081129K${String(Math.floor(410 + (Date.now() % 500))).padStart(4, '0')}`;

      const referral = ReferralRecordSchema.parse({
        id: `ref-${String(Date.now())}`,
        nomorRujukan: referralNumber,
        pasienId: payload.ticket.pasienId,
        namaPasien: payload.ticket.namaPasien,
        faskesPerujuk: payload.ticket.namaFasilitas,
        hospitalId: payload.hospital.id,
        rumahSakitTujuan: payload.hospital.nama,
        alamatRs: payload.hospital.alamat,
        poliSpesialis: payload.specialist.poli,
        dokterSpesialis: payload.specialist.dokter,
        rencanaTanggalLabel: payload.plannedDay.tanggalLengkap,
        rencanaTanggalIso: toIsoDateOnly(plannedDate),
        rencanaJam: payload.plannedJam,
        tanggalTerbitIso: toIsoDateOnly(issuedDate),
        tanggalKedaluwarsaIso: toIsoDateOnly(expiryDate),
        tanggalKedaluwarsaLabel: formatIndonesianDateShort(expiryDate),
        keluhanAsal: payload.ticket.keluhan,
        diagnosaAwal:
          payload.diagnosaAwal.trim() ||
          `Perlu evaluasi lanjutan ${payload.specialist.poli}`,
        aktif: true,
      });

      const historyEntry = VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: payload.ticket.tanggalLengkap,
        namaFasilitas: payload.ticket.namaFasilitas,
        poli: payload.ticket.namaPoli,
        dokter: payload.ticket.tenagaMedis || 'Dokter Faskes 1',
        diagnosaRingkas: `${referral.diagnosaAwal} — Dirujuk ke ${payload.hospital.nama} (${payload.specialist.poli})`,
        resepObat: `Surat Rujukan ${referralNumber} (berlaku 3 bulan s/d ${referral.tanggalKedaluwarsaLabel})`,
      });

      setAccount((prev) => ({
        ...prev,
        visitHistory: [historyEntry, ...prev.visitHistory],
        referrals: [
          referral,
          ...prev.referrals.map((r) =>
            r.pasienId === payload.ticket.pasienId ? { ...r, aktif: false } : r,
          ),
        ],
      }));

      return referral;
    },
    [],
  );

  const completeFkrtlWithoutFollowUp = useCallback(
    (ticket: QueueTicket, diagnosaRingkas: string, resepObat: string) => {
      const historyEntry = VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: ticket.tenagaMedis || 'Dokter Spesialis',
        diagnosaRingkas:
          diagnosaRingkas.trim() || 'Pemeriksaan spesialis selesai — tidak perlu kontrol ulang',
        resepObat: resepObat.trim() || 'Lanjutkan obat rutin sesuai anjuran',
      });
      setAccount((prev) => ({
        ...prev,
        visitHistory: [historyEntry, ...prev.visitHistory],
        referrals: prev.referrals.map((r) =>
          ticket.referralId && r.id === ticket.referralId ? { ...r, aktif: false } : r,
        ),
        followUpSchedules: prev.followUpSchedules.map((f) =>
          f.pasienId === ticket.pasienId ? { ...f, aktif: false } : f,
        ),
      }));
    },
    [],
  );

  const scheduleFkrtlFollowUp = useCallback(
    (payload: {
      ticket: QueueTicket;
      nextControlDay: DayOption;
      nextControlJam: string;
      catatanDokter: string;
    }): FollowUpSchedule => {
      const nextDate = resolveDateFromDayId(payload.nextControlDay.id);
      const schedule = FollowUpScheduleSchema.parse({
        id: `fu-${String(Date.now())}`,
        referralId: payload.ticket.referralId ?? '',
        pasienId: payload.ticket.pasienId,
        namaPasien: payload.ticket.namaPasien,
        rumahSakitTujuan: payload.ticket.namaFasilitas,
        poliSpesialis: payload.ticket.namaPoli.split('—')[0]?.trim() ?? payload.ticket.namaPoli,
        dokterSpesialis: payload.ticket.tenagaMedis || 'Dokter Spesialis',
        tanggalKontrolLabel: payload.nextControlDay.tanggalLengkap,
        tanggalKontrolIso: toIsoDateOnly(nextDate),
        jamKontrol: payload.nextControlJam,
        catatanDokter:
          payload.catatanDokter.trim() || 'Kontrol ulang evaluasi terapi & hasil lab',
        aktif: true,
      });

      const historyEntry = VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: payload.ticket.tanggalLengkap,
        namaFasilitas: payload.ticket.namaFasilitas,
        poli: payload.ticket.namaPoli,
        dokter: schedule.dokterSpesialis,
        diagnosaRingkas: `${schedule.catatanDokter} — Jadwal kontrol: ${schedule.tanggalKontrolLabel}`,
        resepObat: 'Obat rutin dilanjutkan hingga kontrol berikutnya',
      });

      setAccount((prev) => ({
        ...prev,
        visitHistory: [historyEntry, ...prev.visitHistory],
        followUpSchedules: [
          schedule,
          ...prev.followUpSchedules.map((f) =>
            f.pasienId === payload.ticket.pasienId ? { ...f, aktif: false } : f,
          ),
        ],
      }));

      return schedule;
    },
    [],
  );

  const markFollowUpBooked = useCallback((followUpId: string) => {
    setAccount((prev) => ({
      ...prev,
      followUpSchedules: prev.followUpSchedules.map((f) =>
        f.id === followUpId ? { ...f, aktif: false } : f,
      ),
    }));
  }, []);

  const recordBranchVisitNote = useCallback(
    (ticket: QueueTicket, office?: BranchOfficeOption) => {
      const historyEntry = VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: office?.nama ?? ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: 'Petugas Layanan BPJS',
        diagnosaRingkas: `Layanan ${ticket.namaPoli} selesai`,
        resepObat: 'Administrasi kepesertaan selesai',
      });
      setAccount((prev) => ({
        ...prev,
        visitHistory: [historyEntry, ...prev.visitHistory],
      }));
    },
    [],
  );

  const applySyncedClinicalFields = useCallback(
    (payload: {
      referrals: AccountState['referrals'];
      followUpSchedules: AccountState['followUpSchedules'];
      visitHistory: AccountState['visitHistory'];
    }) => {
      setAccount((prev) => ({
        ...prev,
        referrals: payload.referrals,
        followUpSchedules: payload.followUpSchedules,
        visitHistory:
          payload.visitHistory.length > 0 ? payload.visitHistory : prev.visitHistory,
      }));
    },
    [],
  );

  return {
    account,
    primaryContact,
    facilityOptions,
    activeReferralFor,
    activeFollowUpFor,
    registerNewAccount,
    addEmergencyContact,
    updateEmergencyContact,
    setPrimaryEmergencyContact,
    removeEmergencyContact,
    setMedicationTaken,
    addMedication,
    removeMedication,
    updateFktpOrAddress,
    saveScreeningResult,
    switchActiveProfile,
    resetToDemoAccount,
    completeFktpWithoutReferral,
    issueFktpReferral,
    completeFkrtlWithoutFollowUp,
    scheduleFkrtlFollowUp,
    markFollowUpBooked,
    recordBranchVisitNote,
    applySyncedClinicalFields,
  };
}
