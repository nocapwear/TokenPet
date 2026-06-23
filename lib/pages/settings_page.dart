import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../pet/pet_window_manager.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsService? _settings;

  // ---- 控制器 ----
  final _baseUrlCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  int _refreshInterval = 3;
  int _themeMode = 0;
  bool _petEnabled = false;
  bool _autoStart = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final s = await SettingsService.create();
    setState(() {
      _settings = s;
      _baseUrlCtrl.text = s.baseUrl;
      _apiKeyCtrl.text = s.apiKey;
      _budgetCtrl.text = s.dailyBudget.toStringAsFixed(2);
      _refreshInterval = s.refreshInterval;
      _themeMode = s.themeMode;
      _petEnabled = s.petEnabled;
      _autoStart = s.autoStart;
    });
  }

  @override
  void dispose() {
    _baseUrlCtrl.dispose();
    _apiKeyCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _settings;
    if (s == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text("⚙ Settings")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section("🔌 API", [
            _textField("Base URL", _baseUrlCtrl, onChanged: (v) => s.setBaseUrl(v)),
            _textField("API Key", _apiKeyCtrl, obscure: true, onChanged: (v) => s.setApiKey(v)),
          ]),
          const SizedBox(height: 12),
          _section("💰 Budget", [
            _textField("每日预算 (\$)", _budgetCtrl,
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) s.setDailyBudget(d);
                }),
          ]),
          const SizedBox(height: 12),
          _section("🔄 Refresh", [
            _dropdown<int>(
              label: "自动刷新间隔",
              value: _refreshInterval,
              items: const {3: "3 秒", 5: "5 秒", 10: "10 秒", 30: "30 秒"},
              onChanged: (v) {
                setState(() => _refreshInterval = v);
                s.setRefreshInterval(v);
              },
            ),
          ]),
          const SizedBox(height: 12),
          _section("🎨 Theme", [
            _dropdown<int>(
              label: "主题",
              value: _themeMode,
              items: const {0: "System", 1: "Light", 2: "Dark"},
              onChanged: (v) {
                setState(() => _themeMode = v);
                s.setThemeMode(v);
              },
            ),
          ]),
          const SizedBox(height: 12),
          _section("🐱 Desktop Pet", [
            _switch("启用桌宠", _petEnabled, (v) {
              setState(() => _petEnabled = v);
              s.setPetEnabled(v);
            }),
            _switch("开机启动", _autoStart, (v) {
              setState(() => _autoStart = v);
              s.setAutoStart(v);
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final pm = currentPetManager;
                  if (pm != null) {
                    // 获取屏幕尺寸并重置
                    final ctx = context;
                    if (ctx.mounted) {
                      final screen = MediaQuery.of(ctx).size;
                      await pm.resetToDefault(screen);
                    }
                  }
                },
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text("重置桌宠位置"),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _section("🔔 Notification Test", [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => NotificationService.instance.showInfo(
                        title: '提示', message: '这是一条信息通知'),
                    icon: const Icon(Icons.info_outline),
                    label: const Text("Info"),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => NotificationService.instance.showWarning(
                        title: '警告', message: '预算已使用 80%'),
                    icon: const Icon(Icons.warning_amber_outlined),
                    label: const Text("Warning"),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => NotificationService.instance.showError(
                        title: '错误', message: 'DeepSeek 连接失败'),
                    icon: const Icon(Icons.error_outline),
                    label: const Text("Error"),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => NotificationService.instance.showSuccess(
                        title: '成功', message: '数据已同步'),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text("Success"),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _section("ℹ About", [
            _readonly("Version", "1.0.0"),
            _readonly("Flutter", "3.x"),
          ]),
        ],
      ),
    );
  }

  // ---- Widget Builders ----
  Widget _section(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _textField(String label, TextEditingController ctrl,
      {bool obscure = false,
      TextInputType? keyboardType,
      ValueChanged<String>? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required Map<T, String> items,
    required ValueChanged<T> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          const Spacer(),
          DropdownButton<T>(
            value: value,
            items: items.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
            underline: const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _readonly(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
