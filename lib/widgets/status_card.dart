import 'package:flutter/material.dart';
import 'base_card.dart';
import 'status_item.dart';

class StatusCard extends StatelessWidget {
  final bool claudeOnline;
  final bool deepseekOnline;
  final bool openaiOnline;

  const StatusCard({
    super.key,
    required this.claudeOnline,
    required this.deepseekOnline,
    this.openaiOnline = true,
  });

  @override
  Widget build(BuildContext context) {
    return BaseCard(
      width: 320,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "🤖 AI 服务状态",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          StatusItem(name: "Claude", online: claudeOnline),
          const SizedBox(height: 10),
          StatusItem(name: "DeepSeek", online: deepseekOnline),
          const SizedBox(height: 10),
          StatusItem(name: "OpenAI", online: openaiOnline),
        ],
      ),
    );
  }
}
