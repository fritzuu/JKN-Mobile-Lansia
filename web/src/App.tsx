import { useMemo, useState } from 'react';
import { ArrowLeftRight, Sparkles } from 'lucide-react';
import { AuthScreen } from './components/screens/AuthScreen.tsx';
import { CardScreen } from './components/screens/CardScreen.tsx';
import { HelpSosScreen, type HelpSectionTab } from './components/screens/HelpSosScreen.tsx';
import { HomeScreen, type HomeFeatureDestination } from './components/screens/HomeScreen.tsx';
import { MenuLainnyaScreen, type MenuFeatureId } from './components/screens/MenuLainnyaScreen.tsx';
import { NotificationsScreen } from './components/screens/NotificationsScreen.tsx';
import { ProfileScreen } from './components/screens/ProfileScreen.tsx';
import { QueueWizardScreen } from './components/screens/QueueWizardScreen.tsx';
import { RegisterWizardScreen } from './components/screens/RegisterWizardScreen.tsx';
import { TicketScreen, type TicketSubTab } from './components/screens/TicketScreen.tsx';
import { EvidenceSidebar } from './components/ui/EvidenceSidebar.tsx';
import { OriginalJknViewer } from './components/ui/OriginalJknViewer.tsx';
import { PhoneShell } from './components/ui/PhoneShell.tsx';
import { useElderAccount } from './hooks/useElderAccount.ts';
import { useElderPrefs } from './hooks/useElderPrefs.ts';
import { useQueueBooking } from './hooks/useQueueBooking.ts';
import type { TabRoute, VoicePrompt } from './schemas/jknSchemas.ts';

type SubScreenRoute =
  | 'none'
  | 'kartu'
  | 'tiket'
  | 'obat'
  | 'riwayat'
  | 'bantuan';

const SUBSCREEN_TITLES: Record<Exclude<SubScreenRoute, 'none'>, string> = {
  kartu: 'Kartu & Faskes JKN',
  tiket: 'Tiket Antrean Saya',
  obat: 'Pengingat Minum Obat',
  riwayat: 'Riwayat Pelayanan',
  bantuan: 'Bantuan & Darurat SOS',
};

