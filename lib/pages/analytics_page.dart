import 'package:flutter/material.dart';
import '../models/analytics_models.dart';
import '../services/analytics_service.dart';
import '../services/refresh_service.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final _service = AnalyticsService();
  final RefreshService _rs = RefreshService();

  bool _loading = true;
  String? _error;
  TodayStats? _today;
  List<ProviderStat> _providers = [];
  List<HourlyPoint> _chart = [];

  @override
  void initState() {
    super.initState();
    _load();
    _rs.register('analytics', const Duration(seconds: 10), _loadSilent);
  }

  /// 首次加载 / 手动刷新 — 显示 loading
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.getTodayStats(),
        _service.getProviderStats(),
        _service.getChartToday(),
      ]);
      if (mounted) {
        setState(() {
          _today = results[0] as TodayStats;
          _providers = results[1] as List<ProviderStat>;
          _chart = results[2] as List<HourlyPoint>;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  /// 后台静默刷新 — 保留旧数据，不闪烁
  Future<void> _loadSilent() async {
    try {
      final results = await Future.wait([
        _service.getTodayStats(),
        _service.getChartToday(),
      ]);
      if (mounted) {
        setState(() {
          _today = results[0] as TodayStats;
          _chart = results[1] as List<HourlyPoint>;
        });
      }
    } catch (_) { /* 静默失败 */ }
  }

  @override
  void dispose() {
    _rs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📈 Analytics")),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            const Text("加载失败", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _load, child: const Text("刷新")),
          ],
        ),
      );
    }
    if (_today == null) {
      return const Center(
        child: Text("暂无统计数据", style: TextStyle(fontSize: 18, color: Colors.grey)),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTodayCard(),
          const SizedBox(height: 16),
          _buildProviderCard(),
          const SizedBox(height: 16),
          _buildChartCard(),
          const SizedBox(height: 16),
          _buildResponseTimeCard(),
        ],
      ),
    );
  }

  // ---- Card 1：今日统计 ----
  Widget _buildTodayCard() {
    final t = _today!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("📊 今日概览", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                _metric("Token", _fmtNum(t.todayToken)),
                _metric("费用", "\$ ${t.todayCost.toStringAsFixed(4)}"),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _metric("请求", "${t.requestCount} 次"),
                _metric("平均", "${t.averageToken} tk"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---- Card 2：Provider ----
  Widget _buildProviderCard() {
    final total = _providers.fold<int>(0, (s, p) => s + p.requestCount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🔌 Provider", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...(_providers.isEmpty
                ? [const Text("暂无数据", style: TextStyle(color: Colors.grey))]
                : _providers.map((p) {
                    final pct = total > 0 ? (p.requestCount / total * 100).toStringAsFixed(1) : "0";
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Text(_label(p.provider), style: const TextStyle(fontSize: 15)),
                          const Spacer(),
                          Text("${p.requestCount} 次", style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          Text("$pct%", style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    );
                  })),
          ],
        ),
      ),
    );
  }

  // ---- Card 3：柱状图 ----
  Widget _buildChartCard() {
    final maxToken = _chart.fold<int>(0, (m, p) => p.token > m ? p.token : m);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("⏳ 今日趋势", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: _chart.map((p) {
                  final h = maxToken > 0 ? (p.token / maxToken * 100).toDouble() : 0.0;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(p.token > 0 ? "${p.token}" : "", style: const TextStyle(fontSize: 9)),
                          const SizedBox(height: 2),
                          Expanded(
                            child: Container(
                              height: h,
                              decoration: BoxDecoration(
                                color: p.token > 0 ? Colors.blue : Colors.grey[200],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text("${p.hour}", style: const TextStyle(fontSize: 9, color: Colors.grey)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Card 4：平均响应时间 ----
  Widget _buildResponseTimeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("⏱ 响应时间", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 40, color: Colors.blue),
                const SizedBox(width: 12),
                Text(
                  "${_today!.averageResponseTime} ms",
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text("今日平均响应时间", style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  // ---- 工具 ----
  Widget _metric(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        ],
      ),
    );
  }

  String _fmtNum(int n) {
    if (n < 1000) return "$n";
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  String _label(String p) {
    switch (p) {
      case 'deepseek': return '🔵 DeepSeek';
      case 'claude':  return '🟠 Claude';
      case 'openai':  return '🟢 OpenAI';
      case 'gemini':  return '🔴 Gemini';
      default:        return p;
    }
  }
}
