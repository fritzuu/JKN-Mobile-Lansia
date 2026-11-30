import { beforeEach, describe, expect, it } from 'vitest';
import { FACILITY_OPTIONS, PATIENT_DATA } from '../data/mockPatientData.ts';
import {
  ElderPrefsSchema,
  FacilityOptionSchema,
  PatientSchema,
  QueueTicketSchema,
} from '../schemas/jknSchemas.ts';
import {
  DEFAULT_ELDER_PREFS,
  loadActiveTicket,
  loadElderPrefs,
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
    window.localStorage.setItem('jkn-lansia-prefs-v1', '{invalid_json');
    expect(loadElderPrefs()).toEqual(DEFAULT_ELDER_PREFS);
    expect(loadActiveTicket()).toBeNull();
  });

  it('persists and loads validated ElderPrefs and QueueTicket', () => {
    const customPrefs = ElderPrefsSchema.parse({
      textScale: 'ekstra',
      autoVoice: true,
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
});
