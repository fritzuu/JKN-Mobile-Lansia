import { useState } from 'react';
import { AuthScreen } from './components/screens/AuthScreen.tsx';
import { CardScreen } from './components/screens/CardScreen.tsx';
import { HelpSosScreen } from './components/screens/HelpSosScreen.tsx';
import { HomeScreen } from './components/screens/HomeScreen.tsx';
import { QueueWizardScreen } from './components/screens/QueueWizardScreen.tsx';
import { TicketScreen } from './components/screens/TicketScreen.tsx';
import { EvidenceSidebar } from './components/ui/EvidenceSidebar.tsx';
import { PhoneShell } from './components/ui/PhoneShell.tsx';
import { OriginalJknViewer } from './components/ui/OriginalJknViewer.tsx';
import { useElderPrefs } from './hooks/useElderPrefs.ts';
import { useQueueBooking } from './hooks/useQueueBooking.ts';
import type { TabRoute } from './schemas/jknSchemas.ts';
import { ArrowLeftRight, Sparkles } from 'lucide-react';

export function App() {
  const elder = useElderPrefs();
  const booking = useQueueBooking();
  const [activeTab, setActiveTab] = useState<TabRoute>('beranda');
  const [inBookingWizard, setInBookingWizard] = useState(false);
  const [wizardStep, setWizardStep] = useState<1 | 2>(1);

  const handleNavigateTab = (tab: TabRoute) => {
    setInBookingWizard(false);
    setWizardStep(1);
    setActiveTab(tab);

    if (!elder.prefs.autoVoice) return;
    if (tab === 'kartu') {
      elder.speakNow({
        clipId: 'tab-kartu',
        text: 'Menampilkan Kartu Indonesia Sehat BPJS Anda dalam posisi tegak dan jelas.',
      });
    } else if (tab === 'bantuan') {
      elder.speakNow({
        clipId: 'tab-bantuan',
        text: 'Halaman Bantuan dan Darurat. Anda dapat menghubungi keluarga, layanan BPJS satu enam lima, atau ambulans.',
      });
    } else if (tab === 'tiket' && !booking.activeTicket) {
      elder.speakNow({
        clipId: 'tab-tiket-kosong',
        text: 'Anda belum memiliki tiket antrean aktif. Tekan tombol hijau untuk mengambil antrean baru.',
      });
    }
  };

  const handleStartBooking = () => {
    booking.resetDraft();
    setActiveTab('beranda');
    setWizardStep(1);
    setInBookingWizard(true);
    if (elder.prefs.autoVoice) {
      elder.speakNow({
        clipId: 'wizard-step-1',
        text: 'Langkah 1 dari 2. Pilih tempat berobat dan waktu kunjungan Anda.',
      });
    }
  };

  const handleSyncFromOriginal = (category: string) => {
    if (category === 'kartu') {
      handleNavigateTab('kartu');
    } else if (category === 'faskes' || category === 'antrean') {
      handleNavigateTab('beranda');
      handleStartBooking();
    } else if (category === 'profil' || category === 'faq') {
      handleNavigateTab('bantuan');
    } else {
      handleNavigateTab('beranda');
    }
  };

  const scrollResetKey = `${String(elder.prefs.isAuthenticated)}-${activeTab}-${String(inBookingWizard)}-${String(wizardStep)}`;

  return (
    <div className="min-h-screen bg-[#CBD5E1] py-6 px-4 flex flex-col items-center">
      {/* Top Banner Navigation Header */}
      <header className="w-full max-w-[1000px] mb-6 flex flex-col sm:flex-row items-center justify-between gap-4 bg-white/90 backdrop-blur-md rounded-2xl p-4 border border-[#94A3B8] shadow-sm">
        <div className="flex items-center gap-3">
          <div className="p-2.5 rounded-xl bg-[#03543F] text-white">
            <Sparkles className="w-5 h-5" />
          </div>
          <div>
            <h1 className="text-[18px] font-black text-[#0F172A] leading-tight">
              Studi Komparasi Desain Interaksi Mobile JKN
            </h1>
            <p className="text-[13px] text-[#475569] font-medium">
              Sisi Kiri: Desain Asli Aplikasi Eksisting &bull; Sisi Kanan: Prototipe Inklusif Lansia (WCAG AAA)
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#F1F5F9] border border-[#CBD5E1] text-[12px] font-bold text-[#334155]">
            <ArrowLeftRight className="w-3.5 h-3.5 text-[#0A4D8C]" />
            Side-by-Side Comparison
          </span>
        </div>
      </header>

      {/* Two-Column Side-by-Side Comparison Container */}
      <div className="w-full max-w-[1000px] flex flex-col lg:flex-row items-center lg:items-start justify-center gap-8">
        {/* SISI KIRI: DESAIN ASLI EKSISTING */}
        <div className="w-full max-w-[430px] flex flex-col items-center">
          <div className="mb-2 text-center">
            <span className="text-[13px] font-black tracking-wider uppercase text-[#DC2626] bg-[#FEE2E2] px-3 py-1 rounded-full border border-[#FCA5A5]">
              ← Desain Asli (Eksisting)
            </span>
          </div>
          <OriginalJknViewer onSyncWithProto={handleSyncFromOriginal} />
        </div>

        {/* SISI KANAN: PROTOTIPE JKN LANSIA KAMI */}
        <div className="w-full max-w-[430px] flex flex-col items-center">
          <div className="mb-2 text-center">
            <span className="text-[13px] font-black tracking-wider uppercase text-[#03543F] bg-[#DCFCE7] px-3 py-1 rounded-full border border-[#86EFAC]">
              Prototipe JKN Lansia (Kami) →
            </span>
          </div>
          <PhoneShell
            activeTab={activeTab}
            textScale={elder.prefs.textScale}
            autoVoice={elder.prefs.autoVoice}
            hasActiveTicket={booking.activeTicket !== null}
            isAuthenticated={elder.prefs.isAuthenticated}
            scrollResetKey={scrollResetKey}
            onNavigateTab={handleNavigateTab}
            onToggleTextScale={elder.toggleTextScale}
            onToggleVoice={elder.toggleAutoVoice}
          >
            {!elder.prefs.isAuthenticated ? (
              <AuthScreen
                isEkstra={elder.isEkstra}
                onAuthenticated={(mode) => {
                  elder.loginWithMode(mode);
                  setActiveTab('beranda');
                }}
                onSpeak={elder.speakNow}
              />
            ) : inBookingWizard ? (
              <QueueWizardScreen
                isEkstra={elder.isEkstra}
                step={wizardStep}
                booking={booking}
                onStepChange={setWizardStep}
                onComplete={() => {
                  setInBookingWizard(false);
                  setWizardStep(1);
                  setActiveTab('tiket');
                }}
                onCancelWizard={() => {
                  setInBookingWizard(false);
                  setWizardStep(1);
                }}
                onSpeak={elder.speakNow}
              />
            ) : activeTab === 'beranda' ? (
              <HomeScreen
                isEkstra={elder.isEkstra}
                activeTicket={booking.activeTicket}
                onStartBooking={handleStartBooking}
                onNavigateTab={handleNavigateTab}
                onSpeak={elder.speakNow}
              />
            ) : activeTab === 'tiket' ? (
              <TicketScreen
                isEkstra={elder.isEkstra}
                activeTicket={booking.activeTicket}
                onStartBooking={handleStartBooking}
                onAdvanceStage={booking.advanceTicketStage}
                onCancelTicket={booking.cancelActiveTicket}
                onSpeak={elder.speakNow}
              />
            ) : activeTab === 'kartu' ? (
              <CardScreen isEkstra={elder.isEkstra} onSpeak={elder.speakNow} />
            ) : (
              <HelpSosScreen elder={elder} />
            )}
          </PhoneShell>
        </div>
      </div>

      {/* Academic Panel placed below comparison */}
      <EvidenceSidebar
        isAuthenticated={elder.prefs.isAuthenticated}
        onLockDemoAuth={elder.logoutToAuthScreen}
      />
    </div>
  );
}
