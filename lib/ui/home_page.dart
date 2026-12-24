import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/almanac_engine.dart';
import '../data/yi_ji_dict.dart';
import '../models/day_almanac.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';
import '../utils/tray_sync.dart';

class HomePage extends StatefulWidget {
  final UserSettings settings;
  final YiJiDict yiJiDict;
  final ValueChanged<UserSettings> onSettingsChanged;

  const HomePage({
    super.key,
    required this.settings,
    required this.yiJiDict,
    required this.onSettingsChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _sundayFirstHeaders = ['日', '一', '二', '三', '四', '五', '六'];
  static const _mondayFirstHeaders = ['一', '二', '三', '四', '五', '六', '日'];

  late DateTime _selectedDate;
  late DateTime _displayMonth;
  late DayAlmanac _almanac;
  late final ScrollController _scrollController;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _displayMonth = DateTime(now.year, now.month, 1);
    _almanac = AlmanacEngine.getDay(_selectedDate);
    _scrollController = ScrollController();
    _syncTodayToTray(_almanac);
  }

  void _syncTodayToTray(DayAlmanac d) {
    final yi = d.yi.take(3).join('、');
    final ji = d.ji.take(2).join('、');
    syncTrayInfo(
      tooltip: '看好日｜${d.lunarDateText}（${d.dayGanZhi}）',
      summary: '宜：$yi${ji.isNotEmpty ? ' ／ 忌：$ji' : ''}',
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectDate(DateTime date, {bool syncMonth = true}) {
    try {
      final next = AlmanacEngine.getDay(date);
      HapticFeedback.lightImpact();
      setState(() {
        _selectedDate = next.solarDate;
        if (syncMonth) {
          _displayMonth = DateTime(next.solarDate.year, next.solarDate.month, 1);
        }
        _almanac = next;
      });
    } on AlmanacRangeException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  void _changeMonth(int delta) {
    final nextMonth = DateTime(_displayMonth.year, _displayMonth.month + delta, 1);
    if (nextMonth.year < AlmanacEngine.minYear ||
        nextMonth.year > AlmanacEngine.maxYear) {
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _displayMonth = nextMonth);
  }

  Future<void> _openSolarPicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(AlmanacEngine.minYear, 1, 1),
      lastDate: DateTime(AlmanacEngine.maxYear, 12, 31),
      locale: const Locale('zh', 'TW'),
    );
    if (picked != null) _selectDate(picked);
  }

  void _openTermSheet(String term, bool isYi) {
    final t = context.almanacTheme;
    final info = widget.yiJiDict.lookup(term);
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
        side: BorderSide(color: t.border, width: t.borderWidth),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isYi ? t.yiBg : t.jiBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isYi ? t.yiColor : t.jiColor,
                        width: t.borderWidth,
                      ),
                    ),
                    child: Text(
                      isYi ? '宜' : '忌',
                      style: TextStyle(
                        color: isYi ? t.yiColor : t.jiColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${info.term}｜${info.plainTitle}',
                      style: TextStyle(
                        color: t.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                info.description,
                style: TextStyle(color: t.textPrimary, height: 1.5),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isYi ? t.yiBg : t.jiBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: t.border, width: t.borderWidth),
                ),
                child: Text(
                  '現代生活提示：${info.modernHint}',
                  style: TextStyle(color: t.textPrimary, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSettingsSheet() {
    final t = context.almanacTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
        side: BorderSide(color: t.border, width: t.borderWidth),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '外觀與偏好設定',
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '主題（八種任選）',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AlmanacThemeId.values.map((id) {
                  final theme = AlmanacTheme.byId(id);
                  final selected = widget.settings.themeId == id;
                  return _ChoiceChipButton(
                    label: theme.displayName,
                    swatch: theme.accent,
                    selected: selected,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.copyWith(themeId: id),
                      );
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text(
                '每週開始日（預設週日）',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _ChoiceChipButton(
                    label: '週日開始',
                    selected: !widget.settings.weekStartsOnMonday,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.copyWith(weekStartsOnMonday: false),
                      );
                      Navigator.pop(ctx);
                    },
                  ),
                  _ChoiceChipButton(
                    label: '週一開始',
                    selected: widget.settings.weekStartsOnMonday,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.copyWith(weekStartsOnMonday: true),
                      );
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                '字體大小',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AlmanacFontScale.values.map((scale) {
                  return _ChoiceChipButton(
                    label: scale.label,
                    selected: widget.settings.fontScale == scale,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.copyWith(fontScale: scale),
                      );
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text(
                '開機畫面停留秒數（設 0 直接進入主頁）',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [0, 1, 2, 3, 5].map((sec) {
                  return _ChoiceChipButton(
                    label: sec == 0 ? '0 秒（關閉）' : '$sec 秒',
                    selected: widget.settings.splashSeconds == sec,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.copyWith(splashSeconds: sec),
                      );
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    final t = context.almanacTheme;
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.cardRadius),
        border: Border.all(color: t.border, width: t.borderWidth),
      ),
      child: child,
    );
    if (!t.enableBlurSurface) return box;
    return ClipRRect(
      borderRadius: BorderRadius.circular(t.cardRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: box,
      ),
    );
  }

  Widget _buildCalendarCard() {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;
    final mondayFirst = widget.settings.weekStartsOnMonday;
    final headers = mondayFirst ? _mondayFirstHeaders : _sundayFirstHeaders;
    final year = _displayMonth.year;
    final month = _displayMonth.month;
    final firstDay = DateTime(year, month, 1);
    final leadingBlanks =
        mondayFirst ? firstDay.weekday - 1 : firstDay.weekday % 7;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;
    final rowCount = totalCells ~/ 7;
    final now = DateTime.now();

    return _panel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: '上個月',
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _openSolarPicker,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      '$year 年 $month 月',
                      textAlign: TextAlign.center,
                      style: tt.titleMedium,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: '下個月',
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(7, (i) {
              final isWeekend =
                  mondayFirst ? (i == 5 || i == 6) : (i == 0 || i == 6);
              return Expanded(
                child: Center(
                  child: Text(
                    headers[i],
                    style: tt.labelSmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isWeekend ? t.accent : t.textSecondary,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < rowCount; row++)
            Row(
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final dayNum = cellIndex - leadingBlanks + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 48));
                }
                final date = DateTime(year, month, dayNum);
                final info = AlmanacEngine.getDay(date);
                final isToday = date.year == now.year &&
                    date.month == now.month &&
                    date.day == now.day;
                final isSelected = date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;
                final isWeekend = date.weekday == DateTime.saturday ||
                    date.weekday == DateTime.sunday;
                final subLabel = info.solarTerm ??
                    (info.lunarDay == 1
                        ? info.lunarDateText.substring(
                            0,
                            info.lunarDateText.indexOf('月') + 1,
                          )
                        : info.lunarDateText.substring(
                            info.lunarDateText.indexOf('月') + 1,
                          ));
                final hasAccentSub = info.solarTerm != null || info.lunarDay == 1;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: '${info.solarDateText} ${info.lunarDateText}',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _selectDate(date, syncMonth: false),
                      child: Container(
                        margin: const EdgeInsets.all(1.5),
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? t.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: isToday && !isSelected
                              ? Border.all(color: t.accent, width: 1.2)
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isToday || isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : isWeekend
                                        ? t.accent
                                        : t.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              subLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: hasAccentSub
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.92)
                                    : hasAccentSub
                                        ? t.accent
                                        : t.textSecondary,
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
    );
  }

  Widget _buildHourGrid(DayAlmanac d) {
    final t = context.almanacTheme;
    final rows = <Widget>[];
    for (var i = 0; i < d.hours.length; i += 2) {
      final left = d.hours[i];
      final right = i + 1 < d.hours.length ? d.hours[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _HourCell(hour: left, theme: t)),
              const SizedBox(width: 8),
              Expanded(
                child: right != null
                    ? _HourCell(hour: right, theme: t)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  void _onBottomNavTap(int index) {
    if (index == 0) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    } else if (index == 1) {
      _selectDate(DateTime.now());
    } else if (index == 2) {
      _openSettingsSheet();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final d = _almanac;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icons/app_icon_192.png',
                width: 28,
                height: 28,
                semanticLabel: '看好日圖示',
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              '看好日',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.0),
            ),
            const SizedBox(width: 8),
            Text(
              'GoodDay',
              style: TextStyle(
                fontSize: 13,
                color: t.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                _buildCalendarCard(),
                const SizedBox(height: 12),
                _panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${d.solarDateText} · ${d.weekdayText}',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  d.lunarDateText,
                                  style: Theme.of(context).textTheme.displaySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${d.yearGanZhi}（${d.zodiac}）· ${d.monthGanZhi} · ${d.dayGanZhi}',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: t.accent, width: 1.0),
                            ),
                            child: Text(
                              '${d.dayTianShenLuck} · ${d.jianChu}日',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetaPill(label: '沖煞', value: d.chongSha),
                          _MetaPill(label: '節氣', value: d.nextSolarTermHint),
                          _MetaPill(label: '月相', value: d.moonPhase),
                        ],
                      ),
                      Divider(height: 26, color: t.border, thickness: t.borderWidth),
                      _YiJiRow(
                        isYi: true,
                        terms: d.yi,
                        onTapTerm: (term) => _openTermSheet(term, true),
                      ),
                      const SizedBox(height: 12),
                      _YiJiRow(
                        isYi: false,
                        terms: d.ji,
                        onTapTerm: (term) => _openTermSheet(term, false),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '點選任一宜／忌詞彙，查看白話說明與現代生活提示',
                        style: TextStyle(color: t.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(t.cardRadius),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _showDetails = !_showDetails);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '詳細黃曆與十二時辰吉凶',
                                  style: TextStyle(
                                    color: t.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                _showDetails
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: t.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        child: _showDetails
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Divider(color: t.border, thickness: t.borderWidth),
                                    const SizedBox(height: 10),
                                    _DetailLine('二十八星宿', d.xingXiu),
                                    _DetailLine('值日星神', d.dayTianShen),
                                    _DetailLine('吉神方位', d.luckyDirections),
                                    _DetailLine('胎神占方', d.taiShen),
                                    _DetailLine('彭祖百忌', d.pengZu),
                                    const SizedBox(height: 12),
                                    Text(
                                      '十二時辰吉凶',
                                      style: TextStyle(
                                        color: t.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildHourGrid(d),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: t.border, width: t.borderWidth),
          ),
        ),
        child: NavigationBar(
          selectedIndex: 0,
          onDestinationSelected: _onBottomNavTap,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: '萬年曆',
            ),
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today),
              label: '回到今天',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: '設定',
            ),
          ],
        ),
      ),
    );
  }
}

class _HourCell extends StatelessWidget {
  final HourFortune hour;
  final AlmanacTheme theme;

  const _HourCell({required this.hour, required this.theme});

  @override
  Widget build(BuildContext context) {
    final lucky = hour.fortune == '吉';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.border, width: theme.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${hour.hourBranch}時 · ${hour.ganZhi}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: lucky ? theme.yiBg : theme.jiBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  hour.fortune,
                  style: TextStyle(
                    color: lucky ? theme.yiColor : theme.jiColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            hour.timeRange,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final String value;
  const _MetaPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.border, width: t.borderWidth),
      ),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style.copyWith(fontSize: 12),
          children: [
            TextSpan(
              text: '$label  ',
              style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value, style: TextStyle(color: t.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _YiJiRow extends StatelessWidget {
  final bool isYi;
  final List<String> terms;
  final ValueChanged<String> onTapTerm;

  const _YiJiRow({
    required this.isYi,
    required this.terms,
    required this.onTapTerm,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final fg = isYi ? t.yiColor : t.jiColor;
    final bg = isYi ? t.yiBg : t.jiBg;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: fg, width: t.borderWidth),
          ),
          child: Text(
            isYi ? '宜' : '忌',
            style: TextStyle(color: fg, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: terms.map((term) {
              return Semantics(
                button: true,
                label: '${isYi ? "宜" : "忌"} $term，點擊查看白話說明',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onTapTerm(term),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 34),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: t.border, width: t.borderWidth),
                    ),
                    child: Text(
                      term,
                      style: TextStyle(color: t.textPrimary),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  const _DetailLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: t.textPrimary, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceChipButton extends StatelessWidget {
  final String label;
  final Color? swatch;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChipButton({
    required this.label,
    this.swatch,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? t.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? t.accent : t.border,
            width: t.borderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (swatch != null) ...[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : swatch,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : t.textPrimary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
