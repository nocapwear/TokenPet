import '../models/provider_status.dart';
import 'budget_monitor.dart';

/// Local Brain — 全局运行时状态
///
/// 所有 UI 从这里读取数据，不直接调 TokenService。
class RuntimeState {
  int todayToken;
  double todayCost;

  /// 预算相关
  double dailyBudget;
  double budgetPercent;
  BudgetStatus budgetStatus;

  int requestCount;
  int averageToken;
  int averageResponseTime;

  /// provider → online 状态（兼容旧字段）
  Map<String, bool> providerStatus;

  /// Provider 详细状态列表
  List<ProviderStatus> providers;

  DateTime lastUpdateTime;

  RuntimeState({
    this.todayToken = 0,
    this.todayCost = 0,
    this.dailyBudget = BudgetMonitor.dailyBudget,
    this.budgetPercent = 0,
    this.budgetStatus = BudgetStatus.normal,
    this.requestCount = 0,
    this.averageToken = 0,
    this.averageResponseTime = 0,
    Map<String, bool>? providerStatus,
    List<ProviderStatus>? providers,
    DateTime? lastUpdateTime,
  })  : providers = providers ?? [],
        providerStatus = providerStatus ?? {'deepseek': true, 'claude': true, 'openai': true},
        lastUpdateTime = lastUpdateTime ?? DateTime.now();

  /// 从 API 数据更新，自动计算预算
  void updateFromApi({
    required int todayToken,
    required double todayCost,
    int? requestCount,
    int? averageToken,
    int? averageResponseTime,
    Map<String, bool>? providerStatus,
  }) {
    this.todayToken = todayToken;
    this.todayCost = todayCost;
    if (requestCount != null) this.requestCount = requestCount;
    if (averageToken != null) this.averageToken = averageToken;
    if (averageResponseTime != null) this.averageResponseTime = averageResponseTime;
    if (providerStatus != null) this.providerStatus = providerStatus;
    lastUpdateTime = DateTime.now();

    // 自动计算预算
    budgetPercent = BudgetMonitor.percent(todayCost);
    budgetStatus = BudgetMonitor.calculate(this);
  }
}
