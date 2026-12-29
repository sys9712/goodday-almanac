import 'package:material_ui/material_ui.dart';

import '../core/variable_festival_calc.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';
import 'widgets/almanac_card.dart';
import 'widgets/section_header.dart';

/// 獨立「設定」分頁（由底部工作列直接切換）
class SettingsPage extends StatelessWidget {
  final UserSettings settings;
  final ValueChanged<UserSettings> onSettingsChanged;

  const SettingsPage({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  Widget _sectionCard(BuildContext context, {required Widget child}) =>
      AlmanacCard(child: child);

  Color _systemCategoryColor(AlmanacTheme t, SystemCategory cat) {
    return switch (cat) {
      SystemCategory.nationalHoliday => t.holidayColor,
      SystemCategory.makeupWork => t.makeupColor,
      SystemCategory.firstFifteenth => t.accent,
      SystemCategory.zuoya => t.yiColor,
      SystemCategory.solarTerm => t.solarTermColor,
      SystemCategory.customBirthday => t.customColor,
      SystemCategory.dailyMemo => t.saturdayColor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '主題（十二種任選）',
                subtitle: '8 款亮色 + 4 款暗色，各具獨立六日與分類色系',
                icon: Icons.palette_outlined,
                color: t.accent,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AlmanacTheme.lightIds.map((id) {
                  final theme = AlmanacTheme.byId(id);
                  final selected = settings.themeId == id;
                  return _SettingChip(
                    label: theme.displayName,
                    swatch: theme.accent,
                    secondarySwatch: theme.saturdayColor,
                    selected: selected,
                    accentColor: theme.accent,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(themeId: id),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Divider(color: t.border, thickness: t.borderWidth),
              const SizedBox(height: 10),
              SectionHeader(
                title: '暗色主題',
                color: t.headingColor,
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(AlmanacTheme.darkIds.length, (i) {
                  final id = AlmanacTheme.darkIds[i];
                  final theme = AlmanacTheme.byId(id);
                  final selected = settings.themeId == id;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: i == 0 ? 0 : 4,
                        right: i == AlmanacTheme.darkIds.length - 1 ? 0 : 4,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => onSettingsChanged(
                          settings.copyWith(themeId: id),
                        ),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? theme.accent : theme.background,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected ? theme.headingColor : theme.border,
                              width: selected ? 1.5 : 0.9,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AlmanacTheme.contrastOn(theme.accent)
                                        : theme.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AlmanacTheme.contrastOn(theme.accent)
                                            .withValues(alpha: 0.8)
                                        : theme.saturdayColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    theme.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? AlmanacTheme.contrastOn(theme.accent)
                                          : theme.textPrimary,
                                      fontSize: 11.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '萬年曆每週開始日',
                icon: Icons.calendar_view_week_outlined,
                color: t.saturdayColor,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SettingChip(
                    label: '週日開始（預設）',
                    selected: !settings.weekStartsOnMonday,
                    accentColor: t.saturdayColor,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(weekStartsOnMonday: false),
                    ),
                  ),
                  _SettingChip(
                    label: '週一開始',
                    selected: settings.weekStartsOnMonday,
                    accentColor: t.saturdayColor,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(weekStartsOnMonday: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '字體大小',
                icon: Icons.format_size_outlined,
                color: t.saturdayColor,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AlmanacFontScale.values.map((scale) {
                  return _SettingChip(
                    label: scale.label,
                    selected: settings.fontScale == scale,
                    accentColor: t.saturdayColor,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(fontScale: scale),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '開機畫面停留秒數',
                subtitle: '設為 0 秒下次開啟直接進入主頁',
                icon: Icons.timer_outlined,
                color: t.customColor,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [0, 1, 2, 3, 5].map((sec) {
                  return _SettingChip(
                    label: sec == 0 ? '0 秒（關閉）' : '$sec 秒',
                    selected: settings.splashSeconds == sec,
                    accentColor: t.customColor,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(splashSeconds: sec),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '語系設定',
                icon: Icons.translate_outlined,
                color: t.solarTermColor,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  ('zh_TW', '繁體中文（預設）'),
                  ('zh_CN', '简体中文'),
                  ('auto', '跟隨系統'),
                ].map((pair) {
                  return _SettingChip(
                    label: pair.$2,
                    selected: settings.localeMode == pair.$1,
                    accentColor: t.solarTermColor,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(localeMode: pair.$1),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '假日主要區域',
                icon: Icons.public_outlined,
                color: t.holidayColor,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: UserSettings.supportedRegions.map((r) {
                  return _SettingChip(
                    label: UserSettings.regionLabels[r] ?? r,
                    selected: settings.primaryRegion == r,
                    accentColor: t.holidayColor,
                    onTap: () => onSettingsChanged(
                      settings.copyWith(primaryRegion: r),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                '附加顯示區域（可多選）',
                style: tt.bodySmall?.copyWith(
                  color: t.headingColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: UserSettings.supportedRegions
                    .where((r) => r != settings.primaryRegion)
                    .map((r) {
                  final on = settings.additionalRegions.contains(r);
                  return _SettingChip(
                    label: UserSettings.regionLabels[r] ?? r,
                    selected: on,
                    accentColor: t.makeupColor,
                    onTap: () {
                      final next = Set<String>.from(settings.additionalRegions);
                      if (on) {
                        next.remove(r);
                      } else {
                        next.add(r);
                      }
                      onSettingsChanged(
                        settings.copyWith(additionalRegions: next),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '日曆子分類開關',
                subtitle: '色點與萬年曆顯示標記相互對應',
                icon: Icons.layers_outlined,
                color: t.headingColor,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SystemCategory.values.map((cat) {
                  final on = settings.enabledSystemCategories.contains(cat.key);
                  final catColor = _systemCategoryColor(t, cat);
                  return _SettingChip(
                    label: cat.label,
                    swatch: catColor,
                    accentColor: catColor,
                    selected: on,
                    onTap: () {
                      final next =
                          Set<String>.from(settings.enabledSystemCategories);
                      if (on) {
                        next.remove(cat.key);
                      } else {
                        next.add(cat.key);
                      }
                      onSettingsChanged(
                        settings.copyWith(enabledSystemCategories: next),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '節慶與信仰顯示',
                subtitle: '僅作為文化與日期參考標記，可依需求自由開關。',
                icon: Icons.auto_awesome_outlined,
                color: t.festivalColor,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () => onSettingsChanged(
                        settings.copyWith(
                          enabledFestivalCategories:
                              FestivalCategory.values.map((e) => e.key).toSet(),
                        ),
                      ),
                      child: const Text('全開'),
                    ),
                    TextButton(
                      onPressed: () => onSettingsChanged(
                        settings.copyWith(enabledFestivalCategories: <String>{}),
                      ),
                      child: const Text('全關'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FestivalCategory.values.map((cat) {
                  final on = settings.enabledFestivalCategories.contains(cat.key);
                  return _SettingChip(
                    label: cat.label,
                    accentColor: t.festivalColor,
                    selected: on,
                    onTap: () {
                      final next = Set<String>.from(
                        settings.enabledFestivalCategories,
                      );
                      if (on) {
                        next.remove(cat.key);
                      } else {
                        next.add(cat.key);
                      }
                      onSettingsChanged(
                        settings.copyWith(enabledFestivalCategories: next),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionCard(
          context,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/icons/app_icon_192.png',
                  width: 48,
                  height: 48,
                  semanticLabel: '看好日圖示',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('看好日 GoodDay Almanac', style: tt.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '版本 1.0.0 · 離線優先 · 零後端 · 無廣告無命理',
                      style: tt.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '支援 1900–2100 年公農曆查詢，設定僅存於本機。',
                      style: tt.bodySmall?.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingChip extends StatelessWidget {
  final String label;
  final Color? swatch;
  final Color? secondarySwatch;
  final Color? accentColor;
  final bool selected;
  final VoidCallback onTap;

  const _SettingChip({
    required this.label,
    this.swatch,
    this.secondarySwatch,
    this.accentColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final c = accentColor ?? t.accent;
    final onSelected = AlmanacTheme.contrastOn(c);
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? c
              : c.withValues(alpha: t.isDark ? 0.1 : 0.05),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? c
                : c.withValues(alpha: t.isDark ? 0.42 : 0.3),
            width: t.borderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (swatch != null) ...[
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: selected ? onSelected : swatch,
                  shape: BoxShape.circle,
                ),
              ),
              if (secondarySwatch != null) ...[
                const SizedBox(width: 2),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: selected
                        ? onSelected.withValues(alpha: 0.78)
                        : secondarySwatch,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? onSelected : t.textPrimary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

