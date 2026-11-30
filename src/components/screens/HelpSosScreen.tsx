import { useState } from 'react';
import {
  Ambulance,
  ChevronDown,
  ChevronUp,
  Headphones,
  Lock,
  PhoneCall,
  Volume2,
} from 'lucide-react';
import { PATIENT_DATA, SIMPLE_FAQS } from '../../data/mockPatientData.ts';
import type { ElderPrefsController } from '../../hooks/useElderPrefs.ts';
import type { VoiceClipId } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { ConfirmDialog } from '../ui/ConfirmDialog.tsx';

interface HelpSosScreenProps {
  elder: ElderPrefsController;
}

interface CallTarget {
  label: string;
  number: string;
  description: string;
  clipId: VoiceClipId;
}

export function HelpSosScreen({ elder }: HelpSosScreenProps) {
  const [openFaqId, setOpenFaqId] = useState<string | null>(SIMPLE_FAQS[0]?.id ?? null);
  const [pendingCall, setPendingCall] = useState<CallTarget | null>(null);
  const [callNotice, setCallNotice] = useState<string | null>(null);

  const isEkstra = elder.isEkstra;
  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';

  const triggerCallConfirm = (target: CallTarget) => {
    setCallNotice(null);
    setPendingCall(target);
  };

  return (
    <section aria-label="Bantuan dan Darurat SOS" className="space-y-5">
      <div className="space-y-1.5">
        <h1 className={`${isEkstra ? 'text-[26px]' : 'text-[22px]'} font-extrabold text-[#0F172A]`}>
          Bantuan &amp; Panggilan Darurat
        </h1>
        <p className={`${bodySize} text-[#334155]`}>
          Jika bingung atau butuh bantuan, langsung hubungi keluarga atau petugas resmi di sini.
        </p>
      </div>

      {callNotice ? (
        <div
          role="status"
          className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 text-[#03543F] font-extrabold text-[18px]"
        >
          {callNotice}
        </div>
      ) : null}

      <div className="space-y-3">
        <AccessibleButton
          variant="primary"
          size="xl"
          isEkstra={isEkstra}
          icon={<PhoneCall className="w-7 h-7" />}
          onClick={() => {
            triggerCallConfirm({
              label: `Hubungi ${PATIENT_DATA.namaPendamping}`,
              number: PATIENT_DATA.teleponPendamping,
              description: `Aplikasi akan menyambungkan telepon ke ${PATIENT_DATA.namaPendamping} (${PATIENT_DATA.teleponPendamping}).`,
              clipId: 'sos-call-caregiver',
            });
          }}
        >
          Telepon {PATIENT_DATA.namaPendamping}
        </AccessibleButton>

        <AccessibleButton
          variant="navy"
          size="xl"
          isEkstra={isEkstra}
          icon={<Headphones className="w-7 h-7" />}
          onClick={() => {
            triggerCallConfirm({
              label: 'BPJS Care Center 165',
              number: '165',
              description: 'Menghubungi layanan bantuan resmi BPJS Kesehatan 24 jam di nomor 165.',
              clipId: 'sos-call-bpjs',
            });
          }}
        >
          Hubungi BPJS Resmi (165)
        </AccessibleButton>

        <AccessibleButton
          variant="danger"
          size="xl"
          isEkstra={isEkstra}
          icon={<Ambulance className="w-7 h-7" />}
          onClick={() => {
            triggerCallConfirm({
              label: 'Darurat Ambulans / IGD 119',
              number: '119',
              description: 'Gunakan hanya untuk kondisi medis darurat. Menyambungkan ke layanan 119.',
              clipId: 'sos-call-emergency',
            });
          }}
        >
          DARURAT MEDIS / IGD (119)
        </AccessibleButton>
      </div>

      <div className="rounded-3xl bg-white border-2 border-[#CBD5E1] p-5 space-y-4">
        <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
          Pengaturan Kenyamanan Layar
        </h2>

        <AccessibleButton
          variant="secondary"
          size="lg"
          isEkstra={isEkstra}
          onClick={elder.toggleTextScale}
        >
          Ukuran Huruf: {isEkstra ? 'Ekstra Besar (Aktif)' : 'Besar (Ketuk untuk Perbesar)'}
        </AccessibleButton>

        <AccessibleButton
          variant="secondary"
          size="lg"
          isEkstra={isEkstra}
          icon={<Volume2 className="w-6 h-6" />}
          onClick={elder.toggleAutoVoice}
        >
          Panduan Suara: {elder.prefs.autoVoice ? 'Aktif' : 'Mati (Ketuk untuk Nyalakan)'}
        </AccessibleButton>

        <AccessibleButton
          variant="secondary"
          size="lg"
          isEkstra={isEkstra}
          icon={<Lock className="w-6 h-6" />}
          onClick={elder.logoutToAuthScreen}
        >
          Uji Layar Masuk (PIN / Pendamping)
        </AccessibleButton>
      </div>

      <div className="space-y-3">
        <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
          Pertanyaan yang Sering Ditanyakan
        </h2>
        {SIMPLE_FAQS.map((item) => {
          const isOpen = openFaqId === item.id;
          return (
            <div
              key={item.id}
              className="rounded-2xl bg-white border-2 border-[#CBD5E1] overflow-hidden"
            >
              <button
                type="button"
                aria-expanded={isOpen}
                onClick={() => {
                  setOpenFaqId(isOpen ? null : item.id);
                }}
                className="w-full min-h-[60px] p-4 text-left font-extrabold text-[#0F172A] flex items-center justify-between gap-3 cursor-pointer"
              >
                <span className={bodySize}>{item.pertanyaan}</span>
                {isOpen ? (
                  <ChevronUp className="w-6 h-6 shrink-0" aria-hidden="true" />
                ) : (
                  <ChevronDown className="w-6 h-6 shrink-0" aria-hidden="true" />
                )}
              </button>
              {isOpen ? (
                <div className="px-4 pb-4 pt-1 border-t border-[#E2E8F0] space-y-3">
                  <p className={`${bodySize} text-[#334155] leading-relaxed`}>{item.jawaban}</p>
                  <button
                    type="button"
                    onClick={() => {
                      elder.speakNow({
                        clipId: item.id,
                        text: `${item.pertanyaan}. ${item.jawaban}`,
                      });
                    }}
                    className="min-h-[48px] px-4 py-2 rounded-xl border-2 border-[#0A4D8C] text-[#0A4D8C] font-bold text-[16px] inline-flex items-center gap-2 cursor-pointer"
                  >
                    <Volume2 className="w-5 h-5" aria-hidden="true" />
                    <span>Bacakan Jawaban</span>
                  </button>
                </div>
              ) : null}
            </div>
          );
        })}
      </div>

      <ConfirmDialog
        open={pendingCall !== null}
        title={pendingCall?.label ?? 'Konfirmasi Panggilan'}
        description={pendingCall?.description ?? ''}
        reassuranceText="Jika tidak sengaja tertekan, pilih tombol Kembali di bawah."
        confirmLabel={`Ya, Panggil ${pendingCall?.number ?? ''}`}
        cancelLabel="Batal, Kembali"
        confirmVariant="primary"
        isEkstra={isEkstra}
        onConfirm={() => {
          if (pendingCall) {
            setCallNotice(
              `Simulasi panggilan terhubung ke ${pendingCall.label} (${pendingCall.number}).`,
            );
            elder.speakNow({
              clipId: pendingCall.clipId,
              text: `Menghubungkan panggilan ke ${pendingCall.label}.`,
            });
          }
          setPendingCall(null);
        }}
        onCancel={() => {
          setPendingCall(null);
        }}
      />
    </section>
  );
}
