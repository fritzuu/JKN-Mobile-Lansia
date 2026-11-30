import { useState } from 'react';
import { AuthScreen } from './components/screens/AuthScreen.tsx';
import { CardScreen } from './components/screens/CardScreen.tsx';
import { HelpSosScreen } from './components/screens/HelpSosScreen.tsx';
import { HomeScreen } from './components/screens/HomeScreen.tsx';
import { QueueWizardScreen } from './components/screens/QueueWizardScreen.tsx';
import { TicketScreen } from './components/screens/TicketScreen.tsx';
import { EvidenceSidebar } from './components/ui/EvidenceSidebar.tsx';
import { PhoneShell } from './components/ui/PhoneShell.tsx';
import { useElderPrefs } from './hooks/useElderPrefs.ts';
import { useQueueBooking } from './hooks/useQueueBooking.ts';
import type { TabRoute } from './schemas/jknSchemas.ts';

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

  const scrollResetKey = `${String(elder.prefs.isAuthenticated)}-${activeTab}-${String(inBookingWizard)}-${String(wizardStep)}`;

  return (
    <div className="min-h-screen bg-[#E2E8F0] lg:py-8 lg:px-6 flex flex-col lg:flex-row items-center lg:items-start justify-center gap-8">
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

      <EvidenceSidebar
        isAuthenticated={elder.prefs.isAuthenticated}
        onLockDemoAuth={elder.logoutToAuthScreen}
      />
    </div>
  );
}
