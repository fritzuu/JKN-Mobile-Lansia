import 'package:flutter/material.dart';

import '../services/faskes_sync_service.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'elder_section_card.dart';
import 'status_badge.dart';

/// Profile configuration card for connecting the Android patient app to the
/// laptop's Vite Faskes 1 & 2 Portal over USB (`127.0.0.1:5173`) or Wi-Fi LAN.
class FaskesSyncCard extends StatefulWidget {
  const FaskesSyncCard({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<FaskesSyncCard> createState() => _FaskesSyncCardState();
}

class _FaskesSyncCardState extends State<FaskesSyncCard> {
  late final TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.controller.prefs.syncServerUrl);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final JknController controller = widget.controller;

    return ElderSectionCard(
      key: const Key('profile-faskes-sync-card'),
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ValueListenableBuilder<SyncConnectionState>(
            valueListenable: controller.syncConnectionNotifier,
            builder: (_, SyncConnectionState state, _) {
              final (String label, StatusTone tone, IconData icon) = switch (state) {
                SyncConnectionState.connected => (
                    'Terhubung Real-Time ke Portal Faskes',
                    StatusTone.success,
                    Icons.wifi_tethering_rounded,
                  ),
                SyncConnectionState.connecting => (
                    'Menyambungkan ke Portal Faskes...',
                    StatusTone.info,
                    Icons.sync_rounded,
                  ),
                SyncConnectionState.error => (
                    'Belum Tersambung (Cek Server Laptop)',
                    StatusTone.warning,
                    Icons.wifi_off_rounded,
                  ),
                SyncConnectionState.disconnected => (
                    'Mode Offline (Sinkronisasi Nonaktif)',
                    StatusTone.neutral,
                    Icons.cloud_off_rounded,
                  ),
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  StatusBadge(
                    label: label,
                    palette: palette,
                    tone: tone,
                    icon: icon,
                  ),
                  ValueListenableBuilder<String?>(
                    valueListenable: controller.syncDetailNotifier,
                    builder: (_, String? detail, _) {
                      if (detail == null || detail.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(detail, style: palette.mutedStyle(14)),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          SizedBox(height: palette.itemSpacing),
          Text(
            'Koneksi Portal Faskes 1 & 2 (Laptop)',
            style: palette.cardTitleStyle,
          ),
          const SizedBox(height: 4),
          Text(
            'Pakai http://127.0.0.1:5173 untuk kabel USB (adb reverse) atau masukkan IP Wi-Fi laptop (misal http://192.168.101.9:5173).',
            style: palette.mutedStyle(14),
          ),
          SizedBox(height: palette.itemSpacing),
          TextField(
            key: const Key('faskes-sync-url-input'),
            controller: _urlCtrl,
            style: palette.bodyStyle(15),
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Alamat Server Portal Web',
              hintText: 'http://127.0.0.1:5173',
            ),
          ),
          SizedBox(height: palette.itemSpacing),
          Row(
            children: <Widget>[
              Expanded(
                child: ElderCompactButton(
                  key: const Key('faskes-sync-usb-preset'),
                  label: 'Kabel USB (127.0.0.1)',
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.neutral,
                  onPressed: () {
                    _urlCtrl.text = 'http://127.0.0.1:5173';
                    controller.configureFaskesSync(
                      serverUrl: _urlCtrl.text,
                      enabled: true,
                    );
                  },
                ),
              ),
              SizedBox(width: palette.itemSpacing),
              Expanded(
                child: ElderCompactButton(
                  key: const Key('faskes-sync-connect-button'),
                  label: 'Sambungkan',
                  icon: Icons.link_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.primarySoft,
                  onPressed: () => controller.configureFaskesSync(
                    serverUrl: _urlCtrl.text,
                    enabled: true,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: palette.itemSpacing + 2),
          Material(
            color: palette.surfaceSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(palette.controlRadius),
              side: BorderSide(color: palette.border, width: 1.2),
            ),
            child: SwitchListTile(
              key: const Key('profile-offline-doctor-sim-toggle'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(palette.controlRadius),
              ),
              title: Text(
                'Simulasi Dokter di HP (Offline)',
                style: palette.bodyStyle(15).copyWith(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                'Aktifkan hanya jika mengetes rujukan/kontrol tanpa portal website.',
                style: palette.mutedStyle(13),
              ),
              value: controller.prefs.offlineDoctorSim,
              onChanged: controller.setOfflineDoctorSim,
            ),
          ),
        ],
      ),
    );
  }
}
