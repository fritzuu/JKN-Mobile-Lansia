import { useState } from 'react';
import {
  Building2,
  ChevronRight,
  Hospital,
  Lock,
  Stethoscope,
} from 'lucide-react';
import { remainingReferralDays } from '../../data/mockPatientData.ts';
import type {
  FollowUpSchedule,
  Patient,
  QueueFlowType,
  ReferralRecord,
} from '../../schemas/jknSchemas.ts';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface QueueTypeSelectorProps {
  isEkstra: boolean;
  activeProfile: Patient;
  activeReferral: ReferralRecord | null;
  activeFollowUp: FollowUpSchedule | null;
  onSelectFlow: (flow: QueueFlowType) => void;
}

export function QueueTypeSelector({
  isEkstra,
  activeProfile,
  activeReferral,
  activeFollowUp,
  onSelectFlow,
}: QueueTypeSelectorProps) {
  const [showLockWarning, setShowLockWarning] = useState(false);
  const titleSize = isEkstra ? 'text-[22px]' : 'text-[19px]';
  const bodySize = isEkstra ? 'text-[17px]' : 'text-[15px]';
  const hasReferral = activeReferral !== null;
  const remainingDays = activeReferral ? remainingReferralDays(activeReferral) : 0;

  return (
    <div className="space-y-3" role="region" aria-label="Pilih Tujuan Antrean">
      <div className="text-center space-y-1 pb-1">
        <h2 className={`${isEkstra ? 'text-[24px]' : 'text-[20px]'} font-extrabold text-[#0A56B3]`}>
          Mau Urus Antrean Ke Mana?
        </h2>
        <p className={`${bodySize} text-[#334155]`}>
          Pilih salah satu tujuan layanan di bawah ini:
        </p>
      </div>

      {/* 1. Periksa ke Klinik Saya (Faskes 1) */}
      <button
        type="button"
        onClick={() => {
          onSelectFlow('fktp');
        }}
        className="w-full min-h-[82px] rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] hover:border-[#0A56B3] p-4 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
      >
        <div className="flex items-center gap-3.5 min-w-0">
          <span className="w-14 h-14 rounded-2xl bg-[#E0F2FE] border border-[#93C5FD] text-[#0A56B3] flex items-center justify-center shrink-0">
            <Stethoscope className="w-7 h-7" aria-hidden="true" />
          </span>
          <div className="min-w-0">
            <span className={`block ${titleSize} font-extrabold text-[#0F172A]`}>
              Periksa ke Klinik Saya
            </span>
            <span className="block text-[14px] font-semibold text-[#334155]">
              {activeProfile.faskesPertama} • Dokter umum &amp; gigi
            </span>
          </div>
        </div>
        <ChevronRight className="w-6 h-6 text-[#334155] shrink-0" aria-hidden="true" />
      </button>

      {/* 2. Lanjut ke Rumah Sakit (Referral-gated) */}
      <button
        type="button"
        onClick={() => {
          if (!hasReferral) {
            setShowLockWarning(true);
            return;
          }
          onSelectFlow('fkrtl');
        }}
        className={`w-full min-h-[82px] rounded-3xl bg-[#FFFFFF] border-2 p-4 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer ${
          hasReferral ? 'border-[#10B981] hover:border-[#03543F]' : 'border-[#F59E0B]'
        }`}
      >
        <div className="flex items-center gap-3.5 min-w-0">
          <span
            className={`w-14 h-14 rounded-2xl border flex items-center justify-center shrink-0 ${
              hasReferral
                ? 'bg-[#ECFDF5] border-[#10B981] text-[#03543F]'
                : 'bg-[#FFFBEB] border-[#F59E0B] text-[#B45309]'
            }`}
          >
            <Hospital className="w-7 h-7" aria-hidden="true" />
          </span>
          <div className="min-w-0 space-y-1">
            <span className={`block ${titleSize} font-extrabold text-[#0F172A]`}>
              Lanjut ke Rumah Sakit
            </span>
            <span className="block text-[14px] font-semibold text-[#334155]">
              {hasReferral
                ? activeFollowUp
                  ? `Kontrol Ulang: ${activeFollowUp.tanggalKontrolLabel} • ${activeReferral.rumahSakitTujuan}`
                  : `${activeReferral.rumahSakitTujuan} (${activeReferral.poliSpesialis})`
                : 'Khusus pasien yang sudah punya surat rujukan dari Klinik'}
            </span>
            <div>
              <StatusBadge
                tone={hasReferral ? 'aktif' : 'peringatan'}
                label={
                  hasReferral
                    ? `Rujukan Aktif • Sisa ${String(remainingDays)} hari`
                    : 'Perlu Rujukan Klinik'
                }
                isEkstra={isEkstra}
              />
            </div>
          </div>
        </div>
        {hasReferral ? (
          <ChevronRight className="w-6 h-6 text-[#03543F] shrink-0" aria-hidden="true" />
        ) : (
          <Lock className="w-6 h-6 text-[#B45309] shrink-0" aria-hidden="true" />
        )}
      </button>

      {showLockWarning && !hasReferral ? (
        <div
          role="alert"
          className="rounded-2xl bg-[#FFFBEB] border-2 border-[#B45309] p-4 space-y-3"
        >
          <p className="text-[15px] font-bold text-[#92400E] leading-snug">
            Belum bisa langsung ke Rumah Sakit. Periksa ke Klinik Anda dulu agar dokter memberi surat rujukan aktif.
          </p>
          <button
            type="button"
            onClick={() => {
              onSelectFlow('fktp');
            }}
            className="w-full min-h-[48px] rounded-xl bg-[#0A56B3] text-white font-extrabold text-[15px] px-4 py-2 cursor-pointer"
          >
            Daftar ke Klinik Saya
          </button>
        </div>
      ) : null}

      {/* 3. Urus Kartu di Kantor BPJS */}
      <button
        type="button"
        onClick={() => {
          onSelectFlow('kantorCabang');
        }}
        className="w-full min-h-[82px] rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] hover:border-[#0A56B3] p-4 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
      >
        <div className="flex items-center gap-3.5 min-w-0">
          <span className="w-14 h-14 rounded-2xl bg-[#FEF3C7] border border-[#F59E0B] text-[#B45309] flex items-center justify-center shrink-0">
            <Building2 className="w-7 h-7" aria-hidden="true" />
          </span>
          <div className="min-w-0">
            <span className={`block ${titleSize} font-extrabold text-[#0F172A]`}>
              Urus Kartu di Kantor BPJS
            </span>
            <span className="block text-[14px] font-semibold text-[#334155]">
              Pindah klinik, ubah data keluarga, atau info BPJS
            </span>
          </div>
        </div>
        <ChevronRight className="w-6 h-6 text-[#334155] shrink-0" aria-hidden="true" />
      </button>
    </div>
  );
}
