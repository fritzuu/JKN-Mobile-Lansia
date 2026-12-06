import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'models/jkn_models.dart';
import 'screens/auth_screen.dart';
import 'screens/card_screen.dart';
import 'screens/clinic_locations_screen.dart';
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
import 'widgets/elder_section_card.dart';
import 'widgets/elder_settings_sheet.dart';

/// Root application widget connecting [JknController] state to the adaptive Material shell.
class MobileJknLansiaApp extends StatefulWidget {
  const MobileJknLansiaApp({
    super.key,
    required this.controller,
    this.themeCache,
  });

  final JknController controller;
  final JknThemeCache? themeCache;

  @override
  State<MobileJknLansiaApp> createState() => _MobileJknLansiaAppState();
}

class _MobileJknLansiaAppState extends State<MobileJknLansiaApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final JknThemeCache _themeCache;
  late JknVisualKey _lastVisualKey;
  bool _sheetPresented = false;
  bool _showRegisterWizard = false;

  @override
  void initState() {
    super.initState();
    _themeCache = widget.themeCache ?? JknThemeCache();
    _lastVisualKey = JknVisualKey.fromPrefs(widget.controller.prefs);
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.refreshNativeMedicationSync();
    } else if (state == AppLifecycleState.paused) {
      widget.controller.handleAppPaused();
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (widget.controller.isElderSettingsOpen && !_sheetPresented) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _presentElderSheet());
    }
    final JknVisualKey nextVisualKey =
        JknVisualKey.fromPrefs(widget.controller.prefs);
    if (nextVisualKey != _lastVisualKey) {
      _lastVisualKey = nextVisualKey;
      setState(() {});
    }
  }

  Future<void> _presentElderSheet() async {
    final BuildContext? navContext = _navKey.currentContext;
    if (navContext == null || _sheetPresented) return;
    _sheetPresented = true;
    await showModalBottomSheet<void>(
      context: navContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (_, _) {
            final (JknPalette livePalette, ThemeData _) =
                _themeCache.resolve(widget.controller.prefs);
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
    final (JknPalette palette, ThemeData theme) = _themeCache.resolve(prefs);

    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      title: 'Mobile JKN — Mode Lansia',
      theme: theme,
      builder: (BuildContext context, Widget? child) {
        final MediaQueryData mq = MediaQuery.of(context);
        final double osFactor = mq.textScaler.scale(1.0).clamp(1.0, 1.15);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(osFactor)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _showRegisterWizard
          ? ListenableBuilder(
              listenable: widget.controller,
              builder: (_, _) {
                final (JknPalette livePalette, ThemeData _) =
                    _themeCache.resolve(widget.controller.prefs);
                return RegisterWizardScreen(
                  controller: widget.controller,
                  palette: livePalette,
                  onCancel: () => setState(() => _showRegisterWizard = false),
                );
              },
            )
          : _MainGateOrShell(
              controller: widget.controller,
              themeCache: _themeCache,
              onOpenRegister: () => setState(() => _showRegisterWizard = true),
            ),
    );
  }
}

@immutable
class _ShellSnapshot {
  const _ShellSnapshot({
    required this.isAuthenticated,
    required this.activeTab,
    required this.subScreen,
    required this.ticketInitialSubTab,
    required this.helpInitialSubTab,
    required this.canGoBack,
    required this.visualKey,
  });

  factory _ShellSnapshot.fromController(JknController controller) {
    final ElderPrefs prefs = controller.prefs;
    return _ShellSnapshot(
      isAuthenticated: prefs.isAuthenticated,
      activeTab: controller.activeTab,
      subScreen: controller.subScreen,
      ticketInitialSubTab: controller.ticketInitialSubTab,
      helpInitialSubTab: controller.helpInitialSubTab,
      canGoBack: controller.canGoBack,
      visualKey: JknVisualKey.fromPrefs(prefs),
    );
  }

  final bool isAuthenticated;
  final TabRoute activeTab;
  final SubScreen subScreen;
  final int ticketInitialSubTab;
  final int helpInitialSubTab;
  final bool canGoBack;
  final JknVisualKey visualKey;

  @override
  bool operator ==(Object other) {
    return other is _ShellSnapshot &&
        other.isAuthenticated == isAuthenticated &&
        other.activeTab == activeTab &&
        other.subScreen == subScreen &&
        other.ticketInitialSubTab == ticketInitialSubTab &&
        other.helpInitialSubTab == helpInitialSubTab &&
        other.canGoBack == canGoBack &&
        other.visualKey == visualKey;
  }

  @override
  int get hashCode => Object.hash(
        isAuthenticated,
        activeTab,
        subScreen,
        ticketInitialSubTab,
        helpInitialSubTab,
        canGoBack,
        visualKey,
      );
}

class _MainGateOrShell extends StatefulWidget {
  const _MainGateOrShell({
    required this.controller,
    required this.themeCache,
    required this.onOpenRegister,
  });

  final JknController controller;
  final JknThemeCache themeCache;
  final VoidCallback onOpenRegister;

  @override
  State<_MainGateOrShell> createState() => _MainGateOrShellState();
}

class _MainGateOrShellState extends State<_MainGateOrShell> {
  late _ShellSnapshot _snapshot;

  @override
  void initState() {
    super.initState();
    _snapshot = _ShellSnapshot.fromController(widget.controller);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _MainGateOrShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _snapshot = _ShellSnapshot.fromController(widget.controller);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final _ShellSnapshot next = _ShellSnapshot.fromController(widget.controller);
    if (next != _snapshot) {
      setState(() => _snapshot = next);
    }
  }

  Widget _buildActiveBody(JknPalette palette) {
    final JknController controller = widget.controller;
    final SubScreen sub = _snapshot.subScreen;
    if (sub != SubScreen.none) {
      return switch (sub) {
        SubScreen.none => HomeScreen(controller: controller, palette: palette),
        SubScreen.kartu => CardScreen(controller: controller, palette: palette),
        SubScreen.daftarAntrean =>
          QueueWizardScreen(controller: controller, palette: palette),
        SubScreen.tiket => TicketScreen(
            controller: controller,
            palette: palette,
            initialSubTab: _snapshot.ticketInitialSubTab,
          ),
        SubScreen.panduanSos => HelpSosScreen(
            controller: controller,
            palette: palette,
            initialSubTab: _snapshot.helpInitialSubTab,
          ),
        SubScreen.lokasiKlinik => ClinicLocationsScreen(
            controller: controller,
            palette: palette,
          ),
      };
    }
    return switch (_snapshot.activeTab) {
      TabRoute.beranda => HomeScreen(controller: controller, palette: palette),
      TabRoute.menu => MenuLainnyaScreen(
          controller: controller,
          palette: palette,
          onOpenRegister: widget.onOpenRegister,
        ),
      TabRoute.notifikasi =>
        NotificationsScreen(controller: controller, palette: palette),
      TabRoute.profil => ProfileScreen(
          controller: controller,
          palette: palette,
          onOpenRegister: widget.onOpenRegister,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final JknController controller = widget.controller;
    final (JknPalette palette, ThemeData _) =
        widget.themeCache.resolve(controller.prefs);

    if (!_snapshot.isAuthenticated) {
      return Scaffold(
        backgroundColor: palette.background,
        body: _withBannerOverlay(
          palette: palette,
          child: ListenableBuilder(
            listenable: controller,
            builder: (_, _) => AuthScreen(
              controller: controller,
              palette: palette,
              onOpenElderSettings: controller.openElderSettings,
              onOpenRegister: widget.onOpenRegister,
            ),
          ),
        ),
      );
    }

    final SubScreen sub = _snapshot.subScreen;
    final bool inSubScreen = sub != SubScreen.none;
    final bool showTopHeader =
        inSubScreen || _snapshot.activeTab != TabRoute.beranda;

    final String resolvedHeaderTitle = inSubScreen
        ? switch (sub) {
            SubScreen.kartu => 'Kartu Digital JKN',
            SubScreen.daftarAntrean => 'Antrean Dokter',
            SubScreen.tiket => _snapshot.ticketInitialSubTab == 1
                ? 'Pengingat Obat'
                : 'Tiket & Obat',
            SubScreen.panduanSos => 'Telepon Keluarga',
            SubScreen.lokasiKlinik => 'Info Lokasi Klinik & RS',
            SubScreen.none => 'Beranda',
          }
        : switch (_snapshot.activeTab) {
            TabRoute.menu => 'Menu Lainnya',
            TabRoute.notifikasi => 'Notifikasi',
            TabRoute.profil => 'Profil Peserta',
            TabRoute.beranda => 'Beranda',
          };

    return PopScope(
      canPop: !inSubScreen &&
          _snapshot.activeTab == TabRoute.beranda &&
          !_snapshot.canGoBack,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop && (inSubScreen || _snapshot.activeTab != TabRoute.beranda)) {
          controller.goBack();
        }
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: _withBannerOverlay(
          palette: palette,
          child: Column(
            children: <Widget>[
              if (showTopHeader)
                _ElderSubHeaderBar(
                  title: resolvedHeaderTitle,
                  palette: palette,
                  speakingNotifier: controller.speakingNotifier,
                  onBack: controller.goBack,
                  onHome: controller.goHome,
                  onToggleVoice: controller.toggleCurrentScreenVoice,
                ),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (_, _) => _buildActiveBody(palette),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _AdaptiveBottomNav(
          controller: controller,
          palette: palette,
        ),
      ),
    );
  }

  Widget _withBannerOverlay({
    required JknPalette palette,
    required Widget child,
  }) {
    final JknController controller = widget.controller;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: ValueListenableBuilder<StatusBannerData?>(
              valueListenable: controller.bannerNotifier,
              builder: (_, StatusBannerData? banner, _) {
                if (banner == null) return const SizedBox.shrink();
                return _OverlayStatusBanner(
                  banner: banner,
                  onDismiss: controller.dismissBanner,
                  palette: palette,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ElderSubHeaderBar extends StatelessWidget {
  const _ElderSubHeaderBar({
    required this.title,
    required this.palette,
    required this.speakingNotifier,
    required this.onBack,
    required this.onHome,
    required this.onToggleVoice,
  });

  final String title;
  final JknPalette palette;
  final ValueListenable<bool> speakingNotifier;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onToggleVoice;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.border, width: palette.borderWidth),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: ElderCompactButton(
                      key: const Key('subscreen-back-home-button'),
                      label: 'Kembali',
                      icon: Icons.arrow_back_rounded,
                      palette: palette,
                      tone: ElderCompactTone.neutral,
                      onPressed: onBack,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ElderCompactButton(
                      key: const Key('appbar-home-button'),
                      label: 'Beranda',
                      icon: Icons.home_rounded,
                      palette: palette,
                      tone: ElderCompactTone.primarySoft,
                      onPressed: onHome,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: palette.sectionTitleStyle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<bool>(
                    valueListenable: speakingNotifier,
                    builder: (_, bool speaking, _) {
                      return ElderCompactButton(
                        key: const Key('subscreen-voice-button'),
                        label: speaking ? 'Hentikan' : 'Dengarkan',
                        icon: speaking
                            ? Icons.stop_circle_rounded
                            : Icons.volume_up_rounded,
                        palette: palette,
                        tone: speaking
                            ? ElderCompactTone.amberSoft
                            : ElderCompactTone.primarySoft,
                        onPressed: onToggleVoice,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayStatusBanner extends StatelessWidget {
  const _OverlayStatusBanner({
    required this.banner,
    required this.onDismiss,
    required this.palette,
  });

  final StatusBannerData banner;
  final VoidCallback onDismiss;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final bool isError = banner.isError;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Material(
        key: const Key('app-overlay-banner'),
        elevation: 8,
        shadowColor: Colors.black45,
        color: isError ? palette.dangerRed : palette.deepNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.controlRadius),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  banner.message,
                  style: palette.bodyStyle(16).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Tutup pesan status',
                child: TextButton(
                  onPressed: onDismiss,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: Size(48, palette.compactButtonHeight),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: Text(
                    'Tutup',
                    style: palette.bodyStyle(16).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Adaptive 4-Tab Bottom Navigation Bar:
/// Expands into a spacious 2x2 grid in Jumbo or narrow Ekstra views so 16sp+ labels never clip.
class _AdaptiveBottomNav extends StatefulWidget {
  const _AdaptiveBottomNav({
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<_AdaptiveBottomNav> createState() => _AdaptiveBottomNavState();
}

class _AdaptiveBottomNavState extends State<_AdaptiveBottomNav> {
  late int _unreadCount;
  late TabRoute _currentTab;
  late bool _inSubScreen;

  @override
  void initState() {
    super.initState();
    _syncSnapshot();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _AdaptiveBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _syncSnapshot();
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _syncSnapshot() {
    _unreadCount = widget.controller.unreadNotificationCount;
    _currentTab = widget.controller.activeTab;
    _inSubScreen = widget.controller.subScreen != SubScreen.none;
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final int nextUnread = widget.controller.unreadNotificationCount;
    final TabRoute nextTab = widget.controller.activeTab;
    final bool nextSub = widget.controller.subScreen != SubScreen.none;
    if (nextUnread != _unreadCount ||
        nextTab != _currentTab ||
        nextSub != _inSubScreen) {
      setState(() {
        _unreadCount = nextUnread;
        _currentTab = nextTab;
        _inSubScreen = nextSub;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final JknController controller = widget.controller;
    final JknPalette palette = widget.palette;
    final int unread = _unreadCount;
    final TabRoute currentTab = _currentTab;
    final bool inSubScreen = _inSubScreen;
    final double width = MediaQuery.sizeOf(context).width;
    final bool useGrid = palette.isJumbo || (palette.isEkstra && width < 400);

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

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(top: BorderSide(color: palette.border, width: palette.borderWidth)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: useGrid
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
                          const SizedBox(width: 8),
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
                      const SizedBox(height: 8),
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
                          const SizedBox(width: 8),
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
                    children: List<Widget>.generate(items.length, (int i) {
                      final _NavSpec spec = items[i];
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i == items.length - 1 ? 0 : 4),
                          child: _NavButton(
                            spec: spec,
                            selected: !inSubScreen && currentTab == spec.tab,
                            palette: palette,
                            onTap: () => controller.selectTab(spec.tab),
                          ),
                        ),
                      );
                    }),
                  ),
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
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Material(
      key: spec.key,
      color: selected ? palette.surfaceSoft : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: selected && palette.highContrastBorders
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: palette.primaryBlue,
                    width: palette.activeBorderWidth,
                  ),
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
                      right: -12,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: palette.dangerRed,
                          borderRadius: BorderRadius.circular(palette.badgeRadius),
                        ),
                        child: Text(
                          '${spec.badgeCount}',
                          style: palette.tabularNumberStyle(
                            baseSize: 16,
                            weight: FontWeight.w900,
                            color: Colors.white,
                          ).copyWith(
                            fontSize: 14 * palette.fontScaleFactor.clamp(1.0, 1.15),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                spec.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: palette.bodyStyle(16).copyWith(
                      fontSize: (14.5 * palette.fontScaleFactor.clamp(1.0, 1.15)),
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      color: fg,
                      height: 1.15,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
