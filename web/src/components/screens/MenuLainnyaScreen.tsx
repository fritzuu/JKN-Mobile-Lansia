import { useMemo, useState } from 'react';
import {
  Accessibility,
  BookOpen,
  ChevronRight,
  Dumbbell,
  MapPin,
  RefreshCw,
  Search,
  Stethoscope,
} from 'lucide-react';

export type MenuFeatureId =
  | 'register'
  | 'obat'
  | 'skrining'
  | 'faskes'
  | 'ubah-data'
  | 'sos'
  | 'panduan';

interface MenuLainnyaScreenProps {
  isEkstra: boolean;
  onSelectFeature: (id: MenuFeatureId) => void;
}

interface MenuItemSpec {
  id: MenuFeatureId;
  title: string;
  subtitle: string;
  keywords: string;
  circleBg: string;
  iconColor: string;
  Icon: typeof Stethoscope;
  highlighted?: boolean;
}

const MENU_ITEMS: readonly MenuItemSpec[] = [
  {
    id: 'register',
    title: 'Pendaftaran Peserta Baru',
    subtitle: 'Daftar sebagai peserta JKN',
    keywords: 'daftar registrasi peserta baru akun',
    circleBg: 'bg-[#DCFCE7]',
    iconColor: 'text-[#047857]',
    Icon: Stethoscope,
  },
  {
    id: 'obat',
    title: 'Jadwal Obat & Info Sehat',
    subtitle: 'Pengingat minum obat & catatan harian',
    keywords: 'obat minum bugar pengingat sehat dosis',
    circleBg: 'bg-[#DBEAFE]',
    iconColor: 'text-[#0A56B3]',
    Icon: Dumbbell,
  },
  {
    id: 'skrining',
    title: 'Cek Kesehatan & Rehabilitasi',
    subtitle: 'Skrining kesehatan lansia 4 pertanyaan',
    keywords: 'rehabilitasi skrining cek kesehatan jantung',
    circleBg: 'bg-[#EDE9FE]',
    iconColor: 'text-[#6D28D9]',
    Icon: Accessibility,
  },
  {
    id: 'faskes',
    title: 'Info Lokasi Klinik & RS',
    subtitle: 'Cari klinik atau rumah sakit terdekat',
    keywords: 'lokasi faskes klinik puskesmas rumah sakit antre',
    circleBg: 'bg-[#CCFBF1]',
    iconColor: 'text-[#0F766E]',
    Icon: MapPin,
  },
  {
    id: 'ubah-data',
    title: 'Ubah Klinik Utama & Alamat',
    subtitle: 'Perbarui klinik utama atau alamat rumah Anda',
    keywords: 'ubah data faskes alamat pindah peserta',
    circleBg: 'bg-[#FEF3C7]',
    iconColor: 'text-[#B45309]',
    Icon: RefreshCw,
  },
];

