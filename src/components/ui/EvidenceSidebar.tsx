import { useState } from 'react';
import { BookOpen, ChevronDown, ChevronUp, ClipboardList, Lock, ShieldCheck } from 'lucide-react';
import { EVIDENCE_MATRIX, SUS_USABILITY_TASKS } from '../../data/mockPatientData.ts';

interface EvidenceSidebarProps {
  isAuthenticated: boolean;
  onLockDemoAuth: () => void;
}

export function EvidenceSidebar({ isAuthenticated, onLockDemoAuth }: EvidenceSidebarProps) {
  const [expanded, setExpanded] = useState(true);
  const [panelTab, setPanelTab] = useState<'matriks' | 'sus'>('matriks');

  return (
    <aside
      aria-label="Panel Evaluasi Ilmiah IMK"
      className="hidden lg:flex flex-col w-full max-w-[440px] bg-white rounded-3xl border-2 border-[#CBD5E1] p-6 shadow-sm self-start space-y-4"
    >
      <div className="flex items-start justify-between gap-3">
        <div className="flex items-center gap-2.5">
          <div className="p-2.5 rounded-xl bg-[#EFF6FF] text-[#0A4D8C] border border-[#0A4D8C]">
            <BookOpen className="w-5 h-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="text-[18px] font-extrabold text-[#0F172A]">
              Panel Uji Akademik (Desktop)
            </h2>
            <p className="text-[14px] text-[#334155]">
              Pemetaan 18 Riset PPT &amp; Skenario Uji SUS
            </p>
          </div>
        </div>

        <button
          type="button"
          onClick={() => {
            setExpanded((prev) => !prev);
          }}
          className="p-2 rounded-xl border border-[#CBD5E1] text-[#0F172A] hover:bg-[#F1F5F9] cursor-pointer"
          aria-expanded={expanded}
          aria-label={expanded ? 'Tutup rincian ilmiah' : 'Buka rincian ilmiah'}
        >
          {expanded ? <ChevronUp className="w-5 h-5" /> : <ChevronDown className="w-5 h-5" />}
        </button>
      </div>

      {isAuthenticated ? (
        <button
          type="button"
          onClick={onLockDemoAuth}
          className="w-full px-4 py-3 rounded-xl border-2 border-[#0A4D8C] bg-[#EFF6FF] text-[#0A4D8C] font-bold text-[15px] flex items-center justify-center gap-2 hover:bg-[#DBEAFE] cursor-pointer"
        >
          <Lock className="w-4 h-4" aria-hidden="true" />
          <span>Simulasikan Layar Masuk / OTP Pendamping</span>
        </button>
      ) : null}

      {expanded ? (
        <div className="space-y-3">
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
                  ? 'bg-[#03543F] text-white border-[#023E2E]'
                  : 'bg-[#FAF9F2] text-[#0F172A] border-[#CBD5E1]'
              }`}
            >
              Matriks 18 Riset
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
                  ? 'bg-[#0A4D8C] text-white border-[#073766]'
                  : 'bg-[#FAF9F2] text-[#0F172A] border-[#CBD5E1]'
              }`}
            >
              <ClipboardList className="w-4 h-4" aria-hidden="true" />
              <span>Skenario Uji SUS</span>
            </button>
          </div>

          {panelTab === 'matriks' ? (
            <div className="space-y-2.5 max-h-[540px] overflow-y-auto pr-1">
              <div className="rounded-2xl bg-[#ECFDF5] border border-[#03543F] p-3.5 flex items-start gap-2.5">
                <ShieldCheck className="w-5 h-5 text-[#03543F] shrink-0 mt-0.5" aria-hidden="true" />
                <p className="text-[14px] text-[#03543F] font-semibold leading-snug">
                  Mode Lansia: WCAG AAA (≥7:1), font Atkinson Hyperlegible, target sentuh 56–64px,
                  dan date picker baris lebar bebas grid sempit.
                </p>
              </div>
              {EVIDENCE_MATRIX.map((row) => (
                <div
                  key={row.parameter}
                  className="rounded-2xl border border-[#CBD5E1] bg-[#FAF9F2] p-3.5 space-y-1.5"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-[14px] font-extrabold text-[#0F172A]">
                      {row.parameter}
                    </span>
                    <span className="text-[12px] font-bold text-[#0A4D8C] bg-[#EFF6FF] px-2 py-0.5 rounded-md">
                      {row.rujukan}
                    </span>
                  </div>
                  <p className="text-[13px] text-[#991B1B]">
                    <strong>Eksisting:</strong> {row.masalahEksisting}
                  </p>
                  <p className="text-[13px] text-[#03543F]">
                    <strong>Redesign:</strong> {row.solusiPrototipe}
                  </p>
                </div>
              ))}
            </div>
          ) : (
            <div className="space-y-2.5 max-h-[540px] overflow-y-auto pr-1">
              <div className="rounded-2xl bg-[#EFF6FF] border border-[#0A4D8C] p-3.5">
                <p className="text-[14px] font-extrabold text-[#0A4D8C]">
                  Target Penelitian (Slide 8): Skor SUS &gt; 75 (Good / Acceptable)
                </p>
                <p className="text-[13px] text-[#334155] mt-1">
                  Gunakan 4 tugas di bawah saat menguji responden lansia tanpa bantuan pendamping:
                </p>
              </div>
              {SUS_USABILITY_TASKS.map((task) => (
                <div
                  key={task.kode}
                  className="rounded-2xl border border-[#CBD5E1] bg-[#FAF9F2] p-3.5 space-y-1"
                >
                  <p className="text-[14px] font-extrabold text-[#0F172A]">
                    {task.kode}. {task.judul}
                  </p>
                  <p className="text-[13px] text-[#334155]">{task.skenario}</p>
                  <p className="text-[13px] font-bold text-[#03543F]">
                    Sukses: {task.kriteriaLolos}
                  </p>
                </div>
              ))}
            </div>
          )}
        </div>
      ) : null}
    </aside>
  );
}
