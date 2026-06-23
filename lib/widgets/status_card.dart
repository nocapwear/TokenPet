import 'package:flutter/material.dart';
import '../models/provider_status.dart';
import 'base_card.dart';
import 'status_item.dart';

class StatusCard extends StatelessWidget {
  final List<ProviderStatus> providers;

  const StatusCard({super.key, required this.providers});

  @override
  Widget build(BuildContext context) {
    return BaseCard(
      width: 320,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("🤖 AI 服务状态",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          if (providers.isEmpty)
            const Text("暂无数据", style: TextStyle(color: Colors.grey))
          else
            ...providers.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: StatusItem(name: _label(p), online: p.online),
                )),
        ],
      ),
    );
  }

  String _label(ProviderStatus p) {
    switch (p.name) {
      case 'deepseek': return 'DeepSeek';
      case 'claude': return 'Claude';
      case 'openai': return 'OpenAI';
      case 'gemini': return 'Gemini';
      default: return p.name;
    }
  }
}
