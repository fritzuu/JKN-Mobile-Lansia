import 'package:flutter/material.dart';

import 'app.dart';
import 'services/storage_service.dart';
import 'services/tactile_service.dart';
import 'services/voice_service.dart';
import 'state/jkn_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cap decoded image memory for 2-3 GB RAM elderly smartphones (default is 100 MB).
  PaintingBinding.instance.imageCache.maximumSize = 40;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 20 << 20;

  final StorageService storage = await StorageService.create();
  final JknController controller = JknController(
    storage: storage,
    voice: VoiceService(),
    tactile: TactileService(),
  );
  await controller.initialize();

  runApp(MobileJknLansiaApp(controller: controller));
}
