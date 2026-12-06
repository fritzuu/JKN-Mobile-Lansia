import { useState } from 'react';
import {
  AlertTriangle,
  ArrowLeft,
  Building2,
  CalendarDays,
  CheckCircle2,
  Edit3,
  ShieldCheck,
  Stethoscope,
  Sun,
  Sunrise,
  Users,
} from 'lucide-react';
import {
  BRANCH_OFFICE_CHOICES,
  FKTP_POLI_OPTIONS,
  FKTP_SCHEDULE_OPTIONS,
  SYMPTOM_CHIPS,
  buildDayOptions,
  dayIdFromIsoDate,
  findDayOptionById,
  getFktpDoctorsFor,
  remainingReferralDays,
} from '../../data/mockPatientData.ts';
import type { useQueueBooking } from '../../hooks/useQueueBooking.ts';
import {
  validateFktpComplaint,
  type FollowUpSchedule,
  type Patient,
  type QueueFlowType,
  type QueueTicket,
  type ReferralRecord,
  type VoicePrompt,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';
import { QueueTypeSelector } from './QueueTypeSelector.tsx';
import { WideDatePicker } from './WideDatePicker.tsx';

interface QueueWizardScreenProps {
  isEkstra: boolean;
  isCustomAccount: boolean;
  activeProfile: Patient;
  familyMembers: readonly Patient[];
  activeFlow: QueueFlowType | null;
  activeReferralFor: (patientId: string) => ReferralRecord | null;
  activeFollowUpFor: (patientId: string) => FollowUpSchedule | null;
  booking: ReturnType<typeof useQueueBooking>;
  onSelectFlow: (flow: QueueFlowType | null) => void;
  onConsumeFollowUp: (followUpId: string) => void;
  onTicketBooked?: (ticket: QueueTicket, followUpId?: string) => void;
  onComplete: () => void;
  onCancelWizard: () => void;
  onSpeak: (prompt: VoicePrompt) => void;
}

function describeScheduleDetail(slotLabel: string): string {
  const lower = slotLabel.toLowerCase();
  if (lower.includes('siang') || lower.includes('13:00') || lower.includes('13:30')) {
    return 'Loket pendaftaran siang dibuka mulai 12:30 WIB • Datang 20 menit lebih awal';
  }
  if (lower.includes('sore') || lower.includes('16:00')) {
    return 'Loket sore dibuka mulai 15:30 WIB • Datang 20 menit lebih awal';
  }
  return 'Loket pagi dibuka mulai 07:30 WIB • Datang 20 menit lebih awal';
}

export function QueueWizardScreen({
  isEkstra,
  activeProfile,
  familyMembers,
  activeFlow,
  activeReferralFor,
  activeFollowUpFor,
  booking,
  onSelectFlow,
  onConsumeFollowUp,
  onTicketBooked,
  onComplete,
  onCancelWizard,
  onSpeak,
}: QueueWizardScreenProps) {
  const [selectedPatientId, setSelectedPatientId] = useState(activeProfile.id);
  const [showFamilyPicker, setShowFamilyPicker] = useState(false);
  const [showFktpCustomize, setShowFktpCustomize] = useState(false);
  const [showBranchCustomize, setShowBranchCustomize] = useState(false);

  // FKTP state
  const [selectedPoli, setSelectedPoli] = useState<string>(
    FKTP_POLI_OPTIONS[0] ?? 'Poli Umum',
  );
  const [selectedDoctor, setSelectedDoctor] = useState<string>(
    getFktpDoctorsFor(activeProfile.faskesPertama, FKTP_POLI_OPTIONS[0] ?? 'Poli Umum')[0] ??
      'dr. Salman Al Faris',
  );
  const [fktpDayId, setFktpDayId] = useState('besok');
  const [fktpSchedule, setFktpSchedule] = useState<string>(
    FKTP_SCHEDULE_OPTIONS[0] ?? 'Pagi (08:00 - 11:30 WIB)',
  );
  const [complaint, setComplaint] = useState<string>(
    SYMPTOM_CHIPS[0] ?? 'Tremor di tangan / kesemutan',
  );
  const [complaintError, setComplaintError] = useState<string | null>(null);

  // Date picker helper state
  const [showWideCalendar, setShowWideCalendar] = useState(false);
  const [weekOffset, setWeekOffset] = useState(0);

  // FKRTL state
  const [fkrtlDayId, setFkrtlDayId] = useState<string | null>(null);
  const [fkrtlSession, setFkrtlSession] = useState<string | null>(null);

  // Branch state
  const [branchId, setBranchId] = useState<string>(
    BRANCH_OFFICE_CHOICES[0]?.id ?? 'kc-surakarta',
  );
  const [branchService, setBranchService] = useState<string>(
    BRANCH_OFFICE_CHOICES[0]?.layanan[0] ?? 'Perubahan Data & Pindah Faskes',
  );
  const [branchDayId, setBranchDayId] = useState('besok');
  const [branchSession, setBranchSession] = useState<string>(
    BRANCH_OFFICE_CHOICES[0]?.jamBuka[0] ?? 'Pagi (08:00 - 11:30 WIB)',
  );

  const selectedPatient =
    familyMembers.find((m) => m.id === selectedPatientId) ?? activeProfile;
  const activeReferral = activeReferralFor(selectedPatient.id);
  const activeFollowUp = activeFollowUpFor(selectedPatient.id);
  const titleSize = isEkstra ? 'text-[23px]' : 'text-[20px]';
  const bodySize = isEkstra ? 'text-[18px]' : 'text-[16px]';

  const quickDays = buildDayOptions(false);

  const switchFlow = (nextFlow: QueueFlowType | null) => {
    setShowWideCalendar(false);
    setShowFktpCustomize(false);
    setShowBranchCustomize(false);
    setShowFamilyPicker(false);
    onSelectFlow(nextFlow);
  };

  const renderFamilySelectorList = (onPicked?: (member: Patient) => void) => (
    <div className="space-y-2">
      {familyMembers.map((member) => {
        const chosen = member.id === selectedPatient.id;
        return (
          <button
            key={member.id}
            type="button"
            onClick={() => {
              setSelectedPatientId(member.id);
              onPicked?.(member);
              setShowFamilyPicker(false);
            }}
            className={`w-full min-h-[54px] rounded-2xl border-2 p-3 text-left flex items-center justify-between gap-2 cursor-pointer ${
              chosen ? 'bg-[#EFF6FF] border-[#0A56B3]' : 'bg-[#F8FAFC] border-[#CBD5E1]'
            }`}
          >
            <div>
              <p className="font-extrabold text-[16px]">{member.nama}</p>
              <p className="text-[14px] text-[#334155]">
                {member.sapaan} • Kartu: {member.nomorKartu}
              </p>
            </div>
            {chosen ? (
              <CheckCircle2 className="w-6 h-6 text-[#0A56B3]" aria-hidden="true" />
            ) : null}
          </button>
        );
      })}
    </div>
  );

  const renderDatePickerBlock = (
    currentDayId: string,
    onSelectDay: (id: string) => void,
  ) => {
    const isCustom = !quickDays.some((d) => d.id === currentDayId);
    const resolved = findDayOptionById(currentDayId, false);
    if (showWideCalendar) {
      return (
        <WideDatePicker
          isEkstra={isEkstra}
          selectedDayId={currentDayId}
          weekOffset={weekOffset}
          onChangeWeek={setWeekOffset}
          onSelectDay={onSelectDay}
          onClose={() => {
            setShowWideCalendar(false);
          }}
        />
      );
    }

    return (
      <div className="space-y-2.5">
        {isCustom ? (
          <div className="rounded-2xl bg-[#0A56B3] border-2 border-[#08428A] text-white px-4 py-3 flex items-center justify-between gap-2">
            <div>
              <span className="block text-[13px] font-bold text-white/90">
                Tanggal Kontrol Dipilih:
              </span>
              <span className="block text-[17px] font-extrabold">
                {resolved.tanggalLengkap}
              </span>
            </div>
            <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" />
          </div>
        ) : null}

        <div className="grid grid-cols-2 gap-2.5">
          {quickDays.map((day) => {
            const chosen = day.id === currentDayId;
            return (
              <button
                key={day.id}
                type="button"
                onClick={() => {
                  onSelectDay(day.id);
                }}
                aria-pressed={chosen}
                className={`min-h-[58px] rounded-2xl border-2 px-3 py-2.5 text-left flex items-center justify-between gap-1.5 cursor-pointer ${
                  chosen
                    ? 'bg-[#0A56B3] border-[#08428A] text-white'
                    : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
                }`}
              >
                <div className="min-w-0">
                  <span className="block font-extrabold text-[15px] leading-tight">
                    {day.label}
                  </span>
                  <span
                    className={`block text-[13px] leading-tight mt-0.5 ${
                      chosen ? 'text-white/90' : 'text-[#334155]'
                    }`}
                  >
                    {day.tanggalLengkap}
                  </span>
                </div>
                {chosen ? <CheckCircle2 className="w-5 h-5 shrink-0" aria-hidden="true" /> : null}
              </button>
            );
          })}
        </div>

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
    );
  };

  const renderScheduleSlotButtons = (
    options: readonly string[],
    selectedValue: string,
    onSelect: (slot: string) => void,
  ) => (
    <div className="space-y-2">
      {options.map((slot) => {
        const chosen = slot === selectedValue;
        const isMorning =
          !slot.toLowerCase().includes('siang') && !slot.toLowerCase().includes('sore');
        return (
          <button
            key={slot}
            type="button"
            onClick={() => {
              onSelect(slot);
            }}
            aria-pressed={chosen}
            className={`w-full min-h-[62px] rounded-2xl border-2 px-3.5 py-2.5 text-left flex items-center gap-3 cursor-pointer ${
              chosen
                ? 'bg-[#0A56B3] text-white border-[#08428A]'
                : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
            }`}
          >
            <span
              className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${
                chosen
                  ? 'bg-white/20 text-white'
                  : isMorning
                    ? 'bg-[#FFFBEB] text-[#B45309] border border-[#F59E0B]'
                    : 'bg-[#EFF6FF] text-[#0A56B3] border border-[#93C5FD]'
              }`}
            >
              {isMorning ? (
                <Sunrise className="w-5 h-5" aria-hidden="true" />
              ) : (
                <Sun className="w-5 h-5" aria-hidden="true" />
              )}
            </span>
            <span className="min-w-0 flex-1">
              <span className="block font-extrabold text-[16px] tabular-nums">{slot}</span>
              <span
                className={`block text-[13px] font-semibold ${
                  chosen ? 'text-white/90' : 'text-[#334155]'
                }`}
              >
                {describeScheduleDetail(slot)}
              </span>
            </span>
            {chosen ? <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" /> : null}
          </button>
        );
      })}
    </div>
  );

  const handleSubmitFktp = () => {
    const check = validateFktpComplaint(complaint);
    if (!check.isValid) {
      setComplaintError(check.errorMessage ?? 'Tuliskan keluhan medis nyata.');
      onSpeak({
        text: check.errorMessage ?? 'Tuliskan keluhan medis nyata yang dirasakan.',
      });
      return;
    }
    const day = findDayOptionById(fktpDayId, false);
    const ticket = booking.bookFktpQueue({
      targetPatient: selectedPatient,
      poli: selectedPoli,
      day,
      sesiJam: fktpSchedule,
      tenagaMedis: selectedDoctor,
      keluhan: complaint.trim(),
    });
    onTicketBooked?.(ticket);
    onSpeak({
      text: `Antrean klinik nomor ${ticket.nomorAntrean} di ${ticket.namaFasilitas} tersimpan.`,
    });
    onComplete();
  };

  return (
    <section aria-label="Pendaftaran Antrean Online" className="space-y-4">
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-2">
        <h1 className={`${titleSize} font-extrabold text-[#0F172A] leading-tight`}>
          {activeFlow === 'fktp'
            ? 'Periksa ke Klinik Saya'
            : activeFlow === 'fkrtl'
              ? 'Lanjut ke Rumah Sakit'
              : activeFlow === 'kantorCabang'
                ? 'Urus Kartu di Kantor BPJS'
                : 'Ambil Antrean'}
        </h1>
        <button
          type="button"
          onClick={() => {
            if (activeFlow !== null) {
              switchFlow(null);
            } else {
              onCancelWizard();
            }
          }}
          className="min-h-[44px] px-3 py-1.5 rounded-xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[#0F172A] font-extrabold text-[14px] flex items-center gap-1.5 shrink-0 cursor-pointer"
        >
          <ArrowLeft className="w-4 h-4" aria-hidden="true" />
          <span>{activeFlow !== null ? 'Ganti Tujuan' : 'Kembali'}</span>
        </button>
      </div>

      {activeFlow === null ? (
        <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4">
          <QueueTypeSelector
            isEkstra={isEkstra}
            activeProfile={activeProfile}
            activeReferral={activeReferralFor(activeProfile.id)}
            activeFollowUp={activeFollowUpFor(activeProfile.id)}
            onSelectFlow={(flow) => {
              switchFlow(flow);
            }}
          />
        </div>
      ) : activeFlow === 'fktp' ? (
        <div className="space-y-4 pb-2">
          {/* 1. Smart Default Card: Patient + Klinik + Poli + Doctor + "Ubah" */}
          <div className="rounded-3xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-4 space-y-3">
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-start gap-3 min-w-0">
                <span className="w-12 h-12 rounded-2xl bg-white border border-[#0A56B3] text-[#0A56B3] flex items-center justify-center shrink-0">
                  <Stethoscope className="w-6 h-6" aria-hidden="true" />
                </span>
                <div className="min-w-0">
                  <p className={`${bodySize} font-extrabold text-[#0F172A] break-words`}>
                    {selectedPatient.nama}
                  </p>
                  <p className="text-[16px] font-extrabold text-[#0A56B3] break-words">
                    {selectedPatient.faskesPertama}
                  </p>
                  <p className="text-[14px] font-semibold text-[#334155]">
                    {selectedPoli} • {selectedDoctor}
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => {
                  setShowFktpCustomize((prev) => !prev);
                }}
                className="min-h-[42px] px-3 py-1.5 rounded-xl border-2 border-[#0F172A] bg-white text-[#0F172A] font-extrabold text-[14px] inline-flex items-center gap-1.5 shrink-0 cursor-pointer"
              >
                <Edit3 className="w-4 h-4" aria-hidden="true" />
                <span>{showFktpCustomize ? 'Selesai' : 'Ubah'}</span>
              </button>
            </div>

            {showFktpCustomize ? (
              <div className="space-y-3 pt-2 border-t border-[#BFDBFE]">
                {familyMembers.length > 1 ? (
                  <div className="space-y-1.5">
                    <p className="text-[14px] font-bold text-[#334155]">
                      Pilih Peserta (Kartu Keluarga):
                    </p>
                    {renderFamilySelectorList((member) => {
                      const docs = getFktpDoctorsFor(member.faskesPertama, selectedPoli);
                      if (!docs.includes(selectedDoctor)) {
                        setSelectedDoctor(docs[0] ?? 'dr. Salman Al Faris');
                      }
                    })}
                  </div>
                ) : null}

                <div className="space-y-1.5">
                  <p className="text-[14px] font-bold text-[#334155]">Bagian Pemeriksaan:</p>
                  <div className="space-y-1.5">
                    {FKTP_POLI_OPTIONS.map((poli) => {
                      const chosen = poli === selectedPoli;
                      return (
                        <button
                          key={poli}
                          type="button"
                          onClick={() => {
                            setSelectedPoli(poli);
                            const docs = getFktpDoctorsFor(selectedPatient.faskesPertama, poli);
                            if (!docs.includes(selectedDoctor)) {
                              setSelectedDoctor(docs[0] ?? 'dr. Salman Al Faris');
                            }
                          }}
                          aria-pressed={chosen}
                          className={`w-full min-h-[48px] rounded-2xl border-2 px-3.5 py-2 text-left font-extrabold text-[15px] cursor-pointer ${
                            chosen
                              ? 'bg-[#0A56B3] text-white border-[#08428A]'
                              : 'bg-white text-[#0F172A] border-[#CBD5E1]'
                          }`}
                        >
                          {poli}
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div className="space-y-1.5">
                  <p className="text-[14px] font-bold text-[#334155]">Pilih Dokter:</p>
                  <div className="space-y-1.5">
                    {getFktpDoctorsFor(selectedPatient.faskesPertama, selectedPoli).map(
                      (doc) => {
                        const chosen = doc === selectedDoctor;
                        return (
                          <button
                            key={doc}
                            type="button"
                            onClick={() => {
                              setSelectedDoctor(doc);
                            }}
                            aria-pressed={chosen}
                            className={`w-full min-h-[48px] rounded-2xl border-2 px-3.5 py-2 text-left font-extrabold text-[15px] cursor-pointer ${
                              chosen
                                ? 'bg-[#0A56B3] text-white border-[#08428A]'
                                : 'bg-white text-[#0F172A] border-[#CBD5E1]'
                            }`}
                          >
                            {doc}
                          </button>
                        );
                      },
                    )}
                  </div>
                </div>
              </div>
            ) : null}
          </div>

          {/* 2. Hari & Detail Jam Kedatangan */}
          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
            <h2 className="text-[18px] font-extrabold text-[#0F172A]">Kapan Datang?</h2>
            {renderDatePickerBlock(fktpDayId, setFktpDayId)}
            <p className="text-[16px] font-extrabold text-[#0F172A] pt-1">
              Jam Kedatangan (Detail Waktu):
            </p>
            {renderScheduleSlotButtons(FKTP_SCHEDULE_OPTIONS, fktpSchedule, setFktpSchedule)}
          </div>

          {/* 3. Keluhan Singkat + Validasi Anti-"Surat Rujukan" */}
          <div
            className={`rounded-3xl bg-[#FFFFFF] border-2 p-4 space-y-3 ${
              complaintError ? 'border-[#B91C1C]' : 'border-[#CBD5E1]'
            }`}
          >
            <h2 className="text-[18px] font-extrabold text-[#0F172A]">Keluhan yang Dirasakan</h2>
            <p className="text-[14px] text-[#334155]">
              Pilih atau tulis keluhan sakit Anda (bukan hanya &quot;minta surat rujukan&quot;).
            </p>
            <div className="flex flex-wrap gap-2">
              {SYMPTOM_CHIPS.map((chip) => (
                <button
                  key={chip}
                  type="button"
                  onClick={() => {
                    setComplaint(chip);
                    setComplaintError(null);
                  }}
                  className={`px-3 py-2 rounded-xl border text-[14px] font-bold cursor-pointer ${
                    complaint.trim() === chip
                      ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0A56B3]'
                      : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
                  }`}
                >
                  {chip}
                </button>
              ))}
            </div>
            <label className="block space-y-1">
              <span className="text-[14px] font-bold text-[#334155]">
                Keluhan Medis Pasien:
              </span>
              <textarea
                rows={2}
                value={complaint}
                onChange={(e) => {
                  const val = e.target.value;
                  setComplaint(val);
                  if (complaintError) {
                    const check = validateFktpComplaint(val);
                    setComplaintError(check.isValid ? null : (check.errorMessage ?? null));
                  }
                }}
                placeholder="Contoh: tremor, tangan kiri lemah, sakit perut"
                className="w-full rounded-2xl border-2 border-[#CBD5E1] p-3 text-[16px]"
              />
            </label>
            {complaintError ? (
              <div
                role="alert"
                className="rounded-2xl bg-[#FEF2F2] border-2 border-[#B91C1C] p-3 flex items-start gap-2 text-[#B91C1C]"
              >
                <AlertTriangle className="w-5 h-5 shrink-0 mt-0.5" aria-hidden="true" />
                <p className="text-[14px] font-extrabold">{complaintError}</p>
              </div>
            ) : null}
          </div>

          <AccessibleButton
            variant="emerald"
            size="xl"
            isEkstra={isEkstra}
            icon={<CheckCircle2 className="w-7 h-7" />}
            onClick={handleSubmitFktp}
          >
            Simpan &amp; Ambil Nomor Antrean
          </AccessibleButton>
        </div>
      ) : activeFlow === 'fkrtl' ? (
        <div className="space-y-4 pb-2">
          {!activeReferral ? (
            <>
              {familyMembers.length > 1 ? (
                <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-2">
                  <div className="flex items-center justify-between gap-2">
                    <p className="font-extrabold text-[16px]">{selectedPatient.nama}</p>
                    <button
                      type="button"
                      onClick={() => {
                        setShowFamilyPicker((prev) => !prev);
                      }}
                      className="min-h-[40px] px-3 py-1 rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[14px] inline-flex items-center gap-1 cursor-pointer"
                    >
                      <Users className="w-4 h-4" aria-hidden="true" />
                      <span>{showFamilyPicker ? 'Tutup' : 'Ganti Anggota'}</span>
                    </button>
                  </div>
                  {showFamilyPicker ? renderFamilySelectorList() : null}
                </div>
              ) : null}
              <div className="rounded-3xl bg-[#FFFBEB] border-2 border-[#B45309] p-5 space-y-3">
                <StatusBadge
                  tone="peringatan"
                  label="BELUM ADA SURAT RUJUKAN AKTIF"
                  isEkstra={isEkstra}
                />
                <p className="text-[17px] font-bold text-[#92400E]">
                  Periksa di Klinik Anda dulu agar dokter memberi surat rujukan ke Rumah Sakit.
                </p>
                <AccessibleButton
                  variant="primary"
                  size="lg"
                  isEkstra={isEkstra}
                  onClick={() => {
                    switchFlow('fktp');
                  }}
                >
                  Daftar ke Klinik Saya
                </AccessibleButton>
              </div>
            </>
          ) : (
            (() => {
              const effDayId =
                fkrtlDayId ??
                (activeFollowUp
                  ? dayIdFromIsoDate(activeFollowUp.tanggalKontrolIso)
                  : dayIdFromIsoDate(activeReferral.rencanaTanggalIso));
              const effSession =
                fkrtlSession ??
                (activeFollowUp ? activeFollowUp.jamKontrol : activeReferral.rencanaJam);
              const sessionChoices = Array.from(
                new Set([
                  activeReferral.rencanaJam,
                  ...(activeFollowUp ? [activeFollowUp.jamKontrol] : []),
                  'Pagi (08:00 - 11:00 WIB)',
                  'Siang (13:00 - 15:00 WIB)',
                ]),
              );

              return (
                <>
                  {activeFollowUp ? (
                    <div className="rounded-3xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 space-y-1.5">
                      <StatusBadge
                        tone="aktif"
                        label="JADWAL KONTROL ULANG OTOMATIS"
                        isEkstra={isEkstra}
                      />
                      <p className="text-[17px] font-extrabold text-[#03543F]">
                        {activeFollowUp.tanggalKontrolLabel} • {activeFollowUp.jamKontrol}
                      </p>
                      <p className="text-[14px] text-[#0F172A]">
                        Catatan dokter: {activeFollowUp.catatanDokter}
                      </p>
                    </div>
                  ) : null}

                  <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-4 space-y-2">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <StatusBadge
                        tone="aktif"
                        label={`RUJUKAN AKTIF • BERLAKU 3 BULAN (SISA ${String(
                          remainingReferralDays(activeReferral),
                        )} HARI)`}
                        isEkstra={isEkstra}
                      />
                      {familyMembers.length > 1 ? (
                        <button
                          type="button"
                          onClick={() => {
                            setShowFamilyPicker((prev) => !prev);
                          }}
                          className="min-h-[38px] px-2.5 py-1 rounded-xl border border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[13px] cursor-pointer"
                        >
                          {showFamilyPicker ? 'Tutup' : 'Ganti Pasien'}
                        </button>
                      ) : null}
                    </div>

                    {showFamilyPicker && familyMembers.length > 1 ? renderFamilySelectorList() : null}

                    <h2 className="text-[20px] font-extrabold text-[#0F172A]">
                      {activeReferral.rumahSakitTujuan}
                    </h2>
                    <p className="text-[16px] font-bold text-[#0A56B3]">
                      {activeReferral.poliSpesialis} • {activeReferral.dokterSpesialis}
                    </p>
                    <p className="text-[14px] text-[#334155]">
                      Pasien: <strong>{selectedPatient.nama}</strong> • No. Rujukan:{' '}
                      <strong>{activeReferral.nomorRujukan}</strong>
                    </p>
                    <p className="text-[14px] font-semibold text-[#03543F]">
                      Rujukan dari {activeReferral.faskesPerujuk} • s/d{' '}
                      {activeReferral.tanggalKedaluwarsaLabel}
                    </p>
                  </div>

                  <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
                    <h2 className="text-[18px] font-extrabold text-[#0F172A]">
                      Tanggal &amp; Jam Kedatangan di RS
                    </h2>
                    {renderDatePickerBlock(effDayId, setFkrtlDayId)}
                    <p className="text-[16px] font-extrabold text-[#0F172A] pt-1">
                      Jam Praktik Spesialis (Detail Waktu):
                    </p>
                    {renderScheduleSlotButtons(sessionChoices, effSession, setFkrtlSession)}
                  </div>

                  <div className="rounded-2xl bg-[#E6F4EE] border-2 border-[#03543F] p-3.5 flex items-start gap-2.5">
                    <ShieldCheck
                      className="w-5 h-5 text-[#03543F] shrink-0 mt-0.5"
                      aria-hidden="true"
                    />
                    <p className="text-[14px] font-bold text-[#03543F]">
                      Surat rujukan klinik otomatis terhubung ke antrean rumah sakit.
                    </p>
                  </div>

                  <AccessibleButton
                    variant="emerald"
                    size="xl"
                    isEkstra={isEkstra}
                    icon={<CheckCircle2 className="w-7 h-7" />}
                    onClick={() => {
                      const day = findDayOptionById(effDayId, false);
                      if (activeFollowUp) {
                        onConsumeFollowUp(activeFollowUp.id);
                      }
                      const ticket = booking.bookFkrtlQueue({
                        targetPatient: selectedPatient,
                        referral: activeReferral,
                        day,
                        sesiJam: effSession,
                        followUp: activeFollowUp,
                      });
                      onTicketBooked?.(ticket, activeFollowUp?.id);
                      onComplete();
                    }}
                  >
                    Ambil Nomor Antrean Rumah Sakit
                  </AccessibleButton>
                </>
              );
            })()
          )}
        </div>
      ) : (
        (() => {
          const office =
            BRANCH_OFFICE_CHOICES.find((o) => o.id === branchId) ??
            BRANCH_OFFICE_CHOICES[0];
          if (!office) return null;
          return (
            <div className="space-y-4 pb-2">
              <div className="rounded-3xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-4 space-y-3">
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-start gap-3 min-w-0">
                    <span className="w-12 h-12 rounded-2xl bg-white border border-[#0A56B3] text-[#0A56B3] flex items-center justify-center shrink-0">
                      <Building2 className="w-6 h-6" aria-hidden="true" />
                    </span>
                    <div className="min-w-0">
                      <p className={`${bodySize} font-extrabold text-[#0F172A] break-words`}>
                        {selectedPatient.nama}
                      </p>
                      <p className="text-[16px] font-extrabold text-[#0A56B3] break-words">
                        {office.nama}
                      </p>
                      <p className="text-[14px] font-semibold text-[#334155]">
                        {branchService}
                      </p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      setShowBranchCustomize((prev) => !prev);
                    }}
                    className="min-h-[42px] px-3 py-1.5 rounded-xl border-2 border-[#0F172A] bg-white text-[#0F172A] font-extrabold text-[14px] inline-flex items-center gap-1.5 shrink-0 cursor-pointer"
                  >
                    <Edit3 className="w-4 h-4" aria-hidden="true" />
                    <span>{showBranchCustomize ? 'Selesai' : 'Ubah'}</span>
                  </button>
                </div>

                {showBranchCustomize ? (
                  <div className="space-y-3 pt-2 border-t border-[#BFDBFE]">
                    {familyMembers.length > 1 ? (
                      <div className="space-y-1.5">
                        <p className="text-[14px] font-bold text-[#334155]">
                          Pilih Peserta (Kartu Keluarga):
                        </p>
                        {renderFamilySelectorList()}
                      </div>
                    ) : null}
                    <div className="space-y-1.5">
                      <p className="text-[14px] font-bold text-[#334155]">Pilih Kantor BPJS:</p>
                      {BRANCH_OFFICE_CHOICES.map((opt) => (
                        <button
                          key={opt.id}
                          type="button"
                          onClick={() => {
                            setBranchId(opt.id);
                            if (!opt.layanan.includes(branchService)) {
                              setBranchService(opt.layanan[0] ?? branchService);
                            }
                          }}
                          className={`w-full rounded-2xl border-2 p-3 text-left cursor-pointer ${
                            opt.id === office.id
                              ? 'bg-[#0A56B3] text-white border-[#08428A]'
                              : 'bg-white border-[#CBD5E1] text-[#0F172A]'
                          }`}
                        >
                          <span className="block font-extrabold text-[15px]">{opt.nama}</span>
                          <span
                            className={`block text-[13px] ${
                              opt.id === office.id ? 'text-white/90' : 'text-[#334155]'
                            }`}
                          >
                            {opt.alamat}
                          </span>
                        </button>
                      ))}
                    </div>
                    <div className="space-y-1.5">
                      <p className="text-[14px] font-bold text-[#334155]">
                        Keperluan Administrasi:
                      </p>
                      {office.layanan.map((lay) => (
                        <button
                          key={lay}
                          type="button"
                          onClick={() => {
                            setBranchService(lay);
                          }}
                          className={`w-full min-h-[46px] rounded-xl border-2 px-3 py-2 text-left font-bold text-[15px] cursor-pointer ${
                            lay === branchService
                              ? 'bg-[#0A56B3] text-white border-[#08428A]'
                              : 'bg-white text-[#0F172A] border-[#CBD5E1]'
                          }`}
                        >
                          {lay}
                        </button>
                      ))}
                    </div>
                  </div>
                ) : null}
              </div>

              <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
                <h2 className="text-[18px] font-extrabold text-[#0F172A]">Kapan Datang?</h2>
                {renderDatePickerBlock(branchDayId, setBranchDayId)}
                <p className="text-[16px] font-extrabold text-[#0F172A] pt-1">
                  Jam Layanan Kantor (Detail Waktu):
                </p>
                {renderScheduleSlotButtons(office.jamBuka, branchSession, setBranchSession)}
              </div>

              <AccessibleButton
                variant="emerald"
                size="xl"
                isEkstra={isEkstra}
                icon={<CheckCircle2 className="w-7 h-7" />}
                onClick={() => {
                  const ticket = booking.bookBranchQueue({
                    targetPatient: selectedPatient,
                    office,
                    layanan: branchService,
                    day: findDayOptionById(branchDayId, false),
                    sesiJam: branchSession,
                  });
                  onTicketBooked?.(ticket);
                  onComplete();
                }}
              >
                Ambil Nomor Antrean Kantor BPJS
              </AccessibleButton>
            </div>
          );
        })()
      )}
    </section>
  );
}
