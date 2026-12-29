import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/almanac_engine.dart';
import '../core/variable_festival_calc.dart';
import '../data/custom_festival_store.dart';
import '../data/holiday_repository.dart';
import '../data/yi_ji_dict.dart';
import '../models/day_almanac.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';
import '../utils/date_format.dart';
import '../utils/tray_sync.dart';
import 'settings_page.dart';
import 'tools_page.dart';
import 'widgets/almanac_card.dart';
import 'widgets/section_header.dart';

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
  static const _lunarMonthNames = [
    '正', '二', '三', '四', '五', '六', '七', '八', '九', '十', '冬', '臘',
  ];

  late DateTime _selectedDate;
  late DateTime _displayMonth;
  late DayAlmanac _almanac;
  late final ScrollController _scrollController;

  // 快取當月每日黃曆與節慶，避免每次點選或展開折疊區重複計算 30 天
  int _cachedMonthKey = -1;
  List<DayAlmanac> _monthDaysCache = const [];
  String _cachedFestivalKey = '';
  List<List<FestivalItem>> _monthFestivalsCache = const [];

  // 快取多區域假日、宗教節慶與自訂節日／手帳備忘（含競態序號）
  int _overlayReqId = 0;
  final Set<String> _loadedHolidayKeys = {};
  final Map<String, List<HolidayItem>> _holidaysByDate = {};
  List<FestivalItem> _festivals = const [];
  CustomFestivalData _customData = const CustomFestivalData();

  int _tabIndex = 0; // 0: 萬年曆, 1: 回到今天, 2: 工具, 3: 設定
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _displayMonth = DateTime(now.year, now.month, 1);
    _ensureMonthCache(_displayMonth);
    _almanac = _monthDaysCache[_selectedDate.day - 1];
    _scrollController = ScrollController();
    _syncTodayToTray(_almanac);
    _loadOverlaysForYear(_displayMonth.year);
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final regionChanged =
        oldWidget.settings.primaryRegion != widget.settings.primaryRegion ||
            !setEquals(
              oldWidget.settings.additionalRegions,
              widget.settings.additionalRegions,
            );
    if (regionChanged) {
      _loadedHolidayKeys.clear();
      _holidaysByDate.clear();
      _loadOverlaysForYear(_displayMonth.year);
    }
    if (!setEquals(
      oldWidget.settings.enabledFestivalCategories,
      widget.settings.enabledFestivalCategories,
    )) {
      _cachedFestivalKey = '';
    }
  }

  Future<void> _loadOverlaysForYear(int year) async {
    final reqId = ++_overlayReqId;
    final primary = widget.settings.primaryRegion;
    final additional = Set<String>.from(widget.settings.additionalRegions);
    final sortedAdditional = (additional.toList()..sort()).join(',');
    final key = '$primary|$sortedAdditional|$year';
    final needFests = _festivals.isEmpty;
    final needHols = !_loadedHolidayKeys.contains(key);

    final fests =
        needFests ? await HolidayRepository.loadFestivals() : _festivals;
    final merged = needHols
        ? await HolidayRepository.loadMergedByDate(
            primaryRegion: primary,
            additionalRegions: additional,
            year: year,
          )
        : const <String, List<HolidayItem>>{};
    final custom = await CustomFestivalStore.load();
    if (!mounted) return;
    // 丟棄過期區域的舊請求，避免快切區域時覆蓋最新假日資料
    final stillCurrentRegion = primary == widget.settings.primaryRegion &&
        setEquals(additional, widget.settings.additionalRegions);
    if (reqId != _overlayReqId && !stillCurrentRegion) return;
    setState(() {
      if (needFests) {
        _festivals = fests;
        _cachedFestivalKey = '';
      }
      _customData = custom;
      if (needHols && stillCurrentRegion) {
        _loadedHolidayKeys.add(key);
        merged.forEach((date, list) {
          _holidaysByDate[date] = list;
        });
      }
    });
  }

  void _ensureMonthFestivalCache() {
    final cats = (widget.settings.enabledFestivalCategories.toList()..sort())
        .join(',');
    final key = '$_cachedMonthKey|${_festivals.length}|$cats';
    if (_cachedFestivalKey == key &&
        _monthFestivalsCache.length == _monthDaysCache.length) {
      return;
    }
    _monthFestivalsCache = _monthDaysCache
        .map(
          (info) => VariableFestivalCalc.matchDate(
            info.solarDate,
            _festivals,
            widget.settings.enabledFestivalCategories,
          ),
        )
        .toList(growable: false);
    _cachedFestivalKey = key;
  }

  List<CustomFestivalEntry> _matchCustomDates(DayAlmanac info) {
    final visibleCats = _customData.categories
        .where((c) => c.visible)
        .map((c) => c.id)
        .toSet();
    final sys = widget.settings.enabledSystemCategories;
    final showBday = sys.contains(SystemCategory.customBirthday.key);
    final showMemo = sys.contains(SystemCategory.dailyMemo.key);
    final d = info.solarDate;
    return _customData.dates.where((e) {
      if (!visibleCats.contains(e.categoryId)) return false;
      if (e.repeatYearly && !showBday) return false;
      if (!e.repeatYearly && !showMemo) return false;
      if (!e.repeatYearly && e.year != null && e.year != d.year) return false;
      if (e.calendarType == 'solar') {
        return e.month == d.month && e.day == d.day;
      }
      if (e.isLeapMonth != info.isLeapMonth) return false;
      return e.month == info.lunarMonth && e.day == info.lunarDay;
    }).toList();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _ensureMonthCache(DateTime month) {
    final key = month.year * 100 + month.month;
    if (_cachedMonthKey == key) return;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    _monthDaysCache = List.generate(
      daysInMonth,
      (i) => AlmanacEngine.getDay(DateTime(month.year, month.month, i + 1)),
      growable: false,
    );
    _cachedMonthKey = key;
    _cachedFestivalKey = '';
  }

  void _syncTodayToTray(DayAlmanac d) {
    final yi = d.yi.take(3).join('、');
    final ji = d.ji.take(2).join('、');
    syncTrayInfo(
      tooltip: '看好日｜${d.lunarDateText}（${d.dayGanZhi}）',
      summary: '宜：$yi${ji.isNotEmpty ? ' ／ 忌：$ji' : ''}',
    );
  }

  void _selectDate(
    DateTime date, {
    bool syncMonth = true,
    bool switchToCalendar = true,
  }) {
    try {
      HapticFeedback.lightImpact();
      final targetMonth = DateTime(date.year, date.month, 1);
      if (syncMonth) _loadOverlaysForYear(targetMonth.year);
      final day = syncMonth
          ? (() {
              _ensureMonthCache(targetMonth);
              return _monthDaysCache[date.day - 1];
            })()
          : AlmanacEngine.getDay(date);
      setState(() {
        if (switchToCalendar) _tabIndex = 0;
        _selectedDate = day.solarDate;
        if (syncMonth) _displayMonth = targetMonth;
        _almanac = day;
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
    _ensureMonthCache(nextMonth);
    _loadOverlaysForYear(nextMonth.year);
    setState(() => _displayMonth = nextMonth);
  }

  /// 判斷目前時間所對應之十二時辰索引（0=子, 1=丑, ... 11=亥）
  int _currentHourIndex() {
    final h = DateTime.now().hour;
    return ((h + 1) ~/ 2) % 12;
  }

  Future<void> _copyDailyText() async {
    final d = _almanac;
    final text = StringBuffer()
      ..writeln('【看好日 GoodDay】')
      ..writeln('${d.solarDateText}（${d.weekdayText}）')
      ..writeln('農曆：${d.lunarDateText}')
      ..writeln('干支：${d.yearGanZhi}（${d.zodiac}）· ${d.monthGanZhi} · ${d.dayGanZhi}')
      ..writeln('沖煞：${d.chongSha}｜${d.dayTianShenLuck} · ${d.jianChu}日')
      ..writeln('節氣：${d.nextSolarTermHint}')
      ..writeln('宜：${d.yi.join("、")}')
      ..writeln('忌：${d.ji.join("、")}');
    await Clipboard.setData(ClipboardData(text: text.toString().trim()));
    if (!mounted) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已複製今日黃曆文字，可直接貼到 LINE 分享')),
    );
  }

  /// 雙向跳轉視窗：國曆 ⇄ 農曆（含閏月選擇）
  Future<void> _openJumpModal() async {
    final t = context.almanacTheme;
    var lunarYear = _almanac.lunarYear;
    var lunarMonth = _almanac.lunarMonth;
    var lunarDay = _almanac.lunarDay;
    var isLeap = _almanac.isLeapMonth;
    String? lunarError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
        side: BorderSide(color: t.border, width: t.borderWidth),
      ),
      builder: (ctx) => DefaultTabController(
        length: 2,
        child: StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  24 + MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '國曆 ⇄ 農曆 快速跳轉',
                      style: Theme.of(ctx).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TabBar(
                      labelColor: t.accent,
                      unselectedLabelColor: t.textSecondary,
                      indicatorColor: t.accent,
                      tabs: const [
                        Tab(text: '國曆日期'),
                        Tab(text: '農曆（含閏月）'),
                      ],
                    ),
                    SizedBox(
                      height: 220,
                      child: TabBarView(
                        children: [
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '目前選取：${_almanac.solarDateText}',
                                  style: Theme.of(ctx).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: t.accent,
                                    foregroundColor:
                                        AlmanacTheme.contrastOn(t.accent),
                                  ),
                                  onPressed: () async {
                                    Navigator.pop(ctx);
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _selectedDate,
                                      firstDate: DateTime(AlmanacEngine.minYear, 1, 1),
                                      lastDate: DateTime(AlmanacEngine.maxYear, 12, 31),
                                      locale: const Locale('zh', 'TW'),
                                    );
                                    if (!mounted || picked == null) return;
                                    _selectDate(picked);
                                  },
                                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                                  label: const Text('開啟國曆日期選擇器'),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<int>(
                                        initialValue: lunarYear,
                                        decoration: const InputDecoration(
                                          labelText: '農曆年',
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                        items: List.generate(
                                          AlmanacEngine.maxYear - AlmanacEngine.minYear + 1,
                                          (i) => AlmanacEngine.minYear + i,
                                        )
                                            .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) setSheetState(() => lunarYear = v);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: DropdownButtonFormField<int>(
                                        initialValue: lunarMonth,
                                        decoration: const InputDecoration(
                                          labelText: '月',
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                        items: List.generate(12, (i) => i + 1)
                                            .map(
                                              (m) => DropdownMenuItem(
                                                value: m,
                                                child: Text('${_lunarMonthNames[m - 1]}月'),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) setSheetState(() => lunarMonth = v);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: DropdownButtonFormField<int>(
                                        initialValue: lunarDay,
                                        decoration: const InputDecoration(
                                          labelText: '日',
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                        items: List.generate(30, (i) => i + 1)
                                            .map((d) => DropdownMenuItem(value: d, child: Text('$d')))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) setSheetState(() => lunarDay = v);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  controlAffinity: ListTileControlAffinity.leading,
                                  title: const Text('閏月'),
                                  value: isLeap,
                                  onChanged: (v) => setSheetState(() {
                                    isLeap = v ?? false;
                                    lunarError = null;
                                  }),
                                ),
                                if (lunarError != null)
                                  Text(
                                    lunarError!,
                                    style: TextStyle(color: t.jiColor, fontSize: 12),
                                  ),
                                const Spacer(),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: t.accent,
                                    foregroundColor:
                                        AlmanacTheme.contrastOn(t.accent),
                                  ),
                                  onPressed: () {
                                    try {
                                      final solar = AlmanacEngine.lunarToSolar(
                                        year: lunarYear,
                                        month: lunarMonth,
                                        day: lunarDay,
                                        isLeapMonth: isLeap,
                                      );
                                      Navigator.pop(ctx);
                                      _selectDate(solar);
                                    } catch (_) {
                                      setSheetState(() {
                                        lunarError = '該農曆日期不存在（請確認是否為閏月或小月 29 日）。';
                                      });
                                    }
                                  },
                                  child: const Text('換算並跳轉'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(info.description, style: Theme.of(ctx).textTheme.bodyMedium),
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
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openHourSheet(HourFortune h) {
    final t = context.almanacTheme;
    final lucky = h.fortune == '吉';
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
                  Expanded(
                    child: Text(
                      '${h.hourBranch}時（${h.timeRange}）· ${h.ganZhi}',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: lucky ? t.yiBg : t.jiBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      h.fortune,
                      style: TextStyle(
                        color: lucky ? t.yiColor : t.jiColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _YiJiRow(
                isYi: true,
                terms: h.yi,
                onTapTerm: (term) => _openTermSheet(term, true),
              ),
              const SizedBox(height: 12),
              _YiJiRow(
                isYi: false,
                terms: h.ji,
                onTapTerm: (term) => _openTermSheet(term, false),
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
  }) =>
      AlmanacCard(padding: padding, allowBlur: true, child: child);

  Widget _buildCalendarCard() {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;
    final mondayFirst = widget.settings.weekStartsOnMonday;
    final headers = mondayFirst ? _mondayFirstHeaders : _sundayFirstHeaders;
    final year = _displayMonth.year;
    final month = _displayMonth.month;
    _ensureMonthCache(_displayMonth);
    _ensureMonthFestivalCache();
    final firstDay = DateTime(year, month, 1);
    final leadingBlanks =
        mondayFirst ? firstDay.weekday - 1 : firstDay.weekday % 7;
    final daysInMonth = _monthDaysCache.length;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;
    final rowCount = totalCells ~/ 7;
    final now = DateTime.now();

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v < -180) {
          _changeMonth(1);
        } else if (v > 180) {
          _changeMonth(-1);
        }
      },
      child: _panel(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: t.headerTint,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: t.border, width: t.borderWidth),
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: '上個月',
                    color: t.headingColor,
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: _openJumpModal,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$year 年 $month 月',
                              style: tt.titleMedium?.copyWith(
                                color: t.headingColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.swap_horiz,
                              size: 16,
                              color: t.accent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '下個月',
                    color: t.headingColor,
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(7, (i) {
                final isSun = mondayFirst ? i == 6 : i == 0;
                final isSat = mondayFirst ? i == 5 : i == 6;
                final Color headerColor = isSun
                    ? t.sundayColor
                    : isSat
                        ? t.saturdayColor
                        : t.textSecondary;
                final Color? headerBg = isSun
                    ? t.sundayColor.withValues(alpha: t.isDark ? 0.16 : 0.09)
                    : isSat
                        ? t.saturdayColor
                            .withValues(alpha: t.isDark ? 0.16 : 0.09)
                        : null;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: headerBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        headers[i],
                        style: tt.labelSmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: headerColor,
                        ),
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
                    return const Expanded(child: SizedBox(height: 52));
                  }
                  final info = _monthDaysCache[dayNum - 1];
                  final date = info.solarDate;
                  final isToday = date.year == now.year &&
                      date.month == now.month &&
                      date.day == now.day;
                  final isSelected = date.year == _selectedDate.year &&
                      date.month == _selectedDate.month &&
                      date.day == _selectedDate.day;
                  final isSat = date.weekday == DateTime.saturday;
                  final isSun = date.weekday == DateTime.sunday;
                  final sys = widget.settings.enabledSystemCategories;
                  final showNational =
                      sys.contains(SystemCategory.nationalHoliday.key);
                  final showMakeup =
                      sys.contains(SystemCategory.makeupWork.key);
                  final showFirstFifteenth =
                      sys.contains(SystemCategory.firstFifteenth.key);
                  final showZuoya = sys.contains(SystemCategory.zuoya.key);
                  final showTerm = sys.contains(SystemCategory.solarTerm.key);

                  final isTerm = showTerm && info.solarTerm != null;
                  final isFirstOrFifteenth = showFirstFifteenth &&
                      (info.lunarDay == 1 || info.lunarDay == 15);
                  final isZuoya = showZuoya &&
                      (info.lunarDay == 2 || info.lunarDay == 16);
                  final dayHolidays =
                      _holidaysByDate[formatIsoDate(date)] ?? const [];
                  final primaryHoliday = showNational
                      ? dayHolidays.cast<HolidayItem?>().firstWhere(
                            (h) => h!.isOffDay,
                            orElse: () => null,
                          )
                      : null;
                  final isNationalHoliday = primaryHoliday != null;
                  final isMakeupWork = showMakeup &&
                      dayHolidays.any((h) => h.type == 'makeup_work');
                  final matchedFestivals = _monthFestivalsCache[dayNum - 1];
                  final matchedCustom = _matchCustomDates(info);
                  final hasCustom = matchedCustom.isNotEmpty;
                  final hasFestival = matchedFestivals.isNotEmpty;
                  final hasOtherFestival = hasFestival || hasCustom;

                  String shortHolidayName(String raw) {
                    final cleaned = raw.replaceAll('（', '').replaceAll('）', '');
                    return cleaned.length > 4 ? cleaned.substring(0, 4) : cleaned;
                  }

                  final subLabel = isNationalHoliday
                      ? shortHolidayName(primaryHoliday.name)
                      : isMakeupWork
                          ? '補班'
                          : isTerm
                              ? info.solarTerm!
                              : hasCustom
                                  ? shortHolidayName(matchedCustom.first.title)
                                  : isZuoya
                                      ? '做牙'
                                      : (info.lunarDay == 1
                                          ? info.lunarDateText.substring(
                                              0,
                                              info.lunarDateText.indexOf('月') + 1,
                                            )
                                          : info.lunarDateText.substring(
                                              info.lunarDateText.indexOf('月') + 1,
                                            ));

                  final onSelected = AlmanacTheme.contrastOn(t.accent);
                  final Color dayNumberColor = isSelected
                      ? onSelected
                      : isNationalHoliday
                          ? t.holidayColor
                          : isMakeupWork
                              ? t.makeupColor
                              : isSun
                                  ? t.sundayColor
                                  : isSat
                                      ? t.saturdayColor
                                      : t.textPrimary;

                  final Color subColor = isSelected
                      ? onSelected.withValues(alpha: 0.94)
                      : isToday
                          ? t.yiColor
                          : isNationalHoliday
                              ? t.holidayColor
                              : isMakeupWork
                                  ? t.makeupColor
                                  : isTerm
                                      ? t.solarTermColor
                                      : hasCustom
                                          ? t.customColor
                                          : hasFestival
                                              ? t.festivalColor
                                              : isFirstOrFifteenth
                                                  ? t.accent
                                                  : isSun
                                                      ? t.sundayColor
                                                          .withValues(alpha: 0.85)
                                                      : isSat
                                                          ? t.saturdayColor
                                                              .withValues(alpha: 0.85)
                                                          : t.textSecondary;

                  final Color cellBg = isSelected
                      ? t.accent
                      : isNationalHoliday
                          ? t.holidayBg
                          : isMakeupWork
                              ? t.makeupBg
                              : isSun
                                  ? t.sundayColor
                                      .withValues(alpha: t.isDark ? 0.08 : 0.04)
                                  : isSat
                                      ? t.saturdayColor.withValues(
                                          alpha: t.isDark ? 0.08 : 0.04,
                                        )
                                      : Colors.transparent;

                  final Border? cellBorder = isSelected
                      ? null
                      : isToday
                          ? Border.all(color: t.accent, width: 1.6)
                          : isNationalHoliday
                              ? Border.all(color: t.holidayColor, width: 0.95)
                              : isMakeupWork
                                  ? Border.all(
                                      color: t.makeupColor,
                                      width: 0.95,
                                    )
                                  : hasCustom
                                      ? Border.all(
                                          color: t.customColor,
                                          width: 0.95,
                                        )
                                      : hasFestival
                                          ? Border.all(
                                              color: t.festivalColor,
                                              width: 0.95,
                                            )
                                          : null;

                  final Color? dotColor = hasCustom
                      ? t.customColor
                      : isTerm
                          ? t.solarTermColor
                          : hasFestival
                              ? t.festivalColor
                              : isFirstOrFifteenth
                                  ? t.accent
                                  : null;

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label:
                          '${info.solarDateText} ${info.lunarDateText}${isNationalHoliday ? ' ${primaryHoliday.name}' : ''}${isMakeupWork ? ' 補班' : ''}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _selectDate(date, syncMonth: false),
                        child: Container(
                          margin: const EdgeInsets.all(1.5),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: cellBg,
                            borderRadius: BorderRadius.circular(8),
                            border: cellBorder,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$dayNum',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isToday ||
                                          isSelected ||
                                          isNationalHoliday ||
                                          isMakeupWork
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: dayNumberColor,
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
                                  fontWeight: (isToday ||
                                          isNationalHoliday ||
                                          isMakeupWork ||
                                          isTerm ||
                                          isFirstOrFifteenth ||
                                          hasOtherFestival)
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: subColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              SizedBox(
                                height: 4,
                                child: dotColor != null
                                    ? Container(
                                        width: 4,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? onSelected
                                              : dotColor,
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            const SizedBox(height: 8),
            Divider(color: t.border, thickness: t.borderWidth),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                _LegendItem(color: t.saturdayColor, label: '週六'),
                _LegendItem(color: t.sundayColor, label: '週日'),
                _LegendItem(color: t.holidayColor, label: '國定假日', boxed: true),
                _LegendItem(color: t.makeupColor, label: '補班', boxed: true),
                _LegendItem(color: t.solarTermColor, label: '節氣'),
                _LegendItem(color: t.festivalColor, label: '節慶', boxed: true),
                _LegendItem(color: t.customColor, label: '自訂', boxed: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHourGrid(DayAlmanac d) {
    final t = context.almanacTheme;
    final now = DateTime.now();
    final isSelectedToday = d.solarDate.year == now.year &&
        d.solarDate.month == now.month &&
        d.solarDate.day == now.day;
    final activeIdx = isSelectedToday ? _currentHourIndex() : -1;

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
              Expanded(
                child: _HourCell(
                  hour: left,
                  theme: t,
                  isCurrent: i == activeIdx,
                  onTap: () => _openHourSheet(left),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: right != null
                    ? _HourCell(
                        hour: right,
                        theme: t,
                        isCurrent: (i + 1) == activeIdx,
                        onTap: () => _openHourSheet(right),
                      )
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
      _loadOverlaysForYear(_displayMonth.year);
      setState(() => _tabIndex = 0);
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    } else if (index == 1) {
      _selectDate(DateTime.now());
    } else if (index == 2 || index == 3) {
      HapticFeedback.lightImpact();
      setState(() => _tabIndex = index);
    }
  }

  Widget _buildCalendarTab() {
    final t = context.almanacTheme;
    final d = _almanac;
    final now = DateTime.now();
    final isSelectedToday = d.solarDate.year == now.year &&
        d.solarDate.month == now.month &&
        d.solarDate.day == now.day;
    final selectedHolidays =
        _holidaysByDate[formatIsoDate(d.solarDate)] ?? const [];
    final selectedFestivals = VariableFestivalCalc.matchDate(
      d.solarDate,
      _festivals,
      widget.settings.enabledFestivalCategories,
    );
    final selectedCustom = _matchCustomDates(d);

    return ListView(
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${d.solarDateText} · ${d.weekdayText}',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            if (isSelectedToday) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: t.yiBg,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: t.yiColor, width: 0.7),
                                ),
                                child: Text(
                                  '今天',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: t.yiColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d.lunarDateText,
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                color: isSelectedToday ? t.yiColor : t.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.yearGanZhi}（${d.zodiac}）· ${d.monthGanZhi} · ${d.dayGanZhi}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                  Builder(
                    builder: (_) {
                      final isAuspicious = d.dayTianShenLuck.contains('吉') ||
                          d.dayTianShenLuck.contains('黃道');
                      final fg = isAuspicious ? t.yiColor : t.jiColor;
                      final bg = isAuspicious ? t.yiBg : t.jiBg;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: fg, width: 1.0),
                        ),
                        child: Text(
                          '${d.dayTianShenLuck} · ${d.jianChu}日',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: fg),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...selectedHolidays.map(
                    (h) => _MetaPill(
                      label: '${h.region} ${h.isOffDay ? '假日' : '補班'}',
                      value: h.name,
                      color: h.isOffDay ? t.holidayColor : t.makeupColor,
                      bgColor: h.isOffDay ? t.holidayBg : t.makeupBg,
                    ),
                  ),
                  ...selectedFestivals.map(
                    (f) => _MetaPill(
                      label: f.category.label,
                      value: f.name,
                      color: t.festivalColor,
                    ),
                  ),
                  ...selectedCustom.map(
                    (c) => _MetaPill(
                      label: c.repeatYearly ? '紀念日' : '備忘',
                      value: c.title,
                      color: t.customColor,
                    ),
                  ),
                  _MetaPill(
                    label: '沖煞',
                    value: d.chongSha,
                    color: t.jiColor,
                  ),
                  _MetaPill(
                    label: '節氣',
                    value: d.nextSolarTermHint,
                    color: t.solarTermColor,
                  ),
                  _MetaPill(
                    label: '月相',
                    value: d.moonPhase,
                    color: t.saturdayColor,
                  ),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '點選詞彙查看白話與現代提示',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: t.headingColor,
                      backgroundColor: t.headerTint.withValues(alpha: 0.6),
                      side: BorderSide(color: t.border, width: t.borderWidth),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: _copyDailyText,
                    icon: const Icon(Icons.copy_outlined, size: 16),
                    label: const Text('複製今日黃曆', style: TextStyle(fontSize: 12)),
                  ),
                ],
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _showDetails ? t.headerTint : Colors.transparent,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(t.cardRadius),
                      bottom: Radius.circular(_showDetails ? 0 : t.cardRadius),
                    ),
                  ),
                  child: SectionHeader(
                    title: '詳細黃曆與十二時辰吉凶',
                    icon: Icons.auto_stories_outlined,
                    color: t.headingColor,
                    trailing: Icon(
                      _showDetails
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: t.headingColor,
                    ),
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
                            const SizedBox(height: 14),
                            SectionHeader(
                              title: '十二時辰吉凶',
                              subtitle: '點擊任一時辰查看宜忌與白話說明',
                              icon: Icons.schedule_outlined,
                              color: t.saturdayColor,
                            ),
                            const SizedBox(height: 10),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;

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
            Text(
              _tabIndex == 3
                  ? '設定'
                  : _tabIndex == 2
                      ? '工具'
                      : '看好日',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            if (_tabIndex == 0) ...[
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
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _tabIndex == 3
                ? SettingsPage(
                    settings: widget.settings,
                    onSettingsChanged: widget.onSettingsChanged,
                  )
                : _tabIndex == 2
                    ? ToolsPage(
                        selectedDay: _almanac,
                        settings: widget.settings,
                        onJumpToDate: (date) => _selectDate(date),
                        onSyncDate: (date) =>
                            _selectDate(date, switchToCalendar: false),
                        onSettingsChanged: widget.onSettingsChanged,
                      )
                    : _buildCalendarTab(),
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
          selectedIndex: _tabIndex,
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
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: '工具',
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
  final bool isCurrent;
  final VoidCallback onTap;

  const _HourCell({
    required this.hour,
    required this.theme,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lucky = hour.fortune == '吉';
    final stateColor = lucky ? theme.yiColor : theme.jiColor;
    final stateBg = lucky ? theme.yiBg : theme.jiBg;
    return Semantics(
      button: true,
      label: '${hour.hourBranch}時 ${hour.ganZhi} ${hour.fortune}${isCurrent ? " 目前時辰" : ""}，點擊查看宜忌',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isCurrent
                ? theme.accent.withValues(alpha: theme.isDark ? 0.14 : 0.08)
                : stateBg.withValues(alpha: theme.isDark ? 0.45 : 0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isCurrent
                  ? theme.accent
                  : stateColor.withValues(alpha: theme.isDark ? 0.4 : 0.28),
              width: isCurrent ? 1.5 : theme.borderWidth,
            ),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: stateBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: stateColor.withValues(alpha: 0.45),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      hour.fortune,
                      style: TextStyle(
                        color: stateColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      hour.timeRange,
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 11,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (isCurrent)
                    Text(
                      '目前',
                      style: TextStyle(
                        color: theme.accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final Color? bgColor;

  const _MetaPill({
    required this.label,
    required this.value,
    this.color,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final c = color ?? t.headingColor;
    final bg = bgColor ?? c.withValues(alpha: t.isDark ? 0.16 : 0.08);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: c.withValues(alpha: t.isDark ? 0.45 : 0.35),
          width: t.borderWidth,
        ),
      ),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style.copyWith(fontSize: 12),
          children: [
            TextSpan(
              text: '$label  ',
              style: TextStyle(color: c, fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                color: t.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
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
            color: fg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            isYi ? '宜' : '忌',
            style: TextStyle(
              color: t.isDark ? t.background : Colors.white,
              fontWeight: FontWeight.w700,
            ),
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
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: fg.withValues(alpha: t.isDark ? 0.45 : 0.3),
                        width: t.borderWidth,
                      ),
                    ),
                    child: Text(
                      term,
                      style: TextStyle(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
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
          Container(
            width: 88,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: t.headerTint.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: t.headingColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: t.textPrimary, fontSize: 13, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool boxed;

  const _LegendItem({
    required this.color,
    required this.label,
    this.boxed = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: boxed ? color.withValues(alpha: 0.25) : color,
            shape: boxed ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: boxed ? BorderRadius.circular(2) : null,
            border: boxed ? Border.all(color: color, width: 1.1) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: t.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
