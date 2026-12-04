import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/elder_segmented_tabs.dart';
import '../widgets/status_badge.dart';

/// Elder-friendly Clinic & Referral Hospital Directory:
/// focused cards showing landmark, address + distance, opening hours,
/// up to 2 accessibility tags, and max 2–3 clear action buttons.
class ClinicLocationsScreen extends StatefulWidget {
  const ClinicLocationsScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<ClinicLocationsScreen> createState() => _ClinicLocationsScreenState();
}

class _ClinicLocationsScreenState extends State<ClinicLocationsScreen> {
  int _filterTab = 0; // 0 = Klinik & RS Anda, 1 = Semua Lokasi

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final Patient patient = widget.controller.patient;
    final List<ClinicLocationInfo> allLocations =
        buildClinicLocationsForPatient(patient);
    final List<ClinicLocationInfo> visibleLocations = _filterTab == 0
        ? allLocations
            .where((ClinicLocationInfo c) => c.isPrimaryClinic || c.isReferralHospital)
            .toList()
        : allLocations;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
      children: <Widget>[
        ElderCompactButton(
          key: const Key('clinic-speak-all-button'),
          label: widget.controller.isSpeaking
              ? 'Hentikan Suara'
              : 'Bacakan Lokasi Klinik Utama',
          icon: widget.controller.isSpeaking
              ? Icons.stop_circle_rounded
              : Icons.volume_up_rounded,
          palette: palette,
          fullWidth: true,
          tone: widget.controller.isSpeaking
              ? ElderCompactTone.amberSoft
              : ElderCompactTone.primarySoft,
          onPressed: () {
            if (widget.controller.isSpeaking) {
              widget.controller.stopVoice();
              return;
            }
            final ClinicLocationInfo primary = allLocations.first;
            widget.controller.speak(
              'Klinik utama Anda adalah ${primary.nama}, patokan ${primary.patokan}, alamat ${primary.alamatLengkap}. Jam buka ${primary.jamPraktik}.',
            );
          },
        ),
        SizedBox(height: palette.itemSpacing + 4),

        ElderSegmentedTabs<int>(
          selectedValue: _filterTab,
          palette: palette,
          onChanged: (int value) => setState(() => _filterTab = value),
          items: const <ElderSegmentedTabItem<int>>[
            ElderSegmentedTabItem<int>(
              key: Key('clinic-filter-registered'),
              value: 0,
              label: 'Klinik & RS Anda',
            ),
            ElderSegmentedTabItem<int>(
              key: Key('clinic-filter-all'),
              value: 1,
              label: 'Semua Lokasi',
            ),
          ],
        ),
        SizedBox(height: palette.sectionSpacing),

        for (int i = 0; i < visibleLocations.length; i++) ...<Widget>[
          _ClinicLocationCard(
            clinic: visibleLocations[i],
            palette: palette,
            controller: widget.controller,
          ),
          if (i < visibleLocations.length - 1) SizedBox(height: palette.sectionSpacing),
        ],
      ],
    );
  }
}

class _ClinicLocationCard extends StatelessWidget {
  const _ClinicLocationCard({
    required this.clinic,
    required this.palette,
    required this.controller,
  });

  final ClinicLocationInfo clinic;
  final JknPalette palette;
  final JknController controller;

  Future<void> _confirmCallClinic(BuildContext context) async {
    final bool ok = await showElderConfirmDialog(
      context: context,
      palette: palette,
      title: 'Telepon ${clinic.nama}?',
      message: 'Nomor: ${clinic.telepon}. Lanjutkan menelepon sekarang?',
      confirmLabel: 'Ya, Telepon Klinik',
      icon: Icons.call_rounded,
    );
    if (ok) {
      await controller.dialPhoneNumber(
        label: clinic.nama,
        phoneNumber: clinic.telepon,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color borderColor = clinic.isPrimaryClinic
        ? palette.emerald
        : clinic.isReferralHospital
            ? palette.primaryBlue
            : palette.border;

    final StatusTone roleTone = clinic.isPrimaryClinic
        ? StatusTone.success
        : clinic.isReferralHospital
            ? StatusTone.info
            : StatusTone.neutral;

    final List<String> highlightedTags = clinic.fasilitasLansia.take(2).toList();

    return ElderSectionCard(
      key: Key('clinic-card-${clinic.id}'),
      palette: palette,
      borderColor: borderColor,
      borderWidth: (clinic.isPrimaryClinic || clinic.isReferralHospital)
          ? palette.activeBorderWidth
          : palette.borderWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              StatusBadge(
                label: clinic.jenisLabel,
                palette: palette,
                tone: roleTone,
                icon: clinic.isPrimaryClinic
                    ? Icons.verified_rounded
                    : Icons.local_hospital_rounded,
              ),
              StatusBadge(
                label: clinic.bukaHariIni ? 'Buka Hari Ini' : 'Libur Hari Ini',
                palette: palette,
                tone: clinic.bukaHariIni ? StatusTone.success : StatusTone.warning,
              ),
            ],
          ),
          SizedBox(height: palette.itemSpacing),

          Text(clinic.nama, style: palette.sectionTitleStyle),
          SizedBox(height: palette.itemSpacing),

          _ClinicInfoLine(
            icon: Icons.flag_rounded,
            primaryText: clinic.patokan,
            secondaryText: '${clinic.alamatLengkap} • ${clinic.jarakTempuh}',
            palette: palette,
            highlight: true,
          ),
          _ClinicInfoLine(
            icon: Icons.schedule_rounded,
            primaryText: clinic.jamPraktik,
            palette: palette,
          ),

          if (highlightedTags.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: highlightedTags
                  .map(
                    (String tag) => StatusBadge(
                      label: tag,
                      palette: palette,
                      tone: StatusTone.neutral,
                      icon: Icons.accessible_rounded,
                    ),
                  )
                  .toList(),
            ),
          ],

          SizedBox(height: palette.itemSpacing + 4),

          AccessibleButton(
            key: Key('clinic-maps-${clinic.id}'),
            label: 'Buka Peta Arah',
            icon: Icons.map_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.primary,
            onPressed: () => controller.openClinicDirections(clinic),
          ),
          SizedBox(height: palette.itemSpacing),
          AccessibleButton(
            key: Key('clinic-call-${clinic.id}'),
            label: 'Telepon (${clinic.telepon})',
            icon: Icons.call_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.secondary,
            onPressed: () => _confirmCallClinic(context),
          ),
          if (clinic.preselectedFacilityId != null) ...<Widget>[
            SizedBox(height: palette.itemSpacing),
            AccessibleButton(
              key: Key('clinic-queue-${clinic.id}'),
              label: 'Ambil Antrean ke Sini',
              icon: Icons.event_available_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.emerald,
              onPressed: () => controller.openSubScreen(
                SubScreen.daftarAntrean,
                preselectedFacilityId: clinic.preselectedFacilityId,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClinicInfoLine extends StatelessWidget {
  const _ClinicInfoLine({
    required this.icon,
    required this.primaryText,
    required this.palette,
    this.secondaryText,
    this.highlight = false,
  });

  final IconData icon;
  final String primaryText;
  final String? secondaryText;
  final JknPalette palette;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon,
            size: 22,
            color: highlight ? palette.emerald : palette.primaryBlue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  primaryText,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                        color: highlight ? palette.deepNavy : palette.textPrimary,
                      ),
                ),
                if (secondaryText != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(secondaryText!, style: palette.mutedStyle(16)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
