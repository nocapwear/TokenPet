import 'package:flutter/material.dart';

class AppTextStyle {
  /// 标题样式（对应你要的 fontSize:22 全局统一）
  static const TextStyle title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    // 以后改字号、字体、颜色只改这里，全项目自动同步
    // fontSize: 24,
    // fontFamily: "自定义字体名",
    // color: Color(0xFF333333),
  );

  /// 大号数值样式
  static const TextStyle bigNumber = TextStyle(
    fontSize: 46,
    fontWeight: FontWeight.bold,
  );

  /// 金额绿色样式
  static const TextStyle moneyGreen = TextStyle(
    fontSize: 36,
    color: Colors.green,
    fontWeight: FontWeight.bold,
  );
}