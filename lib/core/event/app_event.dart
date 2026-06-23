/// 全局应用事件 — 所有模块通过 EventBus 通信，禁止直接调用 PetController
sealed class AppEvent {
  const AppEvent();
}

/// Token 数据已更新
class TokenUpdatedEvent extends AppEvent {
  final int todayToken;
  final double todayCost;
  const TokenUpdatedEvent({required this.todayToken, required this.todayCost});
}

/// 预算告警
class BudgetWarningEvent extends AppEvent {
  final double usedPercent;
  final double remaining;
  const BudgetWarningEvent({required this.usedPercent, required this.remaining});
}

/// Provider 掉线
class ProviderOfflineEvent extends AppEvent {
  final String provider;
  const ProviderOfflineEvent({required this.provider});
}

/// Provider 恢复在线
class ProviderOnlineEvent extends AppEvent {
  final String provider;
  const ProviderOnlineEvent({required this.provider});
}

/// 收到新 AI 消息
class NewMessageEvent extends AppEvent {
  final String role;
  final String content;
  const NewMessageEvent({required this.role, required this.content});
}

/// 桌宠被点击
class PetClickedEvent extends AppEvent {
  const PetClickedEvent();
}

/// 主窗口激活（恢复显示）
class WindowActivatedEvent extends AppEvent {
  const WindowActivatedEvent();
}

/// 主窗口隐藏到托盘
class WindowHiddenEvent extends AppEvent {
  const WindowHiddenEvent();
}
