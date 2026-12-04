import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/status_badge.dart';

/// 3-in-1 Clinical Care Hub matching Web TicketScreen + MedicationTrackerPanel 1:1.
class TicketScreen extends StatefulWidget {
  const TicketScreen({
    super.key,
    required this.controller,
    required this.palette,
    this.initialSubTab = 0,
  });

  final JknController controller;
  final JknPalette palette;
  final int initialSubTab;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  late int _subTab;
  bool _showAddMed = false;
  final TextEditingController _medNameCtrl = TextEditingController();
  final TextEditingController _medDoseCtrl = TextEditingController();
  MedicationSchedule _medSchedule = MedicationSchedule.pagi;

  @override
  void initState() {
    super.initState();
    _subTab = widget.initialSubTab.clamp(0, 2);
  }

  @override
  void didUpdateWidget(covariant TicketScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      _subTab = widget.initialSubTab.clamp(0, 2);
    }
  }

  @override
  void dispose() {
    _medNameCtrl.dispose();
    _medDoseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: <Widget>[
        // Web 3-pill horizontal tabs (#0A56B3 active / #FFFFFF inactive)
        if (palette.isJumbo)
          Column(
            children: <Widget>[
              _SubTabPill(
                key: const Key('ticket-subtab-tiket'),
                label: 'Tiket',
                selected: _subTab == 0,
                palette: palette,
                onTap: () => setState(() => _subTab = 0),
              ),
              const SizedBox(height: 6),
              _SubTabPill(
                key: const Key('ticket-subtab-obat'),
                label: 'Obat Harian',
                selected: _subTab == 1,
                palette: palette,
                onTap: () => setState(() => _subTab = 1),
              ),
              const SizedBox(height: 6),
              _SubTabPill(
                key: const Key('ticket-subtab-riwayat'),
                label: 'Riwayat',
                selected: _subTab == 2,
                palette: palette,
                onTap: () => setState(() => _subTab = 2),
              ),
            ],
          )
        else
          Row(
            children: <Widget>[
              Expanded(
                child: _SubTabPill(
                  key: const Key('ticket-subtab-tiket'),
                  label: 'Tiket',
                  selected: _subTab == 0,
                  palette: palette,
                  onTap: () => setState(() => _subTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SubTabPill(
                  key: const Key('ticket-subtab-obat'),
                  label: 'Obat Harian',
                  selected: _subTab == 1,
                  palette: palette,
                  onTap: () => setState(() => _subTab = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SubTabPill(
                  key: const Key('ticket-subtab-riwayat'),
                  label: 'Riwayat',
                  selected: _subTab == 2,
                  palette: palette,
                  onTap: () => setState(() => _subTab = 2),
                ),
              ),
            ],
          ),
        const SizedBox(height: 16),

        if (_subTab == 0) _buildTicketTab(context, palette),
        if (_subTab == 1) _buildMedsTab(context, palette),
        if (_subTab == 2) _buildHistoryTab(palette),
      ],
    );
  }

  Widget _buildTicketTab(BuildContext context, JknPalette palette) {
    final QueueTicket? ticket = widget.controller.activeTicket;
    final FacilityOption referralFacility = widget.controller.availableFacilities.first;

    if (ticket == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StatusBadge(
                  label: 'BELUM ADA TIKET AKTIF',
                  palette: palette,
                  tone: StatusTone.warning,
                ),
                const SizedBox(height: 12),
                Text('Anda Belum Mengambil Nomor Antrean', style: palette.titleStyle(20)),
                const SizedBox(height: 6),
                Text(
                  'Tekan tombol biru di bawah untuk mendaftar antrean dalam 2 langkah mudah.',
                  style: palette.mutedStyle(15),
                ),
                const SizedBox(height: 16),
                AccessibleButton(
                  label: 'Ambil Antrean Sekarang',
                  icon: Icons.event_available_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () =>
                      widget.controller.openSubScreen(SubScreen.daftarAntrean),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Referral Status Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF0A56B3), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StatusBadge(
                  label: 'SURAT RUJUKAN AKTIF',
                  palette: palette,
                  tone: StatusTone.success,
                ),
                const SizedBox(height: 10),
                Text(referralFacility.namaFasilitas, style: palette.titleStyle(19)),
                Text(
                  referralFacility.namaPoli,
                  style: palette.titleStyle(15.5)
                      .copyWith(color: const Color(0xFF0A56B3)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Nomor Rujukan: ${referralFacility.nomorRujukan ?? "-"}',
                  style: palette.mutedStyle(14.5),
                ),
                const SizedBox(height: 4),
                Text(
                  'Berlaku sampai: ${referralFacility.berlakuSampai ?? "23 Desember 2026"}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF03543F),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF10B981)),
                  ),
                  child: const Text(
                    'Masih berlaku lebih dari 3 minggu — aman untuk kontrol rutin.',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF03543F),
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (ticket.statusTahap == QueueStatusStep.dipanggil) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF03543F),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF023E2E), width: 2),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'GILIRAN ANDA SEKARANG!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                        ),
                      ),
                      Text(
                        'Silakan menuju ruang periksa ${ticket.namaPoli}.',
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        // Confirmed Ticket White Card (2px #0A56B3) matching Web
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF0A56B3), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: StatusBadge(
                  label: 'TIKET SUDAH TERKONFIRMASI',
                  palette: palette,
                  tone: StatusTone.success,
                ),
              ),
              const SizedBox(height: 14),

              // Inset Blue Queue Number Box
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF0A56B3), width: 2),
                ),
                child: Column(
                  children: <Widget>[
                    const Text(
                      'NOMOR ANTREAN ANDA',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.nomorAntrean,
                      key: const Key('active-ticket-number'),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0A56B3),
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kode Booking: ${ticket.kodeBooking}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              AccessibleButton(
                label: 'Bacakan Tiket dengan Suara',
                icon: Icons.volume_up_rounded,
                palette: palette,
                variant: AccessibleButtonVariant.secondary,
                onPressed: () => widget.controller.speak(
                  'Tiket antrean Anda aktif atas nama ${ticket.namaPasien}. Nomor antrean ${ticket.nomorAntrean} di ${ticket.namaFasilitas}, ${ticket.namaPoli}. Jadwal ${ticket.tanggalLengkap}, perkiraan dipanggil pukul ${ticket.perkiraanDipanggil}.',
                ),
              ),
              const SizedBox(height: 14),

              Text(ticket.namaFasilitas, style: palette.titleStyle(19)),
              Text(
                ticket.namaPoli,
                style: palette.titleStyle(16).copyWith(color: const Color(0xFF0A56B3)),
              ),
              const SizedBox(height: 8),
              _IconLine(
                icon: Icons.person_outline_rounded,
                text: 'Pasien: ${ticket.namaPasien}',
                palette: palette,
              ),
              _IconLine(
                icon: Icons.location_on_outlined,
                text: ticket.alamat,
                palette: palette,
              ),
              _IconLine(
                icon: Icons.access_time_rounded,
                text: '${ticket.tanggalLengkap} • Perkiraan: ${ticket.perkiraanDipanggil}',
                palette: palette,
              ),
              Text(
                'Keperluan: ${ticket.keluhan}',
                style: palette.mutedStyle(14.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Status Giliran Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Status Giliran', style: palette.titleStyle(18)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF93C5FD)),
                    ),
                    child: Text(
                      'Sisa ${ticket.sisaAntrean} pasien',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0A56B3),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _StepIndicatorRow(current: ticket.statusTahap, palette: palette),
              if (ticket.statusTahap != QueueStatusStep.dipanggil) ...<Widget>[
                const SizedBox(height: 12),
                AccessibleButton(
                  key: const Key('ticket-advance-status-button'),
                  label: ticket.statusTahap == QueueStatusStep.terdaftar
                      ? 'Saya Sudah Tiba di Lokasi (Check-In)'
                      : 'Cek Giliran Masuk Ruang Dokter',
                  palette: palette,
                  variant: AccessibleButtonVariant.secondary,
                  onPressed: widget.controller.advanceQueueStep,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Yang Perlu Disiapkan Emerald Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF03543F), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Yang Perlu Disiapkan:',
                style: palette.titleStyle(18).copyWith(color: const Color(0xFF03543F)),
              ),
              const SizedBox(height: 8),
              Text('• Bawa KTP asli', style: palette.bodyStyle(16)),
              Text(
                '• Datang 20 menit lebih awal',
                style: palette.bodyStyle(16),
              ),
              Text(
                '• Tunjukkan nomor ${ticket.nomorAntrean}',
                style: palette.bodyStyle(16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Safe Cancel Box
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Berhalangan Hadir?', style: palette.titleStyle(18)),
              const SizedBox(height: 4),
              Text(
                'Jika berhalangan datang, Anda bisa membatalkan tiket ini. Kartu BPJS dan rujukan tetap aman.',
                style: palette.mutedStyle(14.5),
              ),
              const SizedBox(height: 12),
              AccessibleButton(
                key: const Key('ticket-cancel-button'),
                label: 'Batalkan Tiket Antrean Ini',
                icon: Icons.cancel_outlined,
                palette: palette,
                variant: AccessibleButtonVariant.dangerOutline,
                onPressed: () async {
                  final bool confirmed = await showElderConfirmDialog(
                    context: context,
                    palette: palette,
                    title: 'Batalkan Tiket Antrean?',
                    message:
                        'Apakah Anda yakin ingin membatalkan antrean nomor ${ticket.nomorAntrean} di ${ticket.namaFasilitas}?',
                    confirmLabel: 'Ya, Batalkan Antrean',
                    isDanger: true,
                  );
                  if (confirmed) {
                    await widget.controller.cancelActiveTicket();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMedsTab(BuildContext context, JknPalette palette) {
    final List<MedicationItem> meds = widget.controller.account.medications;
    final MedicationItem? undoItem = widget.controller.medUndoSnapshot;
    final int pending = meds.where((MedicationItem m) => !m.sudahDiminum).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Top Header Card matching Web MedicationTrackerPanel
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: 2),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              StatusBadge(
                label: pending == 0
                    ? 'SEMUA OBAT SUDAH DIMINUM'
                    : '$pending OBAT BELUM DIMINUM',
                palette: palette,
                tone: pending == 0 ? StatusTone.success : StatusTone.warning,
              ),
              OutlinedButton.icon(
                key: const Key('med-toggle-add-form'),
                onPressed: () => setState(() => _showAddMed = !_showAddMed),
                icon: Icon(_showAddMed ? Icons.close_rounded : Icons.add_rounded),
                label: Text(_showAddMed ? 'Tutup' : 'Tambah'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Green Undo Banner matching Web
        if (undoItem != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF03543F), width: 2),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${undoItem.namaObat} dicatat sudah diminum.',
                    style: const TextStyle(
                      color: Color(0xFF03543F),
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  key: const Key('med-undo-button'),
                  onPressed: widget.controller.undoLastMedicationToggle,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0F172A),
                    side: const BorderSide(color: Color(0xFF0F172A), width: 2),
                  ),
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: const Text(
                    'Batalkan',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (_showAddMed) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF0A56B3), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Tambah Pengingat Obat', style: palette.titleStyle(18)),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('med-name-input'),
                  controller: _medNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Obat',
                    hintText: 'Contoh: Obat Kolesterol',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('med-dose-input'),
                  controller: _medDoseCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Aturan Pakai',
                    hintText: 'Contoh: 1 Tablet sesudah makan',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: MedicationSchedule.values.map((MedicationSchedule sched) {
                    final bool sel = sched == _medSchedule;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: sched != MedicationSchedule.malam ? 6 : 0,
                        ),
                        child: OutlinedButton(
                          onPressed: () => setState(() => _medSchedule = sched),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                sel ? const Color(0xFF0A56B3) : const Color(0xFFF8FAFC),
                            foregroundColor:
                                sel ? Colors.white : const Color(0xFF0F172A),
                          ),
                          child: Text(medicationScheduleLabel(sched)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                AccessibleButton(
                  key: const Key('med-save-button'),
                  label: 'Simpan Pengingat Obat',
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () async {
                    await widget.controller.addMedication(
                      namaObat: _medNameCtrl.text,
                      dosis: _medDoseCtrl.text,
                      jadwal: _medSchedule,
                    );
                    _medNameCtrl.clear();
                    _medDoseCtrl.clear();
                    if (mounted) setState(() => _showAddMed = false);
                  },
                ),
              ],
            ),
          ),
        ],

        for (final MedicationItem med in meds) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: med.sudahDiminum ? const Color(0xFFECFDF5) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: med.sudahDiminum ? const Color(0xFF03543F) : palette.border,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.medication_rounded,
                      size: 26,
                      color: med.sudahDiminum
                          ? const Color(0xFF03543F)
                          : const Color(0xFF92400E),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF92400E)),
                            ),
                            child: Text(
                              'Jadwal: ${medicationScheduleLabel(med.jadwal)}',
                              style: const TextStyle(
                                color: Color(0xFF92400E),
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Text(med.namaObat, style: palette.titleStyle(17)),
                          Text(med.dosis, style: palette.mutedStyle(14.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          key: Key('med-delete-${med.id}'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => widget.controller.deleteMedication(med.id),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: palette.border, width: 2),
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: palette.dangerRed,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AccessibleButton(
                  key: Key('med-toggle-${med.id}'),
                  label: med.sudahDiminum
                      ? 'Sudah Diminum (Ketuk Ubah)'
                      : 'Tandai Sudah Minum',
                  icon: Icons.check_circle_outline_rounded,
                  palette: palette,
                  variant: med.sudahDiminum
                      ? AccessibleButtonVariant.secondary
                      : AccessibleButtonVariant.primary,
                  onPressed: () => widget.controller.toggleMedication(med.id),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHistoryTab(JknPalette palette) {
    final List<VisitHistoryItem> visits = widget.controller.account.visitHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Riwayat Kunjungan Berobat', style: palette.titleStyle(20)),
        const SizedBox(height: 12),
        for (final VisitHistoryItem visit in visits) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                  ),
                  child: Text(
                    visit.tanggal,
                    style: const TextStyle(
                      color: Color(0xFF0A56B3),
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${visit.namaFasilitas} (${visit.poli})',
                  style: palette.titleStyle(17),
                ),
                Text(
                  visit.dokter,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0A56B3),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(visit.diagnosaRingkas, style: palette.mutedStyle(15)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    'Resep Obat: ${visit.resepObat}',
                    style: palette.bodyStyle(14.5),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text('Obat Rutin yang Ditanggung BPJS', style: palette.titleStyle(18.5)),
        const SizedBox(height: 10),
        for (final CoveredMedicineInfo med in coveredMedicines) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.border, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(med.nama, style: palette.titleStyle(16)),
                Text(med.kegunaan, style: palette.mutedStyle(14.5)),
                const SizedBox(height: 2),
                Text(
                  med.catatan,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF03543F),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    required this.palette,
  });

  final IconData icon;
  final String text;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 19, color: const Color(0xFF0A56B3)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: palette.bodyStyle(15))),
        ],
      ),
    );
  }
}

class _SubTabPill extends StatelessWidget {
  const _SubTabPill({
    super.key,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF0A56B3) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 54),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFF08428A) : palette.border,
              width: 2,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5 * palette.fontScaleFactor.clamp(1.0, 1.15),
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicatorRow extends StatelessWidget {
  const _StepIndicatorRow({
    required this.current,
    required this.palette,
  });

  final QueueStatusStep current;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final int activeIdx = switch (current) {
      QueueStatusStep.terdaftar => 0,
      QueueStatusStep.menuju => 1,
      QueueStatusStep.dipanggil => 2,
    };
    const List<String> labels = <String>['1. Terdaftar', '2. Sudah Tiba', '3. Dipanggil'];

    if (palette.isJumbo) {
      return Column(
        children: List<Widget>.generate(3, (int i) {
          final bool isCur = i == activeIdx;
          final bool passed = i < activeIdx;
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isCur
                  ? const Color(0xFF0A56B3)
                  : passed
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isCur
                    ? const Color(0xFF08428A)
                    : passed
                        ? const Color(0xFF10B981)
                        : palette.border,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (passed || isCur) ...<Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: isCur ? Colors.white : const Color(0xFF03543F),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  labels[i],
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isCur
                        ? Colors.white
                        : passed
                            ? const Color(0xFF03543F)
                            : const Color(0xFF334155),
                  ),
                ),
              ],
            ),
          );
        }),
      );
    }

    return Row(
      children: List<Widget>.generate(3, (int i) {
        final bool isCur = i == activeIdx;
        final bool passed = i < activeIdx;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: isCur
                  ? const Color(0xFF0A56B3)
                  : passed
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isCur
                    ? const Color(0xFF08428A)
                    : passed
                        ? const Color(0xFF10B981)
                        : palette.border,
                width: 2,
              ),
            ),
            child: Column(
              children: <Widget>[
                if (passed || isCur) ...<Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: isCur ? Colors.white : const Color(0xFF03543F),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isCur
                        ? Colors.white
                        : passed
                            ? const Color(0xFF03543F)
                            : const Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
