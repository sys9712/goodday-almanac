import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/models/user_settings.dart';
import 'package:goodday_almanac/theme/almanac_themes.dart';

void main() {
  test('supports exactly 12 themes (8 light + 4 dark), all 4-character names', () {
    expect(AlmanacThemeId.values.length, 12);
    expect(AlmanacTheme.lightIds.length, 8);
    expect(AlmanacTheme.darkIds.length, 4);
    for (final id in AlmanacTheme.lightIds) {
      final theme = AlmanacTheme.byId(id);
      expect(theme.isDark, isFalse);
      expect(theme.displayName.length, 4, reason: '${theme.displayName} must be 4 chars');
    }
    for (final id in AlmanacTheme.darkIds) {
      final theme = AlmanacTheme.byId(id);
      expect(theme.isDark, isTrue);
      expect(theme.displayName.length, 4, reason: '${theme.displayName} must be 4 chars');
    }
    // 雲霧玻璃不透明度須高於 85%，避免與底層內容混色
    expect(AlmanacTheme.glass.surface.a, greaterThanOrEqualTo(0.85));
  });

  test('defaults to paper theme, normal font, 3s splash, and Sunday start', () {
    final s = UserSettings();
    expect(s.themeId, AlmanacThemeId.paper);
    expect(s.fontScale, AlmanacFontScale.normal);
    expect(s.splashSeconds, 3);
    expect(s.weekStartsOnMonday, isFalse);
    expect(
      s.enabledFestivalCategories,
      containsAll(['buddhism', 'taoism', 'folk']),
    );
    expect(s.enabledFestivalCategories.contains('islam'), isFalse);
  });

  test('serializes weekStartsOnMonday, clamps splashSeconds, ignores profileMode', () {
    final s0 = UserSettings.fromJsonString(
      '{"profileMode":"elder","themeId":"sakura","fontScale":"large","splashSeconds":0,"weekStartsOnMonday":true}',
    );
    expect(s0.themeId, AlmanacThemeId.sakura);
    expect(s0.fontScale, AlmanacFontScale.large);
    expect(s0.splashSeconds, 0);
    expect(s0.weekStartsOnMonday, isTrue);

    final roundTrip = UserSettings.fromJsonString(
      s0.copyWith(
        localeMode: 'zh_CN',
        primaryRegion: 'SG',
        additionalRegions: {'TW', 'HK'},
      ).toJsonString(),
    );
    expect(roundTrip.weekStartsOnMonday, isTrue);
    expect(roundTrip.themeId, AlmanacThemeId.sakura);
    expect(roundTrip.localeMode, 'zh_CN');
    expect(roundTrip.primaryRegion, 'SG');
    expect(roundTrip.additionalRegions, {'TW', 'HK'});
    expect(roundTrip.enabledSystemCategories, contains('national_holiday'));

    final sHigh = UserSettings.fromJsonString('{"splashSeconds":99}');
    expect(sHigh.splashSeconds, 5);

    final sLow = UserSettings.fromJsonString('{"splashSeconds":-2}');
    expect(sLow.splashSeconds, 0);
  });
}
