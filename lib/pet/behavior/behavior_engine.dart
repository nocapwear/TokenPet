import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../model/emotion.dart';
import '../model/motion_selector.dart';
import '../controller/emotion_controller.dart';
import '../controller/bubble_controller.dart';
import '../../runtime/runtime_event.dart';
import '../../runtime/runtime_manager.dart';
import '../../notification/notification_center.dart';
import 'intent.dart';
import 'behavior_rule.dart';
import 'bubble_pool.dart';

/// 统一行为引擎 — 所有模块通过 NotificationCenter 统一通知
class BehaviorEngine {
  static final BehaviorEngine instance = BehaviorEngine._();

  final EmotionController _emotion = EmotionController.instance;
  final BubbleController _bubble = BubbleController.instance;
  final MotionSelector _motion = MotionSelector();
  final NotificationCenter _nc = NotificationCenter.instance;
  final Random _rng = Random();

  StreamSubscription<RuntimeEvent>? _sub;

  BehaviorEngine._() {
    startListening();
  }

  void startListening() {
    _sub?.cancel();
    final rm = RuntimeManager.instance;

    rm.subscribe(RuntimeEventType.budgetWarning, (_) {
      _nc.warning('预算提醒', '今天预算已达到 80%');
      react(PetIntent.warning);
    });

    rm.subscribe(RuntimeEventType.budgetCritical, (_) {
      _nc.error('预算告警', '今天预算已超标！');
      react(PetIntent.warning);
    });

    rm.subscribe(RuntimeEventType.budgetRecovered, (_) {
      _nc.success('预算恢复', '预算使用已回落到正常水平');
      react(PetIntent.greet);
    });

    rm.subscribe(RuntimeEventType.providerOffline, (_) {
      _nc.error('Provider 离线', 'Service Provider 连接中断');
      react(PetIntent.error);
    });

    rm.subscribe(RuntimeEventType.providerRecovered, (_) {
      _nc.success('Provider 恢复', 'Service Provider 已恢复连接');
      react(PetIntent.greet);
    });

    rm.subscribe(RuntimeEventType.providerSlow, (_) {
      _nc.warning('延迟提醒', 'Service Provider 响应延迟超过 500ms');
      react(PetIntent.thinking);
    });

    rm.subscribe(RuntimeEventType.petWake, (_) => react(PetIntent.greet));
    rm.subscribe(RuntimeEventType.petSleep, (_) => react(PetIntent.sleep));
    rm.subscribe(RuntimeEventType.tokenUpdated, (_) => react(PetIntent.praise));
  }

  void react(PetIntent intent) {
    final emotion = _resolveEmotion(intent);
    final bubble = _pickBubble(intent);

    if (emotion != null) _emotion.setEmotion(emotion);
    if (bubble != null && bubble.isNotEmpty) _bubble.show(bubble);

    final targetEmotion = emotion ?? PetEmotion.idle;
    _motion.select(targetEmotion);

    debugPrint('[Behavior] intent=${intent.name} → emotion=${targetEmotion.name}');
  }

  PetEmotion? _resolveEmotion(PetIntent intent) {
    for (final rule in behaviorRules) {
      if (rule.intent == intent) return rule.emotion;
    }
    return null;
  }

  String? _pickBubble(PetIntent intent) {
    final pool = bubblePool[intent];
    if (pool == null || pool.isEmpty) return null;
    return pool[_rng.nextInt(pool.length)];
  }

  void dispose() {
    _sub?.cancel();
  }
}
