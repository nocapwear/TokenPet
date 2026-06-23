import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'cubism_controller.dart';

/// Live2D Cubism 渲染 Widget
///
/// loaded   → 显示 Live2D 模型纹理（Texture Widget）
/// loading  → 显示 Loading 占位
/// error    → 显示错误 + 回退图标
/// unloaded → 显示默认机器人图标
class CubismWidget extends StatefulWidget {
  final CubismController controller;

  const CubismWidget({super.key, required this.controller});

  @override
  State<CubismWidget> createState() => _CubismWidgetState();
}

class _CubismWidgetState extends State<CubismWidget> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    switch (ctrl.state) {
      case CubismLoadState.loaded:
        // TODO: 返回 Texture Widget 绑定 Cubism 渲染纹理
        return const SizedBox(
          width: 160,
          height: 160,
          child: Center(child: Text('Live2D', style: TextStyle(color: Colors.grey))),
        );

      case CubismLoadState.loading:
        return _buildPlaceholder(
          icon: Icons.hourglass_empty,
          label: 'Loading Live2D...',
          color: AppTheme.primary,
          showSpinner: true,
        );

      case CubismLoadState.error:
        return _buildPlaceholder(
          icon: Icons.smart_toy,
          label: ctrl.error ?? 'Load failed',
          color: Colors.grey,
        );

      case CubismLoadState.unloaded:
        return const CircleAvatar(
          radius: 50,
          backgroundColor: Color(0xFF4F7CFF),
          child: Icon(Icons.smart_toy, size: 55, color: Colors.white),
        );
    }
  }

  Widget _buildPlaceholder({
    required IconData icon,
    required String label,
    required Color color,
    bool showSpinner = false,
  }) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showSpinner)
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(strokeWidth: 3, color: color),
            )
          else
            Icon(icon, size: 50, color: color),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }
}
