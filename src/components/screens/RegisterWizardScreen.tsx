import { useState } from 'react';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  HeartHandshake,
  ShieldCheck,
  Stethoscope,
  User,
} from 'lucide-react';
import { FKTP_CHOICES } from '../../data/mockPatientData.ts';
import type { RegisterAccountInput } from '../../hooks/useElderAccount.ts';
import type { RegistrationHelper, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface RegisterWizardScreenProps {
  isEkstra: boolean;
  onCompleteRegistration: (input: RegisterAccountInput) => void;
  onCancel: () => void;
  onSpeak: (prompt: VoicePrompt, isCustomAccount?: boolean) => void;
}

const KEYPAD_DIGITS = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'] as const;
const RELATION_CHIPS = ['Anak', 'Pasangan', 'Kerabat', 'Tetangga'] as const;

export function RegisterWizardScreen({
  isEkstra,
  onCompleteRegistration,
  onCancel,
  onSpeak,
}: RegisterWizardScreenProps) {
  const [step, setStep] = useState<1 | 2 | 3 | 4>(1);
  const [helperRole, setHelperRole] = useState<RegistrationHelper>('keluarga');
  const [nama, setNama] = useState('');
  const [nik, setNik] = useState('');
  const [nomorKartu, setNomorKartu] = useState('');
  const [tanggalLahir, setTanggalLahir] = useState('15-04-1952');
  const [usiaTahun, setUsiaTahun] = useState('74');
  const [alamat, setAlamat] = useState('');
  const [fktpId, setFktpId] = useState(FKTP_CHOICES[0]?.id ?? 'fktp-salman');

  const [pendampingNama, setPendampingNama] = useState('');
  const [pendampingHubungan, setPendampingHubungan] = useState('Anak');
  const [pendampingHp, setPendampingHp] = useState('');
  const [pinCode, setPinCode] = useState('');
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';
  const inputClass =
    'w-full min-h-[56px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] px-4 py-3 text-[18px] font-bold text-[#0F172A] focus:border-[#03543F] focus:outline-none';

  const fillSampleIdentity = () => {
    setNama('Aminah Lestari');
    setNik('3311025504520003');
    setNomorKartu('0009876543210');
    setTanggalLahir('15-04-1952');
    setUsiaTahun('74');
    setAlamat('JL. MELATI NO. 8, KARTASURA, SUKOHARJO');
    setErrorMsg(null);
  };

  const handleNextFromStep2 = () => {
    if (nama.trim().length < 2) {
      setErrorMsg('Nama lengkap pasien wajib diisi minimal 2 huruf.');
      return;
    }
    if (!/^\d{16}$/.test(nik.trim())) {
      setErrorMsg(`NIK harus tepat 16 angka (saat ini baru ${String(nik.trim().length)} angka).`);
      return;
    }
    if (!/^\d{13}$/.test(nomorKartu.trim())) {
      setErrorMsg(
        `Nomor Kartu BPJS harus 13 angka (saat ini ${String(nomorKartu.trim().length)} angka).`,
      );
      return;
    }
    if (alamat.trim().length < 3) {
      setErrorMsg('Alamat tempat tinggal perlu diisi singkat.');
      return;
    }
    const parsedAge = Number.parseInt(usiaTahun, 10);
    if (Number.isNaN(parsedAge) || parsedAge < 1 || parsedAge > 120) {
      setErrorMsg('Isi usia pasien dengan angka yang benar (misalnya 72).');
      return;
    }
    setErrorMsg(null);
    setStep(3);
  };

  const handleNextFromStep3 = () => {
    if (pendampingNama.trim().length < 2) {
      setErrorMsg('Masukkan nama anggota keluarga atau kontak darurat.');
      return;
    }
    if (!/^[0-9+\-\s]{8,16}$/.test(pendampingHp.trim())) {
      setErrorMsg('Masukkan nomor HP kontak darurat yang valid (8–16 angka).');
      return;
    }
    setErrorMsg(null);
    setStep(4);
  };

  const handleFinish = () => {
    if (!/^\d{6}$/.test(pinCode)) {
      setErrorMsg('Buat PIN 6 angka terlebih dahulu agar akun aman dan mudah dibuka.');
      return;
    }
    setErrorMsg(null);
    onSpeak(
      {
        text: `Pendaftaran selesai. Selamat datang Bapak atau Ibu ${nama.trim()}. Akun dan kontak darurat sudah aktif.`,
        forceDynamicTts: true,
      },
      true,
    );
    onCompleteRegistration({
      helperRole,
      nama,
      nik,
      nomorKartu,
      tanggalLahir,
      usiaTahun: Number.parseInt(usiaTahun, 10) || 70,
      alamat,
      fktpId,
      pendampingNama,
      pendampingHubungan,
      pendampingHp,
      pinCode,
    });
  };

  const stepTitles: Record<1 | 2 | 3 | 4, string> = {
    1: 'Siapa yang Membantu Daftar?',
    2: 'Data Peserta BPJS Lansia',
    3: 'Tambah Kontak Darurat Utama',
    4: 'Buat PIN 6 Angka yang Mudah',
  };

  return (
    <section aria-label="Pendaftaran Akun Baru Ramah Lansia" className="space-y-4">
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
        <div className="flex items-center justify-between gap-2">
          <StatusBadge
            tone="terjadwal"
            label={`DAFTAR: LANGKAH ${String(step)} / 4`}
            isEkstra={isEkstra}
          />
          <button
            type="button"
            onClick={() => {
              setErrorMsg(null);
              if (step === 1) {
                onCancel();
              } else {
                setStep((prev) => (prev > 1 ? ((prev - 1) as 1 | 2 | 3 | 4) : 1));
              }
            }}
            className="min-h-[48px] px-3.5 py-2 rounded-xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[#0F172A] font-extrabold text-[15px] flex items-center gap-1.5 cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" aria-hidden="true" />
            <span>Kembali</span>
          </button>
        </div>

        <h1 className={`${isEkstra ? 'text-[25px]' : 'text-[22px]'} font-extrabold text-[#0F172A]`}>
          {stepTitles[step]}
        </h1>

        <div className="grid grid-cols-4 gap-2" aria-hidden="true">
          {[1, 2, 3, 4].map((idx) => (
            <div
              key={idx}
              className={`h-2.5 rounded-full ${idx <= step ? 'bg-[#0A56B3]' : 'bg-[#E2E8F0]'}`}
            />
          ))}
        </div>
      </div>

      {errorMsg ? (
        <div
          role="alert"
          className="rounded-2xl bg-[#FEF2F2] border-2 border-[#991B1B] p-4 text-[#991B1B] font-extrabold text-[17px]"
        >
          {errorMsg}
        </div>
      ) : null}

      {step === 1 ? (
        <div className="space-y-4">
          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-3">
            <p className={`${bodySize} text-[#334155]`}>
              Pendaftaran boleh dibantu anak atau petugas klinik agar pengisian NIK tidak merepotkan.
            </p>
            {(
              [
                {
                  id: 'keluarga',
                  title: 'Anak / Keluarga Mendampingi',
                  desc: 'Saya membantu orang tua saya mengaktifkan akun.',
                  Icon: HeartHandshake,
                },
                {
                  id: 'petugas',
                  title: 'Petugas Klinik / Rumah Sakit',
                  desc: 'Saya petugas loket yang membantu pasien mendaftar.',
                  Icon: Stethoscope,
                },
                {
                  id: 'mandiri',
                  title: 'Saya Sendiri (Lansia)',
                  desc: 'Saya ingin mendaftar sendiri langkah demi langkah.',
                  Icon: User,
                },
              ] as const
            ).map(({ id, title, desc, Icon }) => {
              const selected = helperRole === id;
              return (
                <button
                  key={id}
                  type="button"
                  aria-pressed={selected}
                  onClick={() => {
                    setHelperRole(id);
                  }}
                  className={`w-full min-h-[82px] rounded-2xl border-2 p-4 text-left flex items-start gap-3 cursor-pointer ${
                    selected
                      ? 'bg-[#EFF6FF] border-[#0A56B3] ring-2 ring-[#0A56B3]'
                      : 'bg-[#F8FAFC] border-[#CBD5E1]'
                  }`}
                >
                  <Icon className="w-7 h-7 text-[#0A56B3] shrink-0 mt-0.5" aria-hidden="true" />
                  <div className="flex-1">
                    <span className={`block ${bodySize} font-extrabold text-[#0F172A]`}>
                      {title}
                    </span>
                    <span className="block text-[15px] text-[#334155]">{desc}</span>
                  </div>
                  {selected ? (
                    <CheckCircle2 className="w-6 h-6 text-[#0A56B3] shrink-0" aria-hidden="true" />
                  ) : null}
                </button>
              );
            })}
          </div>

          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            icon={<ArrowRight className="w-6 h-6" />}
            onClick={() => {
              setErrorMsg(null);
              setStep(2);
            }}
          >
            Lanjut Isi Data Peserta
          </AccessibleButton>
        </div>
      ) : null}

      {step === 2 ? (
        <div className="space-y-4">
          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-4">
            <div className="flex items-center justify-between gap-2">
              <p className="text-[15px] font-bold text-[#334155]">
                {helperRole === 'mandiri'
                  ? 'Siapkan KTP & Kartu BPJS Anda:'
                  : 'Pendamping/petugas dapat mengisi data KTP pasien:'}
              </p>
              <button
                type="button"
                onClick={fillSampleIdentity}
                className="min-h-[44px] px-3 py-1.5 rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[14px] shrink-0 cursor-pointer"
              >
                Isi Contoh Data
              </button>
            </div>

            <label className="block space-y-1.5">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Nama Lengkap Sesuai KTP
              </span>
              <input
                type="text"
                value={nama}
                onChange={(e) => {
                  setNama(e.target.value);
                }}
                placeholder="Contoh: Aminah Lestari"
                className={inputClass}
              />
            </label>

            <label className="block space-y-1.5">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                NIK (16 Angka di KTP)
              </span>
              <input
                type="text"
                inputMode="numeric"
                maxLength={16}
                value={nik}
                onChange={(e) => {
                  setNik(e.target.value.replace(/\D/g, ''));
                }}
                placeholder="16 digit angka"
                className={`${inputClass} font-mono`}
              />
            </label>

            <label className="block space-y-1.5">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Nomor Kartu BPJS (13 Angka)
              </span>
              <input
                type="text"
                inputMode="numeric"
                maxLength={13}
                value={nomorKartu}
                onChange={(e) => {
                  setNomorKartu(e.target.value.replace(/\D/g, ''));
                }}
                placeholder="13 digit angka"
                className={`${inputClass} font-mono`}
              />
            </label>

            <div className="grid grid-cols-2 gap-3">
              <label className="block space-y-1.5">
                <span className="block text-[16px] font-extrabold text-[#0F172A]">
                  Tanggal Lahir
                </span>
                <input
                  type="text"
                  value={tanggalLahir}
                  onChange={(e) => {
                    setTanggalLahir(e.target.value);
                  }}
                  placeholder="15-04-1952"
                  className={inputClass}
                />
              </label>

              <label className="block space-y-1.5">
                <span className="block text-[16px] font-extrabold text-[#0F172A]">
                  Usia (Tahun)
                </span>
                <input
                  type="text"
                  inputMode="numeric"
                  maxLength={3}
                  value={usiaTahun}
                  onChange={(e) => {
                    setUsiaTahun(e.target.value.replace(/\D/g, ''));
                  }}
                  className={inputClass}
                />
              </label>
            </div>

            <label className="block space-y-1.5">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Alamat Lengkap
              </span>
              <input
                type="text"
                value={alamat}
                onChange={(e) => {
                  setAlamat(e.target.value);
                }}
                placeholder="Contoh: Jl. Melati No. 8, Sukoharjo"
                className={inputClass}
              />
            </label>

            <div className="space-y-2">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Klinik / Dokter Keluarga Utama:
              </span>
              <div className="space-y-2">
                {FKTP_CHOICES.map((fktp) => {
                  const chosen = fktp.id === fktpId;
                  return (
                    <button
                      key={fktp.id}
                      type="button"
                      aria-pressed={chosen}
                      onClick={() => {
                        setFktpId(fktp.id);
                      }}
                      className={`w-full min-h-[56px] rounded-2xl border-2 px-4 py-3 text-left flex items-center justify-between gap-2 cursor-pointer ${
                        chosen
                          ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0A56B3]'
                          : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
                      }`}
                    >
                      <div>
                        <span className="block font-extrabold text-[16px]">{fktp.nama}</span>
                        <span className="block text-[14px] text-[#334155]">{fktp.alamat}</span>
                      </div>
                      {chosen ? (
                        <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" />
                      ) : null}
                    </button>
                  );
                })}
              </div>
            </div>
          </div>

          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            icon={<ArrowRight className="w-6 h-6" />}
            onClick={handleNextFromStep2}
          >
            Lanjut Tambah Kontak Darurat
          </AccessibleButton>
        </div>
      ) : null}

      {step === 3 ? (
        <div className="space-y-4">
          <div className="rounded-2xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-4">
            <p className="text-[16px] font-bold text-[#0F172A] leading-snug">
              Kontak darurat sangat penting untuk tombol SOS cepat &amp; membantu verifikasi masuk
              tanpa gagal SMS OTP.
            </p>
          </div>

          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-4">
            <div className="flex items-center justify-between gap-2">
              <span className="text-[16px] font-extrabold text-[#0F172A]">Data Pendamping</span>
              <button
                type="button"
                onClick={() => {
                  setPendampingNama('Mas Andi');
                  setPendampingHubungan('Anak');
                  setPendampingHp('0812-8899-7766');
                  setErrorMsg(null);
                }}
                className="min-h-[44px] px-3 py-1.5 rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[14px] cursor-pointer"
              >
                Isi Contoh Kontak
              </button>
            </div>

            <label className="block space-y-1.5">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Nama Kontak Darurat / Pendamping
              </span>
              <input
                type="text"
                value={pendampingNama}
                onChange={(e) => {
                  setPendampingNama(e.target.value);
                }}
                placeholder="Contoh: Mas Andi atau Ibu Sari"
                className={inputClass}
              />
            </label>

            <div className="space-y-2">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Hubungan dengan Pasien:
              </span>
              <div className="grid grid-cols-2 gap-2">
                {RELATION_CHIPS.map((rel) => {
                  const active = pendampingHubungan === rel;
                  return (
                    <button
                      key={rel}
                      type="button"
                      aria-pressed={active}
                      onClick={() => {
                        setPendampingHubungan(rel);
                      }}
                      className={`min-h-[52px] rounded-xl border-2 font-extrabold text-[16px] cursor-pointer ${
                        active
                          ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                          : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                      }`}
                    >
                      {rel}
                    </button>
                  );
                })}
              </div>
            </div>

            <label className="block space-y-1.5">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Nomor HP / WhatsApp Aktif
              </span>
              <input
                type="tel"
                value={pendampingHp}
                onChange={(e) => {
                  setPendampingHp(e.target.value);
                }}
                placeholder="Contoh: 0812-8899-7766"
                className={`${inputClass} font-mono`}
              />
            </label>
          </div>

          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            icon={<ArrowRight className="w-6 h-6" />}
            onClick={handleNextFromStep3}
          >
            Lanjut Buat PIN 6 Angka
          </AccessibleButton>
        </div>
      ) : null}

      {step === 4 ? (
        <div className="space-y-4">
          <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-4 space-y-4">
            <div className="flex items-center justify-between gap-2">
              <p className="text-[16px] font-extrabold text-[#0F172A]">
                Ketuk 6 Angka PIN Pilihan:
              </p>
              <button
                type="button"
                onClick={() => {
                  setPinCode('150452');
                  setErrorMsg(null);
                }}
                className="min-h-[44px] px-3 py-1.5 rounded-xl border-2 border-[#92400E] bg-[#FFFBEB] text-[#92400E] font-extrabold text-[14px] cursor-pointer"
              >
                Pakai Tgl Lahir (150452)
              </button>
            </div>

            <div className="grid grid-cols-6 gap-2" aria-label={`PIN baru ${String(pinCode.length)} dari 6 digit`}>
              {Array.from({ length: 6 }, (_, index) => {
                const digit = pinCode[index];
                return (
                  <div
                    key={index}
                    className="h-14 rounded-xl border-2 border-[#0F172A] bg-[#F8FAFC] flex items-center justify-center text-[22px] font-extrabold text-[#0F172A]"
                  >
                    {digit ?? ''}
                  </div>
                );
              })}
            </div>

            <div className="grid grid-cols-3 gap-2.5">
              {KEYPAD_DIGITS.slice(0, 9).map((digit) => (
                <button
                  key={digit}
                  type="button"
                  onClick={() => {
                    setErrorMsg(null);
                    setPinCode((prev) => (prev.length < 6 ? prev + digit : prev));
                  }}
                  className="min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-[#F8FAFC] hover:bg-[#E2E8F0] text-[24px] font-extrabold text-[#0F172A] cursor-pointer"
                >
                  {digit}
                </button>
              ))}
              <button
                type="button"
                onClick={() => {
                  setPinCode('');
                }}
                className="min-h-[56px] rounded-2xl border-2 border-[#991B1B] bg-[#FFFFFF] text-[17px] font-extrabold text-[#991B1B] cursor-pointer"
              >
                Ulangi
              </button>
              <button
                type="button"
                onClick={() => {
                  setPinCode((prev) => (prev.length < 6 ? prev + '0' : prev));
                }}
                className="min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-[#F8FAFC] hover:bg-[#E2E8F0] text-[24px] font-extrabold text-[#0F172A] cursor-pointer"
              >
                0
              </button>
              <button
                type="button"
                onClick={() => {
                  setPinCode((prev) => prev.slice(0, -1));
                }}
                className="min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[17px] font-extrabold text-[#0F172A] cursor-pointer"
              >
                Hapus
              </button>
            </div>
          </div>

          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            icon={<ShieldCheck className="w-7 h-7" />}
            onClick={handleFinish}
          >
            SELESAI &amp; AKTIFKAN AKUN
          </AccessibleButton>
        </div>
      ) : null}
    </section>
  );
}
