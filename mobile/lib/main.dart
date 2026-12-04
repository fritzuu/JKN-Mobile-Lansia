import 'package:flutter/material.dart';

import 'app.dart';
import 'services/storage_service.dart';
import 'services/tactile_service.dart';
import 'services/voice_service.dart';
import 'state/jkn_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final StorageService storage = await StorageService.create();
  final JknController controller = JknController(
    storage: storage,
    voice: VoiceService(),
    tactile: TactileService(),
  );
  await controller.initialize();

  runApp(MobileJknLansiaApp(controller: controller));
}
