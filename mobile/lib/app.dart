import 'package:flutter/material.dart';

import 'models/jkn_models.dart';
import 'screens/auth_screen.dart';
import 'screens/card_screen.dart';
import 'screens/help_sos_screen.dart';
import 'screens/home_screen.dart';
import 'screens/menu_lainnya_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/queue_wizard_screen.dart';
import 'screens/register_wizard_screen.dart';
import 'screens/ticket_screen.dart';
import 'state/jkn_controller.dart';
import 'theme/jkn_theme.dart';
import 'widgets/elder_settings_sheet.dart';

/// Root Flutter Application for Mobile JKN Mode Lansia (Android Native).
class MobileJknLansiaApp extends StatefulWidget {
  const MobileJknLansiaApp({
    super.key,
    required this.controller,
  });

  final JknController controller;

  @override
  State<MobileJknLansiaApp> createState() => _MobileJknLansiaAppState();
}

class _MobileJknLansiaAppState extends State<MobileJknLansiaApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  bool _showRegisterWizard = false;
  bool _sheetPresented = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (widget.controller.isElderSettingsOpen && !_sheetPresented) {
      _sheetPresented = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _presentElderSheet();
      });
    }
    setState(() {});
  }

  Future<void> _presentElderSheet() async {
    final BuildContext? ctx = _navKey.currentContext;
    if (ctx == null) {
      _sheetPresented = false;
      widget.controller.closeElderSettings();
      return;
    }

    await showModalBottomSheet<void>(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (_, _) {
            final JknPalette livePalette = JknPalette.fromPrefs(widget.controller.prefs);
            return ElderSettingsSheet(
              controller: widget.controller,
              palette: livePalette,
            );
          },
        );
      },
    );
    _sheetPresented = false;
    if (widget.controller.isElderSettingsOpen) {
      widget.controller.closeElderSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ElderPrefs prefs = widget.controller.prefs;
    final JknPalette palette = JknPalette.fromPrefs(prefs);

    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      title: 'Mobile JKN — Mode Lansia',
      theme: buildJknThemeData(palette),
      home: _showRegisterWizard
          ? RegisterWizardScreen(
              controller: widget.controller,
              palette: palette,
              onCancel: () => setState(() => _showRegisterWizard = false),
            )
          : _MainGateOrShell(
              controller: widget.controller,
              palette: palette,
              onOpenRegister: () => setState(() => _showRegisterWizard = true),
            ),
    );
  }
}

class _MainGateOrShell extends StatelessWidget {
  const _MainGateOrShell({
    required this.controller,
    required this.palette,
    required this.onOpenRegister,
  });

  final JknController controller;
  final JknPalette palette;
  final VoidCallback onOpenRegister;

  @override
  Widget build(BuildContext context) {
    final bool authenticated = controller.prefs.isAuthenticated;

    if (!authenticated) {
      return Scaffold(
        backgroundColor: palette.background,
        body: Column(
          children: <Widget>[
            if (controller.bannerMessage != null)
              SafeArea(
                bottom: false,
                child: _InlineStatusBanner(controller: controller, palette: palette),
              ),
            Expanded(
              child: AuthScreen(
                controller: controller,
                palette: palette,
                onOpenElderSettings: controller.openElderSettings,
                onOpenRegister: onOpenRegister,
              ),
            ),
          ],
        ),
      );
    }

    final SubScreen sub = controller.subScreen;
    final bool inSubScreen = sub != SubScreen.none;
    final bool showTopHeader = inSubScreen || controller.activeTab != TabRoute.beranda;

    final String resolvedHeaderTitle = inSubScreen
        ? switch (sub) {
            SubScreen.kartu => 'Kartu Digital',
            SubScreen.daftarAntrean => 'Antrean Online',
            SubScreen.tiket => 'Tiket & Obat',
            SubScreen.panduanSos => 'Bantuan & Darurat',
            SubScreen.none => 'Beranda',
          }
        : switch (controller.activeTab) {
            TabRoute.menu => 'Menu Lainnya',
            TabRoute.notifikasi => 'Notifikasi',
            TabRoute.profil => 'Profil Peserta',
            TabRoute.beranda => 'Beranda',
          };

    Widget bodyWidget;
    if (inSubScreen) {
      bodyWidget = switch (sub) {
        SubScreen.none => HomeScreen(controller: controller, palette: palette),
        SubScreen.kartu => CardScreen(controller: controller, palette: palette),
        SubScreen.daftarAntrean =>
          QueueWizardScreen(controller: controller, palette: palette),
        SubScreen.tiket => TicketScreen(
            controller: controller,
            palette: palette,
            initialSubTab: controller.ticketInitialSubTab,
          ),
        SubScreen.panduanSos => HelpSosScreen(
            controller: controller,
            palette: palette,
            initialSubTab: controller.helpInitialSubTab,
          ),
      };
    } else {
      bodyWidget = switch (controller.activeTab) {
        TabRoute.beranda => HomeScreen(controller: controller, palette: palette),
        TabRoute.menu => MenuLainnyaScreen(
            controller: controller,
            palette: palette,
            onOpenRegister: onOpenRegister,
          ),
        TabRoute.notifikasi =>
          NotificationsScreen(controller: controller, palette: palette),
        TabRoute.profil => ProfileScreen(
            controller: controller,
            palette: palette,
            onOpenRegister: onOpenRegister,
          ),
      };
    }

    return PopScope(
      canPop: !inSubScreen && controller.activeTab == TabRoute.beranda,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop && (inSubScreen || controller.activeTab != TabRoute.beranda)) {
          controller.goHome();
        }
      },
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: showTopHeader
            ? AppBar(
                backgroundColor: palette.surface,
                surfaceTintColor: Colors.transparent,
                centerTitle: true,
                leadingWidth: 68,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
                  child: Material(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: const Key('subscreen-back-home-button'),
                      onTap: controller.goHome,
                      borderRadius: BorderRadius.circular(14),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                ),
                title: Text(
                  resolvedHeaderTitle,
                  style: palette.titleStyle(18.5),
                ),
                actions: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 12, top: 4, bottom: 4),
                    child: Material(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        key: const Key('appbar-home-button'),
                        onTap: controller.goHome,
                        borderRadius: BorderRadius.circular(14),
                        child: const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.home_rounded,
                            color: Color(0xFF0A56B3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.2),
                  child: Container(height: 1.2, color: palette.border),
                ),
              )
            : null,
        body: Column(
          children: <Widget>[
            if (controller.bannerMessage != null)
              SafeArea(
                bottom: false,
                top: !showTopHeader,
                child: _InlineStatusBanner(controller: controller, palette: palette),
              ),
            Expanded(child: bodyWidget),
          ],
        ),
        bottomNavigationBar: _AdaptiveBottomNav(
          controller: controller,
          palette: palette,
        ),
      ),
    );
  }
}

