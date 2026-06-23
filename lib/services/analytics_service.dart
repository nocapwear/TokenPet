import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/analytics_models.dart';

class AnalyticsService {
  final String _base = ApiConfig.baseUrl;

  Future<TodayStats> getTodayStats() async {
    final res = await http.get(Uri.parse('$_base/api/token/today'));
    if (res.statusCode == 200) {
      return TodayStats.fromJson(jsonDecode(res.body));
    }
    throw Exception('获取今日统计失败');
  }

  Future<List<ProviderStat>> getProviderStats() async {
    final res = await http.get(Uri.parse('$_base/api/provider/statistics'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list.map((e) => ProviderStat.fromJson(e)).toList();
    }
    throw Exception('获取 Provider 统计失败');
  }

  Future<List<HourlyPoint>> getChartToday() async {
    final res = await http.get(Uri.parse('$_base/api/chart/today'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list.map((e) => HourlyPoint.fromJson(e)).toList();
    }
    throw Exception('获取图表数据失败');
  }
}
