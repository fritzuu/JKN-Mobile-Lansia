import { useState } from 'react';
import { Activity, CheckCircle2 } from 'lucide-react';
import type { ScreeningResult } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface HealthScreeningPanelProps {
  isEkstra: boolean;
  lastScreening: ScreeningResult | null;
  onSaveResult: (result: ScreeningResult) => void;
}

const QUESTIONS: readonly { id: string; text: string }[] = [
  {
    id: 'q1',
    text: 'Apakah 1 bulan terakhir tekanan darah Anda sering tinggi (≥ 140/90)?',
  },
  {
    id: 'q2',
    text: 'Apakah sering merasa sangat haus atau sering buang air kecil di malam hari?',
  },
  {
    id: 'q3',
    text: 'Apakah sering terasa nyeri dada, sesak ringan, atau cepat lelah saat berjalan?',
  },
  {
    id: 'q4',
    text: 'Apakah ada riwayat keluarga dengan diabetes, jantung, atau stroke?',
  },
];

export function HealthScreeningPanel({
  isEkstra,
  lastScreening,
  onSaveResult,
}: HealthScreeningPanelProps) {
  const [answers, setAnswers] = useState<Record<string, boolean | undefined>>({});
  const [showForm, setShowForm] = useState(lastScreening === null);

  const bodySize = isEkstra ? 'text-[19px]' : 'text-[17px]';
  const allAnswered = QUESTIONS.every((q) => typeof answers[q.id] === 'boolean');

  const handleSubmit = () => {
    const yesCount = QUESTIONS.filter((q) => answers[q.id] === true).length;
    const result: ScreeningResult =
      yesCount >= 2
        ? {
            tanggalLabel: '4 Desember 2026',
            kategori: 'Perlu Periksa Dokter',
            ringkasan: `Ada ${String(yesCount)} tanda risiko yang perlu dicek dokter keluarga.`,
            saran: 'Disarankan ambil antrean pemeriksaan rutin tensi & gula darah minggu ini.',
          }
        : yesCount === 1
          ? {
              tanggalLabel: '4 Desember 2026',
              kategori: 'Sedang',
              ringkasan: 'Ada 1 faktor yang perlu dipantau saat kontrol rutin.',
              saran: 'Tetap minum obat teratur, kurangi garam/gula, dan laporkan ke dokter saat kontrol.',
            }
          : {
              tanggalLabel: '4 Desember 2026',
              kategori: 'Rendah',
              ringkasan: 'Kondisi kesehatan dasar Anda terpantau baik.',
              saran: 'Pertahankan pola makan sehat, jalan pagi ringan, dan kontrol rutin bulanan.',
            };

    onSaveResult(result);
    setShowForm(false);
  };

  return (
    <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-5 space-y-4">
      <div className="flex items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <Activity className="w-6 h-6 text-[#0A56B3]" aria-hidden="true" />
          <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
            Cek Kesehatan Mandiri Lansia
          </h2>
        </div>
      </div>

      {lastScreening && !showForm ? (
        <div className="space-y-3">
          <StatusBadge
            tone={
              lastScreening.kategori === 'Rendah'
                ? 'aktif'
                : lastScreening.kategori === 'Sedang'
                  ? 'peringatan'
                  : 'tutup'
            }
            label={`HASIL SKRINING: ${lastScreening.kategori.toUpperCase()}`}
            isEkstra={isEkstra}
          />
          <p className={`${bodySize} font-bold text-[#0F172A]`}>{lastScreening.ringkasan}</p>
          <p className="text-[16px] text-[#334155]">{lastScreening.saran}</p>
          <p className="text-[14px] font-semibold text-[#334155]">
            Diisi pada: {lastScreening.tanggalLabel}
          </p>
          <AccessibleButton
            variant="secondary"
            size="lg"
            isEkstra={isEkstra}
            onClick={() => {
              setShowForm(true);
            }}
          >
            Isi Ulang Cek Kesehatan
          </AccessibleButton>
        </div>
      ) : (
        <div className="space-y-4">
          <p className="text-[16px] text-[#334155]">
            Jawab 4 pertanyaan singkat di bawah ini (pengganti menu Skrining):
          </p>

          {QUESTIONS.map((q, index) => {
            const val = answers[q.id];
            return (
              <div
                key={q.id}
                className="rounded-2xl bg-[#F8FAFC] border-2 border-[#CBD5E1] p-4 space-y-3"
              >
                <p className={`${bodySize} font-bold text-[#0F172A]`}>
                  {index + 1}. {q.text}
                </p>
                <div className="grid grid-cols-2 gap-2.5">
                  <button
                    type="button"
                    aria-pressed={val === true}
                    onClick={() => {
                      setAnswers((prev) => ({ ...prev, [q.id]: true }));
                    }}
                    className={`min-h-[52px] rounded-xl border-2 font-extrabold text-[17px] cursor-pointer ${
                      val === true
                        ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                        : 'bg-[#FFFFFF] text-[#0F172A] border-[#CBD5E1]'
                    }`}
                  >
                    Ya
                  </button>
                  <button
                    type="button"
                    aria-pressed={val === false}
                    onClick={() => {
                      setAnswers((prev) => ({ ...prev, [q.id]: false }));
                    }}
                    className={`min-h-[52px] rounded-xl border-2 font-extrabold text-[17px] cursor-pointer ${
                      val === false
                        ? 'bg-[#03543F] text-[#FFFFFF] border-[#023E2E]'
                        : 'bg-[#FFFFFF] text-[#0F172A] border-[#CBD5E1]'
                    }`}
                  >
                    Tidak
                  </button>
                </div>
              </div>
            );
          })}

          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            disabled={!allAnswered}
            icon={<CheckCircle2 className="w-6 h-6" />}
            onClick={handleSubmit}
          >
            {allAnswered ? 'Lihat Hasil Skrining' : 'Jawab Semua 4 Pertanyaan Dulu'}
          </AccessibleButton>
        </div>
      )}
    </div>
  );
}
