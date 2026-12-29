import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:goodday_almanac/theme/almanac_themes.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color fg, Color bg) {
  double lum(Color c) {
    double ch(double v) =>
        v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final l1 = lum(fg);
  final l2 = lum(bg);
  final bright = math.max(l1, l2);
  final dark = math.min(l1, l2);
  return (bright + 0.05) / (dark + 0.05);
}

void main() {
  test('all 12 themes distinguish Saturday vs Sunday and pass contrast >= 4.5', () {
    for (final id in AlmanacThemeId.values) {
      final t = AlmanacTheme.byId(id);
      expect(t.saturdayColor, isNot(equals(t.sundayColor)),
          reason: '${t.displayName} must distinguish Saturday and Sunday');

      // Effective opaque card surface (composite glass over background)
      final bg = t.surface.a < 1.0
          ? Color.alphaBlend(t.surface, t.background)
          : t.surface;

      final checks = <String, Color>{
        'textPrimary': t.textPrimary,
        'textSecondary': t.textSecondary,
        'headingColor': t.headingColor,
        'accent': t.accent,
        'yiColor': t.yiColor,
        'jiColor': t.jiColor,
        'saturdayColor': t.saturdayColor,
        'sundayColor': t.sundayColor,
        'holidayColor': t.holidayColor,
        'makeupColor': t.makeupColor,
        'solarTermColor': t.solarTermColor,
        'festivalColor': t.festivalColor,
        'customColor': t.customColor,
      };

      checks.forEach((name, fg) {
        final ratio = _contrastRatio(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${t.displayName}.$name contrast $ratio < 4.5',
        );
      });

      final td = t.toThemeData();
      expect(
        _contrastRatio(td.colorScheme.onPrimary, td.colorScheme.primary),
        greaterThanOrEqualTo(4.5),
        reason: '${t.displayName} onPrimary vs primary contrast < 4.5',
      );
      expect(
        _contrastRatio(td.colorScheme.onSecondary, td.colorScheme.secondary),
        greaterThanOrEqualTo(4.5),
        reason: '${t.displayName} onSecondary vs secondary contrast < 4.5',
      );
      expect(
        _contrastRatio(td.colorScheme.onError, td.colorScheme.error),
        greaterThanOrEqualTo(4.5),
        reason: '${t.displayName} onError vs error contrast < 4.5',
      );

      for (final entry in {
        'accent': t.accent,
        'saturdayColor': t.saturdayColor,
        'holidayColor': t.holidayColor,
        'makeupColor': t.makeupColor,
        'solarTermColor': t.solarTermColor,
        'festivalColor': t.festivalColor,
        'customColor': t.customColor,
        'headingColor': t.headingColor,
      }.entries) {
        final onFg = AlmanacTheme.contrastOn(entry.value);
        final ratio = _contrastRatio(onFg, entry.value);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason:
              '${t.displayName} contrastOn(${entry.key}) ratio $ratio < 4.5',
        );
      }
    }
  });
}
