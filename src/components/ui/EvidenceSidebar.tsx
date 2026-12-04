import { useState } from 'react';
import { BookOpen, ChevronDown, ChevronUp, ClipboardList, Lock, ShieldCheck } from 'lucide-react';
import { EVIDENCE_MATRIX, SUS_USABILITY_TASKS } from '../../data/mockPatientData.ts';

interface EvidenceSidebarProps {
  isAuthenticated: boolean;
  onLockDemoAuth: () => void;
}

export function EvidenceSidebar({ isAuthenticated, onLockDemoAuth }: EvidenceSidebarProps) {
  const [expanded, setExpanded] = useState(false);
  const [panelTab, setPanelTab] = useState<'matriks' | 'sus'>('matriks');

  return (
    <div className="w-full max-w-[900px] mt-6 bg-[#FFFFFF] rounded-3xl border border-[#CBD5E1] p-5 shadow-sm space-y-4">
      <button
        type="button"
        onClick={() => {
          setExpanded((prev) => !prev);
        }}
        aria-expanded={expanded}
        className="w-full flex items-center justify-between gap-3 text-left cursor-pointer select-none"
      >
        <div className="flex items-center gap-3">
          <div className="p-2.5 rounded-xl bg-[#EFF6FF] text-[#0A56B3] border border-[#93C5FD]">
            <BookOpen className="w-5 h-5" aria-hidden="true" />
          </div>
          <div>
            <div className="flex flex-wrap items-center gap-2">
              <h2 className="text-[17px] font-extrabold text-[#0F172A]">
                Panel Riset &amp; Pengujian Akademik IMK
              </h2>
              <span className="text-[12px] bg-[#F1F5F9] text-[#334155] border border-[#CBD5E1] font-bold px-2 py-0.5 rounded-md">
                {EVIDENCE_MATRIX.length} Riset &amp; {SUS_USABILITY_TASKS.length} Skenario SUS
              </span>
            </div>
            <p className="text-[13px] text-[#475569]">
              {expanded
                ? 'Klik untuk menciutkan panel referensi ilmiah.'
                : 'Klik untuk melihat pemetaan komparasi ilmiah & skenario uji usability.'}
            </p>
          </div>
        </div>

        <span className="p-2 rounded-xl border border-[#CBD5E1] text-[#0F172A] shrink-0">
          {expanded ? <ChevronUp className="w-5 h-5" /> : <ChevronDown className="w-5 h-5" />}
        </span>
      </button>

      {isAuthenticated ? (
        <button
          type="button"
          onClick={onLockDemoAuth}
          className="px-3.5 py-2 rounded-xl border border-[#93C5FD] bg-[#EFF6FF] text-[#0A56B3] font-bold text-[13px] inline-flex items-center gap-1.5 hover:bg-[#DBEAFE] cursor-pointer"
        >
          <Lock className="w-3.5 h-3.5" aria-hidden="true" />
          <span>Simulasi Masuk / Daftar Akun Baru</span>
        </button>
      ) : null}

      {expanded && (
        <div className="space-y-4 pt-2 border-t border-[#E2E8F0]">
          <div className="grid grid-cols-2 gap-2" role="tablist" aria-label="Tab Evaluasi">
            <button
              type="button"
              role="tab"
              aria-selected={panelTab === 'matriks'}
              onClick={() => {
                setPanelTab('matriks');
              }}
              className={`px-3 py-2 rounded-xl border-2 text-[14px] font-extrabold cursor-pointer ${
                panelTab === 'matriks'
                  ? 'bg-[#0A56B3] text-white border-[#08428A]'
                  : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
              }`}
            >
              Matriks {EVIDENCE_MATRIX.length} Riset IMK
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={panelTab === 'sus'}
              onClick={() => {
                setPanelTab('sus');
              }}
              className={`px-3 py-2 rounded-xl border-2 text-[14px] font-extrabold flex items-center justify-center gap-1.5 cursor-pointer ${
                panelTab === 'sus'
                  ? 'bg-[#03543F] text-white border-[#023E2E]'
                  : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
              }`}
            >
              <ClipboardList className="w-4 h-4" aria-hidden="true" />
              <span>Skenario Uji SUS</span>
            </button>
          </div>

          {panelTab === 'matriks' ? (
            <div className="space-y-3 max-h-[460px] overflow-y-auto pr-1">
              <div className="rounded-2xl bg-[#ECFDF5] border border-[#10B981] p-3 flex items-start gap-2.5">
                <ShieldCheck className="w-5 h-5 text-[#03543F] shrink-0 mt-0.5" aria-hidden="true" />
                <p className="text-[13px] text-[#03543F] font-semibold leading-snug">
                  Mode Lansia v3.0: Hirarki ikonik Mobile JKN (Hero Wave, Kartu Digital, Grid 2x2
                  pastel, Menu Lainnya bercari, Notifikasi &amp; Profil), kontras ≥7:1, registrasi
                  pendamping, kontak darurat SOS, pengingat obat + Undo, dan skrining lansia.
                </p>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                {EVIDENCE_MATRIX.map((row) => (
                  <div
                    key={row.parameter}
                    className="rounded-2xl border border-[#CBD5E1] bg-[#F8FAFC] p-3.5 space-y-1.5"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-[13px] font-extrabold text-[#0F172A]">
                        {row.parameter}
                      </span>
                      <span className="text-[11px] font-bold text-[#0A56B3] bg-[#EFF6FF] border border-[#BFDBFE] px-2 py-0.5 rounded-md">
                        {row.rujukan}
                      </span>
                    </div>
                    <p className="text-[12px] text-[#B91C1C]">
                      <strong>Eksisting:</strong> {row.masalahEksisting}
                    </p>
                    <p className="text-[12px] text-[#03543F]">
                      <strong>Solusi Prototipe:</strong> {row.solusiPrototipe}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div className="space-y-3 max-h-[460px] overflow-y-auto pr-1">
              <div className="rounded-2xl bg-[#EFF6FF] border border-[#93C5FD] p-3">
                <p className="text-[13px] font-extrabold text-[#0A56B3]">
                  Target Penelitian: Skor SUS &gt; 75 (Good / Acceptable)
                </p>
                <p className="text-[12px] text-[#334155] mt-0.5">
                  Gunakan {SUS_USABILITY_TASKS.length} skenario di bawah saat menguji responden lansia
                  &amp; pendamping keluarga:
                </p>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                {SUS_USABILITY_TASKS.map((task) => (
                  <div
                    key={task.kode}
                    className="rounded-2xl border border-[#CBD5E1] bg-[#F8FAFC] p-3.5 space-y-1"
                  >
                    <p className="text-[13px] font-extrabold text-[#0F172A]">
                      {task.kode}. {task.judul}
                    </p>
                    <p className="text-[12px] text-[#334155]">{task.skenario}</p>
                    <p className="text-[12px] font-bold text-[#03543F]">
                      Sukses: {task.kriteriaLolos}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
