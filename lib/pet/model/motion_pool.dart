import 'emotion.dart';
import 'motion_info.dart';

/// Motion Pool — 全局动作库
///
/// 后续每个 MotionInfo 映射到一个 Live2D motion3.json
final List<MotionInfo> motionPool = [
  // ---- Idle ----
  MotionInfo(id: 'idle01', emotion: PetEmotion.idle, displayName: '待机 01', weight: 30, cooldown: 5),
  MotionInfo(id: 'idle02', emotion: PetEmotion.idle, displayName: '待机 02', weight: 30, cooldown: 5),
  MotionInfo(id: 'idle03', emotion: PetEmotion.idle, displayName: '待机 03', weight: 25, cooldown: 5),
  MotionInfo(id: 'idle04', emotion: PetEmotion.idle, displayName: '待机 04', weight: 25, cooldown: 5),

  // ---- Happy ----
  MotionInfo(id: 'happy01', emotion: PetEmotion.happy, displayName: '开心 01', weight: 20, cooldown: 4),
  MotionInfo(id: 'happy02', emotion: PetEmotion.happy, displayName: '开心 02', weight: 20, cooldown: 4),
  MotionInfo(id: 'happy03', emotion: PetEmotion.happy, displayName: '开心 03', weight: 20, cooldown: 4),
  MotionInfo(id: 'happy04', emotion: PetEmotion.happy, displayName: '开心 04', weight: 15, cooldown: 4),

  // ---- Thinking ----
  MotionInfo(id: 'think01', emotion: PetEmotion.thinking, displayName: '思考 01', weight: 20, cooldown: 3),
  MotionInfo(id: 'think02', emotion: PetEmotion.thinking, displayName: '思考 02', weight: 20, cooldown: 3),
  MotionInfo(id: 'think03', emotion: PetEmotion.thinking, displayName: '思考 03', weight: 20, cooldown: 3),

  // ---- Warning ----
  MotionInfo(id: 'warn01', emotion: PetEmotion.warning, displayName: '警告 01', weight: 10, cooldown: 5),
  MotionInfo(id: 'warn02', emotion: PetEmotion.warning, displayName: '警告 02', weight: 10, cooldown: 5),

  // ---- Sad ----
  MotionInfo(id: 'sad01', emotion: PetEmotion.sad, displayName: '难过 01', weight: 10, cooldown: 5),
  MotionInfo(id: 'sad02', emotion: PetEmotion.sad, displayName: '难过 02', weight: 10, cooldown: 5),

  // ---- Talking ----
  MotionInfo(id: 'talk01', emotion: PetEmotion.talking, displayName: '说话 01', weight: 10, cooldown: 3),
  MotionInfo(id: 'talk02', emotion: PetEmotion.talking, displayName: '说话 02', weight: 10, cooldown: 3),

  // ---- Sleep ----
  MotionInfo(id: 'sleep01', emotion: PetEmotion.sleep, displayName: '休眠 01', weight: 10, cooldown: 10),
];
