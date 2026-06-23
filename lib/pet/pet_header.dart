import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 桌宠头部：头像 + 名称
class PetHeader extends StatelessWidget {
  final VoidCallback? onTap;

  const PetHeader({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.primary,
            child: const Icon(Icons.smart_toy, size: 35, color: Colors.white),
          ),
          const SizedBox(height: 6),
          const Text(
            "TokenPet",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
