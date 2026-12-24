import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_settings.dart';

/// 本機偏好安全讀寫（無痕或受限環境自動退回預設值）
class SettingsStore {
  static const _settingsKey = 'almanac_user_settings_v2';

  static Future<UserSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return UserSettings.fromJsonString(prefs.getString(_settingsKey));
    } catch (_) {
      return const UserSettings();
    }
  }

  static Future<void> save(UserSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsKey, settings.toJsonString());
    } catch (_) {
      // 無痕模式或儲存空間受限時靜默降級，不阻斷核心曆法功能
    }
  }
}
