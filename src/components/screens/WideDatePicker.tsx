import { ArrowLeft, ArrowRight, CheckCircle2 } from 'lucide-react';
import {
  MAX_WEEK_OFFSET,
  WEEK_LABELS,
  buildWeekDateOptions,
} from '../../data/mockPatientData.ts';

interface WideDatePickerProps {
  isEkstra: boolean;
  selectedDayId: string;
  weekOffset: number;
  onChangeWeek: (nextOffset: number) => void;
  onSelectDay: (dayId: string) => void;
  onClose: () => void;
}

export function WideDatePicker({
  isEkstra,
  selectedDayId,
  weekOffset,
  onChangeWeek,
  onSelectDay,
  onClose,
}: WideDatePickerProps) {
  const weekDays = buildWeekDateOptions(weekOffset);
  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';

  return (
    <div className="space-y-3 pt-1" role="region" aria-label="Pilih Tanggal Kontrol Lain">
      <div className="flex items-center justify-between gap-2">
        <button
          type="button"
          onClick={onClose}
          className="min-h-[52px] px-3.5 py-2 rounded-xl border-2 border-[#0F172A] bg-white text-[#0F172A] font-extrabold text-[15px] flex items-center gap-1.5 cursor-pointer"
        >
          <ArrowLeft className="w-5 h-5" aria-hidden="true" />
          <span>Pilihan Cepat</span>
        </button>
        <span className="text-[15px] font-extrabold text-[#0A4D8C]">
          {WEEK_LABELS[weekOffset]}
        </span>
      </div>

      {/* Week Stepper with Large 56px Touch Targets */}
      <div className="grid grid-cols-2 gap-2.5">
        <button
          type="button"
          disabled={weekOffset <= 0}
          onClick={() => {
            onChangeWeek(Math.max(0, weekOffset - 1));
          }}
          className={`min-h-[56px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[15px] flex items-center justify-center gap-1.5 ${
            weekOffset <= 0
              ? 'border-[#CBD5E1] bg-[#F1F5F9] text-[#64748B] cursor-not-allowed'
              : 'border-[#0F172A] bg-white text-[#0F172A] cursor-pointer hover:bg-[#F1F5F9]'
          }`}
        >
          <ArrowLeft className="w-5 h-5 shrink-0" aria-hidden="true" />
          <span>Minggu Sebelumnya</span>
        </button>

        <button
          type="button"
          disabled={weekOffset >= MAX_WEEK_OFFSET}
          onClick={() => {
            onChangeWeek(Math.min(MAX_WEEK_OFFSET, weekOffset + 1));
          }}
          className={`min-h-[56px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[15px] flex items-center justify-center gap-1.5 ${
            weekOffset >= MAX_WEEK_OFFSET
              ? 'border-[#CBD5E1] bg-[#F1F5F9] text-[#64748B] cursor-not-allowed'
              : 'border-[#0A4D8C] bg-[#EFF6FF] text-[#0A4D8C] cursor-pointer hover:bg-[#DBEAFE]'
          }`}
        >
          <span>Minggu Depan</span>
          <ArrowRight className="w-5 h-5 shrink-0" aria-hidden="true" />
        </button>
      </div>

      {/* Wide Single-Column Date Cards (zero cramped 7-column squares) */}
      <div className="space-y-2.5">
        {weekDays.map((day) => {
          const chosen = day.id === selectedDayId;
          return (
            <button
              key={day.id}
              type="button"
              disabled={!day.tersedia}
              onClick={() => {
                onSelectDay(day.id);
                onClose();
              }}
              aria-pressed={chosen}
              className={`w-full min-h-[60px] rounded-2xl border-2 px-4 py-3 text-left flex items-center justify-between gap-3 ${
                !day.tersedia
                  ? 'bg-[#FEF2F2] border-[#FCA5A5] text-[#991B1B] opacity-80 cursor-not-allowed'
                  : chosen
                    ? 'bg-[#0A4D8C] border-[#073766] text-white cursor-pointer'
                    : 'bg-[#FAF9F2] border-[#0F172A] text-[#0F172A] cursor-pointer hover:bg-[#E2E8F0]'
              }`}
            >
              <div>
                <span className={`block ${bodySize} font-extrabold`}>{day.label}</span>
                <span
                  className={`block text-[15px] ${
                    chosen ? 'text-white/90' : !day.tersedia ? 'text-[#991B1B]' : 'text-[#03543F] font-bold'
                  }`}
                >
                  {day.alasanTutup ?? 'Jadwal Praktik Buka'}
                </span>
              </div>
              {chosen ? <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" /> : null}
            </button>
          );
        })}
      </div>
    </div>
  );
}
