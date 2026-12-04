import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/elder_nav_row.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/status_badge.dart';

/// Profile & Family Switcher Tab using unified tokens, [ElderSectionCard],
/// [ElderNavRow], tabular figures, and overflow-safe [Wrap] family switcher.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.palette,
    required this.onOpenRegister,
  });

  final JknController controller;
  final JknPalette palette;
  final VoidCallback onOpenRegister;

  @override
  Widget build(BuildContext context) {
    final Patient active = controller.patient;
    final List<Patient> members = controller.account.familyMembers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Peserta Aktif', style: palette.mutedStyle(16)),
                      Text(active.nama, style: palette.pageTitleStyle),
                    ],
                  ),
                  StatusBadge(
                    label: active.statusAktif ? 'Aktif' : 'Cek Status',
                    palette: palette,
                    tone: active.statusAktif ? StatusTone.success : StatusTone.warning,
                    icon: active.statusAktif
                        ? Icons.verified_rounded
                        : Icons.info_outline_rounded,
                  ),
                ],
              ),
              SizedBox(height: palette.itemSpacing + 2),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surfaceSoft,
                  borderRadius: BorderRadius.circular(palette.controlRadius),
                  border: Border.all(
                    color: palette.border,
                    width: palette.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('No. Kartu BPJS', style: palette.mutedStyle(16)),
                    const SizedBox(height: 2),
                    Text(
                      active.nomorKartu,
                      style: palette.tabularNumberStyle(baseSize: 18),
                    ),
                    SizedBox(height: palette.itemSpacing),
                    Text('Klinik Utama', style: palette.mutedStyle(16)),
                    const SizedBox(height: 2),
                    Text(
                      active.faskesPertama,
                      style: palette.bodyStyle(16).copyWith(
                            fontWeight: FontWeight.w800,
                            color: palette.primaryBlue,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: palette.itemSpacing + 4),
              Text(
                'Ganti Anggota Keluarga (${members.length} Orang):',
                style: palette.bodyStyle(16).copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: palette.itemSpacing),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List<Widget>.generate(members.length, (int i) {
                  final Patient member = members[i];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i == members.length - 1 ? 0 : palette.itemSpacing,
                    ),
                    child: _FamilyMemberButton(
                      member: member,
                      selected: member.id == active.id,
                      palette: palette,
                      onTap: () => controller.switchFamilyMember(member.id),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        ElderNavRow(
          title: 'Kartu Digital JKN & Klinik Utama',
          subtitle: 'Lihat kartu BPJS dan atur Klinik Utama',
          icon: Icons.credit_card_rounded,
          iconBg: palette.surfaceSoft,
          iconColor: palette.primaryBlue,
          palette: palette,
          onTap: () => controller.openSubScreen(SubScreen.kartu),
        ),
        SizedBox(height: palette.itemSpacing),
        ElderNavRow(
          title: 'Telepon Keluarga (${controller.account.emergencyContacts.length})',
          subtitle: 'Kelola kontak keluarga dan layanan darurat',
          icon: Icons.phone_in_talk_rounded,
          iconBg: const Color(0xFFFEE2E2),
          iconColor: palette.dangerRed,
          palette: palette,
          onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 0),
        ),
        SizedBox(height: palette.itemSpacing),
        ElderNavRow(
          title: 'Mode Lansia & Ukuran Huruf',
          subtitle: 'Atur besar tulisan, warna nyaman, atau suara panduan',
          icon: Icons.tune_rounded,
          iconBg: const Color(0xFFEDE9FE),
          iconColor: const Color(0xFF6D28D9),
          palette: palette,
          onTap: controller.openElderSettings,
        ),
        SizedBox(height: palette.sectionSpacing),

        AccessibleButton(
          label: 'Daftarkan Akun Lansia Baru',
          icon: Icons.person_add_alt_1_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: onOpenRegister,
        ),
        SizedBox(height: palette.itemSpacing),
        AccessibleButton(
          key: const Key('profile-logout-button'),
          label: 'Keluar / Kunci Layar Masuk',
          icon: Icons.lock_outline_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: controller.logout,
        ),
      ],
    );
  }
}

class _FamilyMemberButton extends StatelessWidget {
  const _FamilyMemberButton({
    required this.member,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final Patient member;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Material(
      key: Key('switch-profile-${member.id}'),
      color: selected ? palette.primaryBlue : palette.surfaceSoft,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? palette.deepNavy : palette.border,
              width: selected ? palette.activeBorderWidth : palette.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  member.nama,
                  style: palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : palette.textPrimary,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? Colors.white : palette.textSecondary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
