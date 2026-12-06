import { useState } from 'react';
import {
  ChevronRight,
  Fingerprint,
  KeyRound,
  Lock,
  RotateCcw,
  ShieldCheck,
  UserCheck,
  UserPlus,
  Users,
} from 'lucide-react';
import type { AuthMode, Patient, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { GrandparentsHeroSvg, MobileJknBrandLogo } from '../ui/GrandparentsHeroSvg.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface AuthScreenProps {
  isEkstra: boolean;
  activeProfile: Patient;
  expectedPin: string;
  isCustomAccount: boolean;
  onAuthenticated: (mode: AuthMode) => void;
  onStartRegister: () => void;
  onResetDemoAccount: () => void;
  onOpenComfortDrawer: () => void;
  onSpeak: (prompt: VoicePrompt, isCustomAccount?: boolean) => void;
}

const KEYPAD_DIGITS = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'] as const;

export function AuthScreen({
  isEkstra,
  activeProfile,
  expectedPin,
  isCustomAccount,
  onAuthenticated,
  onStartRegister,
  onResetDemoAccount,
  onOpenComfortDrawer,
  onSpeak,
}: AuthScreenProps) {
  const [selectedTab, setSelectedTab] = useState<AuthMode>('biometrik');
  const [pin, setPin] = useState('');
  const [pinError, setPinError] = useState<string | null>(null);
  const [caregiverSent, setCaregiverSent] = useState(false);

  const handleDigit = (digit: string) => {
    setPinError(null);
    setPin((prev) => (prev.length < 6 ? prev + digit : prev));
  };

  const handlePinSubmit = () => {
    if (pin.length < 6) {
      setPinError(`Masukkan 6 angka PIN terlebih dahulu (contoh PIN akun ini: ${expectedPin}).`);
      return;
    }
    if (pin !== expectedPin) {
      setPinError(`PIN belum cocok. Untuk demo akun ini, gunakan PIN: ${expectedPin}.`);
      return;
    }
    onSpeak(
      {
        clipId: 'auth-pin-success',
        text: `Berhasil masuk. Selamat datang ${activeProfile.sapaan}.`,
      },
      isCustomAccount,
    );
    onAuthenticated('pin');
  };

  const handleCaregiverRequest = () => {
    setCaregiverSent(true);
    onSpeak(
      {
        clipId: 'auth-caregiver-sent',
        text: `Permintaan persetujuan sudah dikirim ke ${activeProfile.namaPendamping}.`,
      },
      isCustomAccount,
    );
  };

  return (
    <section aria-label="Layar Masuk Ramah Lansia" className="pb-4">
      {/* Blue Sky Wave Hero Header matching Reference UI */}
      <div className="relative px-4 pt-4 pb-4 space-y-2 overflow-hidden">
        <div
          aria-hidden="true"
          className="hero-wave-surface pointer-events-none absolute inset-0 bg-cover bg-top bg-no-repeat"
          style={{ backgroundImage: "url('/images/hero-wave-bg.webp')" }}
        />
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-x-0 bottom-0 h-12 bg-gradient-to-b from-transparent to-[#F2F6FC]"
        />
        <div className="relative flex items-center justify-between gap-2">
          <MobileJknBrandLogo />
          <button
            type="button"
            onClick={onOpenComfortDrawer}
            className="min-h-[44px] px-3.5 py-1.5 rounded-full bg-white/95 border border-[#BFDBFE] text-[#0F172A] font-extrabold text-[14px] inline-flex items-center gap-1.5 shadow-sm cursor-pointer hover:bg-[#EFF6FF]"
          >
            <UserCheck className="w-4 h-4 text-[#0A56B3]" aria-hidden="true" />
            <span>Mode Lansia</span>
            <ChevronRight className="w-4 h-4 text-[#0A56B3]" aria-hidden="true" />
          </button>
        </div>

        <div className="relative flex items-end justify-between gap-2 pt-1">
          <div className="space-y-1 min-w-0">
            <p className="text-[14px] font-bold text-[#0F172A]/80">Selamat datang di JKN!</p>
            <h1
              className={`${isEkstra ? 'text-[26px]' : 'text-[23px]'} font-black text-[#0F172A] leading-tight`}
            >
              Masuk atau Daftar Akun JKN
            </h1>
            <p className="text-[14px] font-semibold text-[#1E293B]">
              Masuk sekali ketuk atau daftar dibantu keluarga.
            </p>
          </div>
          <GrandparentsHeroSvg compact />
        </div>
      </div>

      <div className="px-4 space-y-4">
        {/* Card 1: Registered Account Login */}
        <div className="rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-4 space-y-3.5 shadow-sm">
          <StatusBadge
            tone="aktif"
            label={`AKUN TERDAFTAR: ${activeProfile.nama}`}
            isEkstra={isEkstra}
          />

          {/* 3 Clean Mode Switchers */}
          <div className="grid grid-cols-3 gap-2" role="tablist" aria-label="Metode Masuk">
            {(
              [
                { id: 'biometrik', label: 'Sidik Jari', Icon: Fingerprint },
                { id: 'pin', label: 'PIN Angka', Icon: KeyRound },
                { id: 'pendamping', label: 'Via Anak', Icon: Users },
              ] as const
            ).map(({ id, label, Icon }) => {
              const active = selectedTab === id;
              return (
                <button
                  key={id}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => {
                    setSelectedTab(id);
                    setPinError(null);
                  }}
                  className={`min-h-[60px] rounded-2xl border-2 px-2 py-2 font-extrabold flex flex-col items-center justify-center gap-1 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A56B3] ${
                    active
                      ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                      : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                  } ${isEkstra ? 'text-[16px]' : 'text-[14px]'}`}
                >
                  <Icon className="w-5 h-5" aria-hidden="true" />
                  <span>{label}</span>
                </button>
              );
            })}
          </div>

          {selectedTab === 'biometrik' ? (
            <div className="space-y-3 pt-1">
              <div className="rounded-2xl bg-[#EFF6FF] border border-[#BFDBFE] p-3.5 flex items-center gap-3">
                <div className="p-2.5 rounded-2xl bg-[#FFFFFF] text-[#0A56B3] border border-[#93C5FD] shrink-0">
                  <Fingerprint className="w-7 h-7" aria-hidden="true" />
                </div>
                <div>
                  <h2 className={`${isEkstra ? 'text-[20px]' : 'text-[18px]'} font-extrabold text-[#0F172A]`}>
                    Masuk Sekali Sentuh
                  </h2>
                  <p className="text-[14px] text-[#334155]">
                    Tanpa ketik kata sandi atau kode SMS OTP.
                  </p>
                </div>
              </div>

              <AccessibleButton
                variant="primary"
                size="xl"
                isEkstra={isEkstra}
                icon={<ShieldCheck className="w-6 h-6" />}
                onClick={() => {
                  onSpeak(
                    {
                      clipId: 'auth-biometric-success',
                      text: `Verifikasi wajah berhasil. Selamat datang ${activeProfile.sapaan}.`,
                    },
                    isCustomAccount,
                  );
                  onAuthenticated('biometrik');
                }}
              >
                Masuk Sekarang (Sidik Jari / Wajah)
              </AccessibleButton>
            </div>
          ) : null}

          {selectedTab === 'pin' ? (
            <div className="space-y-3.5 pt-1">
              <div className="flex items-center justify-between gap-2">
                <h2 className={`${isEkstra ? 'text-[20px]' : 'text-[18px]'} font-extrabold text-[#0F172A]`}>
                  Masukkan 6 Angka PIN
                </h2>
                <button
                  type="button"
                  onClick={() => {
                    setPin(expectedPin);
                    setPinError(null);
                  }}
                  className="min-h-[42px] px-3 py-1 rounded-xl border border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[14px] cursor-pointer"
                >
                  Isi Demo PIN
                </button>
              </div>

              <div
                aria-label={`PIN terisi ${String(pin.length)} dari 6 digit`}
                className="grid grid-cols-6 gap-2"
              >
                {Array.from({ length: 6 }, (_, index) => {
                  const char = pin[index];
                  return (
                    <div
                      key={index}
                      className="h-12 rounded-xl border-2 border-[#0A56B3] bg-[#F8FAFC] flex items-center justify-center text-[22px] font-extrabold text-[#0F172A]"
                    >
                      {char ? '●' : ''}
                    </div>
                  );
                })}
              </div>

              {pinError ? (
                <p
                  role="alert"
                  className="rounded-xl bg-[#FEF2F2] border border-[#FCA5A5] p-3 text-[#B91C1C] font-bold text-[15px]"
                >
                  {pinError}
                </p>
              ) : null}

              <div className="grid grid-cols-3 gap-2">
                {KEYPAD_DIGITS.slice(0, 9).map((digit) => (
                  <button
                    key={digit}
                    type="button"
                    onClick={() => {
                      handleDigit(digit);
                    }}
                    className="min-h-[52px] rounded-2xl border border-[#CBD5E1] bg-[#F8FAFC] hover:bg-[#EFF6FF] text-[22px] font-extrabold text-[#0F172A] cursor-pointer"
                  >
                    {digit}
                  </button>
                ))}
                <button
                  type="button"
                  onClick={() => {
                    setPin('');
                    setPinError(null);
                  }}
                  className="min-h-[52px] rounded-2xl border border-[#FCA5A5] bg-[#FEF2F2] text-[15px] font-extrabold text-[#B91C1C] cursor-pointer"
                >
                  Ulangi
                </button>
                <button
                  type="button"
                  onClick={() => {
                    handleDigit('0');
                  }}
                  className="min-h-[52px] rounded-2xl border border-[#CBD5E1] bg-[#F8FAFC] hover:bg-[#EFF6FF] text-[22px] font-extrabold text-[#0F172A] cursor-pointer"
                >
                  0
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setPin((prev) => prev.slice(0, -1));
                  }}
                  className="min-h-[52px] rounded-2xl border border-[#CBD5E1] bg-[#FFFFFF] text-[15px] font-extrabold text-[#0F172A] cursor-pointer"
                >
                  Hapus
                </button>
              </div>

              <AccessibleButton
                variant="primary"
                size="xl"
                isEkstra={isEkstra}
                icon={<Lock className="w-6 h-6" />}
                onClick={handlePinSubmit}
              >
                Buka Aplikasi
              </AccessibleButton>
            </div>
          ) : null}

          {selectedTab === 'pendamping' ? (
            <div className="space-y-3.5 pt-1">
              <div className="rounded-2xl bg-[#FFFBEB] border border-[#F59E0B] p-3.5 space-y-1">
                <h2 className={`${isEkstra ? 'text-[20px]' : 'text-[18px]'} font-extrabold text-[#0F172A]`}>
                  Nomor HP Dipegang Keluarga?
                </h2>
                <p className="text-[15px] text-[#334155]">
                  Kami kirim tombol persetujuan ke HP <strong>{activeProfile.namaPendamping}</strong>{' '}
                  ({activeProfile.teleponPendamping}).
                </p>
              </div>

              {!caregiverSent ? (
                <AccessibleButton
                  variant="amber"
                  size="xl"
                  isEkstra={isEkstra}
                  onClick={handleCaregiverRequest}
                >
                  Kirim Izin Masuk ke HP Keluarga
                </AccessibleButton>
              ) : (
                <div className="space-y-3">
                  <div className="rounded-2xl bg-[#ECFDF5] border border-[#10B981] p-3.5">
                    <p className="text-[16px] font-extrabold text-[#03543F]">
                      {activeProfile.namaPendamping} telah menyetujui akses masuk Anda!
                    </p>
                  </div>
                  <AccessibleButton
                    variant="primary"
                    size="xl"
                    isEkstra={isEkstra}
                    onClick={() => {
                      onAuthenticated('pendamping');
                    }}
                  >
                    Masuk ke Beranda Sekarang
                  </AccessibleButton>
                </div>
              )}
            </div>
          ) : null}
        </div>

        {/* Card 2: Prominent Registration Card (Reference Style) */}
        <button
          type="button"
          onClick={onStartRegister}
          className="w-full min-h-[82px] rounded-3xl bg-[#ECFDF5] hover:bg-[#DCFCE7] border-2 border-[#10B981] p-4 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
        >
          <div className="flex items-center gap-3 min-w-0">
            <span className="w-12 h-12 rounded-2xl bg-[#03543F] text-white flex items-center justify-center shrink-0">
              <UserPlus className="w-6 h-6" aria-hidden="true" />
            </span>
            <div className="min-w-0">
              <span
                className={`block ${isEkstra ? 'text-[20px]' : 'text-[18px]'} font-extrabold text-[#0F172A]`}
              >
                Daftar Akun Lansia Baru
              </span>
              <span className="block text-[14px] font-semibold text-[#334155]">
                Dibantu anak, keluarga, atau petugas loket
              </span>
            </div>
          </div>
          <span className="w-9 h-9 rounded-full bg-white border border-[#10B981] text-[#03543F] flex items-center justify-center shrink-0">
            <ChevronRight className="w-5 h-5" aria-hidden="true" />
          </span>
        </button>

        {isCustomAccount ? (
          <button
            type="button"
            onClick={onResetDemoAccount}
            className="w-full min-h-[50px] rounded-2xl border border-[#CBD5E1] bg-[#FFFFFF] text-[#334155] font-bold text-[15px] flex items-center justify-center gap-2 cursor-pointer"
          >
            <RotateCcw className="w-4 h-4" aria-hidden="true" />
            <span>Kembali ke Akun Contoh (Bapak Budi Santoso)</span>
          </button>
        ) : null}
      </div>
    </section>
  );
}
