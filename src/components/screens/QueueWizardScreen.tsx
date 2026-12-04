import { ArrowLeft } from 'lucide-react';
import type { useQueueBooking } from '../../hooks/useQueueBooking.ts';
import type { FacilityOption, Patient, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { StatusBadge } from '../ui/StatusBadge.tsx';
import { WizardStepOne } from './WizardStepOne.tsx';
import { WizardStepTwo } from './WizardStepTwo.tsx';

interface QueueWizardScreenProps {
  isEkstra: boolean;
  isCustomAccount: boolean;
  familyMembers: readonly Patient[];
  facilityOptions: readonly FacilityOption[];
  step: 1 | 2;
  booking: ReturnType<typeof useQueueBooking>;
  onStepChange: (nextStep: 1 | 2) => void;
  onComplete: () => void;
  onCancelWizard: () => void;
  onSpeak: (prompt: VoicePrompt) => void;
}

export function QueueWizardScreen({
  isEkstra,
  isCustomAccount,
  familyMembers,
  facilityOptions,
  step,
  booking,
  onStepChange,
  onComplete,
  onCancelWizard,
  onSpeak,
}: QueueWizardScreenProps) {
  const { selectedPatient, selectedFacility, confirmBooking } = booking;
  const titleSize = isEkstra ? 'text-[26px]' : 'text-[22px]';

  const handleGoToConfirm = () => {
    onStepChange(2);
    onSpeak({
      clipId: isCustomAccount
        ? undefined
        : selectedFacility?.jenis === 'fkrtl'
          ? 'wizard-step-2-rs'
          : 'wizard-step-2-klinik',
      text: `Langkah 2 dari 2. Periksa ringkasan pendaftaran Anda untuk ${selectedPatient.nama} di ${selectedFacility?.namaFasilitas ?? ''}.`,
    });
  };

  const handleFinalConfirm = () => {
    const ticket = confirmBooking();
    onSpeak({
      clipId: isCustomAccount
        ? undefined
        : ticket.jenis === 'fkrtl'
          ? 'ticket-created-rs'
          : 'ticket-created-klinik',
      text: `Tiket antrean berhasil dibuat. Nomor antrean Anda ${ticket.nomorAntrean} di ${ticket.namaFasilitas}.`,
    });
    onComplete();
  };

  return (
    <section aria-label="Pendaftaran Antrean 2 Langkah" className="space-y-4">
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
        <div className="flex items-center justify-between gap-2">
          <StatusBadge
            tone="terjadwal"
            label={`LANGKAH ${String(step)} DARI 2`}
            isEkstra={isEkstra}
          />
          <button
            type="button"
            onClick={step === 2 ? () => { onStepChange(1); } : onCancelWizard}
            className="min-h-[48px] px-3.5 py-2 rounded-xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[#0F172A] font-extrabold text-[16px] flex items-center gap-1.5 cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" aria-hidden="true" />
            <span>Kembali</span>
          </button>
        </div>

        <h1 className={`${titleSize} font-extrabold text-[#0F172A]`}>
          {step === 1 ? 'Pilih Tempat & Waktu Berobat' : 'Periksa & Pastikan Data'}
        </h1>

        <div className="grid grid-cols-2 gap-2" aria-hidden="true">
          <div className="h-3 rounded-full bg-[#0A56B3]" />
          <div
            className={`h-3 rounded-full ${step === 2 ? 'bg-[#0A56B3]' : 'bg-[#CBD5E1]'}`}
          />
        </div>
      </div>

      {step === 1 ? (
        <WizardStepOne
          isEkstra={isEkstra}
          familyMembers={familyMembers}
          facilityOptions={facilityOptions}
          booking={booking}
          onNext={handleGoToConfirm}
        />
      ) : (
        <WizardStepTwo
          isEkstra={isEkstra}
          booking={booking}
          onConfirm={handleFinalConfirm}
          onBack={() => {
            onStepChange(1);
          }}
        />
      )}
    </section>
  );
}
