import 'package:flutter/foundation.dart';
import '../../pet/controller/bubble_controller.dart';
import '../notification_model.dart';
import 'notification_adapter.dart';

/// 气泡适配器 — 通知 → 桌宠气泡
class BubbleAdapter extends NotificationAdapter {
  @override
  String get name => 'BubbleAdapter';

  final BubbleController _bubble = BubbleController.instance;

  @override
  void show(AppNotification n) {
    debugPrint('[BubbleAdapter] ${n.title}: ${n.message}');
    _bubble.show('${n.title}\n${n.message}');
  }
}
