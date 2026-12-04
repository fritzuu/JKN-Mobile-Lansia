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
  MedicationItemSchema,
  PatientSchema,
  ScreeningResultSchema,
  normalizeEmergencyContacts,
  type AccountState,
  type EmergencyContact,
  type MedicationItem,
  type RegistrationHelper,
  type ScreeningResult,
} from '../schemas/jknSchemas.ts';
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

  return {
    account,
    primaryContact,
    facilityOptions,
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
  };
}
