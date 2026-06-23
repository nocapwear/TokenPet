import 'package:flutter/foundation.dart';
import '../notification_model.dart';
import 'notification_adapter.dart';

/// 历史适配器 — 通知 → 保存到历史记录（供 History 页面读取）
class HistoryAdapter extends NotificationAdapter {
  @override
  String get name => 'HistoryAdapter';

  final List<AppNotification> records = [];

  @override
  void show(AppNotification n) {
    debugPrint('[HistoryAdapter] Recorded: ${n.title}');
    records.insert(0, n);
    if (records.length > 500) records.removeLast();
  }
}
