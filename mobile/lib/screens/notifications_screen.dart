import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';

/// Daily Reminders & Notifications Tab matching Web NotificationsScreen 1:1:
/// - Top white summary card ("Pengingat & Kabar Layanan" + outlined "Bacakan Pengingat Hari Ini")
/// - Active ticket green banner ("ANTREAN AKTIF • ...")
/// - "Pengingat Minum Obat" + "Kelola Semua" + amber `#FFFBEB` medication cards
/// - Bottom shortcut row ("Cek Kesehatan Mandiri Lansia").
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final QueueTicket? ticket = controller.activeTicket;
    final List<MedicationItem> pendingMeds = controller.account.medications
        .where((MedicationItem m) => !m.sudahDiminum)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        // Top Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: palette.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Color(0xFF0A56B3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Pengingat Hari Ini', style: palette.titleStyle(19)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Material(
                key: const Key('notif-speak-all-button'),
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () {
                    final String ticketSpeech = ticket == null
                        ? ''
                        : 'Anda punya tiket aktif nomor ${ticket.nomorAntrean} di ${ticket.namaFasilitas}, perkiraan pukul ${ticket.perkiraanDipanggil}. ';
                    final String medSpeech = pendingMeds.isEmpty
                        ? 'Semua obat rutin hari ini sudah diminum.'
                        : 'Ada ${pendingMeds.length} obat yang belum diminum hari ini, yaitu ${pendingMeds.map((MedicationItem m) => m.namaObat).join(", ")}.';
                    controller.speak('$ticketSpeech$medSpeech');
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF0A56B3), width: 2),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(Icons.volume_up_rounded, color: Color(0xFF0A56B3)),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Bacakan Pengingat Hari Ini',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0A56B3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        // Active Ticket Alert Banner
        if (ticket != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF03543F), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.confirmation_number_rounded, color: Color(0xFF03543F)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ANTREAN AKTIF • ${ticket.nomorAntrean}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF03543F),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(ticket.namaFasilitas, style: palette.titleStyle(18)),
                const SizedBox(height: 2),
                Text(
                  'Jadwal ${ticket.hariLabel}, perkiraan dipanggil ${ticket.perkiraanDipanggil}.',
                  style: palette.mutedStyle(14.5),
                ),
                const SizedBox(height: 12),
                AccessibleButton(
                  label: 'Buka Tiket & Konfirmasi Hadir',
                  palette: palette,
                  variant: AccessibleButtonVariant.emerald,
                  onPressed: () =>
                      controller.openSubScreen(SubScreen.tiket, ticketTab: 0),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        // Medication Reminders
        Row(
          children: <Widget>[
            Expanded(
              child: Text('Pengingat Minum Obat', style: palette.titleStyle(18)),
            ),
            TextButton(
              onPressed: () => controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
              child: const Text(
                'Kelola Semua',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0A56B3),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (pendingMeds.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.check_circle_rounded, color: Color(0xFF03543F), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Hebat! Semua obat rutin hari ini sudah diminum.',
                    style: palette.titleStyle(15.5).copyWith(color: const Color(0xFF03543F)),
                  ),
                ),
              ],
            ),
          )
        else
          for (final MedicationItem med in pendingMeds) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: palette.warmAntiGlare ? palette.surface : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: palette.highContrastBorders
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF59E0B),
                  width: palette.borderWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: const Icon(Icons.medication_rounded, color: Color(0xFFB45309)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'JADWAL ${medicationScheduleLabel(med.jadwal).toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF92400E),
                              ),
                            ),
                            Text(med.namaObat, style: palette.titleStyle(17)),
                            Text(med.dosis, style: palette.mutedStyle(14.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AccessibleButton(
                    label: 'Tandai Sudah Minum',
                    icon: Icons.check_circle_outline_rounded,
                    palette: palette,
                    variant: AccessibleButtonVariant.emerald,
                    onPressed: () => controller.toggleMedication(med.id),
                  ),
                ],
              ),
            ),
          ],
        const SizedBox(height: 4),

        // Latest Screening Shortcut Row
        Material(
          color: palette.surface,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 1),
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: palette.border, width: palette.borderWidth),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.monitor_heart_rounded,
                      color: Color(0xFF6D28D9),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Cek Kesehatan Mandiri', style: palette.titleStyle(17.5)),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFF0A56B3)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
