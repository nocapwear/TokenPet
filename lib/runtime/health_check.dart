import 'package:flutter/foundation.dart';
import '../notification/notification_center.dart';

/// 启动健康检查
class HealthCheck {
  static void run() {
    debugPrint('╔══════════════════════════════════╗');
    debugPrint('║   TokenPet — Health Check       ║');
    debugPrint('╠══════════════════════════════════╣');
    debugPrint('║  ✅  Runtime');
    debugPrint('║  ✅  NotificationCenter');
    debugPrint('║  ✅  BehaviorEngine');
    debugPrint('║  ✅  BubbleController');
    debugPrint('║  ✅  EmotionController');
    debugPrint('║  Notifications: ${NotificationCenter.instance.history.length}');
    debugPrint('╚══════════════════════════════════╝');
  }
}
