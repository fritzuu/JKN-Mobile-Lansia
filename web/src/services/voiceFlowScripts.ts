import type {
  FollowUpSchedule,
  Patient,
  QueueFlowType,
  QueueTicket,
  ReferralRecord,
  TabRoute,
  VoicePrompt,
} from '../schemas/jknSchemas.ts';

export type VoiceSubRoute = 'none' | 'kartu' | 'tiket' | 'obat' | 'riwayat' | 'bantuan';

interface ScreenVoiceContext {
  activeTab: TabRoute;
  subScreen: VoiceSubRoute;
  helpSection: 'sos' | 'skrining' | 'panduan';
  inBookingWizard: boolean;
  queueFlow: QueueFlowType | null;
  activeProfile: Patient;
  activeTicket: QueueTicket | null;
  activeReferral: ReferralRecord | null;
  activeFollowUp: FollowUpSchedule | null;
  pendingMedsCount: number;
}

/**
 * Generates concise, action-guided spoken summaries matched to every route
 * and wizard step so elderly users get uniform guidance from one header button.
 */
export function buildScreenVoicePrompt(ctx: ScreenVoiceContext): VoicePrompt {
  const {
    activeTab,
    subScreen,
    helpSection,
    inBookingWizard,
    queueFlow,
    activeProfile,
    activeTicket,
    activeReferral,
    activeFollowUp,
    pendingMedsCount,
  } = ctx;

  if (inBookingWizard) {
    if (queueFlow === 'fktp') {
      return {
        forceDynamicTts: true,
        text: `Daftar ke Klinik ${activeProfile.faskesPertama}. Jadwal sudah dipilihkan otomatis. Isi keluhan singkat lalu tekan tombol hijau Ambil Antrean.`,
      };
    }
    if (queueFlow === 'fkrtl') {
      return {
        forceDynamicTts: true,
        text: activeReferral
          ? `Daftar ke ${activeReferral.rumahSakitTujuan}, ${activeReferral.poliSpesialis}. Pilih tanggal dan jam kunjungan lalu tekan Ambil Antrean.`
          : 'Rumah Sakit masih terkunci karena belum ada surat rujukan aktif. Pilih Daftar ke Klinik Saya terlebih dahulu.',
      };
    }
    if (queueFlow === 'kantorCabang') {
      return {
        forceDynamicTts: true,
        text: 'Daftar antrean Kantor Cabang BPJS. Pilih layanan administrasi dan jam kunjungan, lalu tekan Ambil Antrean.',
      };
    }
    return {
      forceDynamicTts: true,
      text: 'Mau berobat ke mana? Pilih Periksa ke Klinik Saya, Lanjut ke Rumah Sakit jika ada rujukan, atau Urus Kartu di Kantor BPJS.',
    };
  }

  if (subScreen === 'kartu') {
    return {
      forceDynamicTts: true,
      text: `Kartu Digital JKN atas nama ${activeProfile.nama}, status aktif, faskes utama ${activeProfile.faskesPertama}. Tekan Perbesar untuk Loket saat di petugas.`,
    };
  }

  if (subScreen === 'obat') {
    return {
      forceDynamicTts: true,
      text:
        pendingMedsCount === 0
          ? 'Pengingat obat harian. Semua obat hari ini sudah diminum.'
          : `Pengingat obat harian. Masih ada ${String(pendingMedsCount)} obat belum diminum. Tekan tanda ceklis setelah minum obat.`,
    };
  }

  if (subScreen === 'riwayat') {
    return {
      forceDynamicTts: true,
      text: 'Riwayat kunjungan dokter dan daftar obat rutin yang ditanggung BPJS.',
    };
  }

  if (subScreen === 'tiket') {
    if (activeTicket) {
      if (activeTicket.statusTahap === 'dipanggil') {
        return {
          forceDynamicTts: true,
          text: `Giliran Anda sekarang! Nomor antrean ${activeTicket.nomorAntrean} di ${activeTicket.namaFasilitas}, silakan masuk ke ${activeTicket.namaPoli}.`,
        };
      }
      return {
        forceDynamicTts: true,
        text: `Nomor antrean Anda ${activeTicket.nomorAntrean} di ${activeTicket.namaFasilitas}, ${activeTicket.tanggalLengkap}, ${activeTicket.sesiJam}. Sisa ${String(activeTicket.sisaAntrean)} pasien lagi. Duduk tenang, HP akan berbunyi saat giliran Anda dipanggil.`,
      };
    }
    if (activeFollowUp) {
      return {
        forceDynamicTts: true,
        text: `Belum ada tiket aktif, namun Anda punya jadwal kontrol ulang ke ${activeFollowUp.rumahSakitTujuan}. Tekan Daftar Kontrol Ulang Sekarang.`,
      };
    }
    if (activeReferral) {
      return {
        forceDynamicTts: true,
        text: `Belum ada tiket aktif, namun surat rujukan ke ${activeReferral.rumahSakitTujuan} sudah aktif. Tekan Ambil Antrean Rumah Sakit.`,
      };
    }
    return {
      forceDynamicTts: true,
      text: 'Belum ada tiket antrean aktif. Tekan Ambil Antrean Sekarang untuk mendaftar.',
    };
  }

  if (subScreen === 'bantuan') {
    if (helpSection === 'skrining') {
      return {
        forceDynamicTts: true,
        text: 'Cek Sehat Lansia. Jawab 4 pertanyaan singkat untuk melihat anjuran kesehatan.',
      };
    }
    if (helpSection === 'panduan') {
      return {
        forceDynamicTts: true,
        text: 'Panduan aplikasi. Tekan salah satu pertanyaan untuk membuka penjelasannya.',
      };
    }
    return {
      forceDynamicTts: true,
      text: `Telepon Keluarga dan Bantuan Darurat. Tekan tombol biru untuk menghubungi ${activeProfile.namaPendamping} atau 119.`,
    };
  }

  if (activeTab === 'notifikasi') {
    return {
      forceDynamicTts: true,
      text: `Halaman pengingat hari ini. Ada ${String(pendingMedsCount)} obat belum diminum${activeTicket ? ' dan 1 tiket antrean aktif' : ''}.`,
    };
  }
  if (activeTab === 'menu') {
    return {
      forceDynamicTts: true,
      text: 'Menu Lainnya. Ketik di kotak pencarian atau pilih langsung layanan yang dibutuhkan.',
    };
  }
  if (activeTab === 'profil') {
    return {
      forceDynamicTts: true,
      text: `Halaman Profil Peserta atas nama ${activeProfile.nama} dan pengaturan Mode Lansia.`,
    };
  }

  const statusLine = activeTicket
    ? `Tiket antrean Anda nomor ${activeTicket.nomorAntrean} di ${activeTicket.namaFasilitas}${
        activeTicket.statusTahap === 'dipanggil'
          ? ', giliran Anda sudah dipanggil'
          : `, sisa ${String(activeTicket.sisaAntrean)} pasien lagi`
      }.`
    : activeFollowUp
      ? `Ada jadwal kontrol ulang ke ${activeFollowUp.rumahSakitTujuan}.`
      : activeReferral
        ? `Ada surat rujukan aktif ke ${activeReferral.rumahSakitTujuan}.`
        : pendingMedsCount > 0
          ? `Masih ada ${String(pendingMedsCount)} obat belum diminum hari ini.`
          : 'Semua jadwal obat dan antrean terpantau aman.';

  return {
    forceDynamicTts: true,
    text: `Selamat datang, ${activeProfile.sapaan}. ${statusLine} Pilih Antrean Dokter, Kartu Digital, Pengingat Obat, atau Telepon Keluarga.`,
  };
}
