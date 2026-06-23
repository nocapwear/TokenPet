import 'package:flutter/foundation.dart';
import 'app_event.dart';

/// 轻量级全局事件总线
///
/// 用法：
///   EventBus.subscribe<BudgetWarningEvent>(this, (e) { ... });
///   EventBus.publish(BudgetWarningEvent(usedPercent: 80, remaining: 1.0));
///   EventBus.unsubscribe(this);
class EventBus {
  static final EventBus instance = EventBus._();

  final Map<Type, List<_Subscription>> _subs = {};

  EventBus._();

  /// 订阅指定类型的事件。`owner` 用于取消订阅时批量移除。
  void subscribe<T extends AppEvent>(Object owner, void Function(T) callback) {
    _subs.putIfAbsent(T, () => []).add(_Subscription(owner, callback));
  }

  /// 发布事件到所有订阅者
  void publish(AppEvent event) {
    final subs = _subs[event.runtimeType];
    if (subs == null) return;
    for (final s in List<_Subscription>.from(subs)) {
      try {
        Function.apply(s.callback, [event]);
      } catch (e) {
        debugPrint('[EventBus] error in subscriber: $e');
      }
    }
  }

  /// 取消 owner 的所有订阅（页面 dispose 时调用）
  void unsubscribe(Object owner) {
    for (final list in _subs.values) {
      list.removeWhere((s) => s.owner == owner);
    }
  }
}

class _Subscription {
  final Object owner;
  final Function callback;
  _Subscription(this.owner, this.callback);
}
