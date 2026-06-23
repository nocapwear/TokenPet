import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/provider_status.dart';
import 'runtime_event.dart';
import 'runtime_manager.dart';
import 'runtime_state.dart';

/// Provider 监控器 — 检测在线状态和延迟，不直接请求 AI
class ProviderMonitor {
  final RuntimeManager _rm = RuntimeManager.instance;

  /// 从 FastAPI 拉取 Provider 状态
  Future<List<ProviderStatus>> fetch() async {
    try {
      final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/provider/status'));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        return list.map((e) => ProviderStatus.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint('[Provider] fetch error: $e');
    }
    return [];
  }

  /// 比较新旧状态，检测变化并发布事件
  void compareAndEmit(RuntimeState state, List<ProviderStatus> oldList, List<ProviderStatus> newList) {
    final oldMap = {for (final p in oldList) p.name: p};
    final newMap = {for (final p in newList) p.name: p};

    for (final name in newMap.keys) {
      final old = oldMap[name];
      final cur = newMap[name]!;
      if (old == null) continue;

      // Online → Offline
      if (old.online && !cur.online) {
        debugPrint('[Provider] $name → Offline');
        _rm.emit(RuntimeEventType.providerOffline);
      }
      // Offline → Online
      if (!old.online && cur.online) {
        debugPrint('[Provider] $name → Recovered');
        _rm.emit(RuntimeEventType.providerRecovered);
      }
      // High latency
      if (cur.latency > 500) {
        debugPrint('[Provider] $name → Slow (${cur.latency}ms)');
        _rm.emit(RuntimeEventType.providerSlow);
      }
    }

    // 打印状态
    for (final p in newList) {
      debugPrint('[Provider] ${p.name}  ${p.online ? "Online" : "Offline"}  ${p.latency}ms');
    }
  }
}
