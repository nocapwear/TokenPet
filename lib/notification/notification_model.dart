import 'notification_level.dart';

/// 应用通知数据模型
class AppNotification {
  final String title;
  final String message;
  final NotificationLevel level;
  final DateTime time;

  const AppNotification({
    required this.title,
    required this.message,
    required this.level,
    DateTime? time,
  }) : time = time ?? const _Now();

  @override
  String toString() => '[${level.name.toUpperCase()}] $title — $message';
}

class _Now implements DateTime {
  const _Now();
  @override dynamic noSuchMethod(Invocation i) => DateTime.now().noSuchMethod(i);
}
