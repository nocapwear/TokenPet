import 'package:flutter/material.dart';
import '../core/event/app_event.dart';
import '../core/event/event_bus.dart';
import '../live2d/cubism_controller.dart';
import '../live2d/cubism_manager.dart';
import '../live2d/cubism_widget.dart';
import 'pet_controller.dart';
import 'controller/bubble_controller.dart';
import 'controller/emotion_controller.dart';
import 'model/emotion.dart';
import 'widgets/bubble_widget.dart';

/// 桌宠主窗口
class DesktopPet extends StatefulWidget {
  const DesktopPet({super.key});

  @override
  State<DesktopPet> createState() => _DesktopPetState();
}

class _DesktopPetState extends State<DesktopPet>
    with TickerProviderStateMixin {
  final PetController _ctrl = PetController.instance;
  final BubbleController _bubble = BubbleController.instance;
  final EmotionController _emotion = EmotionController.instance;

  late AnimationController _anim;
  late AnimationController _breathe;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    // 呼吸动画 — 让角色持续轻微缩放
    _breathe = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _ctrl.addListener(_onChanged);
    _bubble.addListener(_onChanged);
    _emotion.addListener(_onChanged);
    _emotion.addListener(_onEmotionChanged);
  }

  void _onEmotionChanged() {
    if (_emotion.current == PetEmotion.thinking) {
      _anim.repeat(reverse: true);
    } else {
      _anim.stop();
      _anim.value = 0;
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _ctrl.removeListener(_onChanged);
    _bubble.removeListener(_onChanged);
    _emotion.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          children: [
            Center(
              child: _buildAvatar(),
            ),
            if (_bubble.isVisible)
              Positioned(top: 5, left: 0, right: 0, child: Center(child: BubbleWidget())),
          ],
        ),
      ),
    );
  }

  /// 根据情绪渲染不同视觉效果
  Widget _buildAvatar() {
    final e = _emotion.current;
    final onTap = () => EventBus.instance.publish(const PetClickedEvent());

    switch (e) {
      case PetEmotion.idle:
        return _petIcon(1.0, Colors.transparent, onTap);

      case PetEmotion.happy:
        return AnimatedScale(
          duration: const Duration(milliseconds: 300),
          scale: 1.25,
          child: _petIcon(1.0, Colors.green.withAlpha(80), onTap),
        );

      case PetEmotion.sad:
        return Opacity(
          opacity: 0.5,
          child: _petIcon(1.0, Colors.grey.withAlpha(100), onTap),
        );

      case PetEmotion.warning:
        return _blinkBorder(Colors.amber, onTap);

      case PetEmotion.thinking:
        return AnimatedRotation(
          duration: const Duration(seconds: 2),
          turns: _anim.value * 0.05,
          child: _petIcon(1.0, Colors.blue.withAlpha(60), onTap),
        );

      case PetEmotion.talking:
        return AnimatedScale(
          duration: const Duration(milliseconds: 200),
          scale: 1.1,
          child: _petIcon(1.0, Colors.purple.withAlpha(60), onTap),
        );

      case PetEmotion.sleep:
        return Opacity(
          opacity: 0.3,
          child: _petIcon(1.0, Colors.transparent, onTap),
        );
    }
  }

  Widget _petIcon(double scale, Color glow, VoidCallback onTap) {
    final cubism = CubismManager.instance.controller('tokenpet');
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: _breathe,
        builder: (_, child) => Transform.scale(
          scale: 1.0 + _breathe.value * 0.04,
          child: child,
        ),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: glow != Colors.transparent
                ? [BoxShadow(color: glow, blurRadius: 20, spreadRadius: 4)]
                : null,
          ),
          child: CubismWidget(controller: cubism),
        ),
      ),
    );
  }

  Widget _blinkBorder(Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha(60),
          border: Border.all(color: color, width: 3),
        ),
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFF4F7CFF),
            child: Icon(Icons.smart_toy, size: 36, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
