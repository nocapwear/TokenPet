import 'dart:async';
import 'package:flutter/foundation.dart';
import 'runtime_event.dart';

/// 全局 Runtime Manager — Local Brain 事件总线
///
/// 用法：
///   RuntimeManager.instance.publish(RuntimeEvent(type: RuntimeEventType.budgetExceeded));
///   RuntimeManager.instance.subscribe(RuntimeEventType.budgetExceeded, callback);
class RuntimeManager {
  static final RuntimeManager instance = RuntimeManager._();

  final StreamController<RuntimeEvent> _ctrl =
      StreamController<RuntimeEvent>.broadcast();

  RuntimeManager._();

  /// 发布事件
  void publish(RuntimeEvent event) {
    debugPrint('[Runtime] Publish: ${event.type.name}');
    _ctrl.add(event);
  }

  /// 快速发布（仅 type，无 payload）
  void emit(RuntimeEventType type) {
    publish(RuntimeEvent(type: type));
  }

  /// 订阅指定类型事件；返回 StreamSubscription 用于取消
  StreamSubscription<RuntimeEvent> subscribe(
    RuntimeEventType type,
    void Function(RuntimeEvent) callback,
  ) {
    return _ctrl.stream.where((e) => e.type == type).listen(callback);
  }

  /// 一次性订阅（回调后自动取消）
  void once(RuntimeEventType type, void Function(RuntimeEvent) callback) {
    late StreamSubscription<RuntimeEvent> sub;
    sub = _ctrl.stream.where((e) => e.type == type).listen((e) {
      callback(e);
      sub.cancel();
    });
  }

  void dispose() {
    _ctrl.close();
  }
}
