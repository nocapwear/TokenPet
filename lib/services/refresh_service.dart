import 'dart:async';

/// 统一刷新服务 — 管理所有页面定时器
///
/// 用法：
///   final _rs = RefreshService();
///   _rs.register('home', const Duration(seconds: 5), () => _load());
///   ...
///   _rs.unregister('home');  // dispose 里调用
class RefreshService {
  final Map<String, Timer> _timers = {};

  /// 注册一个定时刷新回调，同一 key 会替换旧的
  void register(String key, Duration interval, void Function() callback) {
    unregister(key);
    _timers[key] = Timer.periodic(interval, (_) => callback());
  }

  /// 取消并移除指定 key 的定时器
  void unregister(String key) {
    _timers.remove(key)?.cancel();
  }

  /// 释放所有定时器
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
  }
}
