import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/variable_festival_calc.dart';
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

  static Set<String> defaultEnabledFestivals() => {
        for (final c in FestivalCategory.values)
          if (c.defaultEnabled) c.key,
      };

  final AlmanacThemeId themeId;
  final AlmanacFontScale fontScale;
  final int splashSeconds;
  final bool weekStartsOnMonday;
  final String selectedCityId;
  final Set<String> enabledFestivalCategories;

  UserSettings({
    this.themeId = AlmanacThemeId.paper,
    this.fontScale = AlmanacFontScale.normal,
    this.splashSeconds = defaultSplashSeconds,
    this.weekStartsOnMonday = false,
    this.selectedCityId = 'taipei',
    Set<String>? enabledFestivalCategories,
  }) : enabledFestivalCategories =
            enabledFestivalCategories ?? defaultEnabledFestivals();

  UserSettings copyWith({
    AlmanacThemeId? themeId,
    AlmanacFontScale? fontScale,
    int? splashSeconds,
    bool? weekStartsOnMonday,
    String? selectedCityId,
    Set<String>? enabledFestivalCategories,
  }) {
    return UserSettings(
      themeId: themeId ?? this.themeId,
      fontScale: fontScale ?? this.fontScale,
      splashSeconds: (splashSeconds ?? this.splashSeconds)
          .clamp(minSplashSeconds, maxSplashSeconds),
      weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
      selectedCityId: selectedCityId ?? this.selectedCityId,
      enabledFestivalCategories:
          enabledFestivalCategories ?? this.enabledFestivalCategories,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeId': themeId.name,
        'fontScale': fontScale.name,
        'splashSeconds': splashSeconds.clamp(minSplashSeconds, maxSplashSeconds),
        'weekStartsOnMonday': weekStartsOnMonday,
        'selectedCityId': selectedCityId,
        'enabledFestivalCategories': enabledFestivalCategories.toList()..sort(),
      };

  String toJsonString() => jsonEncode(toJson());

  /// 向下相容舊版資料（自動忽略已移除的 profileMode 欄位）
  static UserSettings fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return UserSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final rawSplash = map['splashSeconds'];
      final splash = rawSplash is int
          ? rawSplash.clamp(minSplashSeconds, maxSplashSeconds)
          : defaultSplashSeconds;
      final rawCats = map['enabledFestivalCategories'];
      final cats = rawCats is List
          ? rawCats.whereType<String>().toSet()
          : defaultEnabledFestivals();
      final city = map['selectedCityId'];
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
        selectedCityId: city is String && city.isNotEmpty ? city : 'taipei',
        enabledFestivalCategories: cats,
      );
    } catch (_) {
      return UserSettings();
    }
  }
}