export function App() {
  const elder = useElderPrefs();
  const {
    account,
    facilityOptions,
    registerNewAccount,
    addEmergencyContact,
    updateEmergencyContact,
    setPrimaryEmergencyContact,
    removeEmergencyContact,
    setMedicationTaken,
    addMedication,
    removeMedication,
    updateFktpOrAddress,
    saveScreeningResult,
    switchActiveProfile,
    resetToDemoAccount,
  } = useElderAccount();

  const booking = useQueueBooking(
    account.activeProfile,
    account.familyMembers,
    facilityOptions,
  );

  const [activeTab, setActiveTab] = useState<TabRoute>('beranda');
  const [subScreen, setSubScreen] = useState<SubScreenRoute>('none');
  const [helpSection, setHelpSection] = useState<HelpSectionTab>('sos');
  const [inBookingWizard, setInBookingWizard] = useState(false);
  const [showRegisterWizard, setShowRegisterWizard] = useState(false);
  const [showComfortDrawer, setShowComfortDrawer] = useState(false);
  const [wizardStep, setWizardStep] = useState<1 | 2>(1);
  const [showMobileOriginal, setShowMobileOriginal] = useState(false);

  const pendingMedsCount = useMemo(
    () => account.medications.filter((m) => !m.sudahDiminum).length,
    [account.medications],
  );

  const notificationCount = pendingMedsCount + (booking.activeTicket ? 1 : 0);

  const speakForAccount = (prompt: VoicePrompt) => {
    elder.speakNow(prompt, account.isCustomAccount);
  };

  const resetOverlays = () => {
    setInBookingWizard(false);
    setShowRegisterWizard(false);
    setShowComfortDrawer(false);
    setSubScreen('none');
    setWizardStep(1);
  };

  const handleNavigateTab = (tab: TabRoute) => {
    resetOverlays();
    setActiveTab(tab);

    if (!elder.prefs.autoVoice) return;
    if (tab === 'notifikasi') {
      speakForAccount({
        text: `Ada ${String(pendingMedsCount)} jadwal obat belum diminum${booking.activeTicket ? ' dan satu tiket antrean aktif' : ''}.`,
      });
    } else if (tab === 'menu') {
      speakForAccount({
        text: 'Menu Lainnya. Anda dapat mencari fitur atau memilih pendaftaran, obat, lokasi faskes, atau darurat SOS.',
      });
    }
  };

  const handleStartBooking = () => {
    booking.resetDraft();
    setShowRegisterWizard(false);
    setSubScreen('none');
    setWizardStep(1);
    setInBookingWizard(true);
    if (elder.prefs.autoVoice) {
      speakForAccount({
        clipId: account.isCustomAccount ? undefined : 'wizard-step-1',
        text: 'Langkah 1 dari 2. Pilih tempat berobat dan waktu kunjungan Anda.',
      });
    }
  };

  const handleOpenDestination = (dest: HomeFeatureDestination) => {
    elder.playCue('tap');
    setInBookingWizard(false);
    setShowRegisterWizard(false);
    if (dest === 'antre') {
      handleStartBooking();
      return;
    }
    if (dest === 'kartu') {
      setSubScreen('kartu');
      if (elder.prefs.autoVoice) {
        speakForAccount({
          clipId: account.isCustomAccount ? undefined : 'tab-kartu',
          text: `Menampilkan Kartu Digital dan Faskes atas nama ${account.activeProfile.nama}.`,
        });
      }
      return;
    }
    if (dest === 'tiket' || dest === 'obat') {
      setSubScreen(dest);
      return;
    }
    setHelpSection(dest === 'panduan' ? 'panduan' : 'sos');
    setSubScreen('bantuan');
  };

  const handleMenuFeature = (id: MenuFeatureId) => {
    elder.playCue('tap');
    switch (id) {
      case 'register':
        setShowRegisterWizard(true);
        break;
      case 'obat':
        setSubScreen('obat');
        break;
      case 'skrining':
        setHelpSection('skrining');
        setSubScreen('bantuan');
        break;
      case 'faskes':
        handleStartBooking();
        break;
      case 'ubah-data':
        setSubScreen('kartu');
        break;
      case 'sos':
        setHelpSection('sos');
        setSubScreen('bantuan');
        break;
      case 'panduan':
        setHelpSection('panduan');
        setSubScreen('bantuan');
        break;
    }
  };

  const handleSyncFromOriginal = (category: string) => {
    if (!elder.prefs.isAuthenticated) {
      if (category === 'registrasi') {
        setShowRegisterWizard(true);
      }
      return;
    }
    if (category === 'kartu') {
      handleOpenDestination('kartu');
    } else if (category === 'faskes' || category === 'antrean') {
      handleStartBooking();
    } else if (category === 'profil') {
      handleNavigateTab('profil');
    } else if (category === 'faq') {
      handleOpenDestination('panduan');
    } else {
      handleNavigateTab('beranda');
    }
  };

  const pageTitle = showRegisterWizard
    ? 'Pendaftaran Peserta Baru'
    : inBookingWizard
      ? 'Antrean Online'
      : subScreen !== 'none'
        ? SUBSCREEN_TITLES[subScreen]
        : null;

  const ticketSubTab: TicketSubTab =
    subScreen === 'obat' ? 'obat' : subScreen === 'riwayat' ? 'riwayat' : 'tiket';

  const scrollResetKey = `${String(elder.prefs.isAuthenticated)}-${String(showRegisterWizard)}-${activeTab}-${subScreen}-${helpSection}-${String(inBookingWizard)}-${String(wizardStep)}`;

  return (
    <div className="min-h-screen bg-[#E6EEF8] py-6 px-4 flex flex-col items-center">
      {/* Top Banner Navigation Header */}
      <header className="w-full max-w-[1000px] mb-6 flex flex-col sm:flex-row items-center justify-between gap-4 bg-[#FFFFFF]/95 backdrop-blur-md rounded-2xl p-4 border border-[#CBD5E1] shadow-sm">
        <div className="flex items-center gap-3">
          <div className="p-2.5 rounded-xl bg-[#0A56B3] text-white">
            <Sparkles className="w-5 h-5" />
          </div>
          <div>
            <h1 className="text-[18px] font-black text-[#0F172A] leading-tight">
              Studi Komparasi Desain Interaksi Mobile JKN
            </h1>
            <p className="text-[13px] text-[#334155] font-medium">
              Sisi Kiri: Desain Asli Eksisting &bull; Sisi Kanan: Prototipe Inklusif Mode Lansia v3.0
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => {
              setShowMobileOriginal((prev) => !prev);
            }}
            className="lg:hidden inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-[#FEF2F2] border border-[#FCA5A5] text-[13px] font-extrabold text-[#B91C1C] cursor-pointer"
          >
            <ArrowLeftRight className="w-4 h-4" aria-hidden="true" />
            <span>{showMobileOriginal ? 'Sembunyikan Asli' : 'Bandingkan Asli'}</span>
          </button>
          <span className="hidden lg:inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#EFF6FF] border border-[#BFDBFE] text-[12px] font-bold text-[#0A56B3]">
            <ArrowLeftRight className="w-3.5 h-3.5" />
            Side-by-Side Comparison
          </span>
        </div>
      </header>

      {/* Two-Column Side-by-Side Comparison Container */}
      <div className="w-full max-w-[1000px] flex flex-col lg:flex-row items-center lg:items-start justify-center gap-8">
        {/* SISI KIRI: DESAIN ASLI EKSISTING */}
        <div
          className={`w-full max-w-[430px] flex-col items-center ${
            showMobileOriginal ? 'flex' : 'hidden lg:flex'
          }`}
        >
          <div className="mb-2 text-center">
            <span className="text-[13px] font-black tracking-wider uppercase text-[#B91C1C] bg-[#FEE2E2] px-3 py-1 rounded-full border border-[#FCA5A5]">
              ← Desain Asli (Eksisting)
            </span>
          </div>
          <OriginalJknViewer onSyncWithProto={handleSyncFromOriginal} />
        </div>

        {/* SISI KANAN: PROTOTIPE JKN LANSIA KAMI */}
        <div className="w-full max-w-[430px] flex flex-col items-center">
          <div className="mb-2 text-center">
            <span className="text-[13px] font-black tracking-wider uppercase text-[#0A56B3] bg-[#DBEAFE] px-3 py-1 rounded-full border border-[#93C5FD]">
              Prototipe JKN Mode Lansia →
            </span>
          </div>
          <PhoneShell
            activeTab={activeTab}
            pageTitle={pageTitle}
            prefs={elder.prefs}
            notificationCount={notificationCount}
            isAuthenticated={elder.prefs.isAuthenticated && !showRegisterWizard}
            showComfortDrawer={showComfortDrawer}
            scrollResetKey={scrollResetKey}
            onNavigateTab={handleNavigateTab}
            onBackFromSubScreen={() => {
              if (showRegisterWizard) {
                setShowRegisterWizard(false);
              } else if (inBookingWizard) {
                setInBookingWizard(false);
              } else if (subScreen !== 'none') {
                setSubScreen('none');
              } else {
                setActiveTab('beranda');
              }
            }}
            onGoHome={() => {
              handleNavigateTab('beranda');
            }}
            onSetTextScale={elder.setTextScale}
            onApplyPreset={elder.applyPreset}
            onToggleWarmAntiGlare={elder.toggleWarmAntiGlare}
            onToggleHighContrastBorders={elder.toggleHighContrastBorders}
            onToggleLargeTouchSpacing={elder.toggleLargeTouchSpacing}
            onToggleReduceMotion={elder.toggleReduceMotion}
            onToggleVoice={elder.toggleAutoVoice}
            onToggleTactile={elder.toggleTactileFeedback}
            onSpeakSettingsGuide={() => {
              speakForAccount({
                text: 'Pengaturan Mode Lansia membantu mata buram dengan huruf Jumbo, mata silau dengan layar hangat, atau tangan gemetar dengan tombol lebih tinggi.',
              });
            }}
            onCloseComfortDrawer={() => {
              setShowComfortDrawer(false);
            }}
          >
            {showRegisterWizard ? (
              <RegisterWizardScreen
                isEkstra={elder.isEkstra}
                onCompleteRegistration={(input) => {
                  const newAcc = registerNewAccount(input);
                  booking.cancelActiveTicket();
                  elder.loginWithMode('pendamping');
                  elder.playCue('confirm');
                  resetOverlays();
                  setActiveTab('beranda');
                  speakForAccount({
                    text: `Pendaftaran akun JKN untuk ${newAcc.activeProfile.sapaan} dan kontak darurat berhasil disimpan.`,
                  });
                }}
                onCancel={() => {
                  setShowRegisterWizard(false);
                }}
                onSpeak={speakForAccount}
              />
            ) : !elder.prefs.isAuthenticated ? (
              <AuthScreen
                isEkstra={elder.isEkstra}
                activeProfile={account.activeProfile}
                expectedPin={account.pinCode}
                isCustomAccount={account.isCustomAccount}
                onAuthenticated={(mode) => {
                  elder.playCue('confirm');
                  elder.loginWithMode(mode);
                  resetOverlays();
                  setActiveTab('beranda');
                }}
                onStartRegister={() => {
                  elder.playCue('tap');
                  setShowRegisterWizard(true);
                }}
                onResetDemoAccount={() => {
                  resetToDemoAccount();
                  booking.cancelActiveTicket();
                }}
                onOpenComfortDrawer={() => {
                  elder.playCue('tap');
                  setShowComfortDrawer(true);
                }}
                onSpeak={speakForAccount}
              />
            ) : inBookingWizard ? (
              <QueueWizardScreen
                isEkstra={elder.isEkstra}
                isCustomAccount={account.isCustomAccount}
                familyMembers={account.familyMembers}
                facilityOptions={facilityOptions}
                step={wizardStep}
                booking={booking}
                onStepChange={setWizardStep}
                onComplete={() => {
                  elder.playCue('confirm');
                  setInBookingWizard(false);
                  setWizardStep(1);
                  setSubScreen('tiket');
                }}
                onCancelWizard={() => {
                  setInBookingWizard(false);
                  setWizardStep(1);
                }}
                onSpeak={speakForAccount}
              />
            ) : subScreen === 'kartu' ? (
              <CardScreen
                isEkstra={elder.isEkstra}
                isJumbo={elder.isJumbo}
                isCustomAccount={account.isCustomAccount}
                activeProfile={account.activeProfile}
                familyMembers={account.familyMembers}
                onUpdateFktpOrAddress={(fktpId, alamatBaru) => {
                  elder.playCue('confirm');
                  updateFktpOrAddress(fktpId, alamatBaru);
                }}
                onSpeak={speakForAccount}
              />
            ) : subScreen === 'tiket' || subScreen === 'obat' || subScreen === 'riwayat' ? (
              <TicketScreen
                isEkstra={elder.isEkstra}
                isJumbo={elder.isJumbo}
                isCustomAccount={account.isCustomAccount}
                activeSubTab={ticketSubTab}
                onChangeSubTab={(nextTab) => {
                  setSubScreen(nextTab);
                }}
                activeTicket={booking.activeTicket}
                facilityOptions={facilityOptions}
                medications={account.medications}
                visitHistory={account.visitHistory}
                onStartBooking={handleStartBooking}
                onAdvanceStage={(nextStage) => {
                  elder.playCue('confirm');
                  booking.advanceTicketStage(nextStage);
                }}
                onCancelTicket={() => {
                  elder.playCue('alert');
                  booking.cancelActiveTicket();
                }}
                onSetMedicationTaken={(id, taken) => {
                  elder.playCue(taken ? 'confirm' : 'tap');
                  setMedicationTaken(id, taken);
                }}
                onAddMedication={(input) => {
                  elder.playCue('confirm');
                  addMedication(input);
                }}
                onRemoveMedication={(id) => {
                  elder.playCue('alert');
                  removeMedication(id);
                }}
                onConfirmCue={() => {
                  elder.playCue('confirm');
                }}
                onSpeak={speakForAccount}
              />
            ) : subScreen === 'bantuan' ? (
              <HelpSosScreen
                elder={elder}
                activeSection={helpSection}
                onChangeSection={setHelpSection}
                contacts={account.emergencyContacts}
                lastScreening={account.lastScreening}
                onAddContact={(input) => {
                  elder.playCue('confirm');
                  addEmergencyContact(input);
                }}
                onUpdateContact={(updated) => {
                  elder.playCue('confirm');
                  updateEmergencyContact(updated);
                }}
                onSetPrimaryContact={(id) => {
                  elder.playCue('confirm');
                  setPrimaryEmergencyContact(id);
                }}
                onRemoveContact={(id) => {
                  elder.playCue('alert');
                  removeEmergencyContact(id);
                }}
                onSaveScreening={(res) => {
                  elder.playCue('confirm');
                  saveScreeningResult(res);
                }}
              />
            ) : activeTab === 'beranda' ? (
              <HomeScreen
                isEkstra={elder.isEkstra}
                isJumbo={elder.isJumbo}
                isCustomAccount={account.isCustomAccount}
                activeProfile={account.activeProfile}
                activeTicket={booking.activeTicket}
                pendingMedsCount={pendingMedsCount}
                onNavigateFeature={handleOpenDestination}
                onOpenComfortDrawer={() => {
                  elder.playCue('tap');
                  setShowComfortDrawer(true);
                }}
                onSpeak={speakForAccount}
              />
            ) : activeTab === 'menu' ? (
              <MenuLainnyaScreen
                isEkstra={elder.isEkstra}
                onSelectFeature={handleMenuFeature}
              />
            ) : activeTab === 'notifikasi' ? (
              <NotificationsScreen
                isEkstra={elder.isEkstra}
                isJumbo={elder.isJumbo}
                activeTicket={booking.activeTicket}
                medications={account.medications}
                lastScreening={account.lastScreening}
                onOpenTicket={() => {
                  setSubScreen('tiket');
                }}
                onOpenMeds={() => {
                  setSubScreen('obat');
                }}
                onMarkMedTaken={(id) => {
                  elder.playCue('confirm');
                  setMedicationTaken(id, true);
                }}
                onOpenScreening={() => {
                  setHelpSection('skrining');
                  setSubScreen('bantuan');
                }}
                onSpeak={speakForAccount}
              />
            ) : (
              <ProfileScreen
                isEkstra={elder.isEkstra}
                isJumbo={elder.isJumbo}
                activeProfile={account.activeProfile}
                familyMembers={account.familyMembers}
                contacts={account.emergencyContacts}
                onSelectFamilyMember={(memberId) => {
                  elder.playCue('confirm');
                  switchActiveProfile(memberId);
                }}
                onOpenCard={() => {
                  setSubScreen('kartu');
                }}
                onOpenContacts={() => {
                  setHelpSection('sos');
                  setSubScreen('bantuan');
                }}
                onOpenComfortDrawer={() => {
                  elder.playCue('tap');
                  setShowComfortDrawer(true);
                }}
                onOpenRegister={() => {
                  setShowRegisterWizard(true);
                }}
                onLogout={() => {
                  resetOverlays();
                  elder.logoutToAuthScreen();
                }}
              />
            )}
          </PhoneShell>
        </div>
      </div>

      {/* Academic Panel placed below comparison */}
      <EvidenceSidebar
        isAuthenticated={elder.prefs.isAuthenticated}
        onLockDemoAuth={() => {
          resetOverlays();
          elder.logoutToAuthScreen();
        }}
      />
    </div>
  );
}
