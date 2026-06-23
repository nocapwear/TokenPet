import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'pet_config.dart';

/// 全局引用 — 供 Settings 等模块跨窗口操作
PetWindowManager? currentPetManager;

/// 桌宠窗口生命周期管理器
class PetWindowManager {
  final PetConfig _config;
  final Size windowSize;
  final EdgeInsets screenMargin;

  PetWindowManager({
    required PetConfig config,
    this.windowSize = const Size(220, 220),
    this.screenMargin = const EdgeInsets.only(right: 20, bottom: 40),
  }) : _config = config;

  /// 初始化窗口属性（无边框、置顶、透明）
  Future<void> initWindow() async {
    await windowManager.ensureInitialized();
    await windowManager.setAsFrameless();
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setBackgroundColor(Colors.transparent);
    await windowManager.setSize(windowSize);
  }

  /// 应用位置：优先恢复保存的位置，否则计算右下角
  Future<void> applyPosition(BuildContext context) async {
    if (_config.hasPosition) {
      await windowManager.setPosition(Offset(_config.x!, _config.y!));
    } else {
      await _moveToDefault(context);
    }
  }

  /// 移动到默认位置（屏幕右下角）
  Future<void> moveToDefault(Size screenSize) async {
    final x = screenSize.width - windowSize.width - screenMargin.right;
    final y = screenSize.height - windowSize.height - screenMargin.bottom;
    await windowManager.setPosition(Offset(x, y));
    await _config.savePosition(x, y);
  }

  /// 拖动结束：保存新位置
  Future<void> onDragEnd() async {
    final pos = await windowManager.getPosition();
    await _config.savePosition(pos.dx, pos.dy);
  }

  /// 重置到默认位置
  Future<void> resetToDefault(Size screenSize) async {
    await _config.resetPosition();
    await moveToDefault(screenSize);
  }

  Future<void> _moveToDefault(BuildContext context) async {
    final screen = MediaQuery.of(context).size;
    await moveToDefault(screen);
  }
}
