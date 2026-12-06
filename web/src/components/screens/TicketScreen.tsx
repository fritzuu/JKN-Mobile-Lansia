import { useState } from 'react';
import {
  BellRing,
  CalendarPlus,
  CheckCircle2,
  ClipboardCheck,
  Clock,
  FileText,
  MapPin,
  UserCheck,
  Volume2,
} from 'lucide-react';
import { COVERED_MEDICINES, remainingReferralDays } from '../../data/mockPatientData.ts';
import type {
  FollowUpSchedule,
  MedicationItem,
  QueueFlowType,
  QueueTicket,
  ReferralRecord,
  VisitHistoryItem,
  VoicePrompt,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { CancelTicketControl } from '../ui/CancelTicketControl.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';
import { MedicationTrackerPanel } from './MedicationTrackerPanel.tsx';

export type TicketSubTab = 'tiket' | 'obat' | 'riwayat';

interface TicketScreenProps {
  isEkstra: boolean;
  isJumbo?: boolean;
  isCustomAccount: boolean;
  activeSubTab: TicketSubTab;
  onChangeSubTab: (sub: TicketSubTab) => void;
  activeTicket: QueueTicket | null;
  activeReferral: ReferralRecord | null;
  activeFollowUp: FollowUpSchedule | null;
  medications: readonly MedicationItem[];
  visitHistory: readonly VisitHistoryItem[];
  onStartBooking: (flow?: QueueFlowType | null) => void;
  onCancelTicket: () => void;
  onSetMedicationTaken: (id: string, taken: boolean) => void;
  onAddMedication: (payload: {
    namaObat: string;
    dosis: string;
    jadwal: MedicationItem['jadwal'];
  }) => void;
  onRemoveMedication: (id: string) => void;
  onConfirmCue: () => void;
  onReplayCall?: () => void;
  onSpeak: (prompt: VoicePrompt, isCustomAccount?: boolean) => void;
}

export function TicketScreen({
  isEkstra,
  isJumbo = false,
  activeSubTab,
  onChangeSubTab,
  activeTicket,
  activeReferral,
  activeFollowUp,
  medications,
  visitHistory,
  onStartBooking,
  onCancelTicket,
  onSetMedicationTaken,
  onAddMedication,
  onRemoveMedication,
  onConfirmCue,
  onReplayCall,
  onSpeak,
}: TicketScreenProps) {
  const [cancelDoneNotice, setCancelDoneNotice] = useState(false);

  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';
  const isCalled = activeTicket?.statusTahap === 'dipanggil';

  return (
    <section aria-label="Tiket, Obat, dan Riwayat Layanan" className="space-y-4">
      {/* Sub-Navigation Pills */}
      <div className="grid grid-cols-3 gap-2" role="tablist" aria-label="Kategori Layanan">
        {(
          [
            { id: 'tiket', label: 'Tiket' },
            { id: 'obat', label: 'Obat Harian' },
            { id: 'riwayat', label: 'Riwayat' },
          ] as const
        ).map(({ id, label }) => {
          const active = activeSubTab === id;
          return (
            <button
              key={id}
              type="button"
              role="tab"
              aria-selected={active}
              onClick={() => {
                onChangeSubTab(id);
              }}
              className={`min-h-[56px] rounded-2xl border-2 px-2 py-2 font-extrabold cursor-pointer ${
                active
                  ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                  : 'bg-[#FFFFFF] text-[#0F172A] border-[#CBD5E1]'
              } ${isJumbo ? 'text-[18px]' : isEkstra ? 'text-[17px]' : 'text-[15px]'}`}
            >
              {label}
            </button>
          );
        })}
      </div>

      {activeSubTab === 'obat' ? (
        <MedicationTrackerPanel
          isEkstra={isEkstra}
          medications={medications}
          onSetTaken={onSetMedicationTaken}
          onAddMedication={onAddMedication}
          onRemoveMedication={onRemoveMedication}
          onConfirmCue={onConfirmCue}
        />
      ) : activeSubTab === 'riwayat' ? (
        <div className="space-y-4">
          <div className="space-y-3">
            <h1 className={`${isEkstra ? 'text-[24px]' : 'text-[21px]'} font-extrabold text-[#0F172A]`}>
              Riwayat Kunjungan Berobat
            </h1>
            {visitHistory.map((visit) => (
              <article
                key={visit.id}
                className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-2"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="px-3 py-1 rounded-lg bg-[#EFF6FF] border border-[#93C5FD] text-[#0A56B3] font-extrabold text-[14px]">
                    {visit.tanggal}
                  </span>
                </div>
                <h2 className={`${bodySize} font-extrabold text-[#0F172A]`}>
                  {visit.namaFasilitas} ({visit.poli})
                </h2>
                <p className="text-[16px] font-bold text-[#0A56B3]">{visit.dokter}</p>
                <p className="text-[16px] text-[#334155]">{visit.diagnosaRingkas}</p>
                <p className="text-[15px] font-semibold text-[#0F172A] bg-[#F8FAFC] rounded-xl p-2.5 border border-[#E2E8F0]">
                  <strong>Resep Obat:</strong> {visit.resepObat}
                </p>
              </article>
            ))}
          </div>

          <div className="space-y-3 pt-2">
            <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A] flex items-center gap-2`}>
              <FileText className="w-6 h-6 text-[#0A56B3]" aria-hidden="true" />
              <span>Obat Rutin yang Ditanggung BPJS</span>
            </h2>
            {COVERED_MEDICINES.map((med) => (
              <div
                key={med.id}
                className="rounded-2xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-1"
              >
                <p className={`${bodySize} font-extrabold text-[#0F172A]`}>{med.nama}</p>
                <p className="text-[16px] text-[#334155]">{med.kegunaan}</p>
                <p className="text-[15px] font-bold text-[#03543F]">{med.catatan}</p>
              </div>
            ))}
          </div>
        </div>
      ) : !activeTicket ? (
        <div className="space-y-5">
          {cancelDoneNotice ? (
            <div
              role="status"
              className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 text-[#03543F] font-bold text-[18px]"
            >
              Antrean berhasil dibatalkan. Kartu BPJS dan rujukan dokter Anda tetap aktif dan aman.
            </div>
          ) : null}

          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-5 space-y-4">
            <StatusBadge tone="peringatan" label="BELUM ADA TIKET AKTIF" isEkstra={isEkstra} />
            <h1 className={`${isEkstra ? 'text-[26px]' : 'text-[22px]'} font-extrabold text-[#0F172A]`}>
              Anda Belum Mengambil Nomor Antrean
            </h1>
            <p className={`${bodySize} text-[#334155] leading-relaxed`}>
              Tekan tombol biru di bawah untuk mendaftar antrean Klinik Saya, Rumah Sakit Rujukan,
              atau Kantor BPJS.
            </p>
            <AccessibleButton
              variant="primary"
              size="xl"
              isEkstra={isEkstra}
              icon={<CalendarPlus className="w-7 h-7" />}
              onClick={() => {
                setCancelDoneNotice(false);
                onStartBooking(null);
              }}
            >
              Ambil Antrean Sekarang
            </AccessibleButton>
          </div>

          {activeFollowUp ? (
            <div className="rounded-3xl bg-[#ECFDF5] border-2 border-[#03543F] p-5 space-y-3">
              <StatusBadge tone="aktif" label="JADWAL KONTROL ULANG TERSEDIA" isEkstra={isEkstra} />
              <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
                {activeFollowUp.rumahSakitTujuan}
              </h2>
              <p className={`${bodySize} font-bold text-[#0A56B3]`}>
                {activeFollowUp.poliSpesialis} • {activeFollowUp.dokterSpesialis}
              </p>
              <p className="text-[16px] font-bold text-[#03543F]">
                Jadwal Kontrol: {activeFollowUp.tanggalKontrolLabel} ({activeFollowUp.jamKontrol})
              </p>
              <p className="text-[15px] text-[#334155]">{activeFollowUp.catatanDokter}</p>
              <AccessibleButton
                variant="emerald"
                size="lg"
                isEkstra={isEkstra}
                onClick={() => {
                  onStartBooking('fkrtl');
                }}
              >
                Daftar Kontrol Ulang Sekarang
              </AccessibleButton>
            </div>
          ) : null}

          {activeReferral ? (
            <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-5 space-y-3">
              <StatusBadge
                tone="aktif"
                label="SURAT RUJUKAN AKTIF • BERLAKU 3 BULAN"
                isEkstra={isEkstra}
              />
              <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
                {activeReferral.rumahSakitTujuan}
              </h2>
              <p className={`${bodySize} font-bold text-[#0A56B3]`}>
                {activeReferral.poliSpesialis} • {activeReferral.dokterSpesialis}
              </p>
              <p className="text-[16px] font-semibold text-[#334155]">
                Nomor Rujukan:{' '}
                <span className="font-mono font-bold text-[#0F172A]">
                  {activeReferral.nomorRujukan}
                </span>
              </p>
              <p className="text-[16px] font-bold text-[#03543F]">
                Berlaku 3 bulan s/d {activeReferral.tanggalKedaluwarsaLabel} (Sisa{' '}
                {String(remainingReferralDays(activeReferral))} hari)
              </p>
              <AccessibleButton
                variant="primary"
                size="lg"
                isEkstra={isEkstra}
                onClick={() => {
                  onStartBooking('fkrtl');
                }}
              >
                Ambil Antrean Rumah Sakit
              </AccessibleButton>
            </div>
          ) : (
            <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-2">
              <StatusBadge tone="peringatan" label="BELUM ADA SURAT RUJUKAN AKTIF" isEkstra={isEkstra} />
              <p className="text-[15px] text-[#334155]">
                Rujukan ke Rumah Sakit diterbitkan setelah pemeriksaan dokter di Klinik Anda.
              </p>
            </div>
          )}
        </div>
      ) : (
        <div className="space-y-5">
          {activeTicket.statusTahap === 'dipanggil' ? (
            <div
              role="status"
              className="rounded-3xl bg-[#03543F] text-[#FFFFFF] border-2 border-[#023E2E] p-5 space-y-3 shadow-md"
            >
              <div className="flex items-start gap-3">
                <BellRing className="w-8 h-8 shrink-0 mt-0.5" aria-hidden="true" />
                <div className="space-y-1">
                  <p className={`${isEkstra ? 'text-[23px]' : 'text-[20px]'} font-extrabold`}>
                    GILIRAN ANDA SEKARANG!
                  </p>
                  <p className="text-[16px] text-[#FFFFFF]/95 font-medium">
                    Silakan menuju ruang periksa {activeTicket.namaPoli}.
                  </p>
                </div>
              </div>
              {onReplayCall ? (
                <button
                  type="button"
                  onClick={onReplayCall}
                  className="w-full min-h-[44px] px-4 py-2 rounded-2xl bg-white text-[#03543F] font-extrabold text-[15px] inline-flex items-center justify-center gap-2 cursor-pointer"
                >
                  <Volume2 className="w-5 h-5 shrink-0" aria-hidden="true" />
                  <span>Ulangi Panggilan</span>
                </button>
              ) : null}
            </div>
          ) : null}

          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-5 space-y-4 shadow-sm">
            <div className="flex items-center justify-between gap-2">
              <StatusBadge tone="aktif" label="TIKET SUDAH TERKONFIRMASI" isEkstra={isEkstra} />
            </div>

            <div className="rounded-2xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-5 text-center space-y-1">
              <p className="text-[16px] font-extrabold text-[#334155] uppercase tracking-wide">
                Nomor Antrean Anda
              </p>
              <p className="text-[54px] font-extrabold text-[#0A56B3] leading-none tracking-tight">
                {activeTicket.nomorAntrean}
              </p>
              <p className="text-[16px] font-bold text-[#0F172A] pt-1">
                Kode Booking: <span className="font-mono">{activeTicket.kodeBooking}</span>
              </p>
            </div>

            <div className="space-y-2 pt-1">
              <h1 className={`${isEkstra ? 'text-[23px]' : 'text-[20px]'} font-extrabold text-[#0F172A]`}>
                {activeTicket.namaFasilitas}
              </h1>
              <p className={`${bodySize} font-bold text-[#0A56B3]`}>{activeTicket.namaPoli}</p>
              <p className="text-[16px] font-bold text-[#0F172A] flex items-center gap-2">
                <UserCheck className="w-5 h-5 shrink-0 text-[#0A56B3]" aria-hidden="true" />
                <span>Pasien: {activeTicket.namaPasien}</span>
              </p>
              <p className="text-[16px] text-[#334155] flex items-start gap-2">
                <MapPin className="w-5 h-5 shrink-0 mt-0.5 text-[#0F172A]" aria-hidden="true" />
                <span>{activeTicket.alamat}</span>
              </p>
              <p className="text-[16px] font-bold text-[#0F172A] flex items-center gap-2">
                <Clock className="w-5 h-5 shrink-0 text-[#0A56B3]" aria-hidden="true" />
                <span>
                  {activeTicket.tanggalLengkap} • Perkiraan: {activeTicket.perkiraanDipanggil}
                </span>
              </p>
              <p className="text-[15px] font-semibold text-[#334155]">
                Keperluan: <span className="font-bold text-[#0F172A]">{activeTicket.keluhan}</span>
              </p>
            </div>
          </div>

          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <h2 className={`${isEkstra ? 'text-[21px]' : 'text-[18px]'} font-extrabold`}>
                Status Giliran
              </h2>
              <span
                className={`px-3 py-1 rounded-xl border font-extrabold text-[15px] ${
                  isCalled
                    ? 'bg-[#ECFDF5] border-[#10B981] text-[#03543F]'
                    : 'bg-[#EFF6FF] border-[#93C5FD] text-[#0A56B3]'
                }`}
              >
                {isCalled ? 'Giliran Anda Dipanggil' : `Sisa ${String(activeTicket.sisaAntrean)} pasien`}
              </span>
            </div>

            <ol className={`grid gap-2 ${isJumbo ? 'grid-cols-1' : 'grid-cols-2'}`}>
              {(
                [
                  { id: 'terdaftar', label: '1. Tiket Terdaftar' },
                  { id: 'dipanggil', label: '2. Dipanggil Petugas' },
                ] as const
              ).map((step, index) => {
                const passed = index === 0 || isCalled;
                const current = (index === 0 && !isCalled) || (index === 1 && isCalled);
                return (
                  <li
                    key={step.id}
                    className={`rounded-2xl border-2 px-2 py-2.5 text-center font-extrabold flex items-center justify-center gap-1.5 ${
                      isJumbo ? 'flex-row text-[17px]' : `flex-col ${isEkstra ? 'text-[16px]' : 'text-[14px]'}`
                    } ${
                      current
                        ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                        : passed
                          ? 'bg-[#ECFDF5] text-[#03543F] border-[#10B981]'
                          : 'bg-[#F8FAFC] text-[#334155] border-[#CBD5E1]'
                    }`}
                  >
                    {passed ? (
                      <CheckCircle2 className="w-5 h-5 shrink-0" aria-hidden="true" />
                    ) : null}
                    <span>{step.label}</span>
                  </li>
                );
              })}
            </ol>

            <p className="text-[15px] text-[#334155] leading-snug">
              {isCalled
                ? `Nomor antrean Anda sedang dipanggil oleh petugas ${activeTicket.namaFasilitas}. Silakan menuju ruang periksa ${activeTicket.namaPoli}.`
                : `Anda tidak perlu menekan tombol apa pun di HP. Status akan otomatis berubah hijau saat petugas ${activeTicket.namaFasilitas} memanggil nomor Anda.`}
            </p>
          </div>

          <div className="rounded-3xl bg-[#ECFDF5] border-2 border-[#03543F] p-5 space-y-2.5">
            <h2 className={`${isEkstra ? 'text-[21px]' : 'text-[19px]'} font-extrabold text-[#03543F] flex items-center gap-2`}>
              <ClipboardCheck className="w-6 h-6 shrink-0" aria-hidden="true" />
              <span>Yang Perlu Disiapkan:</span>
            </h2>
            <ul className={`${bodySize} space-y-1.5 text-[#0F172A] font-semibold list-disc pl-6`}>
              <li>Bawa KTP asli saat datang ke lokasi.</li>
              <li>Datang 20 menit sebelum jam {activeTicket.perkiraanDipanggil}.</li>
              <li>Tunjukkan nomor {activeTicket.nomorAntrean} ke petugas pendaftaran.</li>
            </ul>
          </div>

          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-5 space-y-3">
            <h2 className={`${isEkstra ? 'text-[21px]' : 'text-[18px]'} font-extrabold text-[#0F172A]`}>
              Berhalangan Hadir?
            </h2>
            <p className="text-[16px] text-[#334155] leading-snug">
              Jika berhalangan datang, Anda bisa membatalkan tiket ini. Kartu BPJS dan rujukan tetap
              aman.
            </p>
            <CancelTicketControl
              ticket={activeTicket}
              isEkstra={isEkstra}
              onConfirmCancel={() => {
                onCancelTicket();
                setCancelDoneNotice(true);
              }}
              onSpeak={onSpeak}
            />
          </div>
        </div>
      )}
    </section>
  );
}
