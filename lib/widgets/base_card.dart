import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
/// 全局通用基础卡片
/// 统一项目所有卡片的圆角、阴影、内边距默认风格，业务卡片仅需传入内容即可
class BaseCard  extends StatelessWidget
{
  /// 卡片内容
  final Widget child;
  ///卡片宽度
  final double? width;
  ///卡片高度
  final double?height;
  ///卡片内边距
  final EdgeInsetsGeometry padding;
  ///卡片阴影
  final List<BoxShadow>? boxShadow;
  ///卡片外边距
  final EdgeInsetsGeometry margin;
  ///点击回调
  final VoidCallback? onTap;
  ///卡片背景色
  final Color backgroundColor;
  const BaseCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(20),
    this.boxShadow,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.backgroundColor = AppTheme.card,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}