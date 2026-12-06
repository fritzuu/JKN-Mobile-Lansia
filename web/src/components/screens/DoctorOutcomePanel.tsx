import { useState } from 'react';
import { CalendarCheck2, CheckCircle2, Send, Stethoscope } from 'lucide-react';
import {
  buildDayOptions,
  buildWeekDateOptions,
  findDayOptionById,
  formatIndonesianDateShort,
  getReferralHospitalsForFktp,
} from '../../data/mockPatientData.ts';
import type {
  DayOption,
  QueueTicket,
  ReferralHospitalOption,
  SpecialistDoctorOption,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface DoctorOutcomePanelProps {
  isEkstra: boolean;
  ticket: QueueTicket;
  onCompleteFktpWithoutReferral: (diag: string, resep: string) => void;
  onIssueFktpReferral: (payload: {
    hospital: ReferralHospitalOption;
    specialist: SpecialistDoctorOption;
    plannedDay: DayOption;
    plannedJam: string;
    diagnosaAwal: string;
  }) => void;
  onCompleteFkrtlWithoutFollowUp: (diag: string, resep: string) => void;
  onScheduleFkrtlFollowUp: (payload: {
    nextControlDay: DayOption;
    nextControlJam: string;
    catatanDokter: string;
  }) => void;
  onCompleteBranch: () => void;
}

export function DoctorOutcomePanel({
  isEkstra,
  ticket,
  onCompleteFktpWithoutReferral,
  onIssueFktpReferral,
  onCompleteFkrtlWithoutFollowUp,
  onScheduleFkrtlFollowUp,
  onCompleteBranch,
}: DoctorOutcomePanelProps) {
  const partnerHospitals = getReferralHospitalsForFktp(ticket.namaFasilitas);
  const firstHospital = partnerHospitals[0];
  const firstSpecialist = firstHospital?.spesialis[0];

  const [needsReferral, setNeedsReferral] = useState(true);
  const [selectedHospitalId, setSelectedHospitalId] = useState(firstHospital?.id ?? '');
  const [selectedSpecId, setSelectedSpecId] = useState(firstSpecialist?.id ?? '');
  const [plannedDayId, setPlannedDayId] = useState('besok');
  const [plannedJam, setPlannedJam] = useState(
    firstSpecialist?.jamPraktik[0] ?? 'Pagi (08:00 - 11:00 WIB)',
  );
  const [diagnosaText, setDiagnosaText] = useState('');
  const [resepText, setResepText] = useState('');

  const nextWeekDays = buildWeekDateOptions(1).filter((d) => d.tersedia);
  const [needsFollowUp, setNeedsFollowUp] = useState(true);
  const [followUpDayId, setFollowUpDayId] = useState(nextWeekDays[0]?.id ?? 'besok');
  const [followUpJam, setFollowUpJam] = useState('Pagi (08:00 - 11:00 WIB)');
  const [followUpNote, setFollowUpNote] = useState(
    'Kontrol evaluasi terapi saraf & bawa hasil lab terbaru',
  );

  if (ticket.jenis === 'kantorCabang') {
    return (
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-5 space-y-3">
        <StatusBadge tone="terjadwal" label="SIMULASI LAYANAN CABANG" isEkstra={isEkstra} />
        <p className="text-[16px] text-[#334155]">
          Tekan tombol di bawah setelah urusan administrasi selesai.
        </p>
        <AccessibleButton
          variant="emerald"
          size="lg"
          isEkstra={isEkstra}
          icon={<CheckCircle2 className="w-6 h-6" />}
          onClick={onCompleteBranch}
        >
          Selesaikan Layanan Cabang
        </AccessibleButton>
      </div>
    );
  }

  if (ticket.jenis === 'fktp') {
    const chosenHospital =
      partnerHospitals.find((h) => h.id === selectedHospitalId) ?? firstHospital;
    const chosenSpec =
      chosenHospital?.spesialis.find((s) => s.id === selectedSpecId) ??
      chosenHospital?.spesialis[0];
    const quickDays = buildDayOptions(false).filter((d) => d.tersedia);
    const validUntil = formatIndonesianDateShort(
      new Date(Date.UTC(2026, 10, 29) + 90 * 86_400_000),
    );

    return (
      <div
        className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-5 space-y-4"
        aria-label="Simulasi Hasil Pemeriksaan Dokter Faskes 1"
      >
        <StatusBadge
          tone="terjadwal"
          label="SIMULASI HASIL PEMERIKSAAN DOKTER FASKES 1"
          isEkstra={isEkstra}
        />

        <div className="grid grid-cols-2 gap-2" role="tablist" aria-label="Keputusan Faskes 1">
          <button
            type="button"
            role="tab"
            aria-selected={!needsReferral}
            onClick={() => {
              setNeedsReferral(false);
            }}
            className={`min-h-[50px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[15px] cursor-pointer ${
              !needsReferral
                ? 'bg-[#0A56B3] text-white border-[#08428A]'
                : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
            }`}
          >
            Selesai di Faskes 1
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={needsReferral}
            onClick={() => {
              setNeedsReferral(true);
            }}
            className={`min-h-[50px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[15px] cursor-pointer ${
              needsReferral
                ? 'bg-[#0A56B3] text-white border-[#08428A]'
                : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
            }`}
          >
            Butuh Rujukan RS
          </button>
        </div>

        {!needsReferral ? (
          <div className="space-y-3">
            <label className="block space-y-1">
              <span className="text-[14px] font-bold text-[#334155]">
                Diagnosa / Catatan Dokter
              </span>
              <input
                type="text"
                value={diagnosaText}
                onChange={(e) => {
                  setDiagnosaText(e.target.value);
                }}
                placeholder="Contoh: Kondisi stabil, obat rawat jalan"
                className="w-full min-h-[48px] rounded-xl border-2 border-[#CBD5E1] px-3 py-2 text-[16px]"
              />
            </label>
            <label className="block space-y-1">
              <span className="text-[14px] font-bold text-[#334155]">
                Resep Obat Faskes 1 (Opsional)
              </span>
              <input
                type="text"
                value={resepText}
                onChange={(e) => {
                  setResepText(e.target.value);
                }}
                placeholder="Contoh: Paracetamol 500mg"
                className="w-full min-h-[48px] rounded-xl border-2 border-[#CBD5E1] px-3 py-2 text-[16px]"
              />
            </label>
            <AccessibleButton
              variant="emerald"
              size="lg"
              isEkstra={isEkstra}
              icon={<CheckCircle2 className="w-6 h-6" />}
              onClick={() => {
                onCompleteFktpWithoutReferral(diagnosaText, resepText);
              }}
            >
              Selesaikan Kunjungan Faskes 1
            </AccessibleButton>
          </div>
        ) : chosenHospital && chosenSpec ? (
          <div className="space-y-3">
            <div className="space-y-2">
              <p className="text-[15px] font-extrabold text-[#0F172A] flex items-center gap-1.5">
                <Stethoscope className="w-5 h-5 text-[#0A56B3]" aria-hidden="true" />
                <span>Rumah Sakit Tujuan (Mitra {ticket.namaFasilitas}):</span>
              </p>
              {partnerHospitals.map((rs) => {
                const chosen = rs.id === chosenHospital.id;
                return (
                  <button
                    key={rs.id}
                    type="button"
                    onClick={() => {
                      setSelectedHospitalId(rs.id);
                      const sp = rs.spesialis[0];
                      if (sp) {
                        setSelectedSpecId(sp.id);
                        setPlannedJam(sp.jamPraktik[0] ?? plannedJam);
                      }
                    }}
                    aria-pressed={chosen}
                    className={`w-full rounded-2xl border-2 p-3 text-left cursor-pointer ${
                      chosen
                        ? 'bg-[#EFF6FF] border-[#0A56B3]'
                        : 'bg-[#F8FAFC] border-[#CBD5E1]'
                    }`}
                  >
                    <span className="block font-extrabold text-[16px] text-[#0F172A]">
                      {rs.nama}
                    </span>
                    <span className="block text-[14px] text-[#334155]">{rs.alamat}</span>
                  </button>
                );
              })}
            </div>

            <div className="space-y-2">
              <p className="text-[15px] font-extrabold text-[#0F172A]">
                Dokter Spesialis &amp; Poli:
              </p>
              {chosenHospital.spesialis.map((sp) => {
                const chosen = sp.id === chosenSpec.id;
                return (
                  <button
                    key={sp.id}
                    type="button"
                    onClick={() => {
                      setSelectedSpecId(sp.id);
                      setPlannedJam(sp.jamPraktik[0] ?? plannedJam);
                    }}
                    aria-pressed={chosen}
                    className={`w-full rounded-2xl border-2 p-3 text-left cursor-pointer ${
                      chosen
                        ? 'bg-[#EFF6FF] border-[#0A56B3]'
                        : 'bg-[#F8FAFC] border-[#CBD5E1]'
                    }`}
                  >
                    <span className="block font-extrabold text-[16px] text-[#0F172A]">
                      {sp.dokter}
                    </span>
                    <span className="block text-[14px] text-[#0A56B3] font-bold">
                      {sp.poli}
                    </span>
                  </button>
                );
              })}
            </div>

            <div className="space-y-2">
              <p className="text-[15px] font-extrabold text-[#0F172A]">
                Rencana Tanggal &amp; Jam Kunjungan:
              </p>
              <div className="grid grid-cols-2 gap-2">
                {quickDays.map((day) => (
                  <button
                    key={day.id}
                    type="button"
                    onClick={() => {
                      setPlannedDayId(day.id);
                    }}
                    className={`min-h-[46px] rounded-xl border-2 px-3 py-2 text-[14px] font-extrabold cursor-pointer ${
                      plannedDayId === day.id
                        ? 'bg-[#0A56B3] text-white border-[#08428A]'
                        : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                    }`}
                  >
                    {day.label}
                  </button>
                ))}
              </div>
              <div className="grid grid-cols-1 gap-2">
                {chosenSpec.jamPraktik.map((slot) => (
                  <button
                    key={slot}
                    type="button"
                    onClick={() => {
                      setPlannedJam(slot);
                    }}
                    className={`min-h-[46px] rounded-xl border-2 px-3 py-2 text-left text-[14px] font-extrabold cursor-pointer ${
                      plannedJam === slot
                        ? 'bg-[#0A56B3] text-white border-[#08428A]'
                        : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                    }`}
                  >
                    {slot}
                  </button>
                ))}
              </div>
            </div>

            <div className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-3 text-[15px] font-bold text-[#03543F]">
              Masa berlaku rujukan: 3 bulan (90 hari) sampai {validUntil}.
            </div>

            <AccessibleButton
              variant="primary"
              size="lg"
              isEkstra={isEkstra}
              icon={<Send className="w-6 h-6" />}
              onClick={() => {
                onIssueFktpReferral({
                  hospital: chosenHospital,
                  specialist: chosenSpec,
                  plannedDay: findDayOptionById(plannedDayId, false),
                  plannedJam,
                  diagnosaAwal: diagnosaText,
                });
              }}
            >
              Terbitkan Rujukan &amp; Tutup Kunjungan
            </AccessibleButton>
          </div>
        ) : null}
      </div>
    );
  }

  return (
    <div
      className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-5 space-y-4"
      aria-label="Status Kontrol Ulang Pasca Faskes Lanjutan"
    >
      <StatusBadge
        tone="terjadwal"
        label="STATUS KONTROL ULANG (PASCA-FASKES LANJUTAN)"
        isEkstra={isEkstra}
      />

      <div className="grid grid-cols-2 gap-2" role="tablist" aria-label="Status Kontrol Ulang">
        <button
          type="button"
          role="tab"
          aria-selected={!needsFollowUp}
          onClick={() => {
            setNeedsFollowUp(false);
          }}
          className={`min-h-[50px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[15px] cursor-pointer ${
            !needsFollowUp
              ? 'bg-[#0A56B3] text-white border-[#08428A]'
              : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
          }`}
        >
          Tidak Perlu Kontrol
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={needsFollowUp}
          onClick={() => {
            setNeedsFollowUp(true);
          }}
          className={`min-h-[50px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[15px] cursor-pointer ${
            needsFollowUp
              ? 'bg-[#0A56B3] text-white border-[#08428A]'
              : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
          }`}
        >
          Perlu Kontrol Ulang
        </button>
      </div>

      {!needsFollowUp ? (
        <div className="space-y-3">
          <p className="text-[15px] text-[#334155]">
            Kunjungan dinyatakan selesai. Tidak ada jadwal atau tiket kontrol lanjutan.
          </p>
          <AccessibleButton
            variant="emerald"
            size="lg"
            isEkstra={isEkstra}
            icon={<CheckCircle2 className="w-6 h-6" />}
            onClick={() => {
              onCompleteFkrtlWithoutFollowUp(diagnosaText, resepText);
            }}
          >
            Selesaikan Kunjungan RS (Selesai)
          </AccessibleButton>
        </div>
      ) : (
        <div className="space-y-3">
          <p className="text-[15px] font-extrabold text-[#0F172A]">
            Pilih Tanggal Kontrol Berikutnya:
          </p>
          <div className="space-y-2">
            {nextWeekDays.slice(0, 3).map((day) => (
              <button
                key={day.id}
                type="button"
                onClick={() => {
                  setFollowUpDayId(day.id);
                }}
                className={`w-full min-h-[48px] rounded-xl border-2 px-3 py-2 text-left text-[15px] font-extrabold cursor-pointer ${
                  followUpDayId === day.id
                    ? 'bg-[#0A56B3] text-white border-[#08428A]'
                    : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                }`}
              >
                {day.tanggalLengkap}
              </button>
            ))}
          </div>
          <div className="grid grid-cols-1 gap-2">
            {['Pagi (08:00 - 11:00 WIB)', 'Siang (13:00 - 15:00 WIB)'].map((slot) => (
              <button
                key={slot}
                type="button"
                onClick={() => {
                  setFollowUpJam(slot);
                }}
                className={`min-h-[46px] rounded-xl border-2 px-3 py-2 text-left text-[14px] font-extrabold cursor-pointer ${
                  followUpJam === slot
                    ? 'bg-[#0A56B3] text-white border-[#08428A]'
                    : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                }`}
              >
                {slot}
              </button>
            ))}
          </div>
          <label className="block space-y-1">
            <span className="text-[14px] font-bold text-[#334155]">
              Catatan Kontrol Dokter Spesialis
            </span>
            <input
              type="text"
              value={followUpNote}
              onChange={(e) => {
                setFollowUpNote(e.target.value);
              }}
              className="w-full min-h-[48px] rounded-xl border-2 border-[#CBD5E1] px-3 py-2 text-[16px]"
            />
          </label>
          <AccessibleButton
            variant="primary"
            size="lg"
            isEkstra={isEkstra}
            icon={<CalendarCheck2 className="w-6 h-6" />}
            onClick={() => {
              onScheduleFkrtlFollowUp({
                nextControlDay: findDayOptionById(followUpDayId, false),
                nextControlJam: followUpJam,
                catatanDokter: followUpNote,
              });
            }}
          >
            Simpan Jadwal Kontrol Ulang
          </AccessibleButton>
        </div>
      )}
    </div>
  );
}
