import { useState } from 'react';
import {
  Activity,
  BellRing,
  Building2,
  Hospital,
  Megaphone,
  RefreshCw,
  Smartphone,
  Stethoscope,
  Wifi,
} from 'lucide-react';
import { remainingReferralDays } from '../../data/mockPatientData.ts';
import type { SyncServerInfo, WebSyncStatus } from '../../hooks/useClinicalSync.ts';
import type {
  DayOption,
  FollowUpSchedule,
  QueueTicket,
  ReferralHospitalOption,
  ReferralRecord,
  SpecialistDoctorOption,
} from '../../schemas/jknSchemas.ts';
import { StatusBadge } from '../ui/StatusBadge.tsx';
import { DoctorOutcomePanel } from './DoctorOutcomePanel.tsx';

interface FaskesPortalScreenProps {
  isEkstra: boolean;
  syncStatus: WebSyncStatus;
  serverInfo: SyncServerInfo;
  activeTicket: QueueTicket | null;
  referrals: readonly ReferralRecord[];
  followUpSchedules: readonly FollowUpSchedule[];
  lastEventMessage: string | null;
  onCallPatient: () => void;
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
  onResetSync: () => void;
}

type PortalDeskTab = 'faskes1' | 'faskes2';

export function FaskesPortalScreen({
  isEkstra,
  syncStatus,
  serverInfo,
  activeTicket,
  referrals,
  followUpSchedules,
  lastEventMessage,
  onCallPatient,
  onCompleteFktpWithoutReferral,
  onIssueFktpReferral,
  onCompleteFkrtlWithoutFollowUp,
  onScheduleFkrtlFollowUp,
  onCompleteBranch,
  onResetSync,
}: FaskesPortalScreenProps) {
  const [selectedDesk, setSelectedDesk] = useState<PortalDeskTab>('faskes1');

  const activeDesk: PortalDeskTab =
    activeTicket?.jenis === 'fkrtl'
      ? 'faskes2'
      : activeTicket?.jenis === 'fktp'
        ? 'faskes1'
        : selectedDesk;

  const activeReferrals = referrals.filter((r) => r.aktif && remainingReferralDays(r) > 0);
  const activeFollowUps = followUpSchedules.filter((f) => f.aktif);

  return (
    <section
      aria-label="Portal Real-Time Faskes 1 dan Faskes 2"
      className="w-full rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] shadow-lg overflow-hidden"
    >
      {/* Portal Top Header */}
      <div className="bg-gradient-to-r from-[#0F172A] to-[#0A56B3] text-white p-4 space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2.5">
            <span className="p-2 rounded-xl bg-white/15">
              <Activity className="w-5 h-5" aria-hidden="true" />
            </span>
            <div>
              <h2 className="text-[18px] font-black leading-tight">
                Portal Dokter Faskes 1 &amp; Faskes 2
              </h2>
              <p className="text-[12px] text-white/85">
                Simulasi PCare FKTP &amp; SIMRS Rujukan — Sinkron Real-Time ke HP Pasien
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={onResetSync}
            className="min-h-[38px] px-3 py-1.5 rounded-xl bg-white/15 hover:bg-white/25 text-white text-[13px] font-bold flex items-center gap-1.5 cursor-pointer"
          >
            <RefreshCw className="w-4 h-4" aria-hidden="true" />
            <span>Reset Antrean</span>
          </button>
        </div>

        {/* Realtime Connection & Mobile URL Box */}
        <div className="rounded-2xl bg-black/25 border border-white/15 p-3 text-[13px] space-y-1">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <span className="inline-flex items-center gap-1.5 font-extrabold">
              <Wifi className="w-4 h-4 text-[#34D399]" aria-hidden="true" />
              <span>
                {syncStatus === 'connected'
                  ? 'Terhubung Real-Time (SSE Relay Aktif)'
                  : syncStatus === 'connecting'
                    ? 'Menyambungkan ke Relay...'
                    : 'Mode Simulasi Lokal'}
              </span>
            </span>
            <span className="inline-flex items-center gap-1 text-white/80 font-semibold">
              <Smartphone className="w-3.5 h-3.5" aria-hidden="true" />
              <span>Klien terhubung: {String(serverInfo.connectedClients)}</span>
            </span>
          </div>
          {serverInfo.lanIp ? (
            <p className="text-white/90 font-mono text-[12px]">
              HP Android Wi-Fi: <strong>http://{serverInfo.lanIp}:5173</strong> • USB:{' '}
              <strong>http://127.0.0.1:5173</strong>
            </p>
          ) : (
            <p className="text-white/80 text-[12px]">
              Jalankan <code>npm run dev -- --host</code> di folder <code>web/</code> atau{' '}
              <code>adb reverse tcp:5173 tcp:5173</code> untuk sinkronisasi ke HP Android.
            </p>
          )}
        </div>

        {lastEventMessage ? (
          <div
            role="status"
            className="rounded-xl bg-[#ECFDF5] text-[#03543F] px-3 py-2 text-[13px] font-bold flex items-center gap-2"
          >
            <BellRing className="w-4 h-4 shrink-0" aria-hidden="true" />
            <span>{lastEventMessage}</span>
          </div>
        ) : null}
      </div>

      {/* Desk Switcher Tabs */}
      <div className="grid grid-cols-2 gap-2 p-3 bg-[#F8FAFC] border-b border-[#CBD5E1]">
        <button
          type="button"
          onClick={() => {
            setSelectedDesk('faskes1');
          }}
          className={`min-h-[48px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[14px] flex items-center justify-center gap-2 cursor-pointer ${
            activeDesk === 'faskes1'
              ? 'bg-[#0A56B3] text-white border-[#08428A]'
              : 'bg-white text-[#0F172A] border-[#CBD5E1]'
          }`}
        >
          <Stethoscope className="w-4 h-4 shrink-0" aria-hidden="true" />
          <span>Meja Faskes 1 (PCare)</span>
        </button>
        <button
          type="button"
          onClick={() => {
            setSelectedDesk('faskes2');
          }}
          className={`min-h-[48px] rounded-2xl border-2 px-3 py-2 font-extrabold text-[14px] flex items-center justify-center gap-2 cursor-pointer ${
            activeDesk === 'faskes2'
              ? 'bg-[#0A56B3] text-white border-[#08428A]'
              : 'bg-white text-[#0F172A] border-[#CBD5E1]'
          }`}
        >
          <Hospital className="w-4 h-4 shrink-0" aria-hidden="true" />
          <span>Meja Faskes 2 / RS</span>
        </button>
      </div>

      <div className="p-4 space-y-4 max-h-[680px] overflow-y-auto">
        {activeTicket?.jenis === 'kantorCabang' ? (
          <div className="space-y-4">
            <div className="rounded-2xl bg-[#FFFBEB] border-2 border-[#F59E0B] p-4 space-y-2">
              <div className="flex items-center gap-2 text-[#92400E] font-extrabold text-[15px]">
                <Building2 className="w-5 h-5" aria-hidden="true" />
                <span>Antrean Kantor Cabang Masuk: {activeTicket.nomorAntrean}</span>
              </div>
              <p className="font-bold text-[#0F172A]">{activeTicket.namaPasien}</p>
              <p className="text-[14px] text-[#334155]">
                {activeTicket.namaFasilitas} • {activeTicket.namaPoli}
              </p>
              {activeTicket.statusTahap !== 'dipanggil' ? (
                <button
                  type="button"
                  onClick={onCallPatient}
                  className="min-h-[46px] px-4 py-2 rounded-xl bg-[#0A56B3] text-white font-extrabold text-[14px] flex items-center gap-2 cursor-pointer"
                >
                  <Megaphone className="w-4 h-4" aria-hidden="true" />
                  <span>Panggil Pasien ({activeTicket.nomorAntrean})</span>
                </button>
              ) : null}
            </div>
            <DoctorOutcomePanel
              isEkstra={isEkstra}
              ticket={activeTicket}
              onCompleteFktpWithoutReferral={onCompleteFktpWithoutReferral}
              onIssueFktpReferral={onIssueFktpReferral}
              onCompleteFkrtlWithoutFollowUp={onCompleteFkrtlWithoutFollowUp}
              onScheduleFkrtlFollowUp={onScheduleFkrtlFollowUp}
              onCompleteBranch={onCompleteBranch}
            />
          </div>
        ) : activeDesk === 'faskes1' ? (
          activeTicket?.jenis === 'fktp' ? (
            <div className="space-y-4">
              <div className="rounded-2xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-4 space-y-2">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <StatusBadge
                    tone="aktif"
                    label={`ANTREAN MASUK • ${activeTicket.nomorAntrean}`}
                    isEkstra={isEkstra}
                  />
                  <span className="text-[13px] font-bold text-[#0A56B3]">
                    {activeTicket.statusTahap.toUpperCase()}
                  </span>
                </div>
                <h3 className="text-[18px] font-extrabold text-[#0F172A]">
                  {activeTicket.namaPasien}
                </h3>
                <p className="text-[14px] font-bold text-[#0A56B3]">
                  {activeTicket.namaFasilitas} • {activeTicket.namaPoli}
                </p>
                <p className="text-[14px] text-[#334155]">
                  Dokter: {activeTicket.tenagaMedis || '-'} • {activeTicket.tanggalLengkap} (
                  {activeTicket.sesiJam})
                </p>
                <p className="rounded-xl bg-white border border-[#BFDBFE] p-2.5 text-[14px] text-[#0F172A]">
                  <strong>Keluhan Pasien:</strong> {activeTicket.keluhan}
                </p>
                {activeTicket.statusTahap !== 'dipanggil' ? (
                  <button
                    type="button"
                    onClick={onCallPatient}
                    className="w-full min-h-[48px] px-4 py-2 rounded-xl bg-[#03543F] text-white font-extrabold text-[15px] flex items-center justify-center gap-2 cursor-pointer"
                  >
                    <Megaphone className="w-5 h-5" aria-hidden="true" />
                    <span>Panggil Antrean {activeTicket.nomorAntrean}</span>
                  </button>
                ) : null}
              </div>

              <DoctorOutcomePanel
                isEkstra={isEkstra}
                ticket={activeTicket}
                onCompleteFktpWithoutReferral={onCompleteFktpWithoutReferral}
                onIssueFktpReferral={onIssueFktpReferral}
                onCompleteFkrtlWithoutFollowUp={onCompleteFkrtlWithoutFollowUp}
                onScheduleFkrtlFollowUp={onScheduleFkrtlFollowUp}
                onCompleteBranch={onCompleteBranch}
              />
            </div>
          ) : (
            <div className="rounded-2xl bg-[#F8FAFC] border-2 border-dashed border-[#CBD5E1] p-5 text-center space-y-2">
              <Stethoscope className="w-10 h-10 text-[#64748B] mx-auto" aria-hidden="true" />
              <p className="text-[16px] font-extrabold text-[#0F172A]">
                Belum Ada Pasien Faskes 1 di Ruang Tunggu
              </p>
              <p className="text-[14px] text-[#475569]">
                Saat pasien mendaftar antrean Faskes 1 lewat HP Android atau HP Web, nomor antrean
                dan keluhannya otomatis muncul di meja dokter ini.
              </p>
            </div>
          )
        ) : activeTicket?.jenis === 'fkrtl' ? (
          <div className="space-y-4">
            <div className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 space-y-2">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <StatusBadge
                  tone="aktif"
                  label={`PASIEN RUJUKAN • ${activeTicket.nomorAntrean}`}
                  isEkstra={isEkstra}
                />
                <span className="text-[13px] font-bold text-[#03543F]">
                  {activeTicket.statusTahap.toUpperCase()}
                </span>
              </div>
              <h3 className="text-[18px] font-extrabold text-[#0F172A]">
                {activeTicket.namaPasien}
              </h3>
              <p className="text-[14px] font-bold text-[#03543F]">
                {activeTicket.namaFasilitas} • {activeTicket.namaPoli}
              </p>
              {activeTicket.nomorRujukan ? (
                <p className="text-[13px] font-mono text-[#334155]">
                  No. Rujukan: {activeTicket.nomorRujukan} ({activeTicket.berlakuSampai})
                </p>
              ) : null}
              {activeTicket.statusTahap !== 'dipanggil' ? (
                <button
                  type="button"
                  onClick={onCallPatient}
                  className="w-full min-h-[48px] px-4 py-2 rounded-xl bg-[#03543F] text-white font-extrabold text-[15px] flex items-center justify-center gap-2 cursor-pointer"
                >
                  <Megaphone className="w-5 h-5" aria-hidden="true" />
                  <span>Panggil ke Poli Spesialis ({activeTicket.nomorAntrean})</span>
                </button>
              ) : null}
            </div>

            <DoctorOutcomePanel
              isEkstra={isEkstra}
              ticket={activeTicket}
              onCompleteFktpWithoutReferral={onCompleteFktpWithoutReferral}
              onIssueFktpReferral={onIssueFktpReferral}
              onCompleteFkrtlWithoutFollowUp={onCompleteFkrtlWithoutFollowUp}
              onScheduleFkrtlFollowUp={onScheduleFkrtlFollowUp}
              onCompleteBranch={onCompleteBranch}
            />
          </div>
        ) : (
          <div className="rounded-2xl bg-[#F8FAFC] border-2 border-dashed border-[#CBD5E1] p-5 text-center space-y-2">
            <Hospital className="w-10 h-10 text-[#64748B] mx-auto" aria-hidden="true" />
            <p className="text-[16px] font-extrabold text-[#0F172A]">
              Belum Ada Pasien Masuk di Faskes 2 / RS Rujukan
            </p>
            <p className="text-[14px] text-[#475569]">
              Setelah dokter Faskes 1 menerbitkan rujukan dan pasien mengambil antrean Faskes
              Rujukan Tingkat Lanjut, pasien muncul di sini untuk pemeriksaan dokter spesialis.
            </p>
          </div>
        )}

        {/* Active Referrals & Follow-up Ledger */}
        {(activeReferrals.length > 0 || activeFollowUps.length > 0) ? (
          <div className="rounded-2xl bg-[#F8FAFC] border border-[#CBD5E1] p-3.5 space-y-2">
            <p className="text-[14px] font-extrabold text-[#0F172A]">
              Rekam Sinkron Aktif Saat Ini:
            </p>
            {activeReferrals.map((r) => (
              <div
                key={r.id}
                className="rounded-xl bg-white border border-[#93C5FD] p-2.5 text-[13px]"
              >
                <span className="font-extrabold text-[#0A56B3]">
                  Rujukan {r.nomorRujukan} ({r.namaPasien})
                </span>
                <p className="text-[#334155]">
                  {r.rumahSakitTujuan} • {r.dokterSpesialis} • Berlaku s/d{' '}
                  {r.tanggalKedaluwarsaLabel}
                </p>
              </div>
            ))}
            {activeFollowUps.map((f) => (
              <div
                key={f.id}
                className="rounded-xl bg-white border border-[#10B981] p-2.5 text-[13px]"
              >
                <span className="font-extrabold text-[#03543F]">
                  Kontrol Ulang ({f.namaPasien}): {f.tanggalKontrolLabel}
                </span>
                <p className="text-[#334155]">
                  {f.rumahSakitTujuan} ({f.jamKontrol})
                </p>
              </div>
            ))}
          </div>
        ) : null}
      </div>
    </section>
  );
}
