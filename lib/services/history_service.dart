import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/history_record.dart';

class HistoryService {
  /// 获取最近 N 条聊天记录，默认 100
  Future<List<HistoryRecord>> getHistory({int limit = 100}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/history').replace(
      queryParameters: {'limit': limit.toString()},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((e) => HistoryRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('获取历史失败 (${response.statusCode})');
    }
  }
}
