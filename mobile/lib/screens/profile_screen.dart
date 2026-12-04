import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/status_badge.dart';

/// Profile & Family Switcher Tab matching Web ProfileScreen 1:1:
/// - White Identity Card ("Peserta Aktif" + Uppercase Name + AKTIF pill + grey inset No. Kartu & Klinik Utama)
/// - Side-by-side selectable Family Member cards (2-col normal, 1-col Jumbo)
/// - 3 Action List Rows (Kartu KIS blue, Kontak Darurat red, Mode Lansia purple)
/// - Green CTA "Daftarkan Akun Lansia Baru" + Secondary "Keluar / Kunci Layar Masuk".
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
        // Identity & Family Card matching Web
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: palette.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Peserta Aktif', style: palette.mutedStyle(14.5)),
                        Text(active.nama, style: palette.titleStyle(22)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: active.statusAktif ? 'AKTIF' : 'CEK STATUS',
                    palette: palette,
                    tone: active.statusAktif ? StatusTone.success : StatusTone.warning,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Inset key-value box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text('No. Kartu BPJS', style: palette.mutedStyle(14)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            active.nomorKartu,
                            textAlign: TextAlign.right,
                            style: palette.titleStyle(15.5).copyWith(fontFamily: 'monospace'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text('Klinik Utama', style: palette.mutedStyle(14)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            active.faskesPertama,
                            textAlign: TextAlign.right,
                            style: palette.titleStyle(15).copyWith(
                              color: const Color(0xFF0A56B3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                'Ganti Anggota Keluarga (${members.length} Orang):',
                style: palette.titleStyle(15.5),
              ),
              const SizedBox(height: 10),
              if (palette.isJumbo)
                Column(
                  children: members
                      .map((Patient m) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _FamilyMemberButton(
                              member: m,
                              selected: m.id == active.id,
                              palette: palette,
                              onTap: () => controller.switchFamilyMember(m.id),
                            ),
                          ))
                      .toList(),
                )
              else
                Row(
                  children: <Widget>[
                    for (int i = 0; i < members.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _FamilyMemberButton(
                          member: members[i],
                          selected: members[i].id == active.id,
                          palette: palette,
                          onTap: () => controller.switchFamilyMember(members[i].id),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3 Clean Single-Line Action Rows
        _ProfileActionRow(
          title: 'Kartu KIS & Klinik',
          icon: Icons.credit_card_rounded,
          iconBg: const Color(0xFFEFF6FF),
          iconColor: const Color(0xFF0A56B3),
          palette: palette,
          onTap: () => controller.openSubScreen(SubScreen.kartu),
        ),
        const SizedBox(height: 10),
        _ProfileActionRow(
          title: 'Kontak Darurat (${controller.account.emergencyContacts.length})',
          icon: Icons.phone_in_talk_rounded,
          iconBg: const Color(0xFFFEE2E2),
          iconColor: const Color(0xFFB91C1C),
          palette: palette,
          onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 0),
        ),
        const SizedBox(height: 10),
        _ProfileActionRow(
          title: 'Mode Lansia & Huruf',
          icon: Icons.tune_rounded,
          iconBg: const Color(0xFFEDE9FE),
          iconColor: const Color(0xFF6D28D9),
          palette: palette,
          onTap: controller.openElderSettings,
        ),
        const SizedBox(height: 16),

        AccessibleButton(
          label: 'Daftarkan Akun Lansia Baru',
          icon: Icons.person_add_alt_1_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: onOpenRegister,
        ),
        const SizedBox(height: 10),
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
    return Material(
      key: Key('switch-profile-${member.id}'),
      color: selected ? const Color(0xFF0A56B3) : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFF08428A) : palette.border,
              width: 2,
            ),
          ),
          child: Row(
            children: <Widget>[
                  Expanded(
                    child: Text(
                      member.nama,
                      style: palette.titleStyle(16).copyWith(
                            color: selected ? Colors.white : const Color(0xFF0F172A),
                          ),
                    ),
                  ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({
    required this.title,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border, width: palette.borderWidth),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(title, style: palette.titleStyle(17.5)),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF0A56B3)),
            ],
          ),
        ),
      ),
    );
  }
}
