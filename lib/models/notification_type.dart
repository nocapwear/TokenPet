import 'package:flutter/material.dart';

/// 通知类型，每种类型对应不同图标和颜色
enum NotificationType {
  info(Icons.info_outline, Colors.blue),
  warning(Icons.warning_amber_outlined, Colors.orange),
  error(Icons.error_outline, Colors.red),
  success(Icons.check_circle_outline, Colors.green);

  final IconData icon;
  final Color color;

  const NotificationType(this.icon, this.color);
}
