
class TokenInfo {
  final int todayToken;
  final double todayCost;
  final double budgetProgress;
  final bool claudeOnline;
  final bool deepseekOnline;

  const TokenInfo({
    required this.todayToken,
    required this.todayCost,
    required this.budgetProgress,
    required this.claudeOnline,
    required this.deepseekOnline,
  });

  factory TokenInfo.mock() => const TokenInfo(
        todayToken: 152348,
        todayCost: 3.42,
        budgetProgress: 0.72,
        claudeOnline: true,
        deepseekOnline: false,
      );

  factory TokenInfo.fromJson(Map<String, dynamic> json) {
    final cost = json['todayCost'];
    final progress = json['budgetProgress'];
    return TokenInfo(
      todayToken: json['todayToken'] as int? ?? 0,
      todayCost: cost is num ? cost.toDouble() : 0.0,
      budgetProgress: progress is num ? progress.toDouble() : 0.0,
      claudeOnline: json['claudeOnline'] as bool? ?? true,
      deepseekOnline: json['deepseekOnline'] as bool? ?? false,
    );
  }
}