import { act, renderHook } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { PATIENT_DATA } from '../data/mockPatientData';
import { useElderAccount } from '../hooks/useElderAccount';
import { SyncActionSchema, type SyncClinicalState } from '../services/clinicalSyncReducer';

describe('cross-platform patient identity & sync matching', () => {
  it('accepts Dart toJson payloads containing null optional fields', () => {
    const parsed = SyncActionSchema.parse({
      type: 'patient:book_ticket',
      ticket: {
        kodeBooking: 'FKTP-4595',
        nomorAntrean: 'P-011',
        pasienId: 'pasien-utama',
        namaPasien: 'BUDI SANTOSO',
        facilityId: 'fktp-pasien-utama',
        jenis: 'fktp',
        namaFasilitas: 'DR. SALMAN AL FARIS',
        namaPoli: 'Poli Umum',
        alamat: 'Jl. Tangkil Baru No. 12',
        hariLabel: 'Hari Ini',
        tanggalLengkap: 'Sabtu, 5 Desember 2026',
        sesiJam: 'Pagi (08:00 - 11:30 WIB)',
        perkiraanDipanggil: '08:40 WIB',
        sisaAntrean: 2,
        keluhan: 'Tremor di tangan',
        statusTahap: 'terdaftar',
        dibuatPadaIso: '2026-12-05T15:13:15.595405',
        tenagaMedis: 'dr. Salman Al Faris',
        nomorRujukan: null,
        berlakuSampai: null,
        referralId: null,
        followUpId: null,
        tanggalIso: '2026-12-05',
      },
      consumeFollowUpId: null,
    });
    expect(parsed.type).toBe('patient:book_ticket');
    if (parsed.type === 'patient:book_ticket') {
      expect(parsed.ticket.nomorRujukan).toBeUndefined();
      expect(parsed.consumeFollowUpId).toBeUndefined();
    }
  });

  it('aligns primary patient ID between web and mobile', () => {
    expect(PATIENT_DATA.id).toBe('pasien-utama');
    expect(PATIENT_DATA.nama).toBe('BUDI SANTOSO');
  });

  it('matches referrals and follow-up schedules by normalized namaPasien when IDs differ', () => {
    const { result } = renderHook(() => useElderAccount());
    const farFuture = new Date(Date.now() + 60 * 86_400_000).toISOString();

    const snapshot: SyncClinicalState = {
      version: 2,
      activeTicket: null,
      referrals: [
        {
          id: 'ref-cross-1',
          nomorRujukan: '0151R0081129K0877',
          pasienId: 'pasien-budi-santoso',
          namaPasien: 'budi santoso',
          faskesPerujuk: 'Klinik Utama Sehat Sentosa',
          hospitalId: 'rsud-dr-iskak',
          rumahSakitTujuan: 'RSUD dr. Iskak',
          alamatRs: 'Jl. Wahidin Sudiro Husodo',
          poliSpesialis: 'Poli Saraf',
          dokterSpesialis: 'dr. Hendra Wijaya, Sp.N',
          rencanaTanggalLabel: 'Selasa, 1 Des 2026',
          rencanaTanggalIso: '2026-12-01',
          rencanaJam: '09:00 WIB',
          tanggalTerbitIso: new Date().toISOString(),
          tanggalKedaluwarsaIso: farFuture,
          tanggalKedaluwarsaLabel: '28 Feb 2027',
          keluhanAsal: 'Tremor tangan kiri',
          diagnosaAwal: 'Observasi tremor',
          aktif: true,
        },
      ],
      followUpSchedules: [
        {
          id: 'fu-cross-1',
          referralId: 'ref-cross-1',
          pasienId: 'pasien-budi-santoso',
          namaPasien: 'BUDI SANTOSO',
          rumahSakitTujuan: 'RSUD dr. Iskak',
          poliSpesialis: 'Poli Saraf',
          dokterSpesialis: 'dr. Hendra Wijaya, Sp.N',
          tanggalKontrolLabel: 'Selasa, 15 Des 2026',
          tanggalKontrolIso: '2026-12-15',
          jamKontrol: '09:30 WIB',
          catatanDokter: 'Kontrol evaluasi tremor',
          aktif: true,
        },
      ],
      visitHistory: [],
      lastEventMessage: 'Rujukan & kontrol tersinkron',
      updatedAtIso: new Date().toISOString(),
    };

    act(() => {
      result.current.applySyncedClinicalFields(snapshot);
    });

    expect(result.current.activeReferralFor('pasien-utama')?.id).toBe('ref-cross-1');
    expect(result.current.activeFollowUpFor('pasien-utama')?.id).toBe('fu-cross-1');
    expect(result.current.activeReferralFor('pasien-istri')).toBeNull();
    expect(result.current.activeFollowUpFor('pasien-istri')).toBeNull();
  });
});
