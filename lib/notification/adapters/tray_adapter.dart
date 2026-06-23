import 'package:flutter/foundation.dart';
import '../notification_model.dart';
import 'notification_adapter.dart';

/// 托盘适配器 — 通知 → 系统托盘提示（Stub）
class TrayAdapter extends NotificationAdapter {
  @override
  String get name => 'TrayAdapter';

  @override
  void show(AppNotification n) {
    debugPrint('[TrayAdapter] ${n.title}: ${n.message}');
    // TODO: 后续接入 tray_manager 的原生托盘通知
  }
}