export function MenuLainnyaScreen({ isEkstra, onSelectFeature }: MenuLainnyaScreenProps) {
  const [query, setQuery] = useState('');

  const filteredItems = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return MENU_ITEMS;
    return MENU_ITEMS.filter(
      (item) =>
        item.title.toLowerCase().includes(q) ||
        item.subtitle.toLowerCase().includes(q) ||
        item.keywords.includes(q),
    );
  }, [query]);

  const titleSize = isEkstra ? 'text-[20px]' : 'text-[18px]';
  const subSize = isEkstra ? 'text-[17px]' : 'text-[15px]';

  return (
    <section aria-label="Menu Lainnya Layanan JKN" className="space-y-4">
      {/* Functional Search Bar matching Reference UI */}
      <div className="relative">
        <Search
          className="w-5 h-5 text-[#64748B] absolute left-4 top-1/2 -translate-y-1/2 pointer-events-none"
          aria-hidden="true"
        />
        <input
          type="search"
          value={query}
          onChange={(e) => {
            setQuery(e.target.value);
          }}
          placeholder="Cari fitur..."
          aria-label="Cari fitur Mobile JKN"
          className="w-full min-h-[54px] rounded-2xl border border-[#CBD5E1] bg-[#FFFFFF] pl-12 pr-4 py-2.5 text-[17px] font-semibold text-[#0F172A] placeholder:text-[#64748B] focus:border-[#0A56B3] focus:outline-none shadow-sm"
        />
      </div>

      <div className="space-y-2.5">
        <h2 className="text-[18px] font-extrabold text-[#0F172A] px-1">Layanan JKN</h2>

        {filteredItems.length === 0 ? (
          <div className="rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-5 text-center space-y-2">
            <p className="text-[17px] font-bold text-[#0F172A]">
              Fitur &ldquo;{query}&rdquo; tidak ditemukan.
            </p>
            <button
              type="button"
              onClick={() => {
                setQuery('');
              }}
              className="px-4 py-2 rounded-xl bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[15px] cursor-pointer"
            >
              Tampilkan Semua Menu
            </button>
          </div>
        ) : (
          <div className="space-y-2.5">
            {filteredItems.map(({ id, title, subtitle, circleBg, iconColor, Icon }) => (
              <button
                key={id}
                type="button"
                onClick={() => {
                  onSelectFeature(id);
                }}
                className="w-full min-h-[72px] rounded-2xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
              >
                <div className="flex items-center gap-3.5 min-w-0">
                  <span
                    className={`w-12 h-12 rounded-full ${circleBg} ${iconColor} flex items-center justify-center shrink-0`}
                  >
                    <Icon className="w-6 h-6" aria-hidden="true" />
                  </span>
                  <div className="min-w-0">
                    <span className={`block ${titleSize} font-extrabold text-[#0F172A] leading-snug`}>
                      {title}
                    </span>
                    <span className={`block ${subSize} text-[#334155]`}>{subtitle}</span>
                  </div>
                </div>
                <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
              </button>
            ))}
          </div>
        )}

        {/* Prominent SOS Emergency Row matching Reference UI */}
        {!query || 'layanan darurat sos telepon 119 165 keluarga'.includes(query.toLowerCase()) ? (
          <button
            type="button"
            onClick={() => {
              onSelectFeature('sos');
            }}
            className="w-full min-h-[72px] rounded-2xl bg-[#FFFFFF] hover:bg-[#FEF2F2] border border-[#FECACA] px-4 py-3 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
          >
            <div className="flex items-center gap-3.5 min-w-0">
              <span className="w-12 h-12 rounded-full bg-[#FEE2E2] text-[#B91C1C] font-black text-[15px] flex items-center justify-center shrink-0">
                SOS
              </span>
              <div className="min-w-0">
                <span className={`block ${titleSize} font-extrabold text-[#0F172A] leading-snug`}>
                  Layanan Darurat (SOS)
                </span>
                <span className={`block ${subSize} text-[#334155]`}>
                  Hubungi keluarga, BPJS 165 &amp; ambulans
                </span>
              </div>
            </div>
            <ChevronRight className="w-5 h-5 text-[#B91C1C] shrink-0" aria-hidden="true" />
          </button>
        ) : null}

        {/* Soft Blue User Guide Row at bottom matching Reference UI */}
        {!query || 'panduan penggunaan cara pakai bantuan'.includes(query.toLowerCase()) ? (
          <button
            type="button"
            onClick={() => {
              onSelectFeature('panduan');
            }}
            className="w-full min-h-[76px] rounded-2xl bg-[#EFF6FF] hover:bg-[#DBEAFE] border border-[#93C5FD] px-4 py-3 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
          >
            <div className="flex items-center gap-3.5 min-w-0">
              <span className="w-12 h-12 rounded-2xl bg-[#FFFFFF] border border-[#93C5FD] text-[#0A56B3] flex items-center justify-center shrink-0">
                <BookOpen className="w-6 h-6" aria-hidden="true" />
              </span>
              <div className="min-w-0">
                <span className={`block ${titleSize} font-extrabold text-[#0F172A] leading-snug`}>
                  Panduan Penggunaan
                </span>
                <span className={`block ${subSize} text-[#1E293B]`}>
                  Pelajari cara menggunakan aplikasi Mobile JKN
                </span>
              </div>
            </div>
            <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
          </button>
        ) : null}
      </div>
    </section>
  );
}
