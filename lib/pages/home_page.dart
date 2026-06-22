import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/info_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/status_card.dart';
import '../widgets/pet_avatar.dart';
import '../theme/app_theme.dart';
import '../models/token_info.dart';
import '../services/token_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Timer _timer;
  late TokenInfo tokenInfo = TokenInfo.mock();

  @override
  void initState() {
    super.initState();
    _loadData();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      tokenInfo = TokenService().randomInfo();
      setState(() {});
    });
  }

  Future<void> _loadData() async {
    tokenInfo = await TokenService().getTodayInfo();
    setState(() {});
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressPercent = (tokenInfo.budgetProgress * 100).toInt();

    return Scaffold(
      appBar: AppBar(title: const Text("🐱 TokenPet")),
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            InfoCard(
              title: "📊 今日 Token",
              value: _formatNumber(tokenInfo.todayToken),
            ),
            const SizedBox(height: 20),
            InfoCard(
              title: "💰 今日费用",
              value: "¥${tokenInfo.todayCost.toStringAsFixed(2)}",
            ),
            const SizedBox(height: 20),
            BudgetCard(
              progress: tokenInfo.budgetProgress,
              text: "已使用$progressPercent%",
            ),
            const SizedBox(height: 20),
            StatusCard(
              claudeOnline: tokenInfo.claudeOnline,
              deepseekOnline: tokenInfo.deepseekOnline,
            ),
            const SizedBox(height: 30),
            const PetAvatar(),
          ],
        ),
      ),
    );
  }

  /// 数字加千分位逗号：152348 → "152,348"
  String _formatNumber(int n) {
    final str = n.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}
