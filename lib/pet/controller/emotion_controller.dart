import 'dart:async';
import 'package:flutter/foundation.dart';
import '../model/emotion.dart';

/// 全局情绪控制器 — 所有模块通过它控制桌宠情绪
///
/// 用法：
///   EmotionController.instance.setEmotion(PetEmotion.happy);
///   EmotionController.instance.reset();
class EmotionController extends ChangeNotifier {
  static final EmotionController instance = EmotionController._();

  PetEmotion _current = PetEmotion.idle;
  Timer? _resetTimer;

  EmotionController._();

  PetEmotion get current => _current;

  void setEmotion(PetEmotion e) {
    debugPrint('[EmotionCtrl] → ${e.name}');
    _current = e;
    notifyListeners();
    if (e != PetEmotion.idle && e != PetEmotion.sleep) {
      _resetTimer?.cancel();
      _resetTimer = Timer(const Duration(seconds: 3), reset);
    }
  }

  void reset() {
    if (_current != PetEmotion.idle) {
      _current = PetEmotion.idle;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }
}
