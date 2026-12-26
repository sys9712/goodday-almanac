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

/// 系統節日子分類開關定義
enum SystemCategory {
  nationalHoliday('national_holiday', '國定假日', true),
  makeupWork('makeup_work', '補班日', true),
  firstFifteenth('first_fifteenth', '初一十五', true),
  zuoya('zuoya', '做牙（初二十六）', false),
  solarTerm('solar_term', '二十四節氣', true),
  customBirthday('custom_birthday', '自訂生日紀念日', true),
  dailyMemo('daily_memo', '極簡手帳備忘', true);

  final String key;
  final String label;
  final bool defaultEnabled;
  const SystemCategory(this.key, this.label, this.defaultEnabled);
}

/// 使用者本機偏好（零後端，僅存 shared_preferences）
@immutable
class UserSettings {
  static const int defaultSplashSeconds = 3;
  static const int minSplashSeconds = 0;
  static const int maxSplashSeconds = 5;

  static const List<String> supportedRegions = ['TW', 'CN', 'HK', 'MY', 'SG'];
  static const Map<String, String> regionLabels = {
    'TW': '台灣',
    'CN': '中國大陸',
    'HK': '香港',
    'MY': '馬來西亞',
    'SG': '新加坡',
  };

  static Set<String> defaultEnabledFestivals() => {
        for (final c in FestivalCategory.values)
          if (c.defaultEnabled) c.key,
      };

  static Set<String> defaultEnabledSystemCategories() => {
        for (final c in SystemCategory.values)
          if (c.defaultEnabled) c.key,
      };

  final AlmanacThemeId themeId;
  final AlmanacFontScale fontScale;
  final int splashSeconds;
  final bool weekStartsOnMonday;
  final String selectedCityId;
  final String localeMode; // zh_TW | zh_CN | auto
  final String primaryRegion; // TW | CN | HK | MY | SG
  final Set<String> additionalRegions;
  final bool enableRemoteHolidaySync;
  final Set<String> enabledSystemCategories;
  final Set<String> enabledFestivalCategories;

  UserSettings({
    this.themeId = AlmanacThemeId.paper,
    this.fontScale = AlmanacFontScale.normal,
    this.splashSeconds = defaultSplashSeconds,
    this.weekStartsOnMonday = false,
    this.selectedCityId = 'taipei',
    this.localeMode = 'zh_TW',
    this.primaryRegion = 'TW',
    Set<String>? additionalRegions,
    this.enableRemoteHolidaySync = false,
    Set<String>? enabledSystemCategories,
    Set<String>? enabledFestivalCategories,
  })  : additionalRegions = additionalRegions ?? const <String>{},
        enabledSystemCategories =
            enabledSystemCategories ?? defaultEnabledSystemCategories(),
        enabledFestivalCategories =
            enabledFestivalCategories ?? defaultEnabledFestivals();

  UserSettings copyWith({
    AlmanacThemeId? themeId,
    AlmanacFontScale? fontScale,
    int? splashSeconds,
    bool? weekStartsOnMonday,
    String? selectedCityId,
    String? localeMode,
    String? primaryRegion,
    Set<String>? additionalRegions,
    bool? enableRemoteHolidaySync,
    Set<String>? enabledSystemCategories,
    Set<String>? enabledFestivalCategories,
  }) {
    return UserSettings(
      themeId: themeId ?? this.themeId,
      fontScale: fontScale ?? this.fontScale,
      splashSeconds: (splashSeconds ?? this.splashSeconds)
          .clamp(minSplashSeconds, maxSplashSeconds),
      weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
      selectedCityId: selectedCityId ?? this.selectedCityId,
      localeMode: localeMode ?? this.localeMode,
      primaryRegion: primaryRegion ?? this.primaryRegion,
      additionalRegions: additionalRegions ?? this.additionalRegions,
      enableRemoteHolidaySync:
          enableRemoteHolidaySync ?? this.enableRemoteHolidaySync,
      enabledSystemCategories:
          enabledSystemCategories ?? this.enabledSystemCategories,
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
        'localeMode': localeMode,
        'primaryRegion': primaryRegion,
        'additionalRegions': additionalRegions.toList()..sort(),
        'enableRemoteHolidaySync': enableRemoteHolidaySync,
        'enabledSystemCategories': enabledSystemCategories.toList()..sort(),
        'enabledFestivalCategories': enabledFestivalCategories.toList()..sort(),
      };

  String toJsonString() => jsonEncode(toJson());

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
      final rawSys = map['enabledSystemCategories'];
      final sysCats = rawSys is List
          ? rawSys.whereType<String>().toSet()
          : defaultEnabledSystemCategories();
      final rawAdd = map['additionalRegions'];
      final addRegs = rawAdd is List
          ? rawAdd
              .whereType<String>()
              .where(supportedRegions.contains)
              .toSet()
          : <String>{};
      final city = map['selectedCityId'];
      final locale = map['localeMode'];
      final region = map['primaryRegion'];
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
        localeMode:
            (locale == 'zh_CN' || locale == 'auto') ? locale as String : 'zh_TW',
        primaryRegion: region is String && supportedRegions.contains(region)
            ? region
            : 'TW',
        additionalRegions: addRegs,
        enableRemoteHolidaySync: map['enableRemoteHolidaySync'] == true,
        enabledSystemCategories: sysCats,
        enabledFestivalCategories: cats,
      );
    } catch (_) {
      return UserSettings();
    }
  }
}
