import 'package:flutter/material.dart';
import '../models/notification_type.dart';
import 'notification_manager.dart';

/// 统一通知中心 — 所有模块的通知统一走这里
///
/// 用法：
///   NotificationService.instance.showInfo(title: '提示', message: 'xxx');
///   NotificationService.instance.showError(title: '错误', message: 'xxx');
class NotificationService {
  static final NotificationService instance = NotificationService._();

  final NotificationManager _manager = NotificationManager();

  /// 全局 navigatorKey，在 main.dart 中注入到 MaterialApp
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  GlobalKey<ScaffoldMessengerState> get messengerKey => _messengerKey;

  NotificationService._();

  // ---- 公开接口 ----

  void showInfo({required String title, String message = '', String? key}) {
    _show(NotificationType.info, title, message, key);
  }

  void showWarning({required String title, String message = '', String? key}) {
    _show(NotificationType.warning, title, message, key);
  }

  void showError({required String title, String message = '', String? key}) {
    _show(NotificationType.error, title, message, key);
  }

  void showSuccess({required String title, String message = '', String? key}) {
    _show(NotificationType.success, title, message, key);
  }

  // ---- 内部 ----

  void _show(NotificationType type, String title, String message, String? key) {
    // 冷却检查：同一 key 在冷却期内不重复通知
    if (key != null && !_manager.canNotify(key)) return;

    final state = _messengerKey.currentState;
    if (state == null) return;

    final content = message.isNotEmpty ? '$title\n$message' : title;

    state.showMaterialBanner(
      MaterialBanner(
        backgroundColor: type.color.withAlpha(25),
        leading: CircleAvatar(
          backgroundColor: type.color,
          radius: 20,
          child: Icon(type.icon, color: Colors.white, size: 22),
        ),
        content: Text(
          content,
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => state.hideCurrentMaterialBanner(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}
