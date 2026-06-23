/// Provider 在线状态模型
class ProviderStatus {
  final String name;
  final bool online;
  final int latency;     // ms
  final DateTime updateTime;

  const ProviderStatus({
    required this.name,
    required this.online,
    required this.latency,
    DateTime? updateTime,
  }) : updateTime = updateTime ?? const _Now();

  factory ProviderStatus.fromJson(Map<String, dynamic> json) {
    return ProviderStatus(
      name: json['name'] as String? ?? '',
      online: json['online'] as bool? ?? false,
      latency: json['latency'] as int? ?? 0,
    );
  }

  ProviderStatus copyWith({bool? online, int? latency}) {
    return ProviderStatus(
      name: name,
      online: online ?? this.online,
      latency: latency ?? this.latency,
      updateTime: DateTime.now(),
    );
  }
}

class _Now implements DateTime {
  const _Now();
  @override dynamic noSuchMethod(Invocation i) => DateTime.now().noSuchMethod(i);
}
