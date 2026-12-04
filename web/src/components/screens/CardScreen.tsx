import { useState } from 'react';
import {
  Check,
  CheckCircle2,
  Copy,
  Edit3,
  Maximize2,
  Minimize2,
  ShieldCheck,
  Volume2,
} from 'lucide-react';
import { FKTP_CHOICES } from '../../data/mockPatientData.ts';
import type { Patient, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface CardScreenProps {
  isEkstra: boolean;
  isJumbo?: boolean;
  isCustomAccount: boolean;
  activeProfile: Patient;
  familyMembers: readonly Patient[];
  onUpdateFktpOrAddress: (fktpId: string, alamatBaru: string) => void;
  onSpeak: (prompt: VoicePrompt, isCustomAccount?: boolean) => void;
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
    <div className="bg-[#FFFFFF] border-2 border-[#0F172A] rounded-2xl p-4 space-y-2">
      <svg
        viewBox="0 0 220 52"
        className="w-full h-14"
        role="img"
        aria-label={`Barcode kartu BPJS ${cardNumber}`}
      >
        {BARCODE_BARS.map((bar, index) => (
          <rect key={index} x={bar.x} y={2} width={bar.width} height={48} fill="#0F172A" />
        ))}
      </svg>
      <p className="text-center font-mono text-[22px] font-extrabold tracking-widest text-[#0F172A]">
        {cardNumber}
      </p>
    </div>
  );
}

