import 'emotion.dart';

/// 单个动作描述 — 后续对应 Live2D motion3.json
class MotionInfo {
  final String id;
  final PetEmotion emotion;
  final String displayName;
  final int weight;
  final int cooldown; // 冷却时间（秒）
  bool enabled;

  MotionInfo({
    required this.id,
    required this.emotion,
    required this.displayName,
    this.weight = 1,
    this.cooldown = 5,
    this.enabled = true,
  });
}
