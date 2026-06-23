import 'package:flutter/material.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:window_manager/window_manager.dart';
import 'pages/main_navigation.dart';
import 'pet/desktop_pet.dart';
import 'pet/pet_config.dart';
import 'pet/pet_window_manager.dart';
import 'services/notification_service.dart';
import 'services/tray_service.dart';
import 'runtime/local_runtime.dart';
import 'notification/notification_center.dart';
import 'notification/adapters/bubble_adapter.dart';
import 'notification/adapters/tray_adapter.dart';
import 'notification/adapters/desktop_adapter.dart';
import 'notification/adapters/history_adapter.dart';
import 'runtime/health_check.dart';
import 'live2d/cubism_manager.dart';
import 'live2d/cubism_bridge.dart';

/// 全局托盘服务
final TrayService trayService = TrayService();

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // 通过 desktop_multi_window 的 API 检测当前窗口角色
  late final bool isPet;
  try {
    final ctrl = await WindowController.fromCurrentEngine();
    isPet = ctrl.arguments == 'pet';
  } catch (_) {
    // fromCurrentEngine 在非 sub-window 抛出异常 → 主窗口
    isPet = args.isNotEmpty && args.first == 'pet';
  }

  if (isPet) {
    await _runPetWindow();
  } else {
    await _runMainWindow();
  }
}

Future<void> _runMainWindow() async {
  await windowManager.ensureInitialized();

  runApp(const TokenPetApp());

  // 托盘初始化（延迟等插件就绪）
  Future.delayed(const Duration(milliseconds: 2000), () {
    trayService.init();
  });

  // 注册通知适配器
  final nc = NotificationCenter.instance;
  nc.registerAdapter(BubbleAdapter());
  nc.registerAdapter(TrayAdapter());
  nc.registerAdapter(DesktopAdapter());
  nc.registerAdapter(HistoryAdapter());

  // 健康检查
  HealthCheck.run();

  // Native 引擎初始化
  final nativeOk = await CubismBridge.initialize();
  debugPrint('[Main] Cubism Native: ${nativeOk ? "Ready" : "Failed"}');

  // Live2D 模型加载
  CubismManager.instance.loadDefaultPet();

  // 启动 Runtime 自动刷新
  LocalRuntime.instance.startAutoRefresh(intervalSeconds: 30);

  // 启动独立桌宠窗口
  _spawnPetWindow();
}

Future<void> _spawnPetWindow() async {
  try {
    // 防止重复创建：检查是否已有 pet 窗口
    final windows = await WindowController.getAll();
    final hasPet = windows.any((w) => w.arguments == 'pet');
    if (hasPet) {
      debugPrint('[Main] Pet window already exists, skip');
      return;
    }
    await WindowController.create(
      const WindowConfiguration(arguments: 'pet', hiddenAtLaunch: false),
    );
    debugPrint('[Main] Pet window spawned');
  } catch (e) {
    debugPrint('[Main] Pet window spawn failed: $e');
  }
}

Future<void> _runPetWindow() async {
  final config = await PetConfig.create();
  final manager = PetWindowManager(config: config);
  currentPetManager = manager;

  await manager.initWindow();
  runApp(PetApp(manager: manager));
}

class TokenPetApp extends StatelessWidget {
  const TokenPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "TokenPet",
      scaffoldMessengerKey: NotificationService.instance.messengerKey,
      home: const MainNavigation(),
    );
  }
}

/// 桌宠子窗口
class PetApp extends StatefulWidget {
  final PetWindowManager manager;

  const PetApp({super.key, required this.manager});

  @override
  State<PetApp> createState() => _PetAppState();
}

class _PetAppState extends State<PetApp> {
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) {
      _ready = true;
      widget.manager.applyPosition(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: GestureDetector(
          onPanStart: (_) => windowManager.startDragging(),
          onPanEnd: (_) => widget.manager.onDragEnd(),
          child: const DesktopPet(),
        ),
      ),
    );
  }
}
