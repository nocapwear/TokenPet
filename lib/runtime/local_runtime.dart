import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'runtime_event.dart';
import 'runtime_manager.dart';
import 'runtime_state.dart';
import 'budget_monitor.dart';
import '../models/provider_status.dart';
import 'provider_monitor.dart';

/// Local Runtime — 数据中枢
class LocalRuntime extends ChangeNotifier {
  static final LocalRuntime instance = LocalRuntime._();

  final RuntimeManager _rm = RuntimeManager.instance;
  final ProviderMonitor _provider = ProviderMonitor();
  final RuntimeState _state = RuntimeState();
  Timer? _timer;

  LocalRuntime._();

  RuntimeState get state => _state;

  void startAutoRefresh({int intervalSeconds = 30}) {
    _timer?.cancel();
    refresh();
    _timer = Timer.periodic(Duration(seconds: intervalSeconds), (_) => refresh());
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  /// 全量刷新
  Future<void> refresh() async {
    debugPrint('[Runtime] Refresh...');
    await _refreshToken();
    await _refreshProviders();
  }

  Future<void> _refreshToken() async {
    try {
      final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/token/today'));
      if (res.statusCode != 200) return;
      final json = jsonDecode(res.body);
      final oldStatus = _state.budgetStatus;

      _state.updateFromApi(
        todayToken: json['todayToken'] as int? ?? 0,
        todayCost: (json['todayCost'] as num?)?.toDouble() ?? 0,
        requestCount: json['requestCount'] as int?,
        averageToken: json['averageToken'] as int?,
        averageResponseTime: json['averageResponseTime'] as int?,
      );
      notifyListeners();
      BudgetMonitor.log(_state, _state.budgetStatus);
      _rm.emit(RuntimeEventType.tokenUpdated);

      final now = _state.budgetStatus;
      if (BudgetMonitor.hasChanged(oldStatus, now)) {
        if (now == BudgetStatus.warning) _rm.emit(RuntimeEventType.budgetWarning);
        else if (now == BudgetStatus.critical) _rm.emit(RuntimeEventType.budgetCritical);
        else if (now == BudgetStatus.normal) _rm.emit(RuntimeEventType.budgetRecovered);
      }
    } catch (e) {
      debugPrint('[Runtime] token refresh error: $e');
    }
  }

  Future<void> _refreshProviders() async {
    try {
      final oldList = List<ProviderStatus>.from(_state.providers);
      final newList = await _provider.fetch();
      if (newList.isNotEmpty) {
        _state.providers = newList;
        _provider.compareAndEmit(_state, oldList, newList);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[Runtime] provider refresh error: $e');
    }
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}
