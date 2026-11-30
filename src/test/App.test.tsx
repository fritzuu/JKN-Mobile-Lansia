import { beforeEach, describe, expect, it } from 'vitest';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { App } from '../App.tsx';

describe('Mobile JKN Mode Lansia — End-to-End Prototype Behavior', () => {
  beforeEach(() => {
    window.localStorage.clear();
  });

  it('renders max 4 essential menu cards on Home and toggles extra-large text cleanly', async () => {
    const user = userEvent.setup();
    render(<App />);

    expect(screen.getByText('Bapak Budi Santoso')).toBeInTheDocument();
    expect(screen.getByText('BPJS AKTIF & AMAN')).toBeInTheDocument();

    const menuGroup = screen.getByRole('group', { name: 'Menu Utama Esensial' });
    const menuButtons = within(menuGroup).getAllByRole('button');
    expect(menuButtons).toHaveLength(4);

    const scaleButton = screen.getByRole('button', { name: /Ubah ukuran teks/i });
    expect(scaleButton).toHaveTextContent('Besar');
    await user.click(scaleButton);
    expect(scaleButton).toHaveTextContent('Ekstra');

    const voiceButton = screen.getByRole('button', { name: /Aktifkan panduan suara/i });
    expect(voiceButton).toHaveTextContent('Suara');
  });

  it('supports Progressive Week-List Date Picker and computes Siang arrival time accurately', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /1\. Daftar Antrean Berobat/i }));
    await user.click(screen.getByRole('button', { name: /^Ganti$/i }));
    await user.click(screen.getByRole('button', { name: /Ibu Siti Rahayu/i }));

    await user.click(screen.getByRole('button', { name: /Pilih Tanggal Lain/i }));
    await user.click(screen.getByRole('button', { name: /Minggu Depan/i }));
    const sundayClosed = screen.getByRole('button', { name: /Minggu \(Libur \/ Tutup\)/i });
    expect(sundayClosed).toBeDisabled();

    await user.click(screen.getByRole('button', { name: /Rabu, 9 Desember 2026/i }));
    await user.click(screen.getByRole('button', { name: /Siang \(13:00 - 15:00\)/i }));

    await user.click(screen.getByRole('button', { name: /Lanjut Periksa Ringkasan/i }));
    expect(screen.getByText('Rabu, 9 Desember 2026')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /YA, AMBIL TIKET ANTREAN/i }));
    expect(screen.getByText('Pasien: Ibu Siti Rahayu')).toBeInTheDocument();
    expect(screen.getByText(/Perkiraan: 13:30 WIB/i)).toBeInTheDocument();
  });

  it('completes queue booking in max 2 linear steps and handles closed-today FKTP cleanly', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /1\. Daftar Antrean Berobat/i }));
    expect(screen.getByText('LANGKAH 1 DARI 2')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Dokter Keluarga \/ Klinik Utama/i }));
    const closedButton = screen.getByRole('button', { name: /Hari Ini \(Tutup\)/i });
    expect(closedButton).toBeDisabled();
    expect(
      screen.getByText(/Klinik sudah tutup jam ini\. Pilih Besok agar langsung dapat antrean\./i),
    ).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Lanjut Periksa Ringkasan/i }));
    expect(screen.getByText('LANGKAH 2 DARI 2')).toBeInTheDocument();
    expect(
      screen.getByText(/Tenang, mengambil antrean AMAN dan tidak membatalkan rujukan/i),
    ).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /YA, AMBIL TIKET ANTREAN/i }));

    expect(screen.getByText('TIKET SUDAH TERKONFIRMASI')).toBeInTheDocument();
    expect(screen.getByText('U-006')).toBeInTheDocument();
    expect(screen.getByText('DR. SALMAN AL FARIS')).toBeInTheDocument();
  });

  it('supports forgiving 2-step ticket cancellation with safety reassurance', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /1\. Daftar Antrean Berobat/i }));
    await user.click(screen.getByRole('button', { name: /Lanjut Periksa Ringkasan/i }));
    await user.click(screen.getByRole('button', { name: /YA, AMBIL TIKET ANTREAN/i }));

    expect(screen.getByText('A-014')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Batalkan Tiket Antrean/i }));
    const phoneShell = screen.getByTestId('phone-shell');
    const dialog = within(phoneShell).getByRole('dialog');
    expect(
      within(dialog).getByText(/rujukan dokter dan kartu BPJS Anda tetap aktif/i),
    ).toBeInTheDocument();

    await user.click(within(dialog).getByRole('button', { name: /Ya, Batalkan Tiket/i }));
    expect(screen.getByText('BELUM ADA TIKET AKTIF')).toBeInTheDocument();
  });

  it('keeps Home Active Ticket Banner free of direct cancel buttons to prevent elderly mis-taps', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /1\. Daftar Antrean Berobat/i }));
    await user.click(screen.getByRole('button', { name: /Lanjut Periksa Ringkasan/i }));
    await user.click(screen.getByRole('button', { name: /YA, AMBIL TIKET ANTREAN/i }));

    await user.click(screen.getByRole('button', { name: /^Beranda$/i }));
    expect(screen.getByRole('button', { name: /Buka Tiket Antrean Saya/i })).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /Batalkan Tiket Antrean/i })).not.toBeInTheDocument();
  });

  it('displays portrait KIS card without rotation and opens Mode Loket', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /^Kartu$/i }));
    expect(screen.getByText('Kartu Indonesia Sehat')).toBeInTheDocument();
    expect(screen.getAllByText('0001234567890').length).toBeGreaterThanOrEqual(1);
    expect(screen.getByText('3311011208540001')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Perbesar untuk Loket/i }));
    expect(screen.getByText('MODE LOKET — SIAP PINDAI')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Tutup Mode Loket/i }));
    expect(screen.queryByText('MODE LOKET — SIAP PINDAI')).not.toBeInTheDocument();
  });

  it('supports caregiver-assisted and PIN authentication flows without SMS OTP failures', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /^Bantuan$/i }));
    await user.click(screen.getByRole('button', { name: /Uji Layar Masuk/i }));

    expect(screen.getByText('Masuk Mudah Tanpa Gagal OTP')).toBeInTheDocument();

    await user.click(screen.getByRole('tab', { name: /Via Anak/i }));
    await user.click(screen.getByRole('button', { name: /Kirim Izin Masuk ke HP Keluarga/i }));
    expect(screen.getByText(/Ibu Sari telah menyetujui akses masuk Anda!/i)).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Masuk ke Beranda Sekarang/i }));
    expect(screen.getByText('Bapak Budi Santoso')).toBeInTheDocument();
  });

  it('supports PIN keypad entry, ticket stage progression, and SOS confirmation dialog', async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /1\. Daftar Antrean Berobat/i }));
    await user.click(screen.getByRole('button', { name: /Lanjut Periksa Ringkasan/i }));
    await user.click(screen.getByRole('button', { name: /YA, AMBIL TIKET ANTREAN/i }));

    await user.click(screen.getByRole('button', { name: /Saya Sudah Tiba di Lokasi \(Check-In\)/i }));
    expect(screen.getByText('Sisa 1 pasien')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /Cek Giliran Masuk Ruang Dokter/i }));
    expect(screen.getByText('GILIRAN ANDA SEKARANG!')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /^Bantuan$/i }));
    await user.click(screen.getByRole('button', { name: /Telepon Ibu Sari \(Anak\)/i }));
    const dialog = screen.getByRole('dialog');
    await user.click(within(dialog).getByRole('button', { name: /Ya, Panggil 0812-3456-7890/i }));
    expect(
      screen.getByText(/Simulasi panggilan terhubung ke Hubungi Ibu Sari \(Anak\)/i),
    ).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: /Uji Layar Masuk/i }));
    await user.click(screen.getByRole('tab', { name: /PIN Angka/i }));
    await user.click(screen.getByRole('button', { name: /Isi Demo PIN/i }));
    await user.click(screen.getByRole('button', { name: /Buka Aplikasi/i }));
    expect(screen.getByRole('heading', { name: 'Bapak Budi Santoso' })).toBeInTheDocument();
  });
});
