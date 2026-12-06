import {
  Activity,
  BellRing,
  CheckCircle2,
  ChevronRight,
  Pill,
  Ticket,
} from 'lucide-react';
import type {
  FollowUpSchedule,
  MedicationItem,
  QueueTicket,
  ReferralRecord,
  ScreeningResult,
  VoicePrompt,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';

interface NotificationsScreenProps {
  isEkstra: boolean;
  isJumbo?: boolean;
  activeTicket: QueueTicket | null;
  activeReferral: ReferralRecord | null;
  activeFollowUp: FollowUpSchedule | null;
  medications: readonly MedicationItem[];
  lastScreening: ScreeningResult | null;
  onOpenTicket: () => void;
  onBookFkrtl: () => void;
  onOpenMeds: () => void;
  onMarkMedTaken: (id: string) => void;
  onOpenScreening: () => void;
  onSpeak?: (prompt: VoicePrompt) => void;
}

export function NotificationsScreen({
  isEkstra,
  isJumbo = false,
  activeTicket,
  activeReferral,
  activeFollowUp,
  medications,
  lastScreening,
  onOpenTicket,
  onBookFkrtl,
  onOpenMeds,
  onMarkMedTaken,
  onOpenScreening,
}: NotificationsScreenProps) {
  const pendingMeds = medications.filter((m) => !m.sudahDiminum);
  const titleSize = isJumbo ? 'text-[22px]' : isEkstra ? 'text-[20px]' : 'text-[18px]';
  const bodySize = isJumbo ? 'text-[19px]' : isEkstra ? 'text-[17px]' : 'text-[15px]';

  return (
    <section aria-label="Notifikasi Penting JKN" className="space-y-4">
      <div className="rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-4 space-y-3 shadow-sm">
        <div className="flex items-center gap-3">
          <span className="w-12 h-12 rounded-2xl bg-[#EFF6FF] text-[#0A56B3] flex items-center justify-center shrink-0">
            <BellRing className="w-6 h-6" aria-hidden="true" />
          </span>
          <div>
            <h2 className={`${titleSize} font-extrabold text-[#0F172A]`}>
              Pengingat &amp; Kabar Layanan
            </h2>
            <p className={`${bodySize} text-[#334155]`}>
              {pendingMeds.length > 0 || activeTicket
                ? 'Ada hal penting yang perlu Anda perhatikan hari ini.'
                : 'Semua jadwal obat dan layanan hari ini sudah aman.'}
            </p>
          </div>
        </div>
      </div>

      {/* Follow-Up or Referral Alert */}
      {activeFollowUp ? (
        <div className="rounded-3xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 space-y-3">
          <span className="inline-block text-[14px] font-black uppercase text-[#03543F]">
            JADWAL KONTROL ULANG OTOMATIS
          </span>
          <p className={`${titleSize} font-extrabold text-[#0F172A]`}>
            {activeFollowUp.rumahSakitTujuan} ({activeFollowUp.poliSpesialis})
          </p>
          <p className={`${bodySize} font-bold text-[#03543F]`}>
            Jadwal: {activeFollowUp.tanggalKontrolLabel} • {activeFollowUp.jamKontrol}
          </p>
          <AccessibleButton variant="emerald" size="lg" isEkstra={isEkstra} onClick={onBookFkrtl}>
            Daftar Kontrol Ulang
          </AccessibleButton>
        </div>
      ) : activeReferral && !activeTicket ? (
        <div className="rounded-3xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-4 space-y-3">
          <span className="inline-block text-[14px] font-black uppercase text-[#0A56B3]">
            RUJUKAN AKTIF FASKES 1 (3 BULAN)
          </span>
          <p className={`${titleSize} font-extrabold text-[#0F172A]`}>
            {activeReferral.rumahSakitTujuan}
          </p>
          <p className={`${bodySize} text-[#334155]`}>
            {activeReferral.poliSpesialis} • Berlaku s/d {activeReferral.tanggalKedaluwarsaLabel}
          </p>
          <AccessibleButton variant="primary" size="lg" isEkstra={isEkstra} onClick={onBookFkrtl}>
            Ambil Antrean RS Rujukan
          </AccessibleButton>
        </div>
      ) : null}

      {/* Active Ticket Alert */}
      {activeTicket ? (
        <div className="rounded-3xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 space-y-3">
          <div className="flex items-start justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <Ticket className="w-6 h-6 text-[#03543F] shrink-0" aria-hidden="true" />
              <span className="text-[15px] font-black uppercase text-[#03543F]">
                ANTREAN AKTIF • {activeTicket.nomorAntrean}
              </span>
            </div>
          </div>
          <p className={`${titleSize} font-extrabold text-[#0F172A]`}>
            {activeTicket.namaFasilitas}
          </p>
          <p className={`${bodySize} text-[#334155]`}>
            Jadwal {activeTicket.hariLabel}, perkiraan dipanggil {activeTicket.perkiraanDipanggil}.
          </p>
          <AccessibleButton
            variant="emerald"
            size="lg"
            isEkstra={isEkstra}
            onClick={onOpenTicket}
          >
            Buka Tiket &amp; Konfirmasi Hadir
          </AccessibleButton>
        </div>
      ) : null}

      {/* Medication Reminders */}
      <div className="space-y-2.5">
        <div className="flex items-center justify-between px-1">
          <h3 className={`${titleSize} font-extrabold text-[#0F172A]`}>Pengingat Minum Obat</h3>
          <button
            type="button"
            onClick={onOpenMeds}
            className={`min-h-[44px] px-2 font-extrabold text-[#0A56B3] hover:underline cursor-pointer ${
              isJumbo ? 'text-[17px]' : 'text-[15px]'
            }`}
          >
            Kelola Semua
          </button>
        </div>

        {pendingMeds.length === 0 ? (
          <div className="rounded-3xl bg-[#FFFFFF] border border-[#10B981] p-4 flex items-center gap-3">
            <CheckCircle2 className="w-7 h-7 text-[#03543F] shrink-0" aria-hidden="true" />
            <p className={`${bodySize} font-bold text-[#03543F]`}>
              Hebat! Semua obat rutin hari ini sudah diminum.
            </p>
          </div>
        ) : (
          pendingMeds.map((med) => (
            <div
              key={med.id}
              className="rounded-3xl bg-[#FFFBEB] border border-[#F59E0B] p-4 space-y-3"
            >
              <div className="flex items-start gap-3">
                <span className="w-11 h-11 rounded-2xl bg-white border border-[#F59E0B] text-[#B45309] flex items-center justify-center shrink-0">
                  <Pill className="w-6 h-6" aria-hidden="true" />
                </span>
                <div>
                  <span className="text-[15px] font-black text-[#92400E] uppercase">
                    Jadwal {med.jadwal}
                  </span>
                  <h4 className={`${titleSize} font-extrabold text-[#0F172A]`}>{med.namaObat}</h4>
                  <p className={`${bodySize} text-[#334155]`}>{med.dosis}</p>
                </div>
              </div>
              <AccessibleButton
                variant="emerald"
                size="lg"
                isEkstra={isEkstra}
                icon={<CheckCircle2 className="w-5 h-5" />}
                onClick={() => {
                  onMarkMedTaken(med.id);
                }}
              >
                Tandai Sudah Minum
              </AccessibleButton>
            </div>
          ))
        )}
      </div>

      {/* Latest Screening Shortcut */}
      <button
        type="button"
        onClick={onOpenScreening}
        className="w-full min-h-[72px] rounded-3xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] p-4 flex items-center justify-between gap-3 text-left cursor-pointer"
      >
        <div className="flex items-center gap-3 min-w-0">
          <span className="w-11 h-11 rounded-2xl bg-[#EDE9FE] text-[#6D28D9] flex items-center justify-center shrink-0">
            <Activity className="w-6 h-6" aria-hidden="true" />
          </span>
          <div className="min-w-0">
            <span className={`block ${titleSize} font-extrabold text-[#0F172A] break-words`}>
              Cek Kesehatan Mandiri Lansia
            </span>
            <span className={`block ${bodySize} text-[#334155]`}>
              {lastScreening
                ? `Hasil terakhir: Risiko ${lastScreening.kategori} (${lastScreening.tanggalLabel})`
                : 'Belum diisi minggu ini — ketuk untuk cek 4 pertanyaan'}
            </span>
          </div>
        </div>
        <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
      </button>
    </section>
  );
}
