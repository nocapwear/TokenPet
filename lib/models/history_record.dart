/// 聊天历史记录模型，对应 GET /api/history 返回的单条数据
class HistoryRecord {
  final int id;
  final String provider;
  final String model;
  final int promptTokens;
  final int completionTokens;
  final int totalTokens;
  final double cost;
  final int requestTime;
  final String createdAt;

  const HistoryRecord({
    required this.id,
    required this.provider,
    required this.model,
    required this.promptTokens,
    required this.completionTokens,
    required this.totalTokens,
    required this.cost,
    required this.requestTime,
    required this.createdAt,
  });

  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    return HistoryRecord(
      id: json['id'] as int,
      provider: json['provider'] as String? ?? '',
      model: json['model'] as String? ?? '',
      promptTokens: json['promptTokens'] as int? ?? 0,
      completionTokens: json['completionTokens'] as int? ?? 0,
      totalTokens: json['totalTokens'] as int? ?? 0,
      cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
      requestTime: json['requestTime'] as int? ?? 0,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
