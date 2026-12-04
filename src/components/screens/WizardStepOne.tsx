import { useState } from 'react';
import { ArrowRight, CalendarDays, CheckCircle2, Users } from 'lucide-react';
import { SYMPTOM_CHIPS } from '../../data/mockPatientData.ts';
import type { useQueueBooking } from '../../hooks/useQueueBooking.ts';
import type { FacilityOption, Patient } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { WideDatePicker } from './WideDatePicker.tsx';

interface WizardStepOneProps {
  isEkstra: boolean;
  familyMembers: readonly Patient[];
  facilityOptions: readonly FacilityOption[];
  booking: ReturnType<typeof useQueueBooking>;
  onNext: () => void;
}

export function WizardStepOne({
  isEkstra,
  familyMembers,
  facilityOptions,
  booking,
  onNext,
}: WizardStepOneProps) {
  const [showFamilyPicker, setShowFamilyPicker] = useState(false);
  const [showWideCalendar, setShowWideCalendar] = useState(false);
  const [weekOffset, setWeekOffset] = useState(0);

  const {
    draft,
    selectedPatient,
    selectedFacility,
    dayOptions,
    selectedDay,
    selectPatient,
    selectFacility,
    selectDay,
    selectSession,
    selectSymptom,
  } = booking;

  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';
  const headingSize = isEkstra ? 'text-[21px]' : 'text-[18px]';
  const closedDay = dayOptions.find((day) => !day.tersedia);
  const isCustomDate = !dayOptions.some((day) => day.id === draft.dayId);

  return (
    <div className="space-y-4 pb-2">
      {/* Smart Default Patient Block — saves vertical scroll */}
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
        <div className="flex items-center justify-between gap-2">
          <div className="min-w-0">
            <p className="text-[14px] font-bold text-[#334155]">1. Pasien yang Berobat:</p>
            <p className={`${bodySize} font-extrabold text-[#0F172A] break-words`}>
              {selectedPatient.sapaan}
            </p>
          </div>
          {familyMembers.length > 1 ? (
            <button
              type="button"
              onClick={() => {
                setShowFamilyPicker((prev) => !prev);
              }}
              className="min-h-[52px] px-3.5 py-2 rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[15px] flex items-center gap-1.5 shrink-0 cursor-pointer"
            >
              <Users className="w-5 h-5" aria-hidden="true" />
              <span>{showFamilyPicker ? 'Tutup' : 'Ganti'}</span>
            </button>
          ) : null}
        </div>

        {showFamilyPicker && familyMembers.length > 1 ? (
          <div className="space-y-2 pt-1">
            {familyMembers.map((member) => {
              const chosen = member.id === draft.pasienId;
              return (
                <button
                  key={member.id}
                  type="button"
                  onClick={() => {
                    selectPatient(member.id);
                    setShowFamilyPicker(false);
                  }}
                  aria-pressed={chosen}
                  className={`w-full min-h-[56px] rounded-2xl border-2 p-3 text-left flex items-center justify-between gap-2 cursor-pointer ${
                    chosen
                      ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0F172A]'
                      : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
                  }`}
                >
                  <div>
                    <p className={`${bodySize} font-extrabold`}>{member.sapaan}</p>
                    <p className="text-[14px] font-semibold text-[#334155] tabular-nums">
                      Kartu: {member.nomorKartu}
                    </p>
                  </div>
                  {chosen ? (
                    <CheckCircle2 className="w-6 h-6 text-[#0A56B3] shrink-0" aria-hidden="true" />
                  ) : null}
                </button>
              );
            })}
          </div>
        ) : null}
      </div>

      {/* Facility Selector */}
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
        <h2 className={`${headingSize} font-extrabold text-[#0F172A]`}>
          2. Mau Berobat ke Mana?
        </h2>
        <div className="space-y-3">
          {facilityOptions.map((fac) => {
            const chosen = fac.id === draft.facilityId;
            return (
              <button
                key={fac.id}
                type="button"
                onClick={() => {
                  selectFacility(fac.id);
                }}
                aria-pressed={chosen}
                className={`w-full min-h-[80px] rounded-2xl border-2 p-4 text-left space-y-1 cursor-pointer ${
                  chosen
                    ? 'bg-[#EFF6FF] border-[#0A56B3] ring-2 ring-[#0A56B3]'
                    : 'bg-[#F8FAFC] border-[#CBD5E1]'
                }`}
              >
                <div className="flex items-start justify-between gap-2">
                  <span className={`${bodySize} font-extrabold text-[#0F172A]`}>
                    {fac.judulSederhana}
                  </span>
                  {chosen ? (
                    <CheckCircle2 className="w-7 h-7 text-[#0A56B3] shrink-0" aria-hidden="true" />
                  ) : null}
                </div>
                <p className="text-[17px] font-bold text-[#0A56B3]">{fac.namaFasilitas}</p>
                <p className="text-[15px] font-medium text-[#334155]">{fac.namaPoli}</p>
                {fac.berlakuSampai ? (
                  <p className="text-[15px] font-bold text-[#03543F]">
                    Rujukan aktif s/d {fac.berlakuSampai}
                  </p>
                ) : null}
              </button>
            );
          })}
        </div>
      </div>

      {/* Progressive Day & Session Picker */}
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-4">
        <h2 className={`${headingSize} font-extrabold text-[#0F172A]`}>3. Pilih Hari &amp; Jam</h2>

        {showWideCalendar ? (
          <WideDatePicker
            isEkstra={isEkstra}
            selectedDayId={draft.dayId}
            weekOffset={weekOffset}
            onChangeWeek={setWeekOffset}
            onSelectDay={selectDay}
            onClose={() => {
              setShowWideCalendar(false);
            }}
          />
        ) : (
          <div className="space-y-2.5">
            {closedDay?.alasanTutup ? (
              <div className="rounded-2xl bg-[#FFFBEB] border-2 border-[#92400E] p-3.5">
                <p className="text-[16px] font-bold text-[#92400E] leading-snug">
                  {closedDay.alasanTutup}
                </p>
              </div>
            ) : null}

            {isCustomDate ? (
              <div className="rounded-2xl bg-[#0A56B3] border-2 border-[#08428A] text-white px-4 py-3 flex items-center justify-between gap-2">
                <div>
                  <span className="block text-[14px] font-bold text-white/90">
                    Tanggal Kontrol Dipilih:
                  </span>
                  <span className={`block ${bodySize} font-extrabold`}>
                    {selectedDay.tanggalLengkap}
                  </span>
                </div>
                <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" />
              </div>
            ) : null}

            {dayOptions.map((day) => {
              const chosen = day.id === draft.dayId;
              return (
                <button
                  key={day.id}
                  type="button"
                  disabled={!day.tersedia}
                  onClick={() => {
                    selectDay(day.id);
                  }}
                  aria-pressed={chosen}
                  className={`w-full min-h-[58px] rounded-2xl border-2 px-4 py-3 text-left flex items-center justify-between gap-3 ${
                    !day.tersedia
                      ? 'bg-[#FEF2F2] border-[#FCA5A5] text-[#991B1B] opacity-80 cursor-not-allowed'
                      : chosen
                        ? 'bg-[#0A56B3] border-[#08428A] text-white cursor-pointer'
                        : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A] cursor-pointer'
                  }`}
                >
                  <div>
                    <span className={`block ${bodySize} font-extrabold`}>{day.label}</span>
                    <span
                      className={`block text-[15px] ${
                        chosen ? 'text-white/95' : 'text-[#334155]'
                      }`}
                    >
                      {day.tanggalLengkap}
                    </span>
                  </div>
                  {chosen ? <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" /> : null}
                </button>
              );
            })}

            <AccessibleButton
              variant="secondary"
              size="lg"
              isEkstra={isEkstra}
              icon={<CalendarDays className="w-6 h-6 text-[#0A56B3]" />}
              onClick={() => {
                setShowWideCalendar(true);
              }}
            >
              Pilih Tanggal Lain (Minggu Depan)
            </AccessibleButton>
          </div>
        )}

        <div className="space-y-2 pt-1">
          <p className="text-[16px] font-extrabold text-[#0F172A]">Pilih Jam Kedatangan:</p>
          <div className="grid grid-cols-1 gap-2.5">
            {(selectedFacility?.jamBuka ?? []).map((slot) => {
              const chosen = slot === draft.sesiJam;
              return (
                <button
                  key={slot}
                  type="button"
                  onClick={() => {
                    selectSession(slot);
                  }}
                  aria-pressed={chosen}
                  className={`min-h-[56px] rounded-2xl border-2 px-4 py-3 font-extrabold text-left flex items-center justify-between cursor-pointer ${
                    chosen
                      ? 'bg-[#0A56B3] text-white border-[#08428A]'
                      : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                  } ${bodySize}`}
                >
                  <span>{slot}</span>
                  {chosen ? <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" /> : null}
                </button>
              );
            })}
          </div>
        </div>

        <div className="space-y-2 pt-1">
          <p className="text-[16px] font-extrabold text-[#0F172A]">
            Keperluan / Keluhan (Ketuk 1 Pilihan):
          </p>
          <div className="grid grid-cols-1 gap-2">
            {SYMPTOM_CHIPS.map((chip) => {
              const chosen = chip === draft.keluhan;
              return (
                <button
                  key={chip}
                  type="button"
                  onClick={() => {
                    selectSymptom(chip);
                  }}
                  aria-pressed={chosen}
                  className={`min-h-[56px] rounded-2xl border-2 px-4 py-2.5 text-left font-bold flex items-center justify-between cursor-pointer ${
                    chosen
                      ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0A56B3]'
                      : 'bg-[#FFFFFF] border-[#CBD5E1] text-[#0F172A]'
                  } ${isEkstra ? 'text-[19px]' : 'text-[17px]'}`}
                >
                  <span>{chip}</span>
                  {chosen ? <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" /> : null}
                </button>
              );
            })}
          </div>
        </div>
      </div>

      {/* Sticky Bottom CTA so Next action is never lost off-screen */}
      <div className="sticky bottom-0 z-10 -mx-4 px-4 pt-3 pb-1 bg-[#F8FAFC]/95 border-t-2 border-[#CBD5E1]">
        <AccessibleButton
          variant="primary"
          size="xl"
          isEkstra={isEkstra}
          icon={<ArrowRight className="w-7 h-7" />}
          onClick={onNext}
        >
          Lanjut Periksa Ringkasan
        </AccessibleButton>
      </div>
    </div>
  );
}
