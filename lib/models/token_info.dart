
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
    return TokenInfo(
      todayToken: json['todayToken'] as int,
      todayCost: (json['todayCost'] as num).toDouble(),
      budgetProgress: (json['budgetProgress'] as num).toDouble(),
      claudeOnline: json['claudeOnline'] as bool,
      deepseekOnline: json['deepseekOnline'] as bool,
    );
  }
}