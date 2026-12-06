import {
  CheckCircle2,
  ChevronRight,
  CreditCard,
  Lock,
  PhoneCall,
  SlidersHorizontal,
  UserPlus,
  Users,
  Volume2,
  VolumeX,
} from 'lucide-react';
import type { EmergencyContact, Patient } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { StatusBadge } from '../ui/StatusBadge.tsx';

interface ProfileScreenProps {
  isEkstra: boolean;
  isJumbo: boolean;
  activeProfile: Patient;
  familyMembers: readonly Patient[];
  contacts: readonly EmergencyContact[];
  onSelectFamilyMember: (memberId: string) => void;
  onOpenCard: () => void;
  onOpenContacts: () => void;
  onOpenComfortDrawer: () => void;
  onOpenRegister: () => void;
  onLogout: () => void;
  autoVoice?: boolean;
  onToggleAutoVoice?: () => void;
}

export function ProfileScreen({
  isEkstra,
  isJumbo,
  activeProfile,
  familyMembers,
  contacts,
  onSelectFamilyMember,
  onOpenCard,
  onOpenContacts,
  onOpenComfortDrawer,
  onOpenRegister,
  onLogout,
  autoVoice = false,
  onToggleAutoVoice,
}: ProfileScreenProps) {
  const primaryContact = contacts.find((c) => c.utama) ?? contacts[0] ?? null;
  const titleSize = isJumbo ? 'text-[22px]' : isEkstra ? 'text-[20px]' : 'text-[18px]';
  const bodySize = isJumbo ? 'text-[18px]' : isEkstra ? 'text-[17px]' : 'text-[15px]';

  return (
    <section aria-label="Profil Peserta JKN" className="space-y-4">
      {/* Identity Card */}
      <div className="rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-5 space-y-3 shadow-sm">
        <div className="flex flex-wrap items-start justify-between gap-2">
          <div>
            <p className={`${bodySize} font-bold text-[#334155]`}>Peserta Aktif</p>
            <h2
              className={`${
                isJumbo ? 'text-[27px]' : isEkstra ? 'text-[25px]' : 'text-[22px]'
              } font-black text-[#0F172A] break-words`}
            >
              {activeProfile.nama}
            </h2>
          </div>
          <StatusBadge
            tone={activeProfile.statusAktif ? 'aktif' : 'terjadwal'}
            label={activeProfile.statusAktif ? 'AKTIF' : 'CEK STATUS'}
            isEkstra={isEkstra}
          />
        </div>

        <dl className={`grid grid-cols-1 gap-2 rounded-2xl bg-[#F8FAFC] border border-[#E2E8F0] p-3.5 ${bodySize}`}>
          <div className="flex flex-wrap justify-between gap-2">
            <dt className="font-semibold text-[#475569]">No. Kartu BPJS</dt>
            <dd className="font-mono font-extrabold text-[#0F172A]">{activeProfile.nomorKartu}</dd>
          </div>
          <div className="flex flex-wrap justify-between gap-2">
            <dt className="font-semibold text-[#475569]">Klinik Utama</dt>
            <dd className="font-extrabold text-[#0A56B3] text-right">{activeProfile.faskesPertama}</dd>
          </div>
        </dl>

        {/* Family Switcher directly inside Profil */}
        {familyMembers.length > 1 ? (
          <div className="pt-1 space-y-2">
            <p className={`${bodySize} font-extrabold text-[#0F172A]`}>
              Ganti Anggota Keluarga ({familyMembers.length} Orang):
            </p>
            <div
              className={`grid gap-2 ${isJumbo ? 'grid-cols-1' : 'grid-cols-2'}`}
              role="group"
              aria-label="Ganti peserta aktif"
            >
              {familyMembers.map((member) => {
                const selected = member.id === activeProfile.id;
                return (
                  <button
                    key={member.id}
                    type="button"
                    aria-pressed={selected}
                    onClick={() => {
                      onSelectFamilyMember(member.id);
                    }}
                    className={`min-h-[56px] rounded-2xl border-2 px-3 py-2.5 text-left flex items-center justify-between gap-2 cursor-pointer ${
                      selected
                        ? 'bg-[#0A56B3] text-white border-[#08428A]'
                        : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1] hover:bg-[#EFF6FF]'
                    }`}
                  >
                    <div className="min-w-0">
                      <span className={`block ${bodySize} font-extrabold leading-tight break-words`}>
                        {member.nama}
                      </span>
                      <span
                        className={`block text-[14px] ${
                          selected ? 'text-white/90' : 'text-[#334155]'
                        }`}
                      >
                        {member.sapaan}
                      </span>
                    </div>
                    {selected ? (
                      <CheckCircle2 className="w-5 h-5 shrink-0" aria-hidden="true" />
                    ) : null}
                  </button>
                );
              })}
            </div>
          </div>
        ) : (
          <p className={`${bodySize} font-bold text-[#334155]`}>
            Anggota Terdaftar: 1 Orang (Peserta Utama)
          </p>
        )}
      </div>

      {/* Clean Action List */}
      <div className="space-y-2.5">
        <button
          type="button"
          onClick={onOpenCard}
          className="w-full min-h-[72px] rounded-2xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-3 text-left cursor-pointer"
        >
          <div className="flex items-center gap-3 min-w-0">
            <span className="w-11 h-11 rounded-2xl bg-[#EFF6FF] text-[#0A56B3] flex items-center justify-center shrink-0">
              <CreditCard className="w-6 h-6" aria-hidden="true" />
            </span>
            <div className="min-w-0">
              <span className={`block ${titleSize} font-extrabold text-[#0F172A] break-words`}>
                Kartu KIS &amp; Ubah Klinik Utama
              </span>
              <span className={`block ${bodySize} text-[#334155]`}>
                Tampilkan barcode loket atau pindah klinik
              </span>
            </div>
          </div>
          <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
        </button>

        <button
          type="button"
          onClick={onOpenContacts}
          className="w-full min-h-[72px] rounded-2xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-3 text-left cursor-pointer"
        >
          <div className="flex items-center gap-3 min-w-0">
            <span className="w-11 h-11 rounded-2xl bg-[#FEE2E2] text-[#B91C1C] flex items-center justify-center shrink-0">
              <PhoneCall className="w-6 h-6" aria-hidden="true" />
            </span>
            <div className="min-w-0">
              <span className={`block ${titleSize} font-extrabold text-[#0F172A] break-words`}>
                Kontak Darurat Keluarga ({contacts.length})
              </span>
              <span className={`block ${bodySize} text-[#334155] break-words`}>
                {primaryContact
                  ? `Utama: ${primaryContact.nama} (${primaryContact.nomorHp})`
                  : 'Ketuk untuk menambah kontak darurat'}
              </span>
            </div>
          </div>
          <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
        </button>

        <button
          type="button"
          onClick={onOpenComfortDrawer}
          className="w-full min-h-[72px] rounded-2xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-3 text-left cursor-pointer"
        >
          <div className="flex items-center gap-3 min-w-0">
            <span className="w-11 h-11 rounded-2xl bg-[#EDE9FE] text-[#6D28D9] flex items-center justify-center shrink-0">
              <SlidersHorizontal className="w-6 h-6" aria-hidden="true" />
            </span>
            <div className="min-w-0">
              <span className={`block ${titleSize} font-extrabold text-[#0F172A] break-words`}>
                Pengaturan Mode Lansia
              </span>
              <span className={`block ${bodySize} text-[#334155]`}>
                Atur ukuran huruf, kondisi khusus &amp; suara
              </span>
            </div>
          </div>
          <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
        </button>

        {onToggleAutoVoice ? (
          <button
            type="button"
            role="switch"
            aria-checked={autoVoice}
            onClick={onToggleAutoVoice}
            className="w-full min-h-[72px] rounded-2xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-3 text-left cursor-pointer"
          >
            <div className="flex items-center gap-3 min-w-0">
              <span className="w-11 h-11 rounded-2xl bg-[#EFF6FF] text-[#0A56B3] flex items-center justify-center shrink-0">
                {autoVoice ? (
                  <Volume2 className="w-6 h-6" aria-hidden="true" />
                ) : (
                  <VolumeX className="w-6 h-6" aria-hidden="true" />
                )}
              </span>
              <div className="min-w-0">
                <span className={`block ${titleSize} font-extrabold text-[#0F172A] break-words`}>
                  Bacakan Layar Otomatis
                </span>
                <span className={`block ${bodySize} text-[#334155]`}>
                  {autoVoice
                    ? 'Panduan suara otomatis dibacakan tiap buka layar. Tombol Dengarkan tetap tersedia.'
                    : 'Layar hening saat dibuka. Tekan tombol Dengarkan kapan saja bila butuh suara.'}
                </span>
              </div>
            </div>
            <span
              className={`px-3.5 py-2 rounded-xl font-extrabold text-[15px] shrink-0 ${
                autoVoice
                  ? 'bg-[#03543F] text-white'
                  : 'bg-[#E2E8F0] text-[#0F172A]'
              }`}
            >
              {autoVoice ? 'Aktif' : 'Mati'}
            </span>
          </button>
        ) : null}
      </div>

      {/* Account Controls */}
      <div className="space-y-2.5 pt-1">
        <AccessibleButton
          variant="emerald"
          size="lg"
          isEkstra={isEkstra}
          icon={<UserPlus className="w-6 h-6" />}
          onClick={onOpenRegister}
        >
          Daftarkan Akun Lansia Baru
        </AccessibleButton>

        <AccessibleButton
          variant="secondary"
          size="lg"
          isEkstra={isEkstra}
          icon={familyMembers.length > 1 ? <Users className="w-5 h-5" /> : <Lock className="w-5 h-5" />}
          onClick={onLogout}
        >
          Keluar / Kunci Layar Masuk
        </AccessibleButton>
      </div>
    </section>
  );
}
