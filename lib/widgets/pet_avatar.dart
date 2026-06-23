import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../pet/controller/emotion_controller.dart';
import '../pet/model/emotion.dart';

class PetAvatar extends StatefulWidget {
  const PetAvatar({super.key});

  @override
  State<PetAvatar> createState() => _PetAvatarState();
}

class _PetAvatarState extends State<PetAvatar> {
  final EmotionController _emotion = EmotionController.instance;

  @override
  void initState() {
    super.initState();
    _emotion.addListener(_onChanged);
  }

  @override
  void dispose() {
    _emotion.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final e = _emotion.current;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(e),
        const SizedBox(height: 12),
        Text(
          "TokenPet",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(PetEmotion e) {
    switch (e) {
      case PetEmotion.happy:
        return AnimatedScale(
          duration: const Duration(milliseconds: 300),
          scale: 1.3,
          child: _circle(Colors.green),
        );

      case PetEmotion.sad:
        return Opacity(
          opacity: 0.4,
          child: _circle(Colors.grey),
        );

      case PetEmotion.warning:
        return _circle(Colors.amber);

      case PetEmotion.thinking:
        return AnimatedRotation(
          duration: const Duration(milliseconds: 800),
          turns: 0.05,
          child: AnimatedRotation(
            duration: const Duration(milliseconds: 800),
            turns: -0.05,
            child: _circle(AppTheme.primary),
          ),
        );

      case PetEmotion.talking:
        return AnimatedScale(
          duration: const Duration(milliseconds: 250),
          scale: 1.15,
          child: _circle(AppTheme.primary),
        );

      case PetEmotion.sleep:
        return Opacity(
          opacity: 0.25,
          child: _circle(AppTheme.primary),
        );

      case PetEmotion.idle:
        return _circle(AppTheme.primary);
    }
  }

  Widget _circle(Color color) {
    return CircleAvatar(
      radius: 55,
      backgroundColor: color,
      child: const Icon(Icons.smart_toy, size: 60, color: Colors.white),
    );
  }
}
