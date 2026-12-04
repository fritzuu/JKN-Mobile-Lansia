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
        const nextContacts = [created, ...existing];
        const topContact = nextContacts.find((item) => item.utama) ?? created;
        return {
          ...prev,
          emergencyContacts: nextContacts,
          activeProfile: {
            ...prev.activeProfile,
            namaPendamping: `${topContact.nama} (${topContact.hubungan})`,
            teleponPendamping: topContact.nomorHp,
          },
        };
      });
    },
    [],
  );

  const updateEmergencyContact = useCallback((updated: EmergencyContact) => {
    const valid = EmergencyContactSchema.parse(updated);
    setAccount((prev) => {
      const nextContacts = prev.emergencyContacts.map((item) => {
        if (item.id === valid.id) return valid;
        return valid.utama ? { ...item, utama: false } : item;
      });
      const topContact = nextContacts.find((item) => item.utama) ?? nextContacts[0];
      return {
        ...prev,
        emergencyContacts: nextContacts,
        activeProfile: topContact
          ? {
              ...prev.activeProfile,
              namaPendamping: `${topContact.nama} (${topContact.hubungan})`,
              teleponPendamping: topContact.nomorHp,
            }
          : prev.activeProfile,
      };
    });
  }, []);

  const setPrimaryEmergencyContact = useCallback((id: string) => {
    setAccount((prev) => {
      const nextContacts = prev.emergencyContacts.map((item) => ({
        ...item,
        utama: item.id === id,
      }));
      const topContact = nextContacts.find((item) => item.utama);
      return {
        ...prev,
        emergencyContacts: nextContacts,
        activeProfile: topContact
          ? {
              ...prev.activeProfile,
              namaPendamping: `${topContact.nama} (${topContact.hubungan})`,
              teleponPendamping: topContact.nomorHp,
            }
          : prev.activeProfile,
      };
    });
  }, []);

  const removeEmergencyContact = useCallback((id: string) => {
    setAccount((prev) => {
      const filtered = prev.emergencyContacts.filter((item) => item.id !== id);
      const hasPrimary = filtered.some((item) => item.utama);
      const nextContacts =
        !hasPrimary && filtered[0]
          ? [{ ...filtered[0], utama: true }, ...filtered.slice(1)]
          : filtered;
      const topContact = nextContacts.find((item) => item.utama) ?? nextContacts[0];
      return {
        ...prev,
        emergencyContacts: nextContacts,
        activeProfile: topContact
          ? {
              ...prev.activeProfile,
              namaPendamping: `${topContact.nama} (${topContact.hubungan})`,
              teleponPendamping: topContact.nomorHp,
            }
          : prev.activeProfile,
      };
    });
  }, []);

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
