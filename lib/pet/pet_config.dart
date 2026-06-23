import 'package:shared_preferences/shared_preferences.dart';

/// 桌宠窗口配置持久化
class PetConfig {
  static const _kX = 'pet_x';
  static const _kY = 'pet_y';

  final SharedPreferences _prefs;

  PetConfig._(this._prefs);

  static Future<PetConfig> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PetConfig._(prefs);
  }

  /// 是否有保存的位置
  bool get hasPosition => _prefs.containsKey(_kX) && _prefs.containsKey(_kY);

  /// 读取保存的 X 坐标
  double? get x => _prefs.getDouble(_kX);

  /// 读取保存的 Y 坐标
  double? get y => _prefs.getDouble(_kY);

  /// 保存窗口位置
  Future<void> savePosition(double x, double y) async {
    await _prefs.setDouble(_kX, x);
    await _prefs.setDouble(_kY, y);
  }

  /// 重置位置（删除保存）
  Future<void> resetPosition() async {
    await _prefs.remove(_kX);
    await _prefs.remove(_kY);
  }
}
