import { useEffect, useRef, useState } from 'react';
import { CheckCircle2, Pill, Plus, RotateCcw, Trash2 } from 'lucide-react';
import { MedicationItemSchema, type MedicationItem } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface MedicationTrackerPanelProps {
  isEkstra: boolean;
  medications: readonly MedicationItem[];
  onSetTaken: (id: string, taken: boolean) => void;
  onAddMedication: (payload: {
    namaObat: string;
    dosis: string;
    jadwal: MedicationItem['jadwal'];
  }) => void;
  onRemoveMedication: (id: string) => void;
  onConfirmCue: () => void;
}

const SCHEDULES: readonly MedicationItem['jadwal'][] = ['Pagi', 'Siang', 'Malam'];

export function MedicationTrackerPanel({
  isEkstra,
  medications,
  onSetTaken,
  onAddMedication,
  onRemoveMedication,
  onConfirmCue,
}: MedicationTrackerPanelProps) {
  const [undoItem, setUndoItem] = useState<{ id: string; namaObat: string } | null>(null);
  const [formOpen, setFormOpen] = useState(false);
  const [namaObat, setNamaObat] = useState('');
  const [dosis, setDosis] = useState('');
  const [jadwal, setJadwal] = useState<MedicationItem['jadwal']>('Pagi');
  const [formError, setFormError] = useState<string | null>(null);
  const undoTimerRef = useRef<number | null>(null);

  useEffect(() => {
    return () => {
      if (undoTimerRef.current !== null) {
        window.clearTimeout(undoTimerRef.current);
      }
    };
  }, []);

  const bodySize = isEkstra ? 'text-[19px]' : 'text-[17px]';
  const pendingCount = medications.filter((m) => !m.sudahDiminum).length;
  const inputClass =
    'w-full min-h-[54px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] px-4 py-2.5 text-[18px] font-bold text-[#0F172A] focus:border-[#0A56B3] focus:outline-none';

  const handleMarkTaken = (med: MedicationItem) => {
    const nextTaken = !med.sudahDiminum;
    onSetTaken(med.id, nextTaken);
    onConfirmCue();

    if (undoTimerRef.current !== null) {
      window.clearTimeout(undoTimerRef.current);
    }

    if (nextTaken) {
      setUndoItem({ id: med.id, namaObat: med.namaObat });
      undoTimerRef.current = window.setTimeout(() => {
        setUndoItem(null);
      }, 6000);
    } else {
      setUndoItem(null);
    }
  };

  const handleAdd = () => {
    const parsed = MedicationItemSchema.safeParse({
      id: 'temp',
      namaObat: namaObat.trim(),
      dosis: dosis.trim(),
      jadwal,
      sudahDiminum: false,
    });
    if (!parsed.success) {
      setFormError(parsed.error.issues[0]?.message ?? 'Lengkapi nama obat dan dosisnya.');
      return;
    }
    onAddMedication({
      namaObat: parsed.data.namaObat,
      dosis: parsed.data.dosis,
      jadwal: parsed.data.jadwal,
    });
    setNamaObat('');
    setDosis('');
    setJadwal('Pagi');
    setFormError(null);
    setFormOpen(false);
  };

  return (
    <div className="space-y-4" role="region" aria-label="Pengingat Minum Obat Harian">
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
        <div className="flex items-center justify-between gap-2">
          <StatusBadge
            tone={pendingCount === 0 ? 'aktif' : 'peringatan'}
            label={
              pendingCount === 0
                ? 'SEMUA OBAT SUDAH DIMINUM'
                : `${String(pendingCount)} OBAT BELUM DIMINUM`
            }
            isEkstra={isEkstra}
          />
          {!formOpen ? (
            <button
              type="button"
              onClick={() => {
                setFormOpen(true);
              }}
              className="min-h-[48px] px-3 py-2 rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[15px] flex items-center gap-1 cursor-pointer"
            >
              <Plus className="w-5 h-5" aria-hidden="true" />
              <span>Tambah</span>
            </button>
          ) : null}
        </div>
        <p className="text-[16px] text-[#334155]">
          Ketuk tombol hijau setelah Anda minum obat. Jika salah tekan, tekan{' '}
          <strong>Batalkan</strong>.
        </p>
      </div>

      {undoItem ? (
        <div
          role="status"
          className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 flex items-center justify-between gap-3"
        >
          <p className="text-[16px] font-extrabold text-[#03543F]">
            {undoItem.namaObat} dicatat sudah diminum.
          </p>
          <button
            type="button"
            onClick={() => {
              onSetTaken(undoItem.id, false);
              setUndoItem(null);
            }}
            className="min-h-[48px] px-3.5 py-2 rounded-xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[#0F172A] font-extrabold text-[15px] flex items-center gap-1.5 shrink-0 cursor-pointer"
          >
            <RotateCcw className="w-4 h-4" aria-hidden="true" />
            <span>Batalkan</span>
          </button>
        </div>
      ) : null}

      {formOpen ? (
        <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-4 space-y-3">
          <h3 className="text-[19px] font-extrabold text-[#0F172A]">Tambah Pengingat Obat</h3>
          {formError ? (
            <p role="alert" className="rounded-xl bg-[#FEF2F2] border-2 border-[#991B1B] p-3 text-[#991B1B] font-bold text-[15px]">
              {formError}
            </p>
          ) : null}
          <label className="block space-y-1">
            <span className="block text-[16px] font-extrabold text-[#0F172A]">Nama Obat</span>
            <input
              type="text"
              value={namaObat}
              onChange={(e) => {
                setNamaObat(e.target.value);
                setFormError(null);
              }}
              placeholder="Contoh: Obat Kolesterol"
              className={inputClass}
            />
          </label>
          <label className="block space-y-1">
            <span className="block text-[16px] font-extrabold text-[#0F172A]">Aturan Pakai</span>
            <input
              type="text"
              value={dosis}
              onChange={(e) => {
                setDosis(e.target.value);
                setFormError(null);
              }}
              placeholder="Contoh: 1 Tablet sesudah makan"
              className={inputClass}
            />
          </label>
          <div className="grid grid-cols-3 gap-2">
            {SCHEDULES.map((slot) => (
              <button
                key={slot}
                type="button"
                aria-pressed={jadwal === slot}
                onClick={() => {
                  setJadwal(slot);
                }}
                className={`min-h-[48px] rounded-xl border-2 font-extrabold text-[16px] cursor-pointer ${
                  jadwal === slot
                    ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                    : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                }`}
              >
                {slot}
              </button>
            ))}
          </div>
          <div className="space-y-2.5 pt-1">
            <AccessibleButton variant="primary" size="lg" isEkstra={isEkstra} onClick={handleAdd}>
              Simpan Pengingat Obat
            </AccessibleButton>
            <AccessibleButton
              variant="secondary"
              size="lg"
              isEkstra={isEkstra}
              onClick={() => {
                setFormOpen(false);
                setFormError(null);
              }}
            >
              Batal
            </AccessibleButton>
          </div>
        </div>
      ) : null}

      <div className="space-y-3">
        {medications.map((med) => (
          <div
            key={med.id}
            className={`rounded-3xl border-2 p-4 space-y-3 ${
              med.sudahDiminum
                ? 'bg-[#ECFDF5] border-[#03543F]'
                : 'bg-[#FFFFFF] border-[#CBD5E1]'
            }`}
          >
            <div className="flex items-start justify-between gap-2">
              <div className="flex items-start gap-2.5">
                <Pill
                  className={`w-6 h-6 shrink-0 mt-1 ${
                    med.sudahDiminum ? 'text-[#03543F]' : 'text-[#92400E]'
                  }`}
                  aria-hidden="true"
                />
                <div>
                  <span
                    className={`inline-block px-2.5 py-0.5 rounded-lg bg-[#FFFBEB] border border-[#92400E] text-[#92400E] font-extrabold mb-1 ${
                      isEkstra ? 'text-[16px]' : 'text-[15px]'
                    }`}
                  >
                    Jadwal: {med.jadwal}
                  </span>
                  <h3 className={`${bodySize} font-extrabold text-[#0F172A]`}>{med.namaObat}</h3>
                  <p className="text-[16px] text-[#334155] font-semibold">{med.dosis}</p>
                </div>
              </div>
              <button
                type="button"
                aria-label={`Hapus pengingat ${med.namaObat}`}
                onClick={() => {
                  onRemoveMedication(med.id);
                }}
                className="min-h-[56px] min-w-[56px] rounded-xl border-2 border-[#CBD5E1] bg-[#FFFFFF] text-[#B91C1C] flex items-center justify-center shrink-0 cursor-pointer hover:bg-[#FEF2F2]"
              >
                <Trash2 className="w-6 h-6" aria-hidden="true" />
              </button>
            </div>

            <AccessibleButton
              variant={med.sudahDiminum ? 'secondary' : 'primary'}
              size="lg"
              isEkstra={isEkstra}
              icon={<CheckCircle2 className="w-6 h-6" />}
              onClick={() => {
                handleMarkTaken(med);
              }}
            >
              {med.sudahDiminum ? 'Sudah Diminum (Ketuk Ubah)' : 'Tandai Sudah Minum'}
            </AccessibleButton>
          </div>
        ))}
      </div>
    </div>
  );
}
