import { CalendarPlus, CreditCard, PhoneCall, Ticket, Volume2 } from 'lucide-react';
import { PATIENT_DATA } from '../../data/mockPatientData.ts';
import type { QueueTicket, TabRoute, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface HomeScreenProps {
  isEkstra: boolean;
  activeTicket: QueueTicket | null;
  onStartBooking: () => void;
  onNavigateTab: (tab: TabRoute) => void;
  onSpeak: (prompt: VoicePrompt) => void;
}

export function HomeScreen({
  isEkstra,
  activeTicket,
  onStartBooking,
  onNavigateTab,
  onSpeak,
}: HomeScreenProps) {
  const titleSize = isEkstra ? 'text-[26px]' : 'text-[22px]';
  const descSize = isEkstra ? 'text-[19px]' : 'text-[16px]';

  const handleReadHome = () => {
    if (!activeTicket) {
      onSpeak({
        clipId: 'home-no-ticket',
        text: `Selamat datang ${PATIENT_DATA.sapaan}. Kartu BPJS Anda aktif dan aman. Anda belum memiliki tiket antrean aktif. Di bawah ada 4 tombol utama: Daftar Antrean Berobat, Kartu BPJS Digital, Tiket dan Jadwal Kontrol, serta Bantuan dan Darurat.`,
      });
      return;
    }
    onSpeak({
      clipId: activeTicket.jenis === 'fkrtl' ? 'home-ticket-rs' : 'home-ticket-klinik',
      text: `Selamat datang ${PATIENT_DATA.sapaan}. Kartu BPJS Anda aktif dan aman. Anda punya tiket antrean aktif nomor ${activeTicket.nomorAntrean} di ${activeTicket.namaFasilitas}.`,
    });
  };

  return (
    <section aria-label="Beranda Mode Lansia" className="space-y-5">
      <div className="rounded-3xl bg-white border-2 border-[#CBD5E1] p-5 space-y-3 shadow-sm">
        <div className="flex items-start justify-between gap-3">
          <div className="space-y-1">
            <p className={`${isEkstra ? 'text-[19px]' : 'text-[17px]'} font-bold text-[#334155]`}>
              Selamat Datang,
            </p>
            <h1 className={`${isEkstra ? 'text-[28px]' : 'text-[24px]'} font-extrabold text-[#0F172A] leading-tight`}>
              {PATIENT_DATA.sapaan}
            </h1>
          </div>
          <button
            type="button"
            onClick={handleReadHome}
            aria-label="Bacakan halaman beranda dengan suara"
            className="min-h-[56px] min-w-[56px] px-3 rounded-2xl border-2 border-[#0A4D8C] bg-[#EFF6FF] text-[#0A4D8C] font-bold flex items-center justify-center gap-1.5 shrink-0 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A4D8C]"
          >
            <Volume2 className="w-6 h-6" aria-hidden="true" />
            <span className="text-[15px] font-extrabold">Baca</span>
          </button>
        </div>

        <StatusBadge tone="aktif" label="BPJS AKTIF & AMAN" isEkstra={isEkstra} />
        <p className={`${descSize} text-[#334155] font-semibold`}>
          {PATIENT_DATA.kelasRawat}
        </p>
      </div>

      {/* Active Ticket Banner — strictly positive view action to prevent accidental cancel */}
      {activeTicket ? (
        <div className="rounded-3xl bg-[#EFF6FF] border-2 border-[#0A4D8C] p-5 space-y-3 shadow-sm">
          <div className="flex items-center justify-between gap-2">
            <StatusBadge tone="terjadwal" label="TIKET ANTREAN AKTIF" isEkstra={isEkstra} />
          </div>
          <div className="flex items-baseline justify-between gap-3">
            <div>
              <p className="text-[15px] font-bold text-[#334155]">Nomor Antrean Anda</p>
              <p className="text-[44px] font-extrabold text-[#0A4D8C] leading-none tracking-tight">
                {activeTicket.nomorAntrean}
              </p>
            </div>
            <div className="text-right">
              <p className="text-[15px] font-bold text-[#334155]">Perkiraan Jam</p>
              <p className="text-[22px] font-extrabold text-[#0F172A]">
                {activeTicket.perkiraanDipanggil}
              </p>
            </div>
          </div>
          <p className={`${descSize} font-bold text-[#0F172A]`}>
            {activeTicket.namaFasilitas} — {activeTicket.hariLabel}
          </p>
          <p className="text-[15px] font-semibold text-[#334155]">
            Pasien: <span className="font-bold text-[#0F172A]">{activeTicket.namaPasien}</span>
          </p>
          <AccessibleButton
            variant="navy"
            size="xl"
            isEkstra={isEkstra}
            icon={<Ticket className="w-6 h-6" />}
            onClick={() => {
              onNavigateTab('tiket');
            }}
          >
            Buka Tiket Antrean Saya
          </AccessibleButton>
        </div>
      ) : null}

      <div className="space-y-3" role="group" aria-label="Menu Utama Esensial">
        <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
          Pilih Keperluan Anda:
        </h2>

        <button
          type="button"
          onClick={onStartBooking}
          className="w-full min-h-[96px] rounded-3xl bg-[#03543F] text-white border-2 border-[#023E2E] p-5 flex items-center gap-4 text-left shadow-sm hover:bg-[#024735] active:scale-[0.99] transition-transform cursor-pointer focus-visible:outline-4 focus-visible:outline-offset-2 focus-visible:outline-[#0A4D8C]"
        >
          <div className="p-3.5 rounded-2xl bg-white/15 shrink-0">
            <CalendarPlus className="w-8 h-8" aria-hidden="true" />
          </div>
          <div className="space-y-1">
            <span className={`block ${titleSize} font-extrabold leading-tight`}>
              1. Daftar Antrean Berobat
            </span>
            <span className={`block ${descSize} text-white/95 font-medium leading-snug`}>
              Ambil nomor ke Dokter Keluarga atau Rumah Sakit (2 langkah).
            </span>
          </div>
        </button>

        <button
          type="button"
          onClick={() => {
            onNavigateTab('kartu');
          }}
          className="w-full min-h-[92px] rounded-3xl bg-white text-[#0F172A] border-2 border-[#0F172A] p-5 flex items-center gap-4 text-left shadow-sm hover:bg-[#F1F5F9] active:scale-[0.99] transition-transform cursor-pointer focus-visible:outline-4 focus-visible:outline-offset-2 focus-visible:outline-[#0A4D8C]"
        >
          <div className="p-3.5 rounded-2xl bg-[#ECFDF5] text-[#03543F] border-2 border-[#03543F] shrink-0">
            <CreditCard className="w-8 h-8" aria-hidden="true" />
          </div>
          <div className="space-y-1">
            <span className={`block ${titleSize} font-extrabold leading-tight`}>
              2. Kartu BPJS Digital
            </span>
            <span className={`block ${descSize} text-[#334155] font-medium leading-snug`}>
              Tunjukkan kartu tegak &amp; jelas saat daftar di loket.
            </span>
          </div>
        </button>

        <button
          type="button"
          onClick={() => {
            onNavigateTab('tiket');
          }}
          className="w-full min-h-[92px] rounded-3xl bg-white text-[#0F172A] border-2 border-[#0F172A] p-5 flex items-center gap-4 text-left shadow-sm hover:bg-[#F1F5F9] active:scale-[0.99] transition-transform cursor-pointer focus-visible:outline-4 focus-visible:outline-offset-2 focus-visible:outline-[#0A4D8C]"
        >
          <div className="p-3.5 rounded-2xl bg-[#EFF6FF] text-[#0A4D8C] border-2 border-[#0A4D8C] shrink-0">
            <Ticket className="w-8 h-8" aria-hidden="true" />
          </div>
          <div className="space-y-1">
            <span className={`block ${titleSize} font-extrabold leading-tight`}>
              3. Tiket &amp; Jadwal Kontrol
            </span>
            <span className={`block ${descSize} text-[#334155] font-medium leading-snug`}>
              {activeTicket
                ? `Lihat nomor ${activeTicket.nomorAntrean} atau ubah kehadiran.`
                : 'Cek nomor antrean dan surat rujukan dokter.'}
            </span>
          </div>
        </button>

        <button
          type="button"
          onClick={() => {
            onNavigateTab('bantuan');
          }}
          className="w-full min-h-[92px] rounded-3xl bg-white text-[#991B1B] border-2 border-[#991B1B] p-5 flex items-center gap-4 text-left shadow-sm hover:bg-[#FEF2F2] active:scale-[0.99] transition-transform cursor-pointer focus-visible:outline-4 focus-visible:outline-offset-2 focus-visible:outline-[#0A4D8C]"
        >
          <div className="p-3.5 rounded-2xl bg-[#FEF2F2] text-[#991B1B] border-2 border-[#991B1B] shrink-0">
            <PhoneCall className="w-8 h-8" aria-hidden="true" />
          </div>
          <div className="space-y-1">
            <span className={`block ${titleSize} font-extrabold leading-tight`}>
              4. Bantuan &amp; Darurat (SOS)
            </span>
            <span className={`block ${descSize} text-[#334155] font-medium leading-snug`}>
              Panggil anak/pendamping, BPJS 165, atau ambulans.
            </span>
          </div>
        </button>
      </div>
    </section>
  );
}
