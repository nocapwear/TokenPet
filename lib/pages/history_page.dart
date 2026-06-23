import 'package:flutter/material.dart';
import '../models/history_record.dart';
import '../services/history_service.dart';
import '../services/refresh_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final HistoryService _service = HistoryService();
  final RefreshService _rs = RefreshService();

  bool _loading = true;
  String? _error;
  List<HistoryRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _load();
    _rs.register('history', const Duration(seconds: 5), _loadSilent);
  }

  /// 首次加载 / 手动刷新 — 显示 loading
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.getHistory();
      if (mounted) setState(() { _records = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  /// 后台静默刷新 — 不显示 loading，不覆盖错误
  Future<void> _loadSilent() async {
    try {
      final data = await _service.getHistory();
      if (mounted) setState(() { _records = data; _error = null; });
    } catch (_) {
      // 静默失败，保留旧数据
    }
  }

  @override
  void dispose() {
    _rs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📜 History")),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text("获取历史失败", style: TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, child: const Text("重试")),
            ],
          ),
        ),
      );
    }
    if (_records.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text("暂无聊天记录", style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _records.length,
      itemBuilder: (_, i) => _buildCard(_records[i]),
    );
  }

  Widget _buildCard(HistoryRecord r) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_providerLabel(r.provider),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text(r.model, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _chip("🔥 ${r.totalTokens} Token"),
                const SizedBox(width: 8),
                _chip("\$ ${r.cost.toStringAsFixed(4)}"),
                const SizedBox(width: 8),
                _chip("${r.requestTime} ms"),
              ],
            ),
            const SizedBox(height: 8),
            Text(r.createdAt, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }

  String _providerLabel(String p) {
    switch (p) {
      case 'deepseek': return '🔵 DeepSeek';
      case 'claude':  return '🟠 Claude';
      case 'openai':  return '🟢 OpenAI';
      case 'gemini':  return '🔴 Gemini';
      default:        return p;
    }
  }
}
