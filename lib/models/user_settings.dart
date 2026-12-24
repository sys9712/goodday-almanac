import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../theme/almanac_themes.dart';

/// 三段字體縮放係數
enum AlmanacFontScale {
  normal(1.0, '標準'),
  large(1.22, '大字'),
  xlarge(1.4, '超大');

  final double factor;
  final String label;
  const AlmanacFontScale(this.factor, this.label);
}

/// 使用者本機偏好（零後端，僅存 shared_preferences）
@immutable
class UserSettings {
  static const int defaultSplashSeconds = 3;
  static const int minSplashSeconds = 0;
  static const int maxSplashSeconds = 5;

  final AlmanacThemeId themeId;
  final AlmanacFontScale fontScale;
  final int splashSeconds;
  final bool weekStartsOnMonday;

  const UserSettings({
    this.themeId = AlmanacThemeId.paper,
    this.fontScale = AlmanacFontScale.normal,
    this.splashSeconds = defaultSplashSeconds,
    this.weekStartsOnMonday = false,
  });

  UserSettings copyWith({
    AlmanacThemeId? themeId,
    AlmanacFontScale? fontScale,
    int? splashSeconds,
    bool? weekStartsOnMonday,
  }) {
    return UserSettings(
      themeId: themeId ?? this.themeId,
      fontScale: fontScale ?? this.fontScale,
      splashSeconds: (splashSeconds ?? this.splashSeconds)
          .clamp(minSplashSeconds, maxSplashSeconds),
      weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeId': themeId.name,
        'fontScale': fontScale.name,
        'splashSeconds': splashSeconds.clamp(minSplashSeconds, maxSplashSeconds),
        'weekStartsOnMonday': weekStartsOnMonday,
      };

  String toJsonString() => jsonEncode(toJson());

  /// 向下相容舊版資料（自動忽略已移除的 profileMode 欄位）
  static UserSettings fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return const UserSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final rawSplash = map['splashSeconds'];
      final splash = rawSplash is int
          ? rawSplash.clamp(minSplashSeconds, maxSplashSeconds)
          : defaultSplashSeconds;
      return UserSettings(
        themeId: AlmanacThemeId.values.firstWhere(
          (e) => e.name == map['themeId'],
          orElse: () => AlmanacThemeId.paper,
        ),
        fontScale: AlmanacFontScale.values.firstWhere(
          (e) => e.name == map['fontScale'],
          orElse: () => AlmanacFontScale.normal,
        ),
        splashSeconds: splash,
        weekStartsOnMonday: map['weekStartsOnMonday'] == true,
      );
    } catch (_) {
      return const UserSettings();
    }
  }
}
