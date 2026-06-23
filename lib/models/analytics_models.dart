/// GET /api/token/today 返回
class TodayStats {
  final int todayToken;
  final double todayCost;
  final int requestCount;
  final int averageToken;
  final int averageResponseTime;

  const TodayStats({
    required this.todayToken,
    required this.todayCost,
    required this.requestCount,
    required this.averageToken,
    required this.averageResponseTime,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      todayToken: json['todayToken'] as int? ?? 0,
      todayCost: (json['todayCost'] as num?)?.toDouble() ?? 0.0,
      requestCount: json['requestCount'] as int? ?? 0,
      averageToken: json['averageToken'] as int? ?? 0,
      averageResponseTime: json['averageResponseTime'] as int? ?? 0,
    );
  }
}

/// GET /api/provider/statistics 单条
class ProviderStat {
  final String provider;
  final int requestCount;
  final int totalTokens;

  const ProviderStat({
    required this.provider,
    required this.requestCount,
    required this.totalTokens,
  });

  factory ProviderStat.fromJson(Map<String, dynamic> json) {
    return ProviderStat(
      provider: json['provider'] as String? ?? '',
      requestCount: json['requestCount'] as int? ?? 0,
      totalTokens: json['totalTokens'] as int? ?? 0,
    );
  }
}

/// GET /api/chart/today 单条
class HourlyPoint {
  final int hour;
  final int token;

  const HourlyPoint({required this.hour, required this.token});

  factory HourlyPoint.fromJson(Map<String, dynamic> json) {
    return HourlyPoint(
      hour: json['hour'] as int? ?? 0,
      token: json['token'] as int? ?? 0,
    );
  }
}
