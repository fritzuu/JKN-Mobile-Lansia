import { ArrowLeft, CheckCircle2, ShieldCheck } from 'lucide-react';
import type { useQueueBooking } from '../../hooks/useQueueBooking.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';

interface WizardStepTwoProps {
  isEkstra: boolean;
  booking: ReturnType<typeof useQueueBooking>;
  onConfirm: () => void;
  onBack: () => void;
}

export function WizardStepTwo({
  isEkstra,
  booking,
  onConfirm,
  onBack,
}: WizardStepTwoProps) {
  const { draft, selectedPatient, selectedFacility, selectedDay } = booking;
  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';

  return (
    <div className="space-y-5">
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0F172A] p-5 space-y-4">
        <h2 className={`${isEkstra ? 'text-[23px]' : 'text-[20px]'} font-extrabold text-[#0F172A]`}>
          Ringkasan Rencana Berobat Anda:
        </h2>

        <dl className="space-y-3 divide-y-2 divide-[#E2E8F0]">
          <div className="pt-1">
            <dt className="text-[15px] font-bold text-[#334155]">Nama Pasien</dt>
            <dd className={`${bodySize} font-extrabold text-[#0F172A]`}>
              {selectedPatient.sapaan}
            </dd>
          </div>
          <div className="pt-3">
            <dt className="text-[15px] font-bold text-[#334155]">Tujuan Berobat</dt>
            <dd className={`${bodySize} font-extrabold text-[#0A56B3]`}>
              {selectedFacility?.namaFasilitas}
            </dd>
            <dd className="text-[16px] font-semibold text-[#334155]">
              {selectedFacility?.namaPoli}
            </dd>
          </div>
          <div className="pt-3">
            <dt className="text-[15px] font-bold text-[#334155]">Hari &amp; Jam</dt>
            <dd className={`${bodySize} font-extrabold text-[#0F172A]`}>
              {selectedDay.tanggalLengkap}
            </dd>
            <dd className="text-[17px] font-bold text-[#0A56B3]">{draft.sesiJam}</dd>
          </div>
          <div className="pt-3">
            <dt className="text-[15px] font-bold text-[#334155]">Keperluan</dt>
            <dd className={`${bodySize} font-bold text-[#0F172A]`}>{draft.keluhan}</dd>
          </div>
        </dl>
      </div>

      <div className="rounded-2xl bg-[#E6F4EE] border-2 border-[#03543F] p-4 flex items-start gap-3">
        <ShieldCheck className="w-7 h-7 text-[#03543F] shrink-0 mt-0.5" aria-hidden="true" />
        <p className={`${isEkstra ? 'text-[19px]' : 'text-[17px]'} font-bold text-[#03543F] leading-snug`}>
          Tenang, mengambil antrean AMAN dan tidak membatalkan rujukan atau kartu BPJS Anda.
        </p>
      </div>

      <div className="space-y-3">
        <AccessibleButton
          variant="primary"
          size="xl"
          isEkstra={isEkstra}
          icon={<CheckCircle2 className="w-7 h-7" />}
          onClick={onConfirm}
        >
          YA, AMBIL TIKET ANTREAN
        </AccessibleButton>

        <AccessibleButton
          variant="secondary"
          size="lg"
          isEkstra={isEkstra}
          icon={<ArrowLeft className="w-6 h-6" />}
          onClick={onBack}
        >
          Kembali Ubah Pilihan
        </AccessibleButton>
      </div>
    </div>
  );
}
