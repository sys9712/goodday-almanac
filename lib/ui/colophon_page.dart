import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/almanac_engine.dart';
import '../core/calligraphy_colophon_time.dart';
import '../core/colophon_generator.dart';
import '../models/day_almanac.dart';
import '../theme/almanac_themes.dart';
import 'widgets/section_header.dart';
import 'widgets/vertical_colophon_preview.dart';

/// 獨立頁面：書畫落款日期產生器（依 Google Drive「落款」資料表設計）
class ColophonPage extends StatefulWidget {
  final DayAlmanac initialDay;
  final ValueChanged<DateTime>? onDateSelected;

  const ColophonPage({
    super.key,
    required this.initialDay,
    this.onDateSelected,
  });

  @override
  State<ColophonPage> createState() => _ColophonPageState();
}

class _ColophonPageState extends State<ColophonPage> {
  static const _prefsKey = 'colophon_prefs_v1';
  static const _verbs = ['無', '書', '題', '畫', '寫', '錄', '作', '誌', '敬書'];

  ColophonTimeData? _data;
  String? _loadError;
  late DayAlmanac _day;
  late int _daysInMonth;

  ColophonStyle _style = ColophonStyle.classic;
  DayDisplayMode _dayMode = DayDisplayMode.sanHuan;
  String? _selectedMonthAlias;
  String? _selectedDayAlias;
  bool _includeSuiCi = true;
  bool _includeYearChar = false;
  bool _includeSolarTerm = false;
  String _selectedVerb = '書';
  bool _verticalPreview = false;
  int _maxCharsPerColumn = 8;
  final _authorCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _day = widget.initialDay;
    _daysInMonth = AlmanacEngine.daysInLunarMonth(
      _day.lunarYear,
      _day.lunarMonth,
      isLeapMonth: _day.isLeapMonth,
    );
    _initDataAndPrefs();
  }

  @override
  void dispose() {
    _authorCtrl.dispose();
    super.dispose();
  }

  Future<void> _initDataAndPrefs() async {
    try {
      final loaded = await ColophonTimeData.loadFromAssets();
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      Map<String, dynamic>? saved;
      if (raw != null && raw.isNotEmpty) {
        try {
          saved = jsonDecode(raw) as Map<String, dynamic>;
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _data = loaded;
        if (saved != null) {
          final styleIdx = saved['style'] as int?;
          if (styleIdx != null &&
              styleIdx >= 0 &&
              styleIdx < ColophonStyle.values.length) {
            _style = ColophonStyle.values[styleIdx];
          }
          final dayIdx = saved['dayMode'] as int?;
          if (dayIdx != null &&
              dayIdx >= 0 &&
              dayIdx < DayDisplayMode.values.length) {
            _dayMode = DayDisplayMode.values[dayIdx];
          }
          _includeSuiCi = saved['includeSuiCi'] as bool? ?? _includeSuiCi;
          _includeYearChar =
              saved['includeYearChar'] as bool? ?? _includeYearChar;
          _includeSolarTerm =
              saved['includeSolarTerm'] as bool? ?? _includeSolarTerm;
          final verb = saved['verb'] as String?;
          if (verb != null && _verbs.contains(verb)) {
            _selectedVerb = verb;
          }
          _verticalPreview =
              saved['verticalPreview'] as bool? ?? _verticalPreview;
          final cols = saved['maxCharsPerColumn'] as int?;
          if (cols != null) _maxCharsPerColumn = cols.clamp(4, 12);
          final author = saved['author'] as String?;
          if (author != null) _authorCtrl.text = author;
        }
        _selectedMonthAlias = loaded.getMonth(_day.lunarMonth)?.seasonOrder;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = '落款資料載入失敗：$e');
    }
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        'style': _style.index,
        'dayMode': _dayMode.index,
        'includeSuiCi': _includeSuiCi,
        'includeYearChar': _includeYearChar,
        'includeSolarTerm': _includeSolarTerm,
        'verb': _selectedVerb,
        'verticalPreview': _verticalPreview,
        'maxCharsPerColumn': _maxCharsPerColumn,
        'author': _authorCtrl.text.trim(),
      }),
    );
  }

  void _changeDate(DateTime next) {
    if (next.year < AlmanacEngine.minYear ||
        next.year > AlmanacEngine.maxYear) {
      return;
    }
    final nextDay = AlmanacEngine.getDay(next);
    final nextDaysInMonth = AlmanacEngine.daysInLunarMonth(
      nextDay.lunarYear,
      nextDay.lunarMonth,
      isLeapMonth: nextDay.isLeapMonth,
    );
    final data = _data;
    setState(() {
      final monthChanged = nextDay.lunarMonth != _day.lunarMonth;
      _day = nextDay;
      _daysInMonth = nextDaysInMonth;
      if (monthChanged && data != null) {
        _selectedMonthAlias = data.getMonth(nextDay.lunarMonth)?.seasonOrder;
      }
      _selectedDayAlias = null;
    });
    widget.onDateSelected?.call(nextDay.solarDate);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.solarDate,
      firstDate: DateTime(AlmanacEngine.minYear, 1, 1),
      lastDate: DateTime(AlmanacEngine.maxYear, 12, 31),
      helpText: '選擇落款日期',
    );
    if (picked != null) {
      _changeDate(picked);
    }
  }

  Future<void> _copyText(String text, {String? label}) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(
      SnackBar(
        content: Text(label ?? '已複製落款：$text'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _card({required Widget child, EdgeInsetsGeometry? padding}) {
    final t = context.almanacTheme;
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.border),
      ),
      child: child,
    );
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('書畫落款產生器'),
        centerTitle: false,
      ),
      body: _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_loadError!, style: tt.bodyMedium),
              ),
            )
          : _data == null
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(context, _data!, t, tt),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ColophonTimeData data,
    AlmanacTheme t,
    TextTheme tt,
  ) {
    final monthEntry = data.getMonth(_day.lunarMonth);
    final seasonEntry = data.getSeason(_day.lunarMonth);
    final phaseAliases = data.getLunarPhaseAliases(
      _day.lunarDay,
      daysInMonth: _daysInMonth,
    );
    final festivalAliases = data.getSpecialDateAliases(
      _day.lunarMonth,
      _day.lunarDay,
      daysInMonth: _daysInMonth,
    );

    final options = ColophonOptions(
      lunarYearGanzhiIndex: data.getGanzhiIndex(_day.yearGanZhi),
      lunarMonth: _day.lunarMonth,
      lunarDay: _day.lunarDay,
      daysInMonth: _daysInMonth,
      isLeapMonth: _day.isLeapMonth,
      dayGanZhi: _day.dayGanZhi,
      solarTerm: _day.solarTerm,
      style: _style,
      dayMode: _dayMode,
      selectedMonthAlias: _selectedMonthAlias,
      selectedDayAlias: _selectedDayAlias,
      includeSuiCi: _includeSuiCi,
      includeYearChar: _includeYearChar,
      includeSolarTerm: _includeSolarTerm,
      verb: _selectedVerb == '無' ? null : _selectedVerb,
      author: _authorCtrl.text.trim().isEmpty ? null : _authorCtrl.text.trim(),
    );

    final generator = ColophonGenerator(data);
    final result = generator.generate(options);
    final variants = generator.buildVariants(options);

    final showPhaseChips =
        _dayMode == DayDisplayMode.lunarPhase && phaseAliases.length > 1;
    final showFestivalChips = (_style == ColophonStyle.festival ||
            _dayMode == DayDisplayMode.festival) &&
        festivalAliases.length > 1;

    final aliasGroups = <(String, List<String>)>[
      if (monthEntry != null)
        (
          '基本・月建・十二律',
          [
            monthEntry.name,
            monthEntry.seasonOrder,
            monthEntry.yuejian,
            if (monthEntry.twelvePitch != null) monthEntry.twelvePitch!,
          ],
        ),
      if (seasonEntry != null && seasonEntry.aliases.isNotEmpty)
        ('季節別稱（${seasonEntry.name}）', seasonEntry.aliases),
      if (monthEntry != null && monthEntry.aliases.isNotEmpty)
        ('月份雅稱', monthEntry.aliases),
    ];

    final sealChar =
        _authorCtrl.text.trim().isNotEmpty ? _authorCtrl.text.trim() : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // 1. 日期選擇列
        _card(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              IconButton(
                tooltip: '前一天',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeDate(
                  _day.solarDate.subtract(const Duration(days: 1)),
                ),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _pickDate,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _day.solarDateText,
                              style: tt.titleSmall?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: t.textSecondary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_day.lunarDateText}・${_day.yearGanZhi} ${_day.dayGanZhi}・${_daysInMonth == 30 ? '大月' : '小月'}',
                          style: tt.bodySmall?.copyWith(color: t.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!_isToday(_day.solarDate))
                TextButton(
                  onPressed: () => _changeDate(DateTime.now()),
                  child: const Text('今天'),
                ),
              IconButton(
                tooltip: '後一天',
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _changeDate(
                  _day.solarDate.add(const Duration(days: 1)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. 即時預覽卡片
        _card(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 6,
                    children: [
                      if (_day.solarTerm != null && _day.solarTerm!.isNotEmpty)
                        _Badge(text: '節氣：${_day.solarTerm}', color: t.yiColor),
                      if (festivalAliases.isNotEmpty)
                        _Badge(text: festivalAliases.first, color: t.accent),
                      if (phaseAliases.isNotEmpty)
                        _Badge(
                          text: '月相：${phaseAliases.first}',
                          color: t.textSecondary,
                        ),
                    ],
                  ),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    segments: const [
                      ButtonSegment(value: false, label: Text('橫排')),
                      ButtonSegment(value: true, label: Text('直排')),
                    ],
                    selected: {_verticalPreview},
                    onSelectionChanged: (s) {
                      setState(() => _verticalPreview = s.first);
                      _savePrefs();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 112),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: t.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: _verticalPreview
                    ? VerticalColophonPreview(
                        text: result,
                        maxCharsPerColumn: _maxCharsPerColumn,
                        sealChar: sealChar,
                      )
                    : SelectableText(
                        result,
                        style: tt.headlineSmall?.copyWith(
                          letterSpacing: 3,
                          fontWeight: FontWeight.w600,
                          color: t.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
              ),
              if (_verticalPreview) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '直排每欄字數：$_maxCharsPerColumn',
                      style: tt.bodySmall?.copyWith(color: t.textSecondary),
                    ),
                    Expanded(
                      child: Slider(
                        value: _maxCharsPerColumn.toDouble(),
                        min: 4,
                        max: 12,
                        divisions: 8,
                        label: '$_maxCharsPerColumn',
                        onChanged: (v) {
                          setState(() => _maxCharsPerColumn = v.round());
                          _savePrefs();
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () => _copyText(result),
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('複製落款'),
                  ),
                  if (variants.length > 1)
                    OutlinedButton.icon(
                      onPressed: () => _copyText(
                        variants.map((v) => '${v.label}：${v.text}').join('\n'),
                        label: '已複製全部 ${variants.length} 種落款組合',
                      ),
                      icon: const Icon(Icons.library_books_outlined, size: 18),
                      label: Text('複製全部（${variants.length}）'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. 落款風格與日期記法
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '落款風格',
                icon: Icons.style_outlined,
                color: t.headingColor,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ColophonStyle.values.map((s) {
                  return ChoiceChip(
                    label: Text(s.label),
                    selected: _style == s,
                    onSelected: (_) {
                      setState(() {
                        _style = s;
                        if (s == ColophonStyle.concise) {
                          _dayMode = DayDisplayMode.none;
                        } else if (s == ColophonStyle.festival) {
                          _dayMode = DayDisplayMode.festival;
                        } else if (_dayMode == DayDisplayMode.none) {
                          _dayMode = DayDisplayMode.sanHuan;
                        }
                      });
                      _savePrefs();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SectionHeader(
                title: '日期記法',
                icon: Icons.event_note_outlined,
                color: t.saturdayColor,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: DayDisplayMode.values.map((m) {
                  return ChoiceChip(
                    label: Text(m.label),
                    selected: _dayMode == m,
                    onSelected: (_) {
                      setState(() {
                        _dayMode = m;
                        _selectedDayAlias = null;
                        if (m != DayDisplayMode.none &&
                            _style == ColophonStyle.concise) {
                          _style = ColophonStyle.classic;
                        }
                      });
                      _savePrefs();
                    },
                  );
                }).toList(),
              ),
              if (showPhaseChips) ...[
                const SizedBox(height: 14),
                Text(
                  '選擇月相別稱',
                  style: tt.labelLarge?.copyWith(color: t.saturdayColor),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: phaseAliases.map((a) {
                    final selected = (_selectedDayAlias ?? phaseAliases.first) == a;
                    return ChoiceChip(
                      label: Text(a),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedDayAlias = a),
                    );
                  }).toList(),
                ),
              ],
              if (showFestivalChips) ...[
                const SizedBox(height: 14),
                Text(
                  '選擇節日別稱',
                  style: tt.labelLarge?.copyWith(color: t.festivalColor),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: festivalAliases.map((a) {
                    final selected =
                        (_selectedDayAlias ?? festivalAliases.first) == a;
                    return ChoiceChip(
                      label: Text(a),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedDayAlias = a),
                    );
                  }).toList(),
                ),
              ],
              if (_style == ColophonStyle.festival && festivalAliases.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    '此日無傳統特殊節日別稱，已自動改以月份與三浣記日呈現。',
                    style: tt.bodySmall?.copyWith(color: t.textSecondary),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. 月份與季節雅稱
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '月份與季節雅稱',
                icon: Icons.eco_outlined,
                color: t.solarTermColor,
                trailing: _day.isLeapMonth
                    ? _Badge(text: '閏月自動加「閏」', color: t.accent)
                    : null,
              ),
              const SizedBox(height: 8),
              for (final (groupLabel, aliases) in aliasGroups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 6),
                  child: Text(
                    groupLabel,
                    style: tt.labelMedium?.copyWith(color: t.solarTermColor),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: aliases.toSet().map((alias) {
                    final selected = _selectedMonthAlias == alias;
                    return ChoiceChip(
                      label: Text(alias),
                      selected: selected,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) =>
                          setState(() => _selectedMonthAlias = alias),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 5. 格式細節與署名
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '格式細節與署名',
                icon: Icons.edit_note_outlined,
                color: t.customColor,
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('加上「歲次」前綴'),
                value: _includeSuiCi,
                onChanged: (v) {
                  setState(() => _includeSuiCi = v);
                  _savePrefs();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('干支後加上「年」字'),
                value: _includeYearChar,
                onChanged: (v) {
                  setState(() => _includeYearChar = v);
                  _savePrefs();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('當日有節氣時附註節氣'),
                subtitle: _day.solarTerm != null && _day.solarTerm!.isNotEmpty
                    ? Text('此日節氣：${_day.solarTerm}')
                    : const Text('此日非節氣日'),
                value: _includeSolarTerm,
                onChanged: (v) {
                  setState(() => _includeSolarTerm = v);
                  _savePrefs();
                },
              ),
              const SizedBox(height: 8),
              Text(
                '結尾動詞',
                style: tt.labelLarge?.copyWith(color: t.customColor),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _verbs.map((v) {
                  return ChoiceChip(
                    label: Text(v),
                    selected: _selectedVerb == v,
                    onSelected: (_) {
                      setState(() => _selectedVerb = v);
                      _savePrefs();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _authorCtrl,
                decoration: const InputDecoration(
                  labelText: '署名／字號／堂號（選填）',
                  hintText: '例如：小明、聽雨軒',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  setState(() {});
                  _savePrefs();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 6. 多種組合一覽
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '此日多種常用落款組合',
                subtitle: '點選可套用至上方預覽，或點右側圖示直接複製。',
                icon: Icons.collections_bookmark_outlined,
                color: t.festivalColor,
              ),
              const SizedBox(height: 8),
              for (final v in variants)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    v.text,
                    style: tt.titleSmall?.copyWith(
                      letterSpacing: 1.2,
                      color: t.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    v.label,
                    style: tt.bodySmall?.copyWith(color: t.festivalColor),
                  ),
                  trailing: IconButton(
                    tooltip: '複製此組合',
                    color: t.accent,
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    onPressed: () => _copyText(v.text),
                  ),
                  onTap: () {
                    setState(() {
                      _style = v.options.style;
                      _dayMode = v.options.dayMode;
                      _selectedMonthAlias = v.options.selectedMonthAlias;
                      _selectedDayAlias = v.options.selectedDayAlias;
                      _includeSuiCi = v.options.includeSuiCi;
                    });
                    _savePrefs();
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
