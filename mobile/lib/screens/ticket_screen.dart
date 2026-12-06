import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../services/faskes_sync_service.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/doctor_outcome_panel.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/elder_segmented_tabs.dart';
import '../widgets/queue_type_selector.dart';
import '../widgets/status_badge.dart';

/// 3-in-1 Clinical Care Hub (Tiket, Obat Harian, Riwayat) using standardized
/// [ElderSegmentedTabs], [ElderSectionCard], [ElderCompactButton], [StatusBadge],
/// anti-glare adaptive surfaces, and confirmation dialogs for destructive actions.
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
  int _medHour = 7;
  int _medMinute = 0;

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

  void _selectSubTab(int next) {
    setState(() => _subTab = next);
    widget.controller.setTicketSubTab(next);
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: <Widget>[
        ElderSegmentedTabs<int>(
          selectedValue: _subTab,
          palette: palette,
          onChanged: _selectSubTab,
          items: const <ElderSegmentedTabItem<int>>[
            ElderSegmentedTabItem<int>(
              key: Key('ticket-subtab-tiket'),
              value: 0,
              label: 'Tiket',
            ),
            ElderSegmentedTabItem<int>(
              key: Key('ticket-subtab-obat'),
              value: 1,
              label: 'Obat Harian',
            ),
            ElderSegmentedTabItem<int>(
              key: Key('ticket-subtab-riwayat'),
              value: 2,
              label: 'Riwayat',
            ),
          ],
        ),
        SizedBox(height: palette.sectionSpacing),
        if (_subTab == 0) _buildTicketTab(context, palette),
        if (_subTab == 1) _buildMedsTab(context, palette),
        if (_subTab == 2) _buildHistoryTab(palette),
      ],
    );
  }

  Widget _buildTicketTab(BuildContext context, JknPalette palette) {
    final QueueTicket? ticket = widget.controller.activeTicket;
    final ReferralRecord? activeReferral = widget.controller.activeReferral;
    final FollowUpSchedule? activeFollowUp = widget.controller.activeFollowUp;

    if (ticket == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ElderSectionCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StatusBadge(
                  label: 'Belum Ada Tiket Aktif',
                  palette: palette,
                  tone: StatusTone.warning,
                ),
                SizedBox(height: palette.itemSpacing + 2),
                Text(
                  'Anda Belum Mengambil Nomor Antrean',
                  style: palette.sectionTitleStyle,
                ),
                const SizedBox(height: 6),
                Text(
                  'Tekan tombol biru di bawah untuk mendaftar antrean Klinik Saya, Rumah Sakit Rujukan, atau Kantor BPJS.',
                  style: palette.mutedStyle(16),
                ),
                SizedBox(height: palette.sectionSpacing),
                AccessibleButton(
                  key: const Key('ticket-empty-book-button'),
                  label: 'Ambil Antrean Sekarang',
                  icon: Icons.event_available_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () =>
                      showQueueTypeSheet(context, widget.controller, palette),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),

          if (activeFollowUp != null) ...<Widget>[
            ElderSectionCard(
              key: const Key('ticket-followup-schedule-card'),
              palette: palette,
              backgroundColor: palette.warmAntiGlare
                  ? palette.surfaceSoft
                  : const Color(0xFFECFDF5),
              borderColor: palette.emerald,
              borderWidth: palette.activeBorderWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  StatusBadge(
                    label: 'Jadwal Kontrol Ulang Tersedia',
                    palette: palette,
                    tone: StatusTone.success,
                    icon: Icons.event_repeat_rounded,
                  ),
                  SizedBox(height: palette.itemSpacing + 2),
                  Text(activeFollowUp.rumahSakitTujuan,
                      style: palette.cardTitleStyle),
                  const SizedBox(height: 4),
                  Text(
                    '${activeFollowUp.poliSpesialis} • ${activeFollowUp.dokterSpesialis}',
                    style: palette.bodyStyle(15).copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.primaryBlue,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Jadwal Kontrol: ${activeFollowUp.tanggalKontrolLabel} (${activeFollowUp.jamKontrol})',
                    style: palette.bodyStyle(16).copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.emerald,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(activeFollowUp.catatanDokter, style: palette.mutedStyle(15)),
                  SizedBox(height: palette.sectionSpacing),
                  AccessibleButton(
                    key: const Key('ticket-book-followup-button'),
                    label: 'Daftar Kontrol Ulang Sekarang',
                    icon: Icons.event_available_rounded,
                    palette: palette,
                    variant: AccessibleButtonVariant.emerald,
                    onPressed: () => widget.controller.openSubScreen(
                      SubScreen.daftarAntrean,
                      queueFlow: QueueFlowType.fkrtl,
                      prefillFollowUp: true,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: palette.sectionSpacing),
          ],

          if (activeReferral != null)
            ElderSectionCard(
              key: const Key('ticket-active-referral-card'),
              palette: palette,
              borderColor: palette.primaryBlue,
              borderWidth: palette.activeBorderWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  StatusBadge(
                    label: 'Surat Rujukan Aktif • Berlaku 3 Bulan',
                    palette: palette,
                    tone: StatusTone.success,
                  ),
                  SizedBox(height: palette.itemSpacing + 2),
                  Text(activeReferral.rumahSakitTujuan,
                      style: palette.cardTitleStyle),
                  const SizedBox(height: 2),
                  Text(
                    '${activeReferral.poliSpesialis} • ${activeReferral.dokterSpesialis}',
                    style: palette.bodyStyle(16).copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.primaryBlue,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Nomor Rujukan: ${activeReferral.nomorRujukan}',
                    style: palette.tabularNumberStyle(
                      baseSize: 16,
                      weight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rujukan dari: ${activeReferral.faskesPerujuk}',
                    style: palette.mutedStyle(15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Berlaku 3 bulan s/d ${activeReferral.tanggalKedaluwarsaLabel} (Sisa ${activeReferral.remainingDaysAt(DateTime.now())} hari)',
                    style: palette.bodyStyle(15).copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.emerald,
                        ),
                  ),
                  SizedBox(height: palette.itemSpacing + 4),
                  AccessibleButton(
                    key: const Key('ticket-book-referral-button'),
                    label: 'Ambil Antrean Rumah Sakit',
                    icon: Icons.local_hospital_rounded,
                    palette: palette,
                    variant: AccessibleButtonVariant.primary,
                    onPressed: () => widget.controller.openSubScreen(
                      SubScreen.daftarAntrean,
                      queueFlow: QueueFlowType.fkrtl,
                    ),
                  ),
                ],
              ),
            )
          else
            ElderSectionCard(
              key: const Key('ticket-no-referral-card'),
              palette: palette,
              borderColor: palette.border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  StatusBadge(
                    label: 'Belum Ada Surat Rujukan Aktif',
                    palette: palette,
                    tone: StatusTone.neutral,
                  ),
                  SizedBox(height: palette.itemSpacing),
                  Text(
                    'Rujukan ke Rumah Sakit hanya diterbitkan setelah pemeriksaan oleh dokter di Klinik Anda (${widget.controller.patient.faskesPertama}).',
                    style: palette.mutedStyle(15),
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
          ElderSectionCard(
            palette: palette,
            backgroundColor: palette.emerald,
            borderColor: const Color(0xFF023E2E),
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Giliran Anda Sekarang!',
                            style: palette.sectionTitleStyle.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Silakan menuju ruang periksa ${ticket.namaPoli}.',
                            style: palette.bodyStyle(16).copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElderCompactButton(
                  key: const Key('ticket-replay-call-button'),
                  label: 'Ulangi Panggilan',
                  icon: Icons.campaign_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.neutral,
                  onPressed: widget.controller.replayCalledTicketAnnouncement,
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        ElderSectionCard(
          palette: palette,
          borderColor: palette.primaryBlue,
          borderWidth: palette.activeBorderWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: StatusBadge(
                  label: 'Tiket Sudah Terkonfirmasi',
                  palette: palette,
                  tone: StatusTone.success,
                  icon: Icons.verified_rounded,
                ),
              ),
              SizedBox(height: palette.itemSpacing + 4),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surfaceSoft,
                  borderRadius: BorderRadius.circular(palette.controlRadius),
                  border: Border.all(
                    color: palette.primaryBlue,
                    width: palette.activeBorderWidth,
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      'Nomor Antrean Anda',
                      style: palette.bodyStyle(16).copyWith(
                            fontWeight: FontWeight.w800,
                            color: palette.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.nomorAntrean,
                      key: const Key('active-ticket-number'),
                      style: palette.tabularNumberStyle(
                        baseSize: 48,
                        weight: FontWeight.w900,
                        color: palette.primaryBlue,
                      ).copyWith(height: 1.08),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Kode Tiket: ${ticket.kodeBooking}',
                      style: palette.tabularNumberStyle(
                        baseSize: 16,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: palette.itemSpacing + 4),

              Text(ticket.namaFasilitas, style: palette.cardTitleStyle),
              const SizedBox(height: 2),
              Text(
                ticket.namaPoli,
                style: palette.bodyStyle(16).copyWith(
                      fontWeight: FontWeight.w800,
                      color: palette.primaryBlue,
                    ),
              ),
              SizedBox(height: palette.itemSpacing),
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
              if (ticket.tenagaMedis.isNotEmpty)
                _IconLine(
                  icon: Icons.medical_services_outlined,
                  text: 'Dokter / Petugas: ${ticket.tenagaMedis}',
                  palette: palette,
                ),
              if (ticket.nomorRujukan != null)
                _IconLine(
                  icon: Icons.assignment_outlined,
                  text:
                      'Rujukan: ${ticket.nomorRujukan}${ticket.berlakuSampai != null ? " • ${ticket.berlakuSampai}" : ""}',
                  palette: palette,
                ),
              Text(
                'Keperluan / Keluhan: ${ticket.keluhan}',
                style: palette.mutedStyle(16),
              ),
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        ElderSectionCard(
          key: const Key('ticket-passive-status-card'),
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Text('Status Giliran', style: palette.cardTitleStyle),
                  StatusBadge(
                    label: ticket.statusTahap == QueueStatusStep.dipanggil
                        ? 'Giliran Anda Dipanggil'
                        : 'Sisa ${ticket.sisaAntrean} pasien',
                    palette: palette,
                    tone: ticket.statusTahap == QueueStatusStep.dipanggil
                        ? StatusTone.success
                        : StatusTone.info,
                  ),
                ],
              ),
              SizedBox(height: palette.itemSpacing + 2),
              _StepIndicatorRow(current: ticket.statusTahap, palette: palette),
              SizedBox(height: palette.itemSpacing + 2),
              Text(
                ticket.statusTahap == QueueStatusStep.dipanggil
                    ? 'Nomor antrean Anda sedang dipanggil oleh petugas ${ticket.namaFasilitas}. Silakan menuju ruang periksa ${ticket.namaPoli}.'
                    : 'Anda tidak perlu menekan tombol apa pun di HP. Status akan otomatis berubah hijau saat petugas ${ticket.namaFasilitas} memanggil nomor Anda.',
                style: palette.mutedStyle(15),
              ),
              SizedBox(height: palette.itemSpacing),
              ValueListenableBuilder<SyncConnectionState>(
                valueListenable: widget.controller.syncConnectionNotifier,
                builder: (_, SyncConnectionState syncState, _) {
                  if (!widget.controller.prefs.syncEnabled) {
                    return const SizedBox.shrink();
                  }
                  if (syncState == SyncConnectionState.connected) {
                    return StatusBadge(
                      label: 'Terhubung otomatis ke ${ticket.namaFasilitas}',
                      palette: palette,
                      tone: StatusTone.success,
                      icon: Icons.check_circle_outline_rounded,
                    );
                  }
                  if (syncState == SyncConnectionState.connecting) {
                    return StatusBadge(
                      label: 'Menyambungkan antrean live...',
                      palette: palette,
                      tone: StatusTone.info,
                      icon: Icons.sync_rounded,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      StatusBadge(
                        label: 'Antrean live belum tersambung ke laptop',
                        palette: palette,
                        tone: StatusTone.warning,
                        icon: Icons.wifi_off_rounded,
                      ),
                      const SizedBox(height: 8),
                      ElderCompactButton(
                        key: const Key('ticket-reconnect-sync-button'),
                        label: 'Sambungkan Ulang Antrean Live',
                        icon: Icons.refresh_rounded,
                        palette: palette,
                        fullWidth: true,
                        tone: ElderCompactTone.primarySoft,
                        onPressed: () {
                          widget.controller.faskesSync.ensureAlive(
                            forceRefresh: true,
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        if (widget.controller.prefs.offlineDoctorSim) ...<Widget>[
          DoctorOutcomePanel(
            ticket: ticket,
            controller: widget.controller,
            palette: palette,
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        ElderSectionCard(
          palette: palette,
          borderColor: palette.dangerRed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Berhalangan hadir? Batalkan agar nomor bisa dipakai pasien lain.',
                style: palette.mutedStyle(16),
              ),
              SizedBox(height: palette.itemSpacing + 2),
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
    final bool alarmsEnabled = widget.controller.prefs.medicationAlarmsEnabled;
    final bool hasPermission = widget.controller.hasMedicationAlarmPermission;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ElderSectionCard(
          palette: palette,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: palette.itemSpacing,
            runSpacing: palette.itemSpacing,
            children: <Widget>[
              StatusBadge(
                label: pending == 0
                    ? 'Semua Obat Sudah Diminum'
                    : '$pending Obat Belum Diminum',
                palette: palette,
                tone: pending == 0 ? StatusTone.success : StatusTone.warning,
              ),
              ElderCompactButton(
                key: const Key('med-toggle-add-form'),
                label: _showAddMed ? 'Tutup' : 'Tambah Obat',
                icon: _showAddMed ? Icons.close_rounded : Icons.add_rounded,
                palette: palette,
                tone: ElderCompactTone.primarySoft,
                onPressed: () => setState(() => _showAddMed = !_showAddMed),
              ),
            ],
          ),
        ),
        SizedBox(height: palette.itemSpacing + 4),

        // Local Medication Alarm Control Card
        ElderSectionCard(
          key: const Key('med-alarm-card'),
          palette: palette,
          backgroundColor: alarmsEnabled && hasPermission
              ? palette.surfaceSoft
              : palette.surface,
          borderColor: !hasPermission
              ? palette.amber
              : alarmsEnabled
                  ? palette.primaryBlue
                  : palette.border,
          borderWidth: alarmsEnabled ? palette.activeBorderWidth : palette.borderWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        alarmsEnabled
                            ? Icons.alarm_on_rounded
                            : Icons.alarm_off_rounded,
                        size: 24,
                        color: alarmsEnabled ? palette.primaryBlue : palette.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text('Alarm Pengingat Obat', style: palette.cardTitleStyle),
                      ),
                    ],
                  ),
                  StatusBadge(
                    label: !hasPermission
                        ? 'Perlu Izin Bunyi'
                        : alarmsEnabled
                            ? 'Alarm Aktif'
                            : 'Alarm Mati',
                    palette: palette,
                    tone: !hasPermission
                        ? StatusTone.warning
                        : alarmsEnabled
                            ? StatusTone.success
                            : StatusTone.neutral,
                  ),
                ],
              ),
              SizedBox(height: palette.itemSpacing - 2),
              Text(
                alarmsEnabled
                    ? 'HP akan berbunyi otomatis di jam minum obat (${meds.isEmpty ? "07:00 • 12:30 • 19:30 WIB" : meds.map((MedicationItem m) => m.formattedAlarmTime).toSet().join(" • ")}) walau layar terkunci.'
                    : 'Alarm suara sedang dimatikan. Nyalakan agar HP mengingatkan Anda minum obat tepat waktu.',
                style: palette.mutedStyle(16),
              ),
              SizedBox(height: palette.itemSpacing + 2),
              if (!hasPermission) ...<Widget>[
                AccessibleButton(
                  key: const Key('med-request-alarm-permission'),
                  label: 'Izinkan Bunyi Alarm Obat',
                  icon: Icons.notifications_active_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.amber,
                  onPressed: widget.controller.requestMedicationAlarmPermission,
                ),
                SizedBox(height: palette.itemSpacing),
              ],
              Wrap(
                spacing: palette.itemSpacing,
                runSpacing: palette.itemSpacing,
                children: <Widget>[
                  ElderCompactButton(
                    key: const Key('med-toggle-alarm-button'),
                    label: alarmsEnabled ? 'Matikan Alarm' : 'Nyalakan Alarm',
                    icon: alarmsEnabled
                        ? Icons.notifications_off_outlined
                        : Icons.notifications_active_rounded,
                    palette: palette,
                    tone: alarmsEnabled
                        ? ElderCompactTone.neutral
                        : ElderCompactTone.primarySoft,
                    onPressed: () =>
                        widget.controller.setMedicationAlarmsEnabled(!alarmsEnabled),
                  ),
                  ElderCompactButton(
                    key: const Key('med-test-alarm-button'),
                    label: 'Coba Bunyikan Alarm',
                    icon: Icons.campaign_rounded,
                    palette: palette,
                    tone: ElderCompactTone.amberSoft,
                    onPressed: widget.controller.triggerTestMedicationAlarm,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: palette.itemSpacing + 4),

        if (undoItem != null) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            backgroundColor: palette.warmAntiGlare
                ? palette.surfaceSoft
                : const Color(0xFFECFDF5),
            borderColor: palette.emerald,
            borderWidth: palette.activeBorderWidth,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: palette.itemSpacing,
              runSpacing: palette.itemSpacing,
              children: <Widget>[
                Text(
                  '${undoItem.namaObat} dicatat sudah diminum.',
                  style: palette.bodyStyle(16).copyWith(
                        color: palette.emerald,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                ElderCompactButton(
                  key: const Key('med-undo-button'),
                  label: 'Batalkan',
                  icon: Icons.undo_rounded,
                  palette: palette,
                  tone: ElderCompactTone.neutral,
                  onPressed: widget.controller.undoLastMedicationToggle,
                ),
              ],
            ),
          ),
          SizedBox(height: palette.itemSpacing + 4),
        ],

        if (_showAddMed) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            borderColor: palette.primaryBlue,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Tambah Pengingat Obat', style: palette.sectionTitleStyle),
                SizedBox(height: palette.itemSpacing + 2),
                TextField(
                  key: const Key('med-name-input'),
                  controller: _medNameCtrl,
                  style: palette.bodyStyle(17),
                  decoration: const InputDecoration(
                    labelText: 'Nama Obat',
                    hintText: 'Contoh: Obat Kolesterol',
                  ),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                TextField(
                  key: const Key('med-dose-input'),
                  controller: _medDoseCtrl,
                  style: palette.bodyStyle(17),
                  decoration: const InputDecoration(
                    labelText: 'Aturan Minum',
                    hintText: 'Contoh: 1 tablet malam hari',
                  ),
                ),
                SizedBox(height: palette.itemSpacing + 4),
                Text('Jadwal Minum:', style: palette.bodyStyle(16).copyWith(fontWeight: FontWeight.w800)),
                SizedBox(height: palette.itemSpacing),
                ElderSegmentedTabs<MedicationSchedule>(
                  selectedValue: _medSchedule,
                  palette: palette,
                  onChanged: (MedicationSchedule value) {
                    final (int h, int m) = defaultAlarmHourMinute(value);
                    setState(() {
                      _medSchedule = value;
                      _medHour = h;
                      _medMinute = m;
                    });
                  },
                  items: MedicationSchedule.values
                      .map(
                        (MedicationSchedule s) => ElderSegmentedTabItem<MedicationSchedule>(
                          value: s,
                          label: medicationScheduleLabel(s),
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                ElderCompactButton(
                  key: const Key('med-pick-time-button'),
                  label: 'Jam Alarm: ${formatHourMinuteWib(_medHour, _medMinute)} (Ubah)',
                  icon: Icons.schedule_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.primarySoft,
                  onPressed: () async {
                    final TimeOfDay? picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: _medHour, minute: _medMinute),
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        _medHour = picked.hour;
                        _medMinute = picked.minute;
                      });
                    }
                  },
                ),
                SizedBox(height: palette.itemSpacing + 4),
                AccessibleButton(
                  key: const Key('med-save-button'),
                  label: 'Simpan Pengingat Obat',
                  icon: Icons.check_circle_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () async {
                    await widget.controller.addMedication(
                      namaObat: _medNameCtrl.text,
                      dosis: _medDoseCtrl.text,
                      jadwal: _medSchedule,
                      alarmHour: _medHour,
                      alarmMinute: _medMinute,
                    );
                    _medNameCtrl.clear();
                    _medDoseCtrl.clear();
                    if (mounted) setState(() => _showAddMed = false);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        for (int i = 0; i < meds.length; i++) ...<Widget>[
          Builder(
            builder: (BuildContext context) {
              final MedicationItem med = meds[i];
              return ElderSectionCard(
                palette: palette,
                backgroundColor: med.sudahDiminum
                    ? (palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFECFDF5))
                    : palette.surface,
                borderColor: med.sudahDiminum ? palette.emerald : palette.border,
                borderWidth:
                    med.sudahDiminum ? palette.activeBorderWidth : palette.borderWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        StatusBadge(
                          label:
                              'Jadwal: ${medicationScheduleLabel(med.jadwal)} • ${med.formattedAlarmTime}',
                          palette: palette,
                          tone: StatusTone.warning,
                        ),
                        ElderCompactButton(
                          key: Key('med-delete-${med.id}'),
                          label: 'Hapus',
                          icon: Icons.delete_outline_rounded,
                          palette: palette,
                          tone: ElderCompactTone.dangerSoft,
                          onPressed: () async {
                            final bool confirmed = await showElderConfirmDialog(
                              context: context,
                              palette: palette,
                              title: 'Hapus Pengingat Obat?',
                              message:
                                  'Obat "${med.namaObat}" akan dihapus dari daftar pengingat harian Anda.',
                              confirmLabel: 'Ya, Hapus Obat',
                              isDanger: true,
                              icon: Icons.delete_outline_rounded,
                            );
                            if (confirmed) {
                              await widget.controller.deleteMedication(med.id);
                            }
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: palette.itemSpacing),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: palette.iconBoxSize,
                          height: palette.iconBoxSize,
                          decoration: BoxDecoration(
                            color: palette.surfaceSoft,
                            borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                          ),
                          child: Icon(
                            Icons.medication_rounded,
                            size: 26,
                            color: med.sudahDiminum ? palette.emerald : palette.amber,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(med.namaObat, style: palette.cardTitleStyle),
                              const SizedBox(height: 2),
                              Text(med.dosis, style: palette.mutedStyle(16)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: palette.itemSpacing + 2),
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
              );
            },
          ),
          if (i < meds.length - 1) SizedBox(height: palette.itemSpacing + 2),
        ],
      ],
    );
  }

  Widget _buildHistoryTab(JknPalette palette) {
    final List<VisitHistoryItem> visits = widget.controller.account.visitHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Riwayat Kunjungan Berobat', style: palette.sectionTitleStyle),
        SizedBox(height: palette.itemSpacing + 2),
        for (int i = 0; i < visits.length; i++) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StatusBadge(
                  label: visits[i].tanggal,
                  palette: palette,
                  tone: StatusTone.info,
                ),
                SizedBox(height: palette.itemSpacing),
                Text(
                  '${visits[i].namaFasilitas} (${visits[i].poli})',
                  style: palette.cardTitleStyle,
                ),
                const SizedBox(height: 2),
                Text(
                  visits[i].dokter,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: palette.primaryBlue,
                      ),
                ),
                const SizedBox(height: 4),
                Text(visits[i].diagnosaRingkas, style: palette.mutedStyle(16)),
                SizedBox(height: palette.itemSpacing),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.surfaceSoft,
                    borderRadius: BorderRadius.circular(palette.controlRadius),
                    border: Border.all(
                      color: palette.border,
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Text(
                    'Resep Obat: ${visits[i].resepObat}',
                    style: palette.bodyStyle(16),
                  ),
                ),
              ],
            ),
          ),
          if (i < visits.length - 1) SizedBox(height: palette.itemSpacing + 2),
        ],
        SizedBox(height: palette.sectionSpacing),
        Text('Obat Rutin yang Ditanggung BPJS', style: palette.sectionTitleStyle),
        SizedBox(height: palette.itemSpacing),
        for (int i = 0; i < coveredMedicines.length; i++) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(coveredMedicines[i].nama, style: palette.cardTitleStyle),
                const SizedBox(height: 2),
                Text(coveredMedicines[i].kegunaan, style: palette.mutedStyle(16)),
                const SizedBox(height: 4),
                Text(
                  coveredMedicines[i].catatan,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: palette.emerald,
                      ),
                ),
              ],
            ),
          ),
          if (i < coveredMedicines.length - 1) SizedBox(height: palette.itemSpacing),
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
          Icon(icon, size: 22, color: palette.primaryBlue),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: palette.bodyStyle(16))),
        ],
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
    final bool isCalled = current == QueueStatusStep.dipanggil;
    final int activeIdx = isCalled ? 1 : 0;
    const List<String> labels = <String>['1. Tiket Terdaftar', '2. Dipanggil Petugas'];

    if (palette.isJumbo || palette.isEkstra) {
      return Column(
        children: List<Widget>.generate(2, (int i) {
          final bool isCur = i == activeIdx;
          final bool passed = i < activeIdx || (i == 1 && isCalled);
          return Padding(
            padding: EdgeInsets.only(bottom: i == 0 ? palette.itemSpacing - 2 : 0),
            child: _StepTile(
              label: labels[i],
              isCur: isCur,
              passed: passed,
              palette: palette,
              horizontal: true,
            ),
          );
        }),
      );
    }

    return Row(
      children: List<Widget>.generate(2, (int i) {
        final bool isCur = i == activeIdx;
        final bool passed = i < activeIdx || (i == 1 && isCalled);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == 0 ? 8 : 0),
            child: _StepTile(
              label: labels[i],
              isCur: isCur,
              passed: passed,
              palette: palette,
              horizontal: false,
            ),
          ),
        );
      }),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.label,
    required this.isCur,
    required this.passed,
    required this.palette,
    required this.horizontal,
  });

  final String label;
  final bool isCur;
  final bool passed;
  final JknPalette palette;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final Color bg = isCur
        ? palette.primaryBlue
        : passed
            ? (palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFECFDF5))
            : palette.surfaceSoft;
    final Color border = isCur
        ? palette.deepNavy
        : passed
            ? palette.emerald
            : palette.border;
    final Color fg = isCur
        ? Colors.white
        : passed
            ? palette.emerald
            : palette.textSecondary;

    return Container(
      constraints: BoxConstraints(minHeight: palette.compactButtonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(palette.controlRadius),
        border: Border.all(
          color: border,
          width: isCur ? palette.activeBorderWidth : palette.borderWidth,
        ),
      ),
      child: horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (passed || isCur) ...<Widget>[
                  Icon(Icons.check_circle_rounded, size: 20, color: fg),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (passed || isCur) ...<Widget>[
                  Icon(Icons.check_circle_rounded, size: 20, color: fg),
                  const SizedBox(height: 4),
                ],
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: fg,
                        height: 1.15,
                      ),
                ),
              ],
            ),
    );
  }
}
