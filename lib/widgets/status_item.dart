import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusItem extends StatelessWidget {
  final String name;
  final bool online;

  const StatusItem({
    super.key,
    required this.name,
    required this.online,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          name,
          style: const TextStyle(fontSize: 16),
        ),
        const Spacer(),
        Text(
          online ? "🟢 在线" : "🔴 离线",
          style: TextStyle(
            fontSize: 16,
            color: online ? AppTheme.success : AppTheme.danger,
          ),
        ),
      ],
    );
  }
}
