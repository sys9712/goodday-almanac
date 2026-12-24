import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/models/user_settings.dart';
import 'package:goodday_almanac/theme/almanac_themes.dart';

void main() {
  test('supports exactly 6 themes via AlmanacTheme.byId', () {
    expect(AlmanacThemeId.values.length, 6);
    for (final id in AlmanacThemeId.values) {
      expect(AlmanacTheme.byId(id).id, id);
    }
  });

  test('defaults to paper theme, normal font, and 3s splash', () {
    const s = UserSettings();
    expect(s.themeId, AlmanacThemeId.paper);
    expect(s.fontScale, AlmanacFontScale.normal);
    expect(s.splashSeconds, 3);
  });

  test('clamps splashSeconds between 0 and 5 and ignores legacy profileMode', () {
    final s0 = UserSettings.fromJsonString(
      '{"profileMode":"elder","themeId":"celadon","fontScale":"large","splashSeconds":0}',
    );
    expect(s0.themeId, AlmanacThemeId.celadon);
    expect(s0.fontScale, AlmanacFontScale.large);
    expect(s0.splashSeconds, 0);

    final sHigh = UserSettings.fromJsonString('{"splashSeconds":99}');
    expect(sHigh.splashSeconds, 5);

    final sLow = UserSettings.fromJsonString('{"splashSeconds":-2}');
    expect(sLow.splashSeconds, 0);
  });
}
