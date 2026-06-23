import 'package:flutter/foundation.dart';
import 'runtime_state.dart';
import '../notification/notification_center.dart';

/// Runtime 状态检查器
class RuntimeInspector {
  /// 打印完整 Runtime 状态
  static void dump(RuntimeState s) {
    final nc = NotificationCenter.instance;
    debugPrint('=' * 50);
    debugPrint('Runtime Inspector — Full State Dump');
    debugPrint('─' * 50);
    debugPrint('Today Token  : ${s.todayToken}');
    debugPrint('Today Cost   : \$${s.todayCost.toStringAsFixed(4)}');
    debugPrint('Daily Budget : \$${s.dailyBudget.toStringAsFixed(2)}');
    debugPrint('Budget %     : ${s.budgetPercent.toStringAsFixed(1)}%');
    debugPrint('Budget Status: ${s.budgetStatus.name}');
    debugPrint('Request Count: ${s.requestCount}');
    debugPrint('Avg Token    : ${s.averageToken}');
    debugPrint('Avg Time     : ${s.averageResponseTime}ms');
    debugPrint('─' * 50);
    debugPrint('Providers    : ${s.providers.length}');
    for (final p in s.providers) {
      debugPrint('  ${p.name}: ${p.online ? "Online" : "Offline"} (${p.latency}ms)');
    }
    debugPrint('─' * 50);
    debugPrint('Notification History : ${nc.history.length}');
    debugPrint('Last Refresh : ${s.lastUpdateTime}');
    debugPrint('=' * 50);
  }
}
