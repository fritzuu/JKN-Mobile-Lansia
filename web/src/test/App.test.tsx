import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { App } from '../App.tsx';

function loginWithBiometric(user: ReturnType<typeof userEvent.setup>) {
  return user.click(screen.getByRole('button', { name: /Masuk Sekarang \(Sidik Jari/i }));
}

describe('Mobile JKN Mode Lansia Prototype v3.0 E2E', () => {
  beforeEach(() => {
    window.localStorage.clear();
    Element.prototype.scrollIntoView = vi.fn();
  });

  it('starts on Login & Registration wave hero screen and logs in via PIN to Beranda 2x2 layout', async () => {
    const user = userEvent.setup();
    render(<App />);

    expect(screen.getByRole('heading', { name: /Masuk atau Daftar Akun JKN/i })).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: /Sidik Jari/i })).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: /PIN Angka/i })).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: /Via Anak/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Daftar Akun Lansia Baru/i })).toBeInTheDocument();

    // Test PIN tab with demo fill
    await user.click(screen.getByRole('tab', { name: /PIN Angka/i }));
    await user.click(screen.getByRole('button', { name: /Isi Demo PIN/i }));
    await user.click(screen.getByRole('button', { name: /Buka Aplikasi/i }));

    // Verify Beranda matches 4 essential cards + clean accessibility controls
    expect(screen.getByText(/Bapak Budi Santoso!/i)).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Bacakan Halaman/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Kartu Digital JKN/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Antrean Online/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Jadwal Obat & Catatan/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Bantuan & Telepon Keluarga/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Menu Lainnya/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Notifikasi/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Profil/i })).toBeInTheDocument();
  });

  it('supports Caregiver-assisted 4-step registration directly from welcome gate and updates all tabs', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /Daftar Akun Lansia Baru/i }));
    expect(screen.getByText(/Siapa yang Membantu Daftar\?/i)).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Anak \/ Keluarga Mendampingi/i }));
    await user.click(screen.getByRole('button', { name: /Lanjut Isi Data Peserta/i }));

    await user.click(screen.getByRole('button', { name: /Isi Contoh Data/i }));
    expect(screen.getByPlaceholderText(/Contoh: Aminah Lestari/i)).toHaveValue('Aminah Lestari');
    await user.click(screen.getByRole('button', { name: /Lanjut Tambah Kontak Darurat/i }));

    await user.type(screen.getByPlaceholderText(/Contoh: Mas Andi atau Ibu Sari/i), 'Mas Andi');
    await user.type(screen.getByPlaceholderText(/Contoh: 0812-8899-7766/i), '081288997766');
    await user.click(screen.getByRole('button', { name: /Lanjut Buat PIN 6 Angka/i }));

    const wizardSection = screen.getByLabelText(/Pendaftaran Akun Baru Ramah Lansia/i);
    for (const digit of ['1', '2', '3', '4', '5', '6']) {
      await user.click(within(wizardSection).getByRole('button', { name: digit }));
    }
    await user.click(screen.getByRole('button', { name: /SELESAI & AKTIFKAN AKUN/i }));

    // Landed on Beranda as new user
    expect(screen.getByText(/Bapak\/Ibu Aminah Lestari!/i)).toBeInTheDocument();

    // Open Kartu Digital JKN
    await user.click(screen.getByRole('button', { name: /Kartu Digital JKN/i }));
    expect(screen.getByText('AMINAH LESTARI')).toBeInTheDocument();

    // Check Profil -> Kontak Darurat shows Mas Andi
    await user.click(screen.getByRole('button', { name: /^Profil$/i }));
    expect(screen.getByText(/Utama: Mas Andi \(081288997766\)/i)).toBeInTheDocument();
  });

  it('supports Menu Lainnya search filter and opens Notifikasi reminders', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    // Go to Menu Lainnya
    await user.click(screen.getByRole('button', { name: /^Menu Lainnya$/i }));
    expect(screen.getByRole('region', { name: /Menu Lainnya Layanan JKN/i }).parentElement).toBeTruthy();

    const searchInput = screen.getByPlaceholderText(/Cari fitur/i);
    await user.type(searchInput, 'Darurat');
    expect(screen.getByRole('button', { name: /Layanan Darurat \(SOS\)/i })).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /Pendaftaran Peserta Baru/i })).not.toBeInTheDocument();

    // Clear search and test Notifikasi tab + Bacakan button
    await user.clear(searchInput);
    await user.click(screen.getByRole('button', { name: /Notifikasi/i }));
    expect(screen.getByText(/Pengingat & Kabar Layanan/i)).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Bacakan Pengingat Hari Ini/i })).toBeInTheDocument();
    expect(screen.getByText(/Amlodipine/i)).toBeInTheDocument();

    // Test switching active family member directly from Profil tab
    await user.click(screen.getByRole('button', { name: /^Profil$/i }));
    await user.click(screen.getByRole('button', { name: /SITI RAHAYU/i }));
    await user.click(screen.getByRole('button', { name: /Ke Beranda/i }));
    expect(screen.getByText(/Ibu Siti Rahayu!/i)).toBeInTheDocument();
  });

  it('completes end-to-end 2-step queue booking from Antrean Online and requires ConfirmDialog on cancel', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    await user.click(screen.getByRole('button', { name: /Antrean Online/i }));
    expect(screen.getByText(/Pilih Tempat & Waktu Berobat/i)).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /RS DR\. OEN SOLO BARU/i }));
    await user.click(screen.getByRole('button', { name: /^Besok/i }));
    await user.click(screen.getByRole('button', { name: /Lanjut Periksa Ringkasan/i }));

    await user.click(screen.getByRole('button', { name: /YA, AMBIL TIKET ANTREAN/i }));
    expect(screen.getByText('A-014')).toBeInTheDocument();

    // Advance check-in stage
    await user.click(screen.getByRole('button', { name: /Saya Sudah Tiba di Lokasi/i }));
    expect(
      screen.getByRole('button', { name: /Cek Giliran Masuk Ruang Dokter/i }),
    ).toBeInTheDocument();

    // Cancel requires confirmation dialog
    await user.click(screen.getByRole('button', { name: /Batalkan Tiket Antrean/i }));
    const dialog = screen.getByRole('dialog');
    await user.click(within(dialog).getByRole('button', { name: /Ya, Batalkan Tiket/i }));
    expect(screen.getByText(/Anda Belum Mengambil Nomor Antrean/i)).toBeInTheDocument();
    expect(screen.getByText(/Masih berlaku lebih dari 3 minggu/i)).toBeInTheDocument();
  });

  it('allows selecting an appointment date beyond 3 days via wide week-list picker', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    await user.click(screen.getByRole('button', { name: /Antrean Online/i }));
    await user.click(screen.getByRole('button', { name: /Pilih Tanggal Lain \(Minggu Depan\)/i }));

    expect(screen.getByRole('region', { name: /Pilih Tanggal Kontrol Lain/i })).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /Minggu Depan/i }));
    await user.click(screen.getByRole('button', { name: /Senin,/i }));

    expect(screen.getByText(/Tanggal Kontrol Dipilih:/i)).toBeInTheDocument();
  });

  it('displays upright portrait KIS card, Mode Loket overlay, and allows FKTP & address update', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    await user.click(screen.getByRole('button', { name: /Kartu Digital JKN/i }));
    const cardSection = screen.getByLabelText(/Kartu BPJS Digital Portrait/i);
    expect(within(cardSection).getAllByText('BUDI SANTOSO').length).toBeGreaterThanOrEqual(1);
    expect(within(cardSection).getByText('0001234567890')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /Bacakan Data Kartu/i })).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Perbesar untuk Loket \(Mode Kasir\)/i }));
    expect(screen.getByRole('dialog', { name: /Mode Loket/i })).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /Tutup Mode Loket/i }));

    await user.click(screen.getByRole('button', { name: /Ubah Data/i }));
    await user.click(screen.getByRole('button', { name: /PUSKESMAS BAKI/i }));
    await user.click(screen.getByRole('button', { name: /Simpan Perubahan Data/i }));

    expect(screen.getByText(/Data Klinik Utama dan alamat berhasil diperbarui/i)).toBeInTheDocument();
    expect(screen.getAllByText(/PUSKESMAS BAKI/i).length).toBeGreaterThanOrEqual(2);
  });

  it('supports Emergency Contacts priority ordering, calm vs manage mode, full CRUD, and 119/165 urgency', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    await user.click(screen.getByRole('button', { name: /Bantuan & Telepon Keluarga/i }));

    // Calm emergency view: CRUD edit/delete controls are hidden by default
    expect(screen.queryByRole('button', { name: /^Ubah kontak /i })).not.toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /^Hapus kontak /i })).not.toBeInTheDocument();

    // Urgency order: DARURAT MEDIS / IGD (119) appears before BPJS Resmi (165)
    const btn119 = screen.getByRole('button', { name: /DARURAT MEDIS \/ IGD \(119\)/i });
    const btn165 = screen.getByRole('button', { name: /Hubungi BPJS Resmi \(165\)/i });
    expect(
      Boolean(btn119.compareDocumentPosition(btn165) & Node.DOCUMENT_POSITION_FOLLOWING),
    ).toBe(true);

    // Add new contact via focused modal dialog
    await user.click(screen.getByRole('button', { name: /Tambah Kontak Keluarga/i }));
    const formDialog = screen.getByRole('dialog');
    await user.type(within(formDialog).getByPlaceholderText(/Contoh: Pak Joko \/ Mbak Rina/i), 'Mbak Rina');
    await user.type(within(formDialog).getByPlaceholderText(/Contoh: 0812-3344-5566/i), '081377665544');
    await user.click(within(formDialog).getByRole('button', { name: /Simpan Kontak Darurat/i }));

    expect(screen.getByText(/Mbak Rina \(Anak\)/i)).toBeInTheDocument();

    // Activate Manage Mode to promote Mbak Rina to Primary #1 (top of list)
    await user.click(screen.getByRole('button', { name: /Atur \/ Ubah Kontak/i }));
    const promoteButtons = screen.getAllByRole('button', { name: /Jadikan Prioritas #1/i });
    const lastPromoteBtn = promoteButtons[promoteButtons.length - 1];
    if (lastPromoteBtn) {
      await user.click(lastPromoteBtn);
    }

    // Mbak Rina card is now placed before Ibu Sari (at the very top)
    const rinaHeading = screen.getByRole('heading', { name: /Mbak Rina \(Anak\)/i });
    const sariHeading = screen.getByRole('heading', { name: /Ibu Sari \(Anak\)/i });
    expect(
      Boolean(rinaHeading.compareDocumentPosition(sariHeading) & Node.DOCUMENT_POSITION_FOLLOWING),
    ).toBe(true);

    // Delete Mbak Rina with ConfirmDialog
    await user.click(screen.getByRole('button', { name: /Hapus kontak Mbak Rina/i }));
    const deleteDialog = screen.getByRole('dialog');
    await user.click(within(deleteDialog).getByRole('button', { name: /Ya, Hapus Kontak/i }));
    expect(screen.queryByText(/Mbak Rina \(Anak\)/i)).not.toBeInTheDocument();

    // Official BPJS 165 call confirmation
    await user.click(screen.getByRole('button', { name: /Hubungi BPJS Resmi \(165\)/i }));
    const callDialog = screen.getByRole('dialog');
    expect(callDialog).toBeInTheDocument();
    await user.click(within(callDialog).getByRole('button', { name: /Ya, Panggil 165/i }));
    expect(screen.getByText(/Simulasi panggilan terhubung.*165/i)).toBeInTheDocument();
  });

  it('supports Daily Medication check-off with Undo, adding medicine, and Visit History', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    await user.click(screen.getByRole('button', { name: /Jadwal Obat & Catatan/i }));
    expect(screen.getByRole('region', { name: /Pengingat Minum Obat Harian/i })).toBeInTheDocument();

    // Mark first pending medicine taken -> shows Undo toast
    const markButtons = screen.getAllByRole('button', { name: /Tandai Sudah Minum/i });
    const firstMark = markButtons[0];
    if (firstMark) {
      await user.click(firstMark);
    }
    expect(screen.getByText(/dicatat sudah diminum/i)).toBeInTheDocument();

    // Undo right away
    await user.click(screen.getByRole('button', { name: /^Batalkan$/i }));
    expect(screen.queryByText(/dicatat sudah diminum/i)).not.toBeInTheDocument();

    // Add a new medication reminder
    await user.click(screen.getByRole('button', { name: /^Tambah$/i }));
    await user.type(screen.getByPlaceholderText(/Contoh: Obat Kolesterol/i), 'Vitamin D3 1000 IU');
    await user.type(screen.getByPlaceholderText(/Contoh: 1 Tablet sesudah makan/i), '1 Tablet pagi');
    await user.click(screen.getByRole('button', { name: /Simpan Pengingat Obat/i }));
    expect(screen.getByText('Vitamin D3 1000 IU')).toBeInTheDocument();

    // Switch to Riwayat tab inside TicketScreen
    await user.click(screen.getByRole('tab', { name: /Riwayat/i }));
    expect(screen.getByText(/Riwayat Kunjungan Berobat/i)).toBeInTheDocument();
    expect(screen.getByText(/Obat Rutin yang Ditanggung BPJS/i)).toBeInTheDocument();
  });

  it('completes the 4-question Elderly Self Health Screening via Menu Lainnya -> Cek Kesehatan', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    await user.click(screen.getByRole('button', { name: /^Menu Lainnya$/i }));
    await user.click(screen.getByRole('button', { name: /Cek Kesehatan & Rehabilitasi/i }));

    const noButtons = screen.getAllByRole('button', { name: /^Tidak$/i });
    expect(noButtons.length).toBe(4);
    for (const btn of noButtons) {
      await user.click(btn);
    }

    await user.click(screen.getByRole('button', { name: /Lihat Hasil Skrining/i }));
    expect(screen.getByText(/HASIL SKRINING: RENDAH/i)).toBeInTheDocument();
  });

  it('opens Mode Lansia drawer for special conditions (Mata Buram Jumbo, Silau, Tremor) without clipping and expands Academic Evidence Panel', async () => {
    const user = userEvent.setup();
    render(<App />);
    await loginWithBiometric(user);

    const shell = screen.getByTestId('phone-shell');
    expect(shell).toHaveAttribute('data-text-scale', 'besar');

    // Open Mode Lansia drawer and activate Mata Buram (Jumbo + High Contrast Borders)
    await user.click(screen.getByRole('button', { name: /Mode Lansia/i }));
    const drawer = screen.getByRole('dialog', { name: /Pengaturan Mode Lansia/i });
    expect(within(drawer).getByRole('button', { name: /Bacakan Penjelasan/i })).toBeInTheDocument();
    await user.click(within(drawer).getByRole('button', { name: /Mata Buram/i }));

    expect(shell).toHaveAttribute('data-text-scale', 'jumbo');
    expect(shell).toHaveAttribute('data-contrast', 'true');
    expect(within(drawer).getByRole('button', { name: /^Jumbo$/i })).toHaveAttribute(
      'aria-pressed',
      'true',
    );

    // Switch to Silau / Katarak (Warm anti-glare + Reduce motion)
    await user.click(within(drawer).getByRole('button', { name: /Silau \/ Katarak/i }));
    expect(shell).toHaveAttribute('data-warm', 'true');
    expect(shell).toHaveAttribute('data-reduce-motion', 'true');

    // Switch to Tangan Gemetar (Large touch spacing + Reduce motion)
    await user.click(within(drawer).getByRole('button', { name: /Tangan Gemetar/i }));
    expect(shell).toHaveAttribute('data-tremor', 'true');

    // Reset back to Standar
    await user.click(within(drawer).getByRole('button', { name: /Kembalikan Standar/i }));
    expect(shell).toHaveAttribute('data-text-scale', 'besar');
    expect(shell).toHaveAttribute('data-tremor', 'false');

    // Verify "Atur Sendiri" tab has simplified Indonesian toggles
    await user.click(within(drawer).getByRole('tab', { name: /Atur Sendiri/i }));
    expect(within(drawer).getByRole('button', { name: /Warna Hangat \(Tidak Silau\)/i })).toBeInTheDocument();
    await user.click(within(drawer).getByRole('tab', { name: /Kondisi Saya/i }));

    // Re-activate Jumbo and close drawer via bottom button to confirm nav adapts without truncation
    await user.click(within(drawer).getByRole('button', { name: /^Jumbo$/i }));
    await user.click(within(drawer).getByRole('button', { name: /Selesai & Simpan Pengaturan/i }));
    expect(screen.getByRole('button', { name: /Menu Lainnya/i })).toHaveTextContent('Menu Lainnya');

    await user.click(screen.getByRole('button', { name: /Panel Riset & Pengujian Akademik IMK/i }));
    expect(screen.getByRole('tab', { name: /Skenario Uji SUS/i })).toBeInTheDocument();
  });
});
