import 'dart:async';
import 'package:flutter/foundation.dart';
import '../model/bubble_model.dart';

/// 全局气泡控制器 — 所有模块统一入口
///
/// 用法：
///   BubbleController.instance.show('你好');
///   BubbleController.instance.hide();
///   BubbleController.instance.update('更新文本');
class BubbleController extends ChangeNotifier {
  static final BubbleController instance = BubbleController._();

  String _text = '';
  bool _visible = false;
  DateTime _created = DateTime.now();
  Timer? _timer;

  BubbleController._();

  // ---- 只读 ----
  String get text => _text;
  bool get isVisible => _visible;
  BubbleModel? get model =>
      _visible
          ? BubbleModel(text: _text, visible: _visible, createdTime: _created)
          : null;

  // ---- 接口 ----

  /// 显示气泡，默认 3 秒后自动关闭。重新调用会刷新计时。
  void show(String text, {Duration duration = const Duration(seconds: 3)}) {
    debugPrint('[BubbleCtrl] show: "$text"');
    _text = text;
    _visible = true;
    _created = DateTime.now();
    _resetTimer(duration);
    notifyListeners();
  }

  /// 关闭气泡
  void hide() {
    _text = '';
    _visible = false;
    _timer?.cancel();
    notifyListeners();
  }

  /// 更新气泡文本（不重置计时器）
  void update(String text) {
    if (!_visible) return;
    _text = text;
    notifyListeners();
  }

  void _resetTimer(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, hide);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
