import { beforeEach, describe, expect, it } from 'vitest';
import {
  FACILITY_OPTIONS,
  PATIENT_DATA,
  buildFacilitiesForPatient,
  createDefaultAccountState,
  getReferralHospitalsForFktp,
} from '../data/mockPatientData.ts';
import {
  AccountStateSchema,
  ElderPrefsSchema,
  EmergencyContactSchema,
  FacilityOptionSchema,
  MedicationItemSchema,
  PatientSchema,
  QueueTicketSchema,
  normalizeEmergencyContacts,
  validateFktpComplaint,
} from '../schemas/jknSchemas.ts';
import {
  DEFAULT_ELDER_PREFS,
  loadAccountState,
  loadActiveTicket,
  loadElderPrefs,
  saveAccountState,
  saveActiveTicket,
  saveElderPrefs,
} from '../services/storageService.ts';

describe('jknSchemas & storageService', () => {
  beforeEach(() => {
    window.localStorage.clear();
  });

  it('validates Budi Santoso patient profile and both facility options', () => {
    expect(() => PatientSchema.parse(PATIENT_DATA)).not.toThrow();
    expect(PATIENT_DATA.nama).toBe('BUDI SANTOSO');
    expect(PATIENT_DATA.nomorKartu).toBe('0001234567890');
    for (const fac of FACILITY_OPTIONS) {
      expect(() => FacilityOptionSchema.parse(fac)).not.toThrow();
    }
  });

  it('falls back safely when localStorage holds corrupted JSON', () => {
    window.localStorage.setItem('jkn-lansia-prefs-v2', '{invalid_json');
    window.localStorage.setItem('jkn-lansia-account-v1', '{corrupt');
    expect(loadElderPrefs()).toEqual(DEFAULT_ELDER_PREFS);
    expect(loadActiveTicket()).toBeNull();
    expect(loadAccountState().activeProfile.nama).toBe('BUDI SANTOSO');
  });

  it('persists and loads validated ElderPrefs (with presets & jumbo) and QueueTicket', () => {
    const customPrefs = ElderPrefsSchema.parse({
      textScale: 'jumbo',
      activePreset: 'silau',
      warmAntiGlare: true,
      highContrastBorders: true,
      largeTouchSpacing: false,
      reduceMotion: true,
      autoVoice: true,
      tactileFeedback: false,
      isAuthenticated: true,
      lastAuthMode: 'pendamping',
    });
    saveElderPrefs(customPrefs);
    expect(loadElderPrefs()).toEqual(customPrefs);

    const sampleTicket = QueueTicketSchema.parse({
      kodeBooking: 'JKN-OEN-261130',
      nomorAntrean: 'A-014',
      pasienId: PATIENT_DATA.id,
      namaPasien: PATIENT_DATA.nama,
      facilityId: 'fac-rs-oen',
      jenis: 'fkrtl',
      namaFasilitas: 'RS DR. OEN SOLO BARU',
      namaPoli: 'Poli Saraf — Kontrol Rutin',
      alamat: 'Jl. Kompleks Perumahan Solo Baru',
      hariLabel: 'Besok',
      tanggalLengkap: 'Senin, 30 November 2026',
      sesiJam: 'Pagi (08:00 - 11:00)',
      perkiraanDipanggil: '08:45 WIB',
      sisaAntrean: 3,
      keluhan: 'Kontrol Rutin & Ambil Obat',
      statusTahap: 'terdaftar',
      dibuatPadaIso: '2026-11-29T12:00:00.000Z',
    });
    saveActiveTicket(sampleTicket);
    expect(loadActiveTicket()).toEqual(sampleTicket);

    saveActiveTicket(null);
    expect(loadActiveTicket()).toBeNull();
  });

  it('validates and persists AccountState with EmergencyContact and MedicationItem', () => {
    const baseState = createDefaultAccountState();
    expect(() => AccountStateSchema.parse(baseState)).not.toThrow();

    const extraContact = EmergencyContactSchema.parse({
      id: 'kontak-test-1',
      nama: 'Ratna Sari',
      hubungan: 'Anak',
      nomorHp: '081299988877',
      utama: false,
    });
    const extraMed = MedicationItemSchema.parse({
      id: 'obat-test-1',
      namaObat: 'Simvastatin 10 mg',
      dosis: '1 tablet malam',
      jadwal: 'Malam',
      sudahDiminum: false,
    });

    const updated = AccountStateSchema.parse({
      ...baseState,
      isCustomAccount: true,
      emergencyContacts: [...baseState.emergencyContacts, extraContact],
      medications: [...baseState.medications, extraMed],
    });
    saveAccountState(updated);
    expect(loadAccountState()).toEqual(updated);
  });

  it('builds dynamic facilities matching the active patient FKTP and address', () => {
    const customPatient = PatientSchema.parse({
      ...PATIENT_DATA,
      id: 'pasien-2',
      nama: 'AMINAH LESTARI',
      faskesPertama: 'Puskesmas Kratonan Surakarta',
      alamatFaskes: 'Jl. Veteran No. 12, Surakarta',
    });
    const facilities = buildFacilitiesForPatient(customPatient);
    expect(facilities[1]?.namaFasilitas).toBe('Puskesmas Kratonan Surakarta');
    expect(facilities[1]?.alamat).toContain('Jl. Veteran No. 12, Surakarta');
  });

  it('normalizeEmergencyContacts always places the primary contact first and enforces one primary', () => {
    const base = createDefaultAccountState().emergencyContacts;
    const flipped = base.map((c) => ({ ...c, utama: c.id === 'ec-pak-rt' }));
    const normalized = normalizeEmergencyContacts(flipped);

    expect(normalized[0]?.id).toBe('ec-pak-rt');
    expect(normalized[0]?.utama).toBe(true);
    expect(normalized.filter((c) => c.utama)).toHaveLength(1);
    expect(normalized[1]?.id).toBe('ec-ibu-sari');
    expect(normalized[1]?.utama).toBe(false);
  });

  it('validates FKTP complaint rules and restricts partner referral hospitals by FKTP', () => {
    expect(validateFktpComplaint('Minta surat rujukan saja').isValid).toBe(false);
    expect(validateFktpComplaint('surat rujukan ke rs').isValid).toBe(false);
    expect(validateFktpComplaint('Tremor dan tangan kiri lemah').isValid).toBe(true);

    const puskesmasPartners = getReferralHospitalsForFktp('PUSKESMAS BAKI').map((h) => h.nama);
    expect(puskesmasPartners).toContain('RSUD IR. SOEKARNO SUKOHARJO');

    const salmanPartners = getReferralHospitalsForFktp('DR. SALMAN AL FARIS').map((h) => h.nama);
    expect(salmanPartners).not.toContain('RSUD IR. SOEKARNO SUKOHARJO');
  });
});
