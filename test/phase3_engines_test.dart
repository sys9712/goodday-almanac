import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/core/era_converter.dart';
import 'package:goodday_almanac/core/sun_times_calc.dart';
import 'package:goodday_almanac/models/user_settings.dart';

void main() {
  test('SunTimesCalc computes reasonable Taipei sunrise/sunset for winter and summer solstice', () {
    final winter = SunTimesCalc.compute(DateTime(2026, 12, 22), CityCoord.taipei);
    final summer = SunTimesCalc.compute(DateTime(2026, 6, 21), CityCoord.taipei);
    expect(winter.sunrise.startsWith('06:'), isTrue);
    expect(winter.sunset.startsWith('17:'), isTrue);
    expect(summer.sunrise.startsWith('05:'), isTrue);
    expect(summer.sunset.startsWith('18:'), isTrue);
    expect(winter.morningGolden, contains('–'));
    expect(winter.eveningGolden, contains('–'));
  });

  test('SunTimesCalc returns tide hints and seasonal notes', () {
    expect(SunTimesCalc.tideHint(15), contains('大潮'));
    expect(SunTimesCalc.tideHint(7), contains('小潮'));
    expect(SunTimesCalc.tideHint(11), contains('中潮'));
    expect(SunTimesCalc.seasonalNote('冬至', 11), contains('湯圓'));
    expect(SunTimesCalc.seasonalNote(null, 4), contains('夏季'));
  });

  test('EraConverter converts Solar, ROC, and GanZhi accurately', () {
    final y2026 = EraConverter.fromSolarYear(2026);
    expect(y2026.rocText, '民國 115 年');
    expect(y2026.ganZhiYear, '丙午年');
    expect(y2026.zodiac, '馬');

    expect(EraConverter.fromSolarYear(1912).rocText, '民國 1 年');
    expect(EraConverter.fromSolarYear(1911).rocText, '民國前 1 年');
    expect(EraConverter.fromRocYear(115).solarYear, 2026);

    final hits = EraConverter.findByGanZhi('丙午');
    expect(hits.map((e) => e.solarYear), containsAll([1906, 1966, 2026, 2086]));
  });

  test('UserSettings persists selectedCityId with taipei default', () {
    final def = UserSettings();
    expect(def.selectedCityId, 'taipei');
    final custom = def.copyWith(selectedCityId: 'singapore');
    final restored = UserSettings.fromJsonString(custom.toJsonString());
    expect(restored.selectedCityId, 'singapore');
  });
}
