import 'package:flutter/foundation.dart';
import 'cubism_controller.dart';

/// Live2D Cubism 全局管理器
///
/// 管理模型生命周期，后续可支持多个模型切换。
class CubismManager {
  static final CubismManager instance = CubismManager._();

  final Map<String, CubismController> _models = {};

  CubismManager._();

  /// 获取或创建一个模型的 Controller
  CubismController controller(String modelId) {
    return _models.putIfAbsent(modelId, () => CubismController());
  }

  /// 加载默认桌宠模型
  Future<void> loadDefaultPet() async {
    debugPrint('[Cubism] Loading default pet model...');
    final ctrl = controller('tokenpet');
    await ctrl.loadModel('assets/live2d/tokenpet/tokenpet.model3.json');
  }

  /// 释放所有模型
  Future<void> disposeAll() async {
    for (final ctrl in _models.values) {
      await ctrl.disposeModel();
    }
    _models.clear();
  }
}
