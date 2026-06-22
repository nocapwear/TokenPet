import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/token_info.dart';

class TokenService {
  /// 从后端获取今日 Token 使用信息
  Future<TokenInfo> getTodayInfo() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/token/today'),
    );
    if (response.statusCode == 200) {
      return TokenInfo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("获取Token失败");
    }
  }

  /// 生成随机 Token 信息，用于 UI 调试
  TokenInfo randomInfo() {
    final rng = Random();
    return TokenInfo(
      todayToken: 150000 + rng.nextInt(30001),
      todayCost: double.parse((3.0 + rng.nextDouble() * 2.0).toStringAsFixed(2)),
      budgetProgress: double.parse((0.4 + rng.nextDouble() * 0.5).toStringAsFixed(2)),
      claudeOnline: rng.nextBool(),
      deepseekOnline: rng.nextBool(),
    );
  }
}
