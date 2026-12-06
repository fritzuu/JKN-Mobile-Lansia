import { Suspense, lazy, useCallback, useMemo, useRef, useState } from 'react';
import { Activity, ArrowLeftRight, Sparkles } from 'lucide-react';
import { AuthScreen } from './components/screens/AuthScreen.tsx';
import type { HelpSectionTab } from './components/screens/HelpSosScreen.tsx';
import { HomeScreen, type HomeFeatureDestination } from './components/screens/HomeScreen.tsx';
import type { MenuFeatureId } from './components/screens/MenuLainnyaScreen.tsx';
import type { TicketSubTab } from './components/screens/TicketScreen.tsx';
import { PhoneShell } from './components/ui/PhoneShell.tsx';

const CardScreen = lazy(() =>
  import('./components/screens/CardScreen.tsx').then((m) => ({ default: m.CardScreen })),
);
const FaskesPortalScreen = lazy(() =>
  import('./components/screens/FaskesPortalScreen.tsx').then((m) => ({
    default: m.FaskesPortalScreen,
  })),
);
const HelpSosScreen = lazy(() =>
  import('./components/screens/HelpSosScreen.tsx').then((m) => ({ default: m.HelpSosScreen })),
);
const MenuLainnyaScreen = lazy(() =>
  import('./components/screens/MenuLainnyaScreen.tsx').then((m) => ({
    default: m.MenuLainnyaScreen,
  })),
);
const NotificationsScreen = lazy(() =>
  import('./components/screens/NotificationsScreen.tsx').then((m) => ({
    default: m.NotificationsScreen,
  })),
);
const ProfileScreen = lazy(() =>
  import('./components/screens/ProfileScreen.tsx').then((m) => ({ default: m.ProfileScreen })),
);
const QueueWizardScreen = lazy(() =>
  import('./components/screens/QueueWizardScreen.tsx').then((m) => ({
    default: m.QueueWizardScreen,
  })),
);
const RegisterWizardScreen = lazy(() =>
  import('./components/screens/RegisterWizardScreen.tsx').then((m) => ({
    default: m.RegisterWizardScreen,
  })),
);
const TicketScreen = lazy(() =>
  import('./components/screens/TicketScreen.tsx').then((m) => ({ default: m.TicketScreen })),
);
const EvidenceSidebar = lazy(() =>
  import('./components/ui/EvidenceSidebar.tsx').then((m) => ({ default: m.EvidenceSidebar })),
);
const OriginalJknViewer = lazy(() =>
  import('./components/ui/OriginalJknViewer.tsx').then((m) => ({
    default: m.OriginalJknViewer,
  })),
);
import {
  formatIndonesianDateShort,
  resolveDateFromDayId,
  toIsoDateOnly,
} from './data/mockPatientData.ts';
import { useClinicalSync } from './hooks/useClinicalSync.ts';
import { useElderAccount } from './hooks/useElderAccount.ts';
import { useElderPrefs } from './hooks/useElderPrefs.ts';
import { useQueueBooking } from './hooks/useQueueBooking.ts';
import {
  FollowUpScheduleSchema,
  ReferralRecordSchema,
  VisitHistoryItemSchema,
  type DayOption,
  type QueueFlowType,
  type ReferralHospitalOption,
  type SpecialistDoctorOption,
  type TabRoute,
  type VoicePrompt,
} from './schemas/jknSchemas.ts';
import { buildScreenVoicePrompt } from './services/voiceFlowScripts.ts';
import type { SyncClinicalState } from './services/clinicalSyncReducer.ts';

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
    activeReferralFor,
    activeFollowUpFor,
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
    completeFktpWithoutReferral,
    issueFktpReferral,
    completeFkrtlWithoutFollowUp,
    scheduleFkrtlFollowUp,
    markFollowUpBooked,
    recordBranchVisitNote,
    applySyncedClinicalFields,
  } = useElderAccount();

  const booking = useQueueBooking(
    account.activeProfile,
    account.familyMembers,
    facilityOptions,
  );
  const { setTicketFromSync } = booking;

  const prevRemoteRef = useRef<{
    statusTahap: string | null;
    referralCount: number;
    followUpCount: number;
  }>({
    statusTahap: null,
    referralCount: 0,
    followUpCount: 0,
  });

  const handleRemoteSyncState = useCallback(
    (remote: SyncClinicalState) => {
      const nextStatus = remote.activeTicket?.statusTahap ?? null;
      const nextRefCount = remote.referrals.filter((r) => r.aktif).length;
      const nextFuCount = remote.followUpSchedules.filter((f) => f.aktif).length;
      const prev = prevRemoteRef.current;

      if (
        remote.activeTicket &&
        prev.statusTahap !== 'dipanggil' &&
        nextStatus === 'dipanggil'
      ) {
        elder.playCue('queueCall');
        elder.speakAfterDelay(
          {
            forceDynamicTts: true,
            text: `Giliran Anda sekarang! Nomor antrean ${remote.activeTicket.nomorAntrean} di ${remote.activeTicket.namaFasilitas}, silakan masuk ke ${remote.activeTicket.namaPoli}.`,
          },
          850,
          account.isCustomAccount,
        );
      } else if (
        nextRefCount > prev.referralCount ||
        nextFuCount > prev.followUpCount
      ) {
        elder.playCue('referralReady');
        if (elder.prefs.autoVoice && remote.lastEventMessage) {
          elder.speakAfterDelay(
            { forceDynamicTts: true, text: remote.lastEventMessage },
            650,
            account.isCustomAccount,
          );
        }
      }

      prevRemoteRef.current = {
        statusTahap: nextStatus,
        referralCount: nextRefCount,
        followUpCount: nextFuCount,
      };

      setTicketFromSync(remote.activeTicket);
      applySyncedClinicalFields({
        referrals: remote.referrals,
        followUpSchedules: remote.followUpSchedules,
        visitHistory: remote.visitHistory,
      });
    },
    [account.isCustomAccount, applySyncedClinicalFields, elder, setTicketFromSync],
  );

  const clinicalSync = useClinicalSync({
    onRemoteState: handleRemoteSyncState,
  });

  const activeReferral = activeReferralFor(account.activeProfile.id);
  const activeFollowUp = activeFollowUpFor(account.activeProfile.id);

  const [activeTab, setActiveTab] = useState<TabRoute>('beranda');
  const [subScreen, setSubScreen] = useState<SubScreenRoute>('none');
  const [helpSection, setHelpSection] = useState<HelpSectionTab>('sos');
  const [inBookingWizard, setInBookingWizard] = useState(false);
  const [queueFlow, setQueueFlow] = useState<QueueFlowType | null>(null);
  const [showRegisterWizard, setShowRegisterWizard] = useState(false);
  const [showComfortDrawer, setShowComfortDrawer] = useState(false);
  const [showMobileOriginal, setShowMobileOriginal] = useState(false);
  const [leftColumnMode, setLeftColumnMode] = useState<'original' | 'faskes'>('original');

  const pendingMedsCount = useMemo(
    () => account.medications.filter((m) => !m.sudahDiminum).length,
    [account.medications],
  );

  const notificationCount =
    pendingMedsCount +
    (booking.activeTicket ? 1 : 0) +
    (activeFollowUp ? 1 : 0) +
    (activeReferral ? 1 : 0);

  const speakForAccount = (prompt: VoicePrompt) => {
    elder.speakNow(prompt, account.isCustomAccount);
  };

  const handleToggleVoiceGuide = () => {
    if (elder.isSpeaking) {
      elder.playCue('tap');
      elder.stopVoice();
      return;
    }
    speakForAccount(
      buildScreenVoicePrompt({
        activeTab,
        subScreen,
        helpSection,
        inBookingWizard,
        queueFlow,
        activeProfile: account.activeProfile,
        activeTicket: booking.activeTicket,
        activeReferral,
        activeFollowUp,
        pendingMedsCount,
      }),
    );
  };

  const resetOverlays = () => {
    elder.stopVoice();
    setInBookingWizard(false);
    setQueueFlow(null);
    setShowRegisterWizard(false);
    setShowComfortDrawer(false);
    setSubScreen('none');
  };

  const handleNavigateTab = (tab: TabRoute) => {
    resetOverlays();
    setActiveTab(tab);

    if (!elder.prefs.autoVoice) return;
    speakForAccount(
      buildScreenVoicePrompt({
        activeTab: tab,
        subScreen: 'none',
        helpSection,
        inBookingWizard: false,
        queueFlow: null,
        activeProfile: account.activeProfile,
        activeTicket: booking.activeTicket,
        activeReferral,
        activeFollowUp,
        pendingMedsCount,
      }),
    );
  };

  const handleStartBooking = (flow: QueueFlowType | null = null) => {
    elder.stopVoice();
    setShowRegisterWizard(false);
    setSubScreen('none');
    setQueueFlow(flow);
    setInBookingWizard(true);
    if (elder.prefs.autoVoice) {
      speakForAccount(
        buildScreenVoicePrompt({
          activeTab,
          subScreen: 'none',
          helpSection,
          inBookingWizard: true,
          queueFlow: flow,
          activeProfile: account.activeProfile,
          activeTicket: booking.activeTicket,
          activeReferral,
          activeFollowUp,
          pendingMedsCount,
        }),
      );
    }
  };

  const handleOpenDestination = (dest: HomeFeatureDestination) => {
    elder.playCue('tap');
    elder.stopVoice();
    setInBookingWizard(false);
    setShowRegisterWizard(false);
    if (dest === 'antre') {
      handleStartBooking();
      return;
    }
    if (dest === 'kartu') {
      setSubScreen('kartu');
      if (elder.prefs.autoVoice) {
        speakForAccount(
          buildScreenVoicePrompt({
            activeTab,
            subScreen: 'kartu',
            helpSection,
            inBookingWizard: false,
            queueFlow: null,
            activeProfile: account.activeProfile,
            activeTicket: booking.activeTicket,
            activeReferral,
            activeFollowUp,
            pendingMedsCount,
          }),
        );
      }
      return;
    }
    if (dest === 'tiket' || dest === 'obat') {
      setSubScreen(dest);
      if (elder.prefs.autoVoice) {
        speakForAccount(
          buildScreenVoicePrompt({
            activeTab,
            subScreen: dest,
            helpSection,
            inBookingWizard: false,
            queueFlow: null,
            activeProfile: account.activeProfile,
            activeTicket: booking.activeTicket,
            activeReferral,
            activeFollowUp,
            pendingMedsCount,
          }),
        );
      }
      return;
    }
    const nextHelp = dest === 'panduan' ? 'panduan' : 'sos';
    setHelpSection(nextHelp);
    setSubScreen('bantuan');
    if (elder.prefs.autoVoice) {
      speakForAccount(
        buildScreenVoicePrompt({
          activeTab,
          subScreen: 'bantuan',
          helpSection: nextHelp,
          inBookingWizard: false,
          queueFlow: null,
          activeProfile: account.activeProfile,
          activeTicket: booking.activeTicket,
          activeReferral,
          activeFollowUp,
          pendingMedsCount,
        }),
      );
    }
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

  const handlePortalFktpFinish = (diag: string, resep: string) => {
    const ticket = clinicalSync.syncState.activeTicket ?? booking.activeTicket;
    if (!ticket) return;
    elder.playCue('confirm');
    completeFktpWithoutReferral(ticket, diag, resep);
    booking.cancelActiveTicket();
    clinicalSync.dispatchAction({
      type: 'doctor:fktp_finish',
      historyItem: VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: ticket.tenagaMedis || 'Dokter Faskes 1',
        diagnosaRingkas: diag.trim() || `Selesai ditangani di Faskes 1 (${ticket.keluhan})`,
        resepObat: resep.trim() || 'Resep obat rawat jalan Faskes 1',
      }),
    });
  };

  const handlePortalIssueReferral = (payload: {
    hospital: ReferralHospitalOption;
    specialist: SpecialistDoctorOption;
    plannedDay: DayOption;
    plannedJam: string;
    diagnosaAwal: string;
  }) => {
    const ticket = clinicalSync.syncState.activeTicket ?? booking.activeTicket;
    if (!ticket) return;
    elder.playCue('confirm');
    const referral = issueFktpReferral({ ...payload, ticket });
    booking.cancelActiveTicket();
    const plannedDate = resolveDateFromDayId(payload.plannedDay.id);
    const issuedDate = new Date(Date.UTC(2026, 10, 29));
    const expiryDate = new Date(issuedDate.getTime() + 90 * 86_400_000);
    const syncedReferral = ReferralRecordSchema.parse({
      ...referral,
      rencanaTanggalIso: toIsoDateOnly(plannedDate),
      tanggalKedaluwarsaLabel: formatIndonesianDateShort(expiryDate),
    });
    clinicalSync.dispatchAction({
      type: 'doctor:fktp_refer',
      referral: syncedReferral,
      historyItem: VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: ticket.tenagaMedis || 'Dokter Faskes 1',
        diagnosaRingkas: `${syncedReferral.diagnosaAwal} — Dirujuk ke ${payload.hospital.nama} (${payload.specialist.poli})`,
        resepObat: `Surat Rujukan ${syncedReferral.nomorRujukan} (berlaku 3 bulan s/d ${syncedReferral.tanggalKedaluwarsaLabel})`,
      }),
    });
  };

  const handlePortalFkrtlFinish = (diag: string, resep: string) => {
    const ticket = clinicalSync.syncState.activeTicket ?? booking.activeTicket;
    if (!ticket) return;
    elder.playCue('confirm');
    completeFkrtlWithoutFollowUp(ticket, diag, resep);
    booking.cancelActiveTicket();
    clinicalSync.dispatchAction({
      type: 'doctor:fkrtl_finish',
      historyItem: VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: ticket.tenagaMedis || 'Dokter Spesialis',
        diagnosaRingkas: diag.trim() || 'Pemeriksaan spesialis selesai — tidak perlu kontrol ulang',
        resepObat: resep.trim() || 'Lanjutkan obat rutin sesuai anjuran',
      }),
    });
  };

  const handlePortalFkrtlFollowUp = (payload: {
    nextControlDay: DayOption;
    nextControlJam: string;
    catatanDokter: string;
  }) => {
    const ticket = clinicalSync.syncState.activeTicket ?? booking.activeTicket;
    if (!ticket) return;
    elder.playCue('confirm');
    const schedule = scheduleFkrtlFollowUp({ ...payload, ticket });
    booking.cancelActiveTicket();
    const syncedFollowUp = FollowUpScheduleSchema.parse(schedule);
    clinicalSync.dispatchAction({
      type: 'doctor:fkrtl_followup',
      followUp: syncedFollowUp,
      historyItem: VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: syncedFollowUp.dokterSpesialis,
        diagnosaRingkas: `${syncedFollowUp.catatanDokter} — Jadwal kontrol: ${syncedFollowUp.tanggalKontrolLabel}`,
        resepObat: 'Obat rutin dilanjutkan hingga kontrol berikutnya',
      }),
    });
  };

  const handlePortalBranchFinish = () => {
    const ticket = clinicalSync.syncState.activeTicket ?? booking.activeTicket;
    if (!ticket) return;
    elder.playCue('confirm');
    recordBranchVisitNote(ticket);
    booking.cancelActiveTicket();
    clinicalSync.dispatchAction({
      type: 'doctor:branch_finish',
      historyItem: VisitHistoryItemSchema.parse({
        id: `visit-${String(Date.now())}`,
        tanggal: ticket.tanggalLengkap,
        namaFasilitas: ticket.namaFasilitas,
        poli: ticket.namaPoli,
        dokter: 'Petugas Layanan BPJS',
        diagnosaRingkas: `Layanan ${ticket.namaPoli} selesai`,
        resepObat: 'Administrasi kepesertaan selesai',
      }),
    });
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

  const scrollResetKey = `${String(elder.prefs.isAuthenticated)}-${String(showRegisterWizard)}-${activeTab}-${subScreen}-${helpSection}-${String(inBookingWizard)}-${queueFlow ?? 'selector'}`;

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

        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            onClick={() => {
              setLeftColumnMode((prev) => (prev === 'original' ? 'faskes' : 'original'));
            }}
            className={`inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl border text-[13px] font-extrabold cursor-pointer ${
              leftColumnMode === 'faskes'
                ? 'bg-[#03543F] border-[#023E2E] text-white'
                : 'bg-[#EFF6FF] border-[#93C5FD] text-[#0A56B3]'
            }`}
          >
            <Activity className="w-4 h-4" aria-hidden="true" />
            <span>
              {leftColumnMode === 'faskes'
                ? 'Kembali ke Desain Asli'
                : 'Portal Faskes 1 & 2 (Real-Time)'}
            </span>
            {leftColumnMode !== 'faskes' &&
            (clinicalSync.syncState.activeTicket || clinicalSync.serverInfo.connectedClients > 1) ? (
              <span className="ml-1 px-2 py-0.5 rounded-full text-[11px] font-black bg-[#03543F] text-white">
                {clinicalSync.syncState.activeTicket ? '1 Antrean Live' : 'HP Terhubung'}
              </span>
            ) : null}
          </button>
          <button
            type="button"
            onClick={() => {
              setShowMobileOriginal((prev) => !prev);
            }}
            className="lg:hidden inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-[#FEF2F2] border border-[#FCA5A5] text-[13px] font-extrabold text-[#B91C1C] cursor-pointer"
          >
            <ArrowLeftRight className="w-4 h-4" aria-hidden="true" />
            <span>
              {showMobileOriginal
                ? 'Sembunyikan Panel Kiri'
                : leftColumnMode === 'faskes'
                  ? 'Buka Portal Faskes'
                  : 'Bandingkan Asli'}
            </span>
          </button>
        </div>
      </header>

      {/* Two-Column Side-by-Side Comparison / Faskes Portal Container */}
      <div className="w-full max-w-[1000px] flex flex-col lg:flex-row items-center lg:items-start justify-center gap-8">
        {/* SISI KIRI: DESAIN ASLI EKSISTING ATAU PORTAL FASKES 1 & 2 REAL-TIME */}
        <div
          className={`w-full max-w-[460px] flex-col items-center ${
            showMobileOriginal || leftColumnMode === 'faskes' ? 'flex' : 'hidden lg:flex'
          }`}
        >
          {leftColumnMode === 'faskes' ? (
            <Suspense
              fallback={
                <div className="p-6 text-center text-sm font-semibold text-slate-500">
                  Memuat...
                </div>
              }
            >
              <FaskesPortalScreen
              isEkstra={elder.isEkstra}
              syncStatus={clinicalSync.status}
              serverInfo={clinicalSync.serverInfo}
              activeTicket={clinicalSync.syncState.activeTicket ?? booking.activeTicket}
              referrals={
                clinicalSync.syncState.referrals.length > 0
                  ? clinicalSync.syncState.referrals
                  : account.referrals
              }
              followUpSchedules={
                clinicalSync.syncState.followUpSchedules.length > 0
                  ? clinicalSync.syncState.followUpSchedules
                  : account.followUpSchedules
              }
              lastEventMessage={clinicalSync.syncState.lastEventMessage}
              onCallPatient={() => {
                const ticket = clinicalSync.syncState.activeTicket ?? booking.activeTicket;
                elder.playCue('queueCall');
                booking.advanceTicketStage('dipanggil');
                clinicalSync.dispatchAction({ type: 'doctor:call_patient' });
                if (ticket) {
                  elder.speakAfterDelay(
                    {
                      forceDynamicTts: true,
                      text: `Giliran Anda sekarang! Nomor antrean ${ticket.nomorAntrean} di ${ticket.namaFasilitas}, silakan masuk ke ${ticket.namaPoli}.`,
                    },
                    850,
                    account.isCustomAccount,
                  );
                }
              }}
              onCompleteFktpWithoutReferral={handlePortalFktpFinish}
              onIssueFktpReferral={handlePortalIssueReferral}
              onCompleteFkrtlWithoutFollowUp={handlePortalFkrtlFinish}
              onScheduleFkrtlFollowUp={handlePortalFkrtlFollowUp}
              onCompleteBranch={handlePortalBranchFinish}
              onResetSync={() => {
                booking.cancelActiveTicket();
                clinicalSync.dispatchAction({ type: 'sync:reset' });
              }}
              />
            </Suspense>
          ) : (
            <>
              <div className="mb-2 text-center">
                <span className="text-[13px] font-black tracking-wider uppercase text-[#B91C1C] bg-[#FEE2E2] px-3 py-1 rounded-full border border-[#FCA5A5]">
                  ← Desain Asli (Eksisting)
                </span>
              </div>
              <Suspense fallback={null}>
                <OriginalJknViewer onSyncWithProto={handleSyncFromOriginal} />
              </Suspense>
            </>
          )}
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
            isSpeaking={elder.isSpeaking}
            scrollResetKey={scrollResetKey}
            onNavigateTab={handleNavigateTab}
            onBackFromSubScreen={() => {
              elder.stopVoice();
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
            onToggleVoiceGuide={handleToggleVoiceGuide}
            onSetTextScale={elder.setTextScale}
            onApplyPreset={elder.applyPreset}
            onToggleWarmAntiGlare={elder.toggleWarmAntiGlare}
            onToggleHighContrastBorders={elder.toggleHighContrastBorders}
            onToggleLargeTouchSpacing={elder.toggleLargeTouchSpacing}
            onToggleReduceMotion={elder.toggleReduceMotion}
            onToggleVoice={elder.toggleAutoVoice}
            onToggleTactile={elder.toggleTactileFeedback}
            onSetHapticStrength={elder.setHapticStrength}
            onSpeakSettingsGuide={() => {
              speakForAccount({
                forceDynamicTts: true,
                text: 'Pengaturan Mode Lansia membantu mata buram dengan huruf Jumbo, mata silau dengan layar hangat, atau tangan gemetar dengan tombol lebih tinggi.',
              });
            }}
            onTestQueueCall={elder.testQueueCallSound}
            onCloseComfortDrawer={() => {
              elder.stopVoice();
              setShowComfortDrawer(false);
            }}
          >
            <Suspense
              fallback={
                <div className="p-6 text-center text-sm font-semibold text-slate-500">
                  Memuat...
                </div>
              }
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
                activeProfile={account.activeProfile}
                familyMembers={account.familyMembers}
                activeFlow={queueFlow}
                activeReferralFor={activeReferralFor}
                activeFollowUpFor={activeFollowUpFor}
                booking={booking}
                onSelectFlow={setQueueFlow}
                onConsumeFollowUp={markFollowUpBooked}
                onTicketBooked={(ticket, followUpId) => {
                  clinicalSync.dispatchAction({
                    type: 'patient:book_ticket',
                    ticket,
                    consumeFollowUpId: followUpId,
                  });
                }}
                onComplete={() => {
                  elder.playCue('confirm');
                  setInBookingWizard(false);
                  setQueueFlow(null);
                  setSubScreen('tiket');
                }}
                onCancelWizard={() => {
                  setInBookingWizard(false);
                  setQueueFlow(null);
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
                activeReferral={activeReferral}
                activeFollowUp={activeFollowUp}
                medications={account.medications}
                visitHistory={account.visitHistory}
                onStartBooking={(flow) => {
                  handleStartBooking(flow ?? null);
                }}
                onCancelTicket={() => {
                  elder.playCue('alert');
                  booking.cancelActiveTicket();
                  clinicalSync.dispatchAction({ type: 'patient:cancel_ticket' });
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
                onReplayCall={() => {
                  const t = booking.activeTicket;
                  if (!t) return;
                  elder.playCue('queueCall');
                  elder.speakAfterDelay(
                    {
                      forceDynamicTts: true,
                      text: `Giliran Anda sekarang! Nomor antrean ${t.nomorAntrean} di ${t.namaFasilitas}, silakan masuk ke ${t.namaPoli}.`,
                    },
                    850,
                    account.isCustomAccount,
                  );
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
                isSpeaking={elder.isSpeaking}
                activeProfile={account.activeProfile}
                activeTicket={booking.activeTicket}
                activeReferral={activeReferral}
                activeFollowUp={activeFollowUp}
                pendingMedsCount={pendingMedsCount}
                onNavigateFeature={handleOpenDestination}
                onOpenComfortDrawer={() => {
                  elder.playCue('tap');
                  elder.stopVoice();
                  setShowComfortDrawer(true);
                }}
                onToggleVoiceGuide={handleToggleVoiceGuide}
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
                activeReferral={activeReferral}
                activeFollowUp={activeFollowUp}
                medications={account.medications}
                lastScreening={account.lastScreening}
                onOpenTicket={() => {
                  setSubScreen('tiket');
                }}
                onBookFkrtl={() => {
                  handleStartBooking('fkrtl');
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
                autoVoice={elder.prefs.autoVoice}
                onToggleAutoVoice={elder.toggleAutoVoice}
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
            </Suspense>
          </PhoneShell>
        </div>
      </div>

      {/* Academic Panel placed below comparison */}
      <Suspense fallback={null}>
        <EvidenceSidebar
          isAuthenticated={elder.prefs.isAuthenticated}
          onLockDemoAuth={() => {
            resetOverlays();
            elder.logoutToAuthScreen();
          }}
        />
      </Suspense>
    </div>
  );
}
