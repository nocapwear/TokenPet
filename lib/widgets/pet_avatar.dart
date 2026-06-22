import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PetAvatar extends StatelessWidget {
  const PetAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 55,
          backgroundColor: AppTheme.primary,
          child: const Icon(
            Icons.smart_toy,
            size: 60,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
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
}
