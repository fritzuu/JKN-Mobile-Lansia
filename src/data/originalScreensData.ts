export interface OriginalScreenInfo {
  id: string;
  title: string;
  category: 'beranda' | 'faskes' | 'antrean' | 'kartu' | 'faq' | 'profil' | 'berita';
  image: string;
  description: string;
  issues: string[];
}

export const ORIGINAL_JKN_SCREENS: OriginalScreenInfo[] = [
  {
    id: 'home-top',
    title: '1. Beranda Asli (Bagian Atas & Ikon)',
    category: 'beranda',
    image: '/original-jkn/media_1796008100574_212b4fc0.jpg',
    description: 'Tampilan beranda utama Mobile JKN eksisting dengan 16+ ikon berdesakan.',
    issues: [
      'Ikon sangat kecil (< 32dp) dan rapat, rawan salah sentuh bagi lansia (tremor/fat-finger).',
      'Label terpotong/wrapping canggung ("NEW Rehab (Cicilan)", "Penambah an Peserta").',
      'Kerapatan visual tinggi menyebabkan cognitive overload bagi pengguna usia lanjut.',
    ],
  },
  {
    id: 'home-antrean',
    title: '2. Beranda Asli (Banner Antrean)',
    category: 'antrean',
    image: '/original-jkn/media_1796008100574_2f707453.jpg',
    description: 'Card ambil antrean online dan menu tambahan di bawah greeting akun.',
    issues: [
      'Banner "Ambil Antrean" terhimpit banner grafis dan teks kecil.',
      'Kontras teks v4.8.0 dan status keluarga di latar putih kurang mencolok.',
      'Tombol aksi "Ambil Antrean" berbentuk kapsul tipis dengan teks berukuran kecil.',
    ],
  },
  {
    id: 'menu-lainnya',
    title: '3. Menu Lainnya (Grid Melimpah)',
    category: 'beranda',
    image: '/original-jkn/media_1796008100574_ee593c5f.jpg',
    description: 'Halaman semua menu dengan puluhan pilihan kategori tidak hierarkis.',
    issues: [
      'Pilihan menu terpecah dua ("Menu Pilihanmu" & "Menu Lainnya") yang membingungkan.',
      'Label teks terpotong ("Pendaftara", "Info Keters").',
      'Ikon ilustrasi beraneka warna tanpa kontras yang memenuhi standar WCAG AAA.',
    ],
  },
  {
    id: 'kartu-kis',
    title: '4. Kartu Indonesia Sehat (Landscape)',
    category: 'kartu',
    image: '/original-jkn/media_1796008100574_49bb23ac.jpg',
    description: 'Tampilan KIS digital dalam orientasi miring/horizontal (landscape).',
    issues: [
      'Lansia dipaksa memutar ponsel atau membaca teks 9-11pt secara horizontal.',
      'Nomor kartu dan NIK tertutup watermark kepulauan abu-abu muda berbenturan kontras.',
      'Barcode kecil sulit dipindai jika layar redup atau kaca pelindung baret.',
    ],
  },
  {
    id: 'faskes-rujukan',
    title: '5. Ambil Antrean Rujukan (Faskes Tingkat Lanjut)',
    category: 'faskes',
    image: '/original-jkn/media_1796008100576_7f898957.jpg',
    description: 'Layar rujukan rumah sakit dengan kartu status bergradasi warna.',
    issues: [
      'Tombol ambil antrean menempati blok gradient warna biru-ungu tanpa petunjuk alur jelas.',
      'Nomor rujukan terpotong elipsis ("0151...").',
      'Teks tanggal "23 Desember 2026" bergaya italic miring, sulit dibaca mata presbiopi.',
    ],
  },
  {
    id: 'faskes-pertama',
    title: '6. Form Faskes Tingkat Pertama (FKTP)',
    category: 'faskes',
    image: '/original-jkn/media_1796008100576_015983e5.jpg',
    description: 'Formulir pendaftaran antrean faskes 1 dengan dropdown berjenjang rapat.',
    issues: [
      'Dropdown rapat bertumpuk (Pilih Poli, Tanggal, Jadwal) rawan salah klik dropdown lain.',
      'Tulisan jadwal terpotong patah menjadi ("Jad wal Bel um Ters...").',
      'Status "TUTUP" warna merah di dalam dropdown sempit.',
    ],
  },
  {
    id: 'profil',
    title: '7. Menu Profil Pengguna',
    category: 'profil',
    image: '/original-jkn/media_1796008100575_36b805d6.jpg',
    description: 'Menu pengaturan akun dan profil dengan daftar navigasi vertikal.',
    issues: [
      'Menu profil hanya mengandalkan teks abu-abu tipis dan chevron panah kecil.',
      'Fitur aksesibilitas tersembunyi paling bawah berupa switch toggle tanpa keterangan.',
      'Tidak ada opsi kontak cepat keluarga atau pendamping darurat.',
    ],
  },
  {
    id: 'berita',
    title: '8. Tab Berita & Artikel',
    category: 'berita',
    image: '/original-jkn/media_1796008100577_3f01a588.jpg',
    description: 'Halaman berita dengan search bar panjang dan tab filter kecil.',
    issues: [
      'Pill filter "Rekomendasi", "Berita Utama" kecil dan bergeser horizontal.',
      'Informasi penting layanan kesehatan tertimbun berita seremonial pemda.',
    ],
  },
  {
    id: 'faq-list',
    title: '9. FAQ / Tanya Jawab (Daftar)',
    category: 'faq',
    image: '/original-jkn/media_1796008100578_76cecc6a.jpg',
    description: 'Daftar pertanyaan umum dengan font tebal dan ikon view counter.',
    issues: [
      'Font judul besar namun baris pembatas rapat tanpa pembeda visual yang jelas.',
      'Target tap seluruh baris tipis dan tidak memberikan feedback visual yang cukup.',
    ],
  },
  {
    id: 'faq-detail',
    title: '10. FAQ Detail Jawaban',
    category: 'faq',
    image: '/original-jkn/media_1796008100579_feb661fc.jpg',
    description: 'Rincian penjelasan FAQ dalam kotak putih berlatar belakang.',
    issues: [
      'Spasi teks padat tanpa pembagian poin atau audio reader.',
      'Header gradient atas memakan 25% tinggi layar tanpa fungsi interaktif.',
    ],
  },
];
