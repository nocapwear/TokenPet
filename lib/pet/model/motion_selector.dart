import 'dart:math';
import 'package:flutter/foundation.dart';
import 'emotion.dart';
import 'motion_info.dart';
import 'motion_pool.dart';

/// Motion 选择器 — 按 Emotion 从 Pool 中随机选择
///
/// 规则：
///   1. 根据 Emotion 过滤
///   2. 排除冷却中的动作
///   3. 按权重随机
///   4. 返回一个 MotionInfo（可能为 null）
class MotionSelector {
  final Random _rng = Random();
  final Map<String, DateTime> _lastPlayed = {};

  /// 选择动作并更新冷却
  MotionInfo? select(PetEmotion emotion) {
    // 过滤
    final candidates = motionPool.where((m) {
      if (!m.enabled || m.emotion != emotion) return false;
      final last = _lastPlayed[m.id];
      if (last != null && DateTime.now().difference(last).inSeconds < m.cooldown) {
        return false;
      }
      return true;
    }).toList();

    if (candidates.isEmpty) return null;

    // 加权随机
    final totalWeight = candidates.fold<int>(0, (s, m) => s + m.weight);
    var roll = _rng.nextInt(totalWeight);
    for (final m in candidates) {
      roll -= m.weight;
      if (roll < 0) {
        _lastPlayed[m.id] = DateTime.now();
        debugPrint('[MotionSelector] Selected: ${m.id} (${m.displayName})');
        return m;
      }
    }
    // fallback
    final fallback = candidates.last;
    _lastPlayed[fallback.id] = DateTime.now();
    return fallback;
  }

  /// 重置所有冷却
  void resetAll() => _lastPlayed.clear();
}
