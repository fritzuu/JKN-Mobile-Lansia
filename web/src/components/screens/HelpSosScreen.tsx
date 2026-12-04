import { useState } from 'react';
import {
  Ambulance,
  ChevronDown,
  ChevronUp,
  Headphones,
  Volume2,
} from 'lucide-react';
import { SIMPLE_FAQS } from '../../data/mockPatientData.ts';
import type { ElderPrefsController } from '../../hooks/useElderPrefs.ts';
import type {
  EmergencyContact,
  ScreeningResult,
  VoiceClipId,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { ConfirmDialog } from '../ui/ConfirmDialog.tsx';
import { EmergencyContactsManager } from './EmergencyContactsManager.tsx';
import { HealthScreeningPanel } from './HealthScreeningPanel.tsx';

export type HelpSectionTab = 'sos' | 'skrining' | 'panduan';

interface HelpSosScreenProps {
  elder: ElderPrefsController;
  activeSection: HelpSectionTab;
  onChangeSection: (section: HelpSectionTab) => void;
  contacts: readonly EmergencyContact[];
  lastScreening: ScreeningResult | null;
  onAddContact: (payload: {
    nama: string;
    hubungan: string;
    nomorHp: string;
    utama?: boolean;
  }) => void;
  onUpdateContact: (updated: EmergencyContact) => void;
  onSetPrimaryContact: (id: string) => void;
  onRemoveContact: (id: string) => void;
  onSaveScreening: (result: ScreeningResult) => void;
}

interface CallTarget {
  label: string;
  number: string;
  description: string;
  clipId?: VoiceClipId;
  forceDynamic?: boolean;
}

export function HelpSosScreen({
  elder,
  activeSection,
  onChangeSection,
  contacts,
  lastScreening,
  onAddContact,
  onUpdateContact,
  onSetPrimaryContact,
  onRemoveContact,
  onSaveScreening,
}: HelpSosScreenProps) {
  const [openFaqId, setOpenFaqId] = useState<string | null>(SIMPLE_FAQS[0]?.id ?? null);
  const [pendingCall, setPendingCall] = useState<CallTarget | null>(null);
  const [callNotice, setCallNotice] = useState<string | null>(null);

  const isEkstra = elder.isEkstra;
  const isJumbo = elder.isJumbo;
  const bodySize = isJumbo ? 'text-[20px]' : isEkstra ? 'text-[19px]' : 'text-[16px]';

  const triggerCallConfirm = (target: CallTarget) => {
    setCallNotice(null);
    setPendingCall(target);
  };

  return (
    <section aria-label="Bantuan, Kontak Darurat, dan Skrining" className="space-y-4">
      {/* Clean 3-Pill Category Selector */}
      <div className="grid grid-cols-3 gap-2" role="tablist" aria-label="Kategori Bantuan">
        {(
          [
            { id: 'sos', label: 'Darurat SOS' },
            { id: 'skrining', label: 'Cek Sehat' },
            { id: 'panduan', label: 'Panduan' },
          ] as const
        ).map(({ id, label }) => {
          const active = activeSection === id;
          return (
            <button
              key={id}
              type="button"
              role="tab"
              aria-selected={active}
              onClick={() => {
                onChangeSection(id);
              }}
              className={`min-h-[56px] rounded-2xl border-2 px-2 py-2 font-extrabold cursor-pointer ${
                active
                  ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                  : 'bg-[#FFFFFF] text-[#0F172A] border-[#CBD5E1]'
              } ${isJumbo ? 'text-[17px]' : isEkstra ? 'text-[16px]' : 'text-[15px]'}`}
            >
              {label}
            </button>
          );
        })}
      </div>

      {activeSection === 'sos' ? (
        <div className="space-y-4">
          {callNotice ? (
            <div
              role="status"
              className="rounded-2xl bg-[#ECFDF5] border border-[#10B981] p-4 text-[#03543F] font-extrabold text-[17px]"
            >
              {callNotice}
            </div>
          ) : null}

          <EmergencyContactsManager
            isEkstra={isEkstra}
            isJumbo={isJumbo}
            contacts={contacts}
            onAdd={onAddContact}
            onUpdate={onUpdateContact}
            onSetPrimary={onSetPrimaryContact}
            onRemove={onRemoveContact}
            onRequestCall={(contact) => {
              triggerCallConfirm({
                label: `Hubungi ${contact.nama} (${contact.hubungan})`,
                number: contact.nomorHp,
                description: `Aplikasi akan menyambungkan telepon ke ${contact.nama} (${contact.nomorHp}).`,
                clipId: contact.id === 'ec-ibu-sari' ? 'sos-call-caregiver' : undefined,
                forceDynamic: contact.id !== 'ec-ibu-sari',
              });
            }}
            urgentServicesSlot={
              <div
                aria-label="Layanan Darurat Resmi 24 Jam"
                className="rounded-3xl bg-[#FEF2F2] border-2 border-[#B91C1C] p-4 space-y-3 shadow-sm"
              >
                <div className="space-y-1">
                  <h2
                    className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#991B1B]`}
                  >
                    Layanan Darurat Resmi 24 Jam
                  </h2>
                  <p className={`${bodySize} text-[#1E293B]`}>
                    Jika sesak napas, nyeri dada, pingsan, atau butuh ambulans segera:
                  </p>
                </div>

                <AccessibleButton
                  variant="danger"
                  size="xl"
                  isEkstra={isEkstra}
                  icon={<Ambulance className="w-7 h-7" />}
                  onClick={() => {
                    triggerCallConfirm({
                      label: 'Darurat Ambulans / IGD 119',
                      number: '119',
                      description:
                        'Gunakan hanya untuk kondisi medis darurat. Menyambungkan ke layanan 119.',
                      clipId: 'sos-call-emergency',
                    });
                  }}
                >
                  DARURAT MEDIS / IGD (119)
                </AccessibleButton>

                <AccessibleButton
                  variant="amber"
                  size="xl"
                  isEkstra={isEkstra}
                  icon={<Headphones className="w-7 h-7" />}
                  onClick={() => {
                    triggerCallConfirm({
                      label: 'BPJS Care Center 165',
                      number: '165',
                      description:
                        'Menghubungi layanan bantuan resmi BPJS Kesehatan 24 jam di nomor 165.',
                      clipId: 'sos-call-bpjs',
                    });
                  }}
                >
                  Hubungi BPJS Resmi (165)
                </AccessibleButton>
              </div>
            }
          />
        </div>
      ) : null}

      {activeSection === 'skrining' ? (
        <HealthScreeningPanel
          isEkstra={isEkstra}
          lastScreening={lastScreening}
          onSaveResult={onSaveScreening}
        />
      ) : null}

      {activeSection === 'panduan' ? (
        <div className="space-y-3">
          <div className="rounded-3xl bg-[#EFF6FF] border border-[#93C5FD] p-4 space-y-1.5">
            <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
              Panduan &amp; Tanya Jawab Cepat
            </h2>
            <p className={`${bodySize} text-[#1E293B]`}>
              Ketuk pertanyaan di bawah untuk membaca jawaban atau mendengarkan suara panduannya.
            </p>
          </div>

          {SIMPLE_FAQS.map((item) => {
            const isOpen = openFaqId === item.id;
            return (
              <div
                key={item.id}
                className="rounded-2xl bg-[#FFFFFF] border border-[#CBD5E1] overflow-hidden shadow-sm"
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
                    <ChevronUp className="w-6 h-6 shrink-0 text-[#0A56B3]" aria-hidden="true" />
                  ) : (
                    <ChevronDown className="w-6 h-6 shrink-0 text-[#0A56B3]" aria-hidden="true" />
                  )}
                </button>
                {isOpen ? (
                  <div className="px-4 pb-4 pt-2 border-t border-[#E2E8F0] space-y-3">
                    <p className={`${bodySize} text-[#334155] leading-relaxed`}>{item.jawaban}</p>
                    <button
                      type="button"
                      onClick={() => {
                        elder.speakNow({
                          clipId: item.id,
                          text: `${item.pertanyaan}. ${item.jawaban}`,
                        });
                      }}
                      className="min-h-[48px] px-4 py-2 rounded-xl border border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[15px] inline-flex items-center gap-2 cursor-pointer"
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
      ) : null}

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
              text: pendingCall.description,
              forceDynamicTts: pendingCall.forceDynamic,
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
