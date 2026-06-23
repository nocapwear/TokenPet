import 'dart:async';
import 'runtime_event.dart';
import 'runtime_manager.dart';

/// 运行时监听生命周期混入 — 页面 dispose 时自动取消所有监听
///
/// 用法：
///   class _MyPageState extends State<MyPage> with RuntimeListener {
///     @override
///     void initState() {
///       super.initState();
///       listen(RuntimeEventType.budgetExceeded, (e) { ... });
///     }
///   }
mixin RuntimeListener {
  final List<StreamSubscription<RuntimeEvent>> _subs = [];

  /// 订阅，自动在 dispose 时取消
  void listen(RuntimeEventType type, void Function(RuntimeEvent) callback) {
    _subs.add(RuntimeManager.instance.subscribe(type, callback));
  }

  /// 发布事件的快捷方式
  void emit(RuntimeEventType type, {dynamic payload}) {
    RuntimeManager.instance.publish(RuntimeEvent(type: type, payload: payload));
  }

  void disposeRuntimeListener() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }
}
