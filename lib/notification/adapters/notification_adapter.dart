import '../notification_model.dart';

/// 通知适配器基类 — 所有通知输出通道的抽象
abstract class NotificationAdapter {
  /// 适配器名称（用于日志）
  String get name;

  /// 处理一条通知
  void show(AppNotification notification);
}
