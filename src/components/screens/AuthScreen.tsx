import { useState } from 'react';
import { Fingerprint, KeyRound, Lock, ShieldCheck, Users } from 'lucide-react';
import { PATIENT_DATA } from '../../data/mockPatientData.ts';
import type { AuthMode, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface AuthScreenProps {
  isEkstra: boolean;
  onAuthenticated: (mode: AuthMode) => void;
  onSpeak: (prompt: VoicePrompt) => void;
}

const KEYPAD_DIGITS = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'] as const;

export function AuthScreen({ isEkstra, onAuthenticated, onSpeak }: AuthScreenProps) {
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
      setPinError('Masukkan 6 angka PIN terlebih dahulu (contoh demo: 120854).');
      return;
    }
    onSpeak({
      clipId: 'auth-pin-success',
      text: 'Berhasil masuk. Selamat datang Bapak Budi Santoso.',
    });
    onAuthenticated('pin');
  };

  const handleCaregiverRequest = () => {
    setCaregiverSent(true);
    onSpeak({
      clipId: 'auth-caregiver-sent',
      text: `Permintaan persetujuan sudah dikirim ke ${PATIENT_DATA.namaPendamping}.`,
    });
  };

  return (
    <section aria-label="Layar Masuk Ramah Lansia" className="space-y-5">
      <div className="rounded-3xl bg-white border-2 border-[#CBD5E1] p-5 space-y-3 shadow-sm">
        <StatusBadge tone="aktif" label="AKUN TERDAFTAR: BUDI SANTOSO" isEkstra={isEkstra} />
        <h1 className={`${isEkstra ? 'text-[28px]' : 'text-[24px]'} font-extrabold text-[#0F172A] leading-tight`}>
          Masuk Mudah Tanpa Gagal OTP
        </h1>
        <p className={`${isEkstra ? 'text-[20px]' : 'text-[17px]'} text-[#334155] leading-relaxed`}>
          Tidak perlu mengetik nomor kartu atau menunggu SMS yang sering gagal. Pilih cara masuk yang paling mudah:
        </p>
      </div>

      {/* 3 Large Mode Switchers */}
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
              className={`min-h-[64px] rounded-2xl border-2 px-2 py-2.5 font-extrabold flex flex-col items-center justify-center gap-1 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A4D8C] ${
                active
                  ? 'bg-[#0A4D8C] text-white border-[#073766]'
                  : 'bg-white text-[#0F172A] border-[#0F172A]'
              } ${isEkstra ? 'text-[17px]' : 'text-[15px]'}`}
            >
              <Icon className="w-6 h-6" aria-hidden="true" />
              <span>{label}</span>
            </button>
          );
        })}
      </div>

      {selectedTab === 'biometrik' ? (
        <div className="rounded-3xl bg-white border-2 border-[#03543F] p-5 space-y-4">
          <div className="flex items-center gap-3">
            <div className="p-3.5 rounded-2xl bg-[#ECFDF5] text-[#03543F] border-2 border-[#03543F]">
              <Fingerprint className="w-9 h-9" aria-hidden="true" />
            </div>
            <div>
              <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[20px]'} font-extrabold`}>
                Masuk Sekali Sentuh
              </h2>
              <p className={`${isEkstra ? 'text-[18px]' : 'text-[16px]'} text-[#334155]`}>
                Gunakan sidik jari atau wajah Anda.
              </p>
            </div>
          </div>

          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            icon={<ShieldCheck className="w-7 h-7" />}
            onClick={() => {
              onSpeak({
                clipId: 'auth-biometric-success',
                text: 'Verifikasi wajah berhasil. Selamat datang.',
              });
              onAuthenticated('biometrik');
            }}
          >
            Masuk Sekarang (Sidik Jari / Wajah)
          </AccessibleButton>
        </div>
      ) : null}

      {selectedTab === 'pin' ? (
        <div className="rounded-3xl bg-white border-2 border-[#CBD5E1] p-5 space-y-4">
          <div className="flex items-center justify-between gap-2">
            <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold`}>
              Masukkan 6 Angka PIN
            </h2>
            <button
              type="button"
              onClick={() => {
                setPin('120854');
                setPinError(null);
              }}
              className="min-h-[44px] px-3 py-1.5 rounded-xl border-2 border-[#0A4D8C] text-[#0A4D8C] font-bold text-[15px] cursor-pointer"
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
                  className="h-14 rounded-xl border-2 border-[#0F172A] bg-[#FAF9F2] flex items-center justify-center text-[24px] font-extrabold text-[#0F172A]"
                >
                  {char ? '●' : ''}
                </div>
              );
            })}
          </div>

          {pinError ? (
            <p role="alert" className="rounded-xl bg-[#FEF2F2] border-2 border-[#991B1B] p-3 text-[#991B1B] font-bold text-[16px]">
              {pinError}
            </p>
          ) : null}

          <div className="grid grid-cols-3 gap-2.5">
            {KEYPAD_DIGITS.slice(0, 9).map((digit) => (
              <button
                key={digit}
                type="button"
                onClick={() => {
                  handleDigit(digit);
                }}
                className="min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-[#FAF9F2] hover:bg-[#E2E8F0] text-[24px] font-extrabold text-[#0F172A] cursor-pointer"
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
              className="min-h-[56px] rounded-2xl border-2 border-[#991B1B] bg-white text-[17px] font-extrabold text-[#991B1B] cursor-pointer"
            >
              Ulangi
            </button>
            <button
              type="button"
              onClick={() => {
                handleDigit('0');
              }}
              className="min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-[#FAF9F2] hover:bg-[#E2E8F0] text-[24px] font-extrabold text-[#0F172A] cursor-pointer"
            >
              0
            </button>
            <button
              type="button"
              onClick={() => {
                setPin((prev) => prev.slice(0, -1));
              }}
              className="min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-white text-[17px] font-extrabold text-[#0F172A] cursor-pointer"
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
        <div className="rounded-3xl bg-white border-2 border-[#0A4D8C] p-5 space-y-4">
          <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[20px]'} font-extrabold text-[#0F172A]`}>
            Nomor HP Dipegang Keluarga?
          </h2>
          <p className={`${isEkstra ? 'text-[19px]' : 'text-[17px]'} text-[#334155] leading-relaxed`}>
            Tidak masalah. Kami akan mengirim tombol persetujuan langsung ke HP{' '}
            <strong>{PATIENT_DATA.namaPendamping}</strong> ({PATIENT_DATA.teleponPendamping}).
          </p>

          {!caregiverSent ? (
            <AccessibleButton
              variant="navy"
              size="xl"
              isEkstra={isEkstra}
              onClick={handleCaregiverRequest}
            >
              Kirim Izin Masuk ke HP Keluarga
            </AccessibleButton>
          ) : (
            <div className="space-y-4">
              <div className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4">
                <p className="text-[18px] font-extrabold text-[#03543F]">
                  Ibu Sari telah menyetujui akses masuk Anda!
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
    </section>
  );
}
