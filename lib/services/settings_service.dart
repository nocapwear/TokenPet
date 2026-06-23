import 'package:shared_preferences/shared_preferences.dart';

/// 本地设置持久化（SharedPreferences）
class SettingsService {
  static const _kBaseUrl = 'base_url';
  static const _kApiKey = 'api_key';
  static const _kBudget = 'daily_budget';
  static const _kRefreshInterval = 'refresh_interval';
  static const _kThemeMode = 'theme_mode';
  static const _kPetEnabled = 'pet_enabled';
  static const _kAutoStart = 'auto_start';

  final SharedPreferences _prefs;

  SettingsService._(this._prefs);

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService._(prefs);
  }

  // ---- 读取 ----
  String get baseUrl => _prefs.getString(_kBaseUrl) ?? 'http://127.0.0.1:8000';
  String get apiKey => _prefs.getString(_kApiKey) ?? '';
  double get dailyBudget => double.tryParse(_prefs.getString(_kBudget) ?? '5.0') ?? 5.0;
  int get refreshInterval => _prefs.getInt(_kRefreshInterval) ?? 3;
  int get themeMode => _prefs.getInt(_kThemeMode) ?? 0;
  bool get petEnabled => _prefs.getBool(_kPetEnabled) ?? false;
  bool get autoStart => _prefs.getBool(_kAutoStart) ?? false;

  // ---- 写入 ----
  Future<void> setBaseUrl(String v) => _prefs.setString(_kBaseUrl, v);
  Future<void> setApiKey(String v) => _prefs.setString(_kApiKey, v);
  Future<void> setDailyBudget(double v) => _prefs.setString(_kBudget, v.toStringAsFixed(2));
  Future<void> setRefreshInterval(int v) => _prefs.setInt(_kRefreshInterval, v);
  Future<void> setThemeMode(int v) => _prefs.setInt(_kThemeMode, v);
  Future<void> setPetEnabled(bool v) => _prefs.setBool(_kPetEnabled, v);
  Future<void> setAutoStart(bool v) => _prefs.setBool(_kAutoStart, v);
}
