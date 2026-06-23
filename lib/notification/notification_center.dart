import 'dart:async';
import 'package:flutter/foundation.dart';
import 'notification_level.dart';
import 'notification_model.dart';
import 'adapters/notification_adapter.dart';

/// 统一通知中心 — 所有模块的单一通知入口
///
/// 通过注册 Adapter 支持多通道输出（Bubble / Tray / Desktop / History）
class NotificationCenter {
  static final NotificationCenter instance = NotificationCenter._();

  final List<AppNotification> _history = [];
  final List<NotificationAdapter> _adapters = [];
  final StreamController<AppNotification> _ctrl =
      StreamController<AppNotification>.broadcast();

  NotificationCenter._();

  List<AppNotification> get history => List.unmodifiable(_history);
  Stream<AppNotification> get stream => _ctrl.stream;

  // ---- Adapter 管理 ----
  void registerAdapter(NotificationAdapter adapter) {
    if (!_adapters.contains(adapter)) _adapters.add(adapter);
    debugPrint('[Notification] Registered: ${adapter.name}');
  }

  void removeAdapter(NotificationAdapter adapter) {
    _adapters.remove(adapter);
  }

  // ---- 通知发送 ----
  void notify({
    required String title,
    required String message,
    NotificationLevel level = NotificationLevel.info,
  }) {
    final n = AppNotification(title: title, message: message, level: level);
    _history.insert(0, n);
    if (_history.length > 100) _history.removeLast();
    _ctrl.add(n);

    debugPrint('[Notification] ${n.toString()}');

    // 广播到所有 Adapter
    for (final adapter in _adapters) {
      try {
        adapter.show(n);
      } catch (e) {
        debugPrint('[Notification] ${adapter.name} error: $e');
      }
    }
  }

  void info(String title, [String message = '']) =>
      notify(title: title, message: message, level: NotificationLevel.info);

  void success(String title, [String message = '']) =>
      notify(title: title, message: message, level: NotificationLevel.success);

  void warning(String title, [String message = '']) =>
      notify(title: title, message: message, level: NotificationLevel.warning);

  void error(String title, [String message = '']) =>
      notify(title: title, message: message, level: NotificationLevel.error);

  void clear() => _history.clear();

  void dispose() {
    _ctrl.close();
  }
}
