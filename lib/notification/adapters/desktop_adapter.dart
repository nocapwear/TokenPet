import 'package:flutter/foundation.dart';
import '../notification_model.dart';
import 'notification_adapter.dart';

/// 桌面适配器 — 通知 → Windows 系统通知（Stub）
class DesktopAdapter extends NotificationAdapter {
  @override
  String get name => 'DesktopAdapter';

  @override
  void show(AppNotification n) {
    debugPrint('[DesktopAdapter] ${n.title}: ${n.message}');
    // TODO: 后续接入 local_notifier 的 Windows 原生通知
  }
}
