import 'package:flutter/foundation.dart';
import 'runtime_state.dart';

/// 预算状态
enum BudgetStatus { normal, warning, critical }

/// 预算监控器 — 纯本地计算，不调 AI
class BudgetMonitor {
  /// 默认阈值
  static const double warningThreshold = 0.80;  // 80%
  static const double criticalThreshold = 1.00; // 100%
  static const double dailyBudget = 5.00;        // 默认每日预算 $5

  /// 计算预算状态
  static BudgetStatus calculate(RuntimeState s) {
    final pct = s.todayCost / dailyBudget;
    if (pct >= criticalThreshold) return BudgetStatus.critical;
    if (pct >= warningThreshold) return BudgetStatus.warning;
    return BudgetStatus.normal;
  }

  /// 计算百分比（0~100+）
  static double percent(double todayCost) {
    return (todayCost / dailyBudget) * 100;
  }

  /// 判断状态是否变化
  static bool hasChanged(BudgetStatus old, BudgetStatus now) => old != now;

  /// 打印日志
  static void log(RuntimeState s, BudgetStatus status) {
    final pct = percent(s.todayCost);
    debugPrint('[Budget] Today Cost: \$${s.todayCost.toStringAsFixed(4)}');
    debugPrint('[Budget] Daily Budget: \$$dailyBudget');
    debugPrint('[Budget] Percent: ${pct.toStringAsFixed(1)}%');
    debugPrint('[Budget] Status: ${status.name}');
  }
}
