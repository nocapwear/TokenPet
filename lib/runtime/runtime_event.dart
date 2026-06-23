/// Local Brain — 运行时事件类型
enum RuntimeEventType {
  tokenUpdated,
  budgetChanged,
  budgetExceeded,
  providerOffline,
  providerRecovered,
  networkLost,
  networkRecovered,
  historyUpdated,
  petWake,
  petSleep,
  budgetWarning,
  budgetCritical,
  budgetRecovered,
  providerSlow,
}

/// 运行时事件
class RuntimeEvent {
  final RuntimeEventType type;
  final dynamic payload;
  final DateTime timestamp;

  RuntimeEvent({
    required this.type,
    this.payload,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() => 'RuntimeEvent($type, payload: $payload)';
}
