import '../model/emotion.dart';
import 'intent.dart';

/// Intent → Emotion 映射规则
class BehaviorRule {
  final PetIntent intent;
  final PetEmotion emotion;

  const BehaviorRule({required this.intent, required this.emotion});
}

/// 全量映射表
const List<BehaviorRule> behaviorRules = [
  BehaviorRule(intent: PetIntent.greet, emotion: PetEmotion.happy),
  BehaviorRule(intent: PetIntent.praise, emotion: PetEmotion.happy),
  BehaviorRule(intent: PetIntent.warning, emotion: PetEmotion.warning),
  BehaviorRule(intent: PetIntent.thinking, emotion: PetEmotion.thinking),
  BehaviorRule(intent: PetIntent.answer, emotion: PetEmotion.talking),
  BehaviorRule(intent: PetIntent.sleep, emotion: PetEmotion.sleep),
  BehaviorRule(intent: PetIntent.idle, emotion: PetEmotion.idle),
  BehaviorRule(intent: PetIntent.error, emotion: PetEmotion.sad),
];
