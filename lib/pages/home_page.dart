import 'package:flutter/material.dart';
import '../widgets/info_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/status_card.dart';
import '../widgets/pet_avatar.dart';
import '../theme/app_theme.dart';
import '../core/event/app_event.dart';
import '../core/event/event_bus.dart';
import '../pet/controller/bubble_controller.dart';
import '../pet/controller/emotion_controller.dart';
import '../pet/model/emotion.dart';
import '../pet/model/motion_selector.dart';
import '../pet/behavior/intent.dart';
import '../pet/behavior/behavior_engine.dart';
import '../pet/widgets/bubble_widget.dart';
import '../runtime/runtime_event.dart';
import '../runtime/runtime_manager.dart';
import '../runtime/local_runtime.dart';
import '../notification/notification_center.dart';
import '../runtime/runtime_inspector.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BubbleController _bubble = BubbleController.instance;
  final MotionSelector _motion = MotionSelector();
  final LocalRuntime _runtime = LocalRuntime.instance;

  @override
  void initState() {
    super.initState();
    _bubble.addListener(_onChanged);
    _runtime.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _bubble.removeListener(_onChanged);
    _runtime.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _runtime.state;
    final progressPercent = s.budgetPercent.toInt();

    return Scaffold(
      appBar: AppBar(title: const Text("🐱 TokenPet")),
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                InfoCard(title: "📊 今日 Token", value: _fmt(s.todayToken)),
                const SizedBox(height: 20),
                InfoCard(title: "💰 今日费用", value: "\$ ${s.todayCost.toStringAsFixed(4)}"),
                const SizedBox(height: 20),
                BudgetCard(progress: s.budgetPercent / 100, text: "已使用$progressPercent%"),
                const SizedBox(height: 20),
                StatusCard(providers: s.providers),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("🧪 EventBus Test", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          ElevatedButton(
                            onPressed: () => EventBus.instance.publish(
                              const TokenUpdatedEvent(todayToken: 99999, todayCost: 2.50),
                            ),
                            child: const Text("Token 更新"),
                          ),
                          ElevatedButton(
                            onPressed: () => EventBus.instance.publish(
                              const BudgetWarningEvent(usedPercent: 85, remaining: 0.75),
                            ),
                            child: const Text("预算告警"),
                          ),
                          ElevatedButton(
                            onPressed: () => EventBus.instance.publish(
                              const ProviderOfflineEvent(provider: "DeepSeek"),
                            ),
                            child: const Text("Provider 掉线"),
                          ),
                          ElevatedButton(
                            onPressed: () => BubbleController.instance.show("你好，我是 TokenPet～"),
                            child: const Text("Hello Bubble"),
                          ),
                          ElevatedButton(
                            onPressed: () => BubbleController.instance.show("今天预算快用完啦！"),
                            child: const Text("Budget Warning"),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        const Text("🎭 Emotion Test", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _emoBtn("Happy", PetEmotion.happy),
                          _emoBtn("Sad", PetEmotion.sad),
                          _emoBtn("Thinking", PetEmotion.thinking),
                          _emoBtn("Idle", PetEmotion.idle),
                          _emoBtn("Sleep", PetEmotion.sleep),
                        ]),
                        const SizedBox(height: 12),
                        const Text("🎬 Motion Pool Test", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _motionBtn("Happy", PetEmotion.happy),
                          _motionBtn("Thinking", PetEmotion.thinking),
                          _motionBtn("Idle", PetEmotion.idle),
                        ]),
                        const SizedBox(height: 12),
                        const Text("🧠 Behavior Engine Test", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _intentBtn("Greet", PetIntent.greet),
                          _intentBtn("Praise", PetIntent.praise),
                          _intentBtn("Thinking", PetIntent.thinking),
                          _intentBtn("Warning", PetIntent.warning),
                          _intentBtn("Sleep", PetIntent.sleep),
                        ]),
                        const SizedBox(height: 12),
                        const Text("⚡ Runtime Test Panel", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _rtBtn("TokenUpdated", RuntimeEventType.tokenUpdated),
                          _rtBtn("BudgetExceeded", RuntimeEventType.budgetExceeded),
                          _rtBtn("ProviderOffline", RuntimeEventType.providerOffline),
                          _rtBtn("ProviderRecovered", RuntimeEventType.providerRecovered),
                          _rtBtn("PetSleep", RuntimeEventType.petSleep),
                          _rtBtn("PetWake", RuntimeEventType.petWake),
                        ]),
                        const SizedBox(height: 12),
                        const Text("🔔 Notification Test Panel", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _notifyBtn("Info", () => NotificationCenter.instance.info('信息通知', '这是一条普通通知')),
                          _notifyBtn("Success", () => NotificationCenter.instance.success('操作成功', '数据已同步完成')),
                          _notifyBtn("Warning", () => NotificationCenter.instance.warning('预算提醒', '今天预算已达到 80%')),
                          _notifyBtn("Error", () => NotificationCenter.instance.error('连接失败', 'DeepSeek 请求超时')),
                        ]),
                        const SizedBox(height: 12),
                        const Text("🛠 Debug Panel", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          _debugBtn("Refresh Runtime", () => _runtime.refresh()),
                          _debugBtn("Budget Warning", () => RuntimeManager.instance.emit(RuntimeEventType.budgetWarning)),
                          _debugBtn("Provider Offline", () => RuntimeManager.instance.emit(RuntimeEventType.providerOffline)),
                          _debugBtn("Pet Sleep", () => RuntimeManager.instance.emit(RuntimeEventType.petSleep)),
                          _debugBtn("Pet Wake", () => RuntimeManager.instance.emit(RuntimeEventType.petWake)),
                          _debugBtn("Show Notification", () => NotificationCenter.instance.warning('Debug', 'Test notification')),
                          _debugBtn("Dump State", () => RuntimeInspector.dump(s)),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const PetAvatar(),
              ],
            ),
          ),
          if (_bubble.isVisible)
            const Positioned(top: 0, left: 0, right: 0, child: Center(child: BubbleWidget())),
        ],
      ),
    );
  }

  static Widget _rtBtn(String label, RuntimeEventType type) {
    return ElevatedButton(
      onPressed: () => RuntimeManager.instance.emit(type),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[100]),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _intentBtn(String label, PetIntent intent) {
    return ElevatedButton(
      onPressed: () => BehaviorEngine.instance.react(intent),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple[100]),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _motionBtn(String label, PetEmotion e) {
    return ElevatedButton(
      onPressed: () => _motion.select(e),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal[100]),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  static Widget _debugBtn(String label, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300]),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }

  static Widget _notifyBtn(String label, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(backgroundColor: Colors.red[100]),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  static Widget _emoBtn(String label, PetEmotion e) {
    return ElevatedButton(
      onPressed: () => EmotionController.instance.setEmotion(e),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey[100]),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  String _fmt(int n) {
    if (n < 1000) return "$n";
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}
