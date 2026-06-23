/// 通知冷却管理器 — 防止重复通知刷屏
///
/// 同一 key 在冷却期内只允许通知一次。
/// 默认冷却时间 60 秒。
class NotificationManager {
  final Map<String, DateTime> _lastNotify = {};
  final int _cooldownSeconds;

  NotificationManager({int cooldownSeconds = 60})
      : _cooldownSeconds = cooldownSeconds;

  /// 检查是否可以再次通知。
  /// 如果不在冷却期，记录本次时间并返回 true。
  bool canNotify(String key) {
    final now = DateTime.now();
    final last = _lastNotify[key];
    if (last != null &&
        now.difference(last).inSeconds < _cooldownSeconds) {
      return false;
    }
    _lastNotify[key] = now;
    return true;
  }

  /// 重置指定 key 的冷却
  void reset(String key) {
    _lastNotify.remove(key);
  }
}
