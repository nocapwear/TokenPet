import 'package:flutter/foundation.dart';

/// Live2D Cubism 模型控制器
///
/// 当前阶段（Sprint11 Day1）：仅定义加载接口。
/// 后续 Sprint 逐步接入 Native Cubism SDK 实现 playMotion / setExpression 等。
class CubismController extends ChangeNotifier {
  CubismLoadState _state = CubismLoadState.unloaded;
  String? _modelPath;
  String? _error;

  /// 加载状态
  CubismLoadState get state => _state;
  String? get modelPath => _modelPath;
  String? get error => _error;
  bool get isLoaded => _state == CubismLoadState.loaded;

  /// 加载模型（暂为占位 — 后续接入 Cubism Native SDK）
  Future<void> loadModel(String path) async {
    _modelPath = path;
    _state = CubismLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      // TODO: 接入 Live2D Cubism Native SDK
      //   1. 初始化 Cubism SDK
      //   2. 加载 .model3.json
      //   3. 创建 Model 实例
      //   4. 绑定渲染纹理
      //   5. 设置 _state = loaded

      // 模拟加载延迟
      await Future.delayed(const Duration(milliseconds: 300));

      // 当前阶段保持 loading 状态，由 UI 显示 Loading 占位
      _state = CubismLoadState.loading;
      _error = 'Cubism Native SDK 尚未接入';
      notifyListeners();
    } catch (e) {
      _state = CubismLoadState.error;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// 释放模型
  Future<void> disposeModel() async {
    // TODO: 释放 Cubism 模型内存
    _state = CubismLoadState.unloaded;
    notifyListeners();
  }
}

/// 模型加载状态
enum CubismLoadState { unloaded, loading, loaded, error }
