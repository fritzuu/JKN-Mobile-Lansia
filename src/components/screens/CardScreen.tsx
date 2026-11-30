import { useState } from 'react';
import { Check, Copy, Maximize2, Minimize2, ShieldCheck } from 'lucide-react';
import { FAMILY_MEMBERS, PATIENT_DATA } from '../../data/mockPatientData.ts';
import type { VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface CardScreenProps {
  isEkstra: boolean;
  onSpeak: (prompt: VoicePrompt) => void;
}

const BARCODE_WIDTHS = [3, 1, 2, 4, 1, 2, 3, 2, 1, 3, 2, 1, 4, 2, 1, 3, 1, 2, 3, 2, 1, 4, 2, 3];

interface BarcodeBar {
  x: number;
  width: number;
}

const BARCODE_BARS: readonly BarcodeBar[] = BARCODE_WIDTHS.reduce<BarcodeBar[]>(
  (acc, width) => {
    const prev = acc[acc.length - 1];
    const x = prev ? prev.x + prev.width + 4 : 22;
    acc.push({ x, width: width * 1.6 });
    return acc;
  },
  [],
);

function PortraitBarcode({ cardNumber }: { cardNumber: string }) {
  return (
    <div className="bg-white border-2 border-[#0F172A] rounded-2xl p-4 space-y-2">
      <svg
        viewBox="0 0 220 52"
        className="w-full h-14"
        role="img"
        aria-label={`Barcode kartu BPJS ${cardNumber}`}
      >
        {BARCODE_BARS.map((bar, index) => (
          <rect
            key={index}
            x={bar.x}
            y={2}
            width={bar.width}
            height={48}
            fill="#0F172A"
          />
        ))}
      </svg>
      <p className="text-center font-mono text-[22px] font-extrabold tracking-widest text-[#0F172A]">
        {cardNumber}
      </p>
    </div>
  );
}

export function CardScreen({ isEkstra, onSpeak }: CardScreenProps) {
  const [selectedId, setSelectedId] = useState<string>(PATIENT_DATA.id);
  const [copied, setCopied] = useState(false);
  const [counterMode, setCounterMode] = useState(false);

  const member = FAMILY_MEMBERS.find((item) => item.id === selectedId) ?? PATIENT_DATA;

  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';

  const handleCopyCardNumber = () => {
    try {
      void navigator.clipboard.writeText(member.nomorKartu).catch(() => undefined);
    } catch {
      // Clipboard API unavailable in restricted contexts.
    }
    setCopied(true);
    onSpeak({
      clipId: 'card-copied',
      text: `Nomor kartu ${member.nomorKartu} berhasil disalin.`,
    });
    window.setTimeout(() => {
      setCopied(false);
    }, 3500);
  };

  return (
    <section aria-label="Kartu BPJS Digital Portrait" className="space-y-5">
      <div className="space-y-2">
        <h1 className={`${isEkstra ? 'text-[26px]' : 'text-[22px]'} font-extrabold text-[#0F172A]`}>
          Kartu Indonesia Sehat (BPJS)
        </h1>
        <p className={`${bodySize} text-[#334155]`}>
          Layar tegak lurus (tidak miring/berputar sendiri) agar mudah dibaca petugas loket.
        </p>
      </div>

      {/* Member Switcher (No tiny bottom dropdown) */}
      <div className="grid grid-cols-2 gap-2.5" role="group" aria-label="Pilih Anggota Keluarga">
        {FAMILY_MEMBERS.map((item) => {
          const active = item.id === member.id;
          return (
            <button
              key={item.id}
              type="button"
              onClick={() => {
                setSelectedId(item.id);
                setCopied(false);
              }}
              aria-pressed={active}
              className={`min-h-[56px] rounded-2xl border-2 px-3 py-2.5 font-extrabold text-center cursor-pointer ${
                active
                  ? 'bg-[#03543F] text-white border-[#023E2E]'
                  : 'bg-white text-[#0F172A] border-[#0F172A]'
              } ${isEkstra ? 'text-[18px]' : 'text-[16px]'}`}
            >
              {item.nama}
            </button>
          );
        })}
      </div>

      {/* High-Contrast Portrait KIS Card (No overlapping watermarks) */}
      <article className="rounded-3xl bg-white border-2 border-[#03543F] overflow-hidden shadow-sm">
        <div className="bg-[#03543F] text-white px-5 py-4 flex items-center justify-between gap-2">
          <div>
            <p className="text-[14px] font-bold uppercase tracking-wider text-white/90">
              BPJS Kesehatan
            </p>
            <h2 className="text-[22px] font-extrabold leading-tight">Kartu Indonesia Sehat</h2>
          </div>
          <ShieldCheck className="w-8 h-8 shrink-0" aria-hidden="true" />
        </div>

        <div className="p-5 space-y-4">
          <StatusBadge tone="aktif" label="STATUS: AKTIF" isEkstra={isEkstra} />

          <PortraitBarcode cardNumber={member.nomorKartu} />

          <dl className="space-y-3 divide-y-2 divide-[#E2E8F0]">
            <div className="pt-1">
              <dt className="text-[15px] font-bold text-[#334155]">Nama Peserta</dt>
              <dd className="text-[22px] font-extrabold text-[#0F172A]">{member.nama}</dd>
            </div>
            <div className="pt-2.5">
              <dt className="text-[15px] font-bold text-[#334155]">NIK</dt>
              <dd className="font-mono text-[20px] font-extrabold text-[#0F172A]">{member.nik}</dd>
            </div>
            <div className="pt-2.5">
              <dt className="text-[15px] font-bold text-[#334155]">Tanggal Lahir</dt>
              <dd className={`${bodySize} font-bold text-[#0F172A]`}>
                {member.tanggalLahir} ({member.usiaTahun} Tahun)
              </dd>
            </div>
            <div className="pt-2.5">
              <dt className="text-[15px] font-bold text-[#334155]">Dokter / Klinik Utama</dt>
              <dd className={`${bodySize} font-extrabold text-[#03543F]`}>
                {member.faskesPertama} ({member.alamatFaskes})
              </dd>
            </div>
            <div className="pt-2.5">
              <dt className="text-[15px] font-bold text-[#334155]">Alamat</dt>
              <dd className="text-[16px] font-semibold text-[#334155] leading-snug">
                {member.alamat}
              </dd>
            </div>
          </dl>
        </div>
      </article>

      {copied ? (
        <div
          role="status"
          className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 text-[#03543F] font-extrabold text-[18px] flex items-center gap-2"
        >
          <Check className="w-6 h-6 shrink-0" aria-hidden="true" />
          <span>Nomor kartu {member.nomorKartu} sudah disalin!</span>
        </div>
      ) : null}

      <div className="space-y-3">
        <AccessibleButton
          variant="navy"
          size="xl"
          isEkstra={isEkstra}
          icon={<Maximize2 className="w-6 h-6" />}
          onClick={() => {
            setCounterMode(true);
          }}
        >
          Perbesar untuk Loket (Mode Kasir)
        </AccessibleButton>

        <AccessibleButton
          variant="secondary"
          size="xl"
          isEkstra={isEkstra}
          icon={<Copy className="w-6 h-6" />}
          onClick={handleCopyCardNumber}
        >
          Salin Nomor Kartu BPJS
        </AccessibleButton>
      </div>

      {/* Mode Loket Fullscreen Portrait Overlay inside PhoneShell */}
      {counterMode ? (
        <div
          role="dialog"
          aria-modal="true"
          aria-label="Mode Loket Kartu Diperbesar"
          className="absolute inset-0 z-50 bg-white flex flex-col justify-between p-6 overflow-y-auto"
        >
          <div className="space-y-2 text-center pt-4">
            <span className="inline-block px-4 py-1.5 rounded-xl bg-[#03543F] text-white font-extrabold text-[18px]">
              MODE LOKET — SIAP PINDAI
            </span>
            <h2 className="text-[28px] font-extrabold text-[#0F172A] pt-2">{member.nama}</h2>
            <p className="text-[18px] font-bold text-[#334155]">NIK: {member.nik}</p>
          </div>

          <div className="space-y-4">
            <PortraitBarcode cardNumber={member.nomorKartu} />
            <p className="text-center text-[18px] font-bold text-[#03543F]">
              Klinik Utama: {member.faskesPertama}
            </p>
          </div>

          <AccessibleButton
            variant="secondary"
            size="xl"
            isEkstra={isEkstra}
            icon={<Minimize2 className="w-6 h-6" />}
            onClick={() => {
              setCounterMode(false);
            }}
          >
            Tutup Mode Loket
          </AccessibleButton>
        </div>
      ) : null}
    </section>
  );
}
