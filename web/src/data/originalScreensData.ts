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
    id: 'home-antrean',
    title: '1. Beranda Asli (Atas & Banner Antrean)',
    category: 'antrean',
    image: '/original-jkn/media_1796008100574_2f707453.jpg',
    description: 'Banner ambil antrean online dan menu awal di bawah sapaan akun.',
    issues: [
      'Versi aplikasi terpotong dua baris ("v4.1 / 8.0") dan teks pencarian terpotong ("Info Pese...").',
      'Tombol aksi "Ambil Antrean" berbentuk kapsul tipis dengan teks deskripsi berukuran kecil.',
      'Ikon baris kedua sudah terpotong oleh tombol navigasi bawah.',
    ],
  },
  {
    id: 'home-scrolled',
    title: '2. Beranda Asli (Grid Ikon & Promo)',
    category: 'beranda',
    image: '/original-jkn/media_1796008100574_212b4fc0.jpg',
    description: 'Tampilan beranda Mobile JKN eksisting dengan 12+ ikon berdesakan dan banner promo.',
    issues: [
      'Ikon kecil dan rapat memicu salah sentuh (tremor/fat-finger), serta label terpotong ("Penambah an Peserta", "SO").',
      'Kerapatan visual tinggi ditambah carousel promo menyebabkan disorientasi kognitif bagi lansia.',
    ],
  },
  {
    id: 'menu-lainnya',
    title: '3. Menu Lainnya (Grid Melimpah)',
    category: 'beranda',
    image: '/original-jkn/media_1796008100574_ee593c5f.jpg',
    description: 'Halaman semua menu dengan 15+ pilihan tanpa hierarki prioritas.',
    issues: [
      'Pilihan menu terpecah dua ("Menu Pilihanmu" & "Menu Lainnya") yang membingungkan.',
      'Label teks terpotong ("Pendaftara", "Info Keters", "Info Jadwal").',
      'Ikon ilustrasi warna-warni tidak memenuhi standar kontras WCAG AAA.',
    ],
  },
  {
    id: 'kartu-kis',
    title: '4. Kartu Indonesia Sehat (Landscape)',
    category: 'kartu',
    image: '/original-jkn/media_1796008100574_49bb23ac.jpg',
    description: 'Tampilan KIS digital memaksa orientasi miring (landscape).',
    issues: [
      'Lansia dipaksa memutar ponsel atau membaca teks kecil secara horizontal dengan tombol kembali (<) tipis.',
      'Nomor kartu dan NIK tertutup watermark diagonal dan peta abu-abu muda.',
      'Barcode kecil sulit dipindai saat di loket pendaftaran.',
    ],
  },
  {
    id: 'faskes-rujukan',
    title: '5. Ambil Antrean Rujukan (FKRTL)',
    category: 'faskes',
    image: '/original-jkn/media_1796008100578_76cecc6a.jpg',
    description: 'Layar rujukan rumah sakit dengan jargon "Faskes Rujukan Tingkat L...".',
    issues: [
      'Judul layar terpotong ("Faskes Rujukan Tingkat L...") dan nomor rujukan terpotong ("0151...").',
      'Blok gradient "Ambil Antrean" tidak menjelaskan berapa langkah lagi yang harus dilalui.',
      'Teks tanggal "Dirujuk : 23 Desember 2026" memakai huruf miring tipis yang sulit dibaca mata presbiopi.',
    ],
  },
  {
    id: 'faskes-pertama',
    title: '6. Form Faskes Tingkat Pertama (FKTP)',
    category: 'faskes',
    image: '/original-jkn/media_1796008100579_feb661fc.jpg',
    description: 'Formulir pendaftaran antrean klinik pertama dengan 5 kontrol bertumpuk.',
    issues: [
      'Dropdown rapat bertumpuk (Peserta, Faskes, Poli, Tanggal, Jadwal) rawan salah tekan.',
      'Bug kolom parah memotong teks menjadi "Jad wal Bel um Ters".',
      'Status "TUTUP" (00:00 - 00:00) menjadi jalan buntu tanpa saran jadwal besok.',
    ],
  },
  {
    id: 'profil',
    title: '7. Menu Profil & Aksesibilitas Tersembunyi',
    category: 'profil',
    image: '/original-jkn/media_1796008100576_7f898957.jpg',
    description: 'Menu akun di tab Profil dengan sakelar aksesibilitas di bagian terbawah.',
    issues: [
      'Fitur aksesibilitas tersembunyi di paling bawah dan terpotong di belakang tombol mengambang "Kartu".',
      'Banyak menu yang tidak relevan bagi lansia ("Kode Referral", "Bugar", "Ubah PIN").',
      'Tidak tersedia akses cepat kontak keluarga atau tombol bantuan darurat.',
    ],
  },
  {
    id: 'berita',
    title: '8. Tab Berita & Artikel',
    category: 'berita',
    image: '/original-jkn/media_1796008100576_015983e5.jpg',
    description: 'Halaman berita dengan area kosong besar dan pill filter terpotong.',
    issues: [
      'Area hero kosong besar dan pill kategori terpotong ("Te...").',
      'Layar JAMKESNEWS juga gagal memuat (tampil layar hitam kosong).',
    ],
  },
  {
    id: 'faq-list',
    title: '9. FAQ / Tanya Jawab (Daftar)',
    category: 'faq',
    image: '/original-jkn/media_1796008100575_36b805d6.jpg',
    description: 'Daftar pertanyaan umum dengan metrik jumlah pembaca abu-abu tipis.',
    issues: [
      'Istilah birokrasi ("PBI", "PBPU/Mandiri/Perseorangan") membingungkan pasien lansia.',
      'Ikon panah dan angka views berkonras rendah abu-abu pudar.',
    ],
  },
  {
    id: 'faq-detail',
    title: '10. FAQ Detail Jawaban',
    category: 'faq',
    image: '/original-jkn/media_1796008100577_3f01a588.jpg',
    description: 'Rincian jawaban FAQ dalam kartu kosong besar tanpa panduan suara.',
    issues: [
      'Terdapat salah ketik ("istrisuami") dan area putih kosong berlebih.',
      'Tidak ada tombol baca suara (audio reader) atau hubungi petugas.',
    ],
  },
];