class _InlineStatusBanner extends StatelessWidget {
  const _InlineStatusBanner({
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final bool isError = controller.bannerIsError;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Material(
        color: isError ? palette.dangerRed : palette.deepNavy,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  controller.bannerMessage ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                onPressed: controller.dismissBanner,
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Adaptive 4-Tab Bottom Navigation Bar:
/// Renders 4 equal columns on Besar/Ekstra, and automatically expands into
/// a spacious 2x2 grid in Jumbo scale so labels never truncate or clip.
class _AdaptiveBottomNav extends StatelessWidget {
  const _AdaptiveBottomNav({
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final int unread = controller.unreadNotificationCount;
    final TabRoute currentTab = controller.activeTab;
    final bool inSubScreen = controller.subScreen != SubScreen.none;

    final List<_NavSpec> items = <_NavSpec>[
      const _NavSpec(
        key: Key('nav-tab-beranda'),
        tab: TabRoute.beranda,
        label: 'Beranda',
        icon: Icons.home_rounded,
      ),
      const _NavSpec(
        key: Key('nav-tab-menu'),
        tab: TabRoute.menu,
        label: 'Menu Lainnya',
        icon: Icons.grid_view_rounded,
      ),
      _NavSpec(
        key: const Key('nav-tab-notifikasi'),
        tab: TabRoute.notifikasi,
        label: 'Notifikasi',
        icon: Icons.notifications_rounded,
        badgeCount: unread,
      ),
      const _NavSpec(
        key: Key('nav-tab-profil'),
        tab: TabRoute.profil,
        label: 'Profil',
        icon: Icons.person_rounded,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border, width: palette.borderWidth)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: palette.isJumbo
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _NavButton(
                            spec: items[0],
                            selected: !inSubScreen && currentTab == items[0].tab,
                            palette: palette,
                            onTap: () => controller.selectTab(items[0].tab),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _NavButton(
                            spec: items[1],
                            selected: !inSubScreen && currentTab == items[1].tab,
                            palette: palette,
                            onTap: () => controller.selectTab(items[1].tab),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _NavButton(
                            spec: items[2],
                            selected: !inSubScreen && currentTab == items[2].tab,
                            palette: palette,
                            onTap: () => controller.selectTab(items[2].tab),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _NavButton(
                            spec: items[3],
                            selected: !inSubScreen && currentTab == items[3].tab,
                            palette: palette,
                            onTap: () => controller.selectTab(items[3].tab),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: items.map((_NavSpec spec) {
                    return Expanded(
                      child: _NavButton(
                        spec: spec,
                        selected: !inSubScreen && currentTab == spec.tab,
                        palette: palette,
                        onTap: () => controller.selectTab(spec.tab),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ),
    );
  }
}

class _NavSpec {
  const _NavSpec({
    required this.key,
    required this.tab,
    required this.label,
    required this.icon,
    this.badgeCount = 0,
  });

  final Key key;
  final TabRoute tab;
  final String label;
  final IconData icon;
  final int badgeCount;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.spec,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final _NavSpec spec;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = selected ? palette.primaryBlue : palette.textSecondary;
    return Material(
      key: spec.key,
      color: selected ? palette.surfaceSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: selected && palette.highContrastBorders
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.primaryBlue, width: 2),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Icon(spec.icon, size: 26, color: fg),
                  if (spec.badgeCount > 0)
                    Positioned(
                      right: -10,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: palette.dangerRed,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${spec.badgeCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                spec.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13 * palette.fontScaleFactor.clamp(1.0, 1.15),
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