export function CardScreen({
  isEkstra,
  isJumbo = false,
  isCustomAccount,
  activeProfile,
  familyMembers,
  onUpdateFktpOrAddress,
  onSpeak,
}: CardScreenProps) {
  const [selectedId, setSelectedId] = useState<string>(activeProfile.id);
  const [copied, setCopied] = useState(false);
  const [counterMode, setCounterMode] = useState(false);
  const [editOpen, setEditOpen] = useState(false);
  const [selectedFktpId, setSelectedFktpId] = useState(
    FKTP_CHOICES.find((f) => f.nama === activeProfile.faskesPertama)?.id ??
      FKTP_CHOICES[0]?.id ??
      'fktp-salman',
  );
  const [alamatBaru, setAlamatBaru] = useState(activeProfile.alamat);
  const [dataUpdatedNotice, setDataUpdatedNotice] = useState(false);

  const member = familyMembers.find((item) => item.id === selectedId) ?? activeProfile;
  const bodySize = isEkstra ? 'text-[20px]' : 'text-[17px]';

  const handleCopyCardNumber = () => {
    try {
      void navigator.clipboard.writeText(member.nomorKartu).catch(() => undefined);
    } catch {
      // Clipboard API unavailable in restricted contexts.
    }
    setCopied(true);
    onSpeak(
      {
        clipId: 'card-copied',
        text: `Nomor kartu ${member.nomorKartu} berhasil disalin.`,
      },
      isCustomAccount,
    );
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

      {familyMembers.length > 1 ? (
        <div
          className={`grid gap-2.5 ${isJumbo ? 'grid-cols-1' : 'grid-cols-2'}`}
          role="group"
          aria-label="Pilih Anggota Keluarga"
        >
          {familyMembers.map((item) => {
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
                    ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                    : 'bg-[#FFFFFF] text-[#0F172A] border-[#CBD5E1]'
                } ${isEkstra ? 'text-[18px]' : 'text-[16px]'}`}
              >
                {item.nama}
              </button>
            );
          })}
        </div>
      ) : null}

      <article className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] overflow-hidden shadow-sm">
        <div className="bg-gradient-to-r from-[#0A56B3] to-[#0284C7] text-[#FFFFFF] px-5 py-4 flex items-center justify-between gap-2">
          <div>
            <p className="text-[14px] font-bold uppercase tracking-wider text-[#FFFFFF]/90">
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
              <dd className={`${bodySize} font-extrabold text-[#0A56B3]`}>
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
          variant="primary"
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
          icon={<Volume2 className="w-6 h-6 text-[#0A56B3]" />}
          onClick={() => {
            onSpeak(
              {
                clipId: isCustomAccount ? undefined : 'tab-kartu',
                text: `Kartu Indonesia Sehat atas nama ${member.nama}, nomor kartu ${member.nomorKartu}, Klinik Utama ${member.faskesPertama}.`,
              },
              isCustomAccount,
            );
          }}
        >
          Bacakan Data Kartu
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

      {/* Simple Faskes / Address Update (replaces complex Mobile JKN Perubahan Data) */}
      <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#CBD5E1] p-5 space-y-3">
        <div className="flex items-center justify-between gap-2">
          <h2 className={`${isEkstra ? 'text-[21px]' : 'text-[18px]'} font-extrabold text-[#0F172A]`}>
            Ubah Klinik Utama / Alamat
          </h2>
          {!editOpen ? (
            <button
              type="button"
              onClick={() => {
                setAlamatBaru(activeProfile.alamat);
                setDataUpdatedNotice(false);
                setEditOpen(true);
              }}
              className="min-h-[48px] px-3.5 py-2 rounded-xl border-2 border-[#0F172A] bg-[#F8FAFC] text-[#0F172A] font-extrabold text-[15px] flex items-center gap-1.5 cursor-pointer"
            >
              <Edit3 className="w-4 h-4" aria-hidden="true" />
              <span>Ubah Data</span>
            </button>
          ) : null}
        </div>

        {dataUpdatedNotice ? (
          <p role="status" className="rounded-xl bg-[#ECFDF5] border-2 border-[#03543F] p-3 text-[#03543F] font-bold text-[16px]">
            Data Klinik Utama dan alamat berhasil diperbarui!
          </p>
        ) : null}

        {editOpen ? (
          <div className="space-y-3 pt-1">
            <div className="space-y-2">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">
                Pilih Klinik / Puskesmas Utama:
              </span>
              {FKTP_CHOICES.map((fktp) => {
                const active = fktp.id === selectedFktpId;
                return (
                  <button
                    key={fktp.id}
                    type="button"
                    aria-pressed={active}
                    onClick={() => {
                      setSelectedFktpId(fktp.id);
                    }}
                    className={`w-full min-h-[54px] rounded-2xl border-2 px-4 py-2.5 text-left flex items-center justify-between gap-2 cursor-pointer ${
                      active
                        ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0A56B3]'
                        : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
                    }`}
                  >
                    <div>
                      <span className="block font-extrabold text-[16px]">{fktp.nama}</span>
                      <span className="block text-[14px] text-[#334155]">{fktp.alamat}</span>
                    </div>
                    {active ? <CheckCircle2 className="w-6 h-6 shrink-0" aria-hidden="true" /> : null}
                  </button>
                );
              })}
            </div>

            <label className="block space-y-1">
              <span className="block text-[16px] font-extrabold text-[#0F172A]">Alamat Domisili</span>
              <input
                type="text"
                value={alamatBaru}
                onChange={(e) => {
                  setAlamatBaru(e.target.value);
                }}
                className="w-full min-h-[54px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] px-4 py-2.5 text-[17px] font-bold text-[#0F172A]"
              />
            </label>

            <div className="space-y-2.5">
              <AccessibleButton
                variant="primary"
                size="lg"
                isEkstra={isEkstra}
                onClick={() => {
                  onUpdateFktpOrAddress(selectedFktpId, alamatBaru);
                  setEditOpen(false);
                  setDataUpdatedNotice(true);
                }}
              >
                Simpan Perubahan Data
              </AccessibleButton>
              <AccessibleButton
                variant="secondary"
                size="lg"
                isEkstra={isEkstra}
                onClick={() => {
                  setEditOpen(false);
                }}
              >
                Batal
              </AccessibleButton>
            </div>
          </div>
        ) : (
          <p className="text-[16px] text-[#334155]">
            Klinik saat ini: <strong className="text-[#0F172A]">{activeProfile.faskesPertama}</strong>
          </p>
        )}
      </div>

      {/* Mode Loket Fullscreen Portrait Overlay inside PhoneShell */}
      {counterMode ? (
        <div
          role="dialog"
          aria-modal="true"
          aria-label="Mode Loket Kartu Diperbesar"
          className="absolute inset-0 z-50 bg-[#FFFFFF] flex flex-col justify-between p-6 overflow-y-auto"
        >
          <div className="space-y-2 text-center pt-4">
            <span className="inline-block px-4 py-1.5 rounded-xl bg-[#0A56B3] text-[#FFFFFF] font-extrabold text-[18px]">
              MODE LOKET — SIAP PINDAI
            </span>
            <h2 className="text-[28px] font-extrabold text-[#0F172A] pt-2">{member.nama}</h2>
            <p className="text-[18px] font-bold text-[#334155]">NIK: {member.nik}</p>
          </div>

          <div className="space-y-4">
            <PortraitBarcode cardNumber={member.nomorKartu} />
            <p className="text-center text-[18px] font-bold text-[#0A56B3]">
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
