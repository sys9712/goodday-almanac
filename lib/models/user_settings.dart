import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../theme/almanac_themes.dart';

/// 跨世代雙預設模式
enum AlmanacProfileMode {
  modern,
  elder,
}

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
  final AlmanacProfileMode profileMode;
  final AlmanacThemeId themeId;
  final AlmanacFontScale fontScale;

  const UserSettings({
    this.profileMode = AlmanacProfileMode.modern,
    this.themeId = AlmanacThemeId.paper,
    this.fontScale = AlmanacFontScale.normal,
  });

  bool get isElderMode => profileMode == AlmanacProfileMode.elder;

  UserSettings copyWith({
    AlmanacProfileMode? profileMode,
    AlmanacThemeId? themeId,
    AlmanacFontScale? fontScale,
  }) {
    return UserSettings(
      profileMode: profileMode ?? this.profileMode,
      themeId: themeId ?? this.themeId,
      fontScale: fontScale ?? this.fontScale,
    );
  }

  /// 一鍵套用「現代模式」或「長輩模式」預設值
  UserSettings switchProfile(AlmanacProfileMode mode) {
    if (mode == AlmanacProfileMode.elder) {
      return const UserSettings(
        profileMode: AlmanacProfileMode.elder,
        themeId: AlmanacThemeId.highContrast,
        fontScale: AlmanacFontScale.large,
      );
    }
    return const UserSettings(
      profileMode: AlmanacProfileMode.modern,
      themeId: AlmanacThemeId.paper,
      fontScale: AlmanacFontScale.normal,
    );
  }

  Map<String, dynamic> toJson() => {
        'profileMode': profileMode.name,
        'themeId': themeId.name,
        'fontScale': fontScale.name,
      };

  String toJsonString() => jsonEncode(toJson());

  static UserSettings fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return const UserSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserSettings(
        profileMode: AlmanacProfileMode.values.firstWhere(
          (e) => e.name == map['profileMode'],
          orElse: () => AlmanacProfileMode.modern,
        ),
        themeId: AlmanacThemeId.values.firstWhere(
          (e) => e.name == map['themeId'],
          orElse: () => AlmanacThemeId.paper,
        ),
        fontScale: AlmanacFontScale.values.firstWhere(
          (e) => e.name == map['fontScale'],
          orElse: () => AlmanacFontScale.normal,
        ),
      );
    } catch (_) {
      return const UserSettings();
    }
  }
}
