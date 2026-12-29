import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auspicious_finder.dart';
import '../core/colophon_formatter.dart';
import '../core/countdown_service.dart';
import '../core/era_converter.dart';
import '../core/fasting_filter.dart';
import '../core/ics_exporter.dart';
import '../core/leave_optimizer.dart';
import '../core/quick_search_engine.dart';
import '../core/sun_times_calc.dart';
import '../core/variable_festival_calc.dart';
import '../data/custom_festival_store.dart';
import '../data/holiday_repository.dart';
import '../models/day_almanac.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';
import '../utils/file_download.dart';
import 'colophon_page.dart';
import 'share_card_modal.dart';
import 'widgets/section_header.dart';

/// Phase 2 & 3 工具中心：萬能搜尋、吉日查詢、連假攻略、拜拜齋期、自訂手帳、農曆生日 .ics、戶外節奏、年代換算、美圖分享卡、倒數與落款
class ToolsPage extends StatefulWidget {
  final DayAlmanac selectedDay;
  final UserSettings settings;
  final ValueChanged<DateTime> onJumpToDate;
  final ValueChanged<UserSettings> onSettingsChanged;

  const ToolsPage({
    super.key,
    required this.selectedDay,
    required this.settings,
    required this.onJumpToDate,
    required this.onSettingsChanged,
  });

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final _searchCtrl = TextEditingController();
  List<FestivalItem> _festivals = const [];
  List<CityCoord> _cities = const [CityCoord.taipei];
  Set<String> _holidays2026 = const {};
  Set<String> _holidays2027 = const {};
  String _loadedRegion = 'TW';
  CustomFestivalData _customData = const CustomFestivalData();
  List<QuickSearchResult> _searchHits = const [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant ToolsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.primaryRegion != widget.settings.primaryRegion) {
      _loadData();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final region = widget.settings.primaryRegion;
    final fests = await HolidayRepository.loadFestivals();
    final h26 = await HolidayRepository.offDaySet(region, 2026);
    final h27 = await HolidayRepository.offDaySet(region, 2027);
    final custom = await CustomFestivalStore.load();
    List<CityCoord> cities = const [CityCoord.taipei];
    try {
      final raw = await rootBundle.loadString('assets/data/cities.json');
      cities = (jsonDecode(raw) as List<dynamic>)
          .map((e) => CityCoord.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _loadedRegion = region;
      _festivals = fests;
      _cities = cities;
      _holidays2026 = h26;
      _holidays2027 = h27;
      _customData = custom;
    });
  }

  Future<void> _deliverTextFile(
    String filename,
    String content,
    String mimeType,
    String fallbackMsg,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final downloaded = downloadTextFile(
      filename: filename,
      content: content,
      mimeType: mimeType,
    );
    if (downloaded) {
      messenger.showSnackBar(SnackBar(content: Text('已開始下載 $filename')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: content));
    messenger.showSnackBar(SnackBar(content: Text(fallbackMsg)));
  }

  Future<void> _openGoogleCalendar(String title, DateTime date, String details) async {
    final messenger = ScaffoldMessenger.of(context);
    final url = IcsExporter.googleCalendarUrl(
      title: title,
      date: date,
      details: details,
    ).toString();
    final opened = openExternalUrl(url);
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: url));
      messenger.showSnackBar(
        const SnackBar(content: Text('已複製 Google 日曆連結，貼到瀏覽器即可新增')),
      );
    }
  }

  void _runSearch(String q) {
    final allH = {..._holidays2026, ..._holidays2027};
    setState(() {
      _searchHits = QuickSearchEngine.search(
        query: q,
        today: DateTime.now(),
        festivals: _festivals,
        holidayDates: allH,
      );
    });
  }

  Widget _card({required Widget child}) {
    final t = context.almanacTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.cardRadius),
        border: Border.all(color: t.border, width: t.borderWidth),
      ),
      child: child,
    );
  }

  Future<void> _openAuspiciousModal() async {
    final t = context.almanacTheme;
    var event = AuspiciousFinder.commonEvents.first;
    String? excludeZodiac;
    var weekendOnly = false;
    var months = 2;
    final allH = {..._holidays2026, ..._holidays2027};

    List<DayAlmanac> calc() {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = start.add(Duration(days: months * 30));
      return AuspiciousFinder.find(
        AuspiciousQuery(
          event: event,
          startDate: start,
          endDate: end,
          excludeZodiac: excludeZodiac,
          weekendOrHolidayOnly: weekendOnly,
        ),
        holidayDates: allH,
      );
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final results = calc();
          final now = DateTime.now();
          final query = AuspiciousQuery(
            event: event,
            startDate: DateTime(now.year, now.month, now.day),
            endDate: DateTime(now.year, now.month, now.day).add(Duration(days: months * 30)),
            excludeZodiac: excludeZodiac,
            weekendOrHolidayOnly: weekendOnly,
          );
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.8,
            maxChildSize: 0.94,
            builder: (ctx, sc) => ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text('大眾版吉日查詢', style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: AuspiciousFinder.commonEvents.map((e) {
                    final sel = event == e;
                    return ChoiceChip(
                      label: Text(e),
                      selected: sel,
                      onSelected: (_) => setS(() => event = e),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: excludeZodiac,
                        decoration: const InputDecoration(
                          labelText: '排除相沖生肖',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('不排除')),
                          ...AuspiciousFinder.zodiacs.map(
                            (z) => DropdownMenuItem(value: z, child: Text('排除沖$z')),
                          ),
                        ],
                        onChanged: (v) => setS(() => excludeZodiac = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: months,
                        decoration: const InputDecoration(
                          labelText: '查詢範圍',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('近 1 個月')),
                          DropdownMenuItem(value: 2, child: Text('近 2 個月')),
                          DropdownMenuItem(value: 3, child: Text('近 3 個月')),
                        ],
                        onChanged: (v) {
                          if (v != null) setS(() => months = v);
                        },
                      ),
                    ),
                  ],
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('僅顯示週末／國定假日'),
                  value: weekendOnly,
                  onChanged: (v) => setS(() => weekendOnly = v ?? false),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '共找到 ${results.length} 天',
                        style: Theme.of(ctx).textTheme.titleSmall,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(
                            text: AuspiciousFinder.formatForLine(query, results),
                          ),
                        );
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('已複製 LINE 快篩文字')),
                        );
                      },
                      icon: const Icon(Icons.copy_outlined, size: 16),
                      label: const Text('複製 LINE'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...results.take(30).map((d) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${d.solarDateText}（${d.weekdayText}）'),
                      subtitle: Text('農曆${d.lunarDateText} · ${d.chongSha}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: '加入 Google 日曆',
                            icon: const Icon(Icons.event_outlined, size: 18),
                            onPressed: () => _openGoogleCalendar(
                              '${query.event}吉日',
                              d.solarDate,
                              '農曆${d.lunarDateText}｜${d.chongSha}',
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              widget.onJumpToDate(d.solarDate);
                            },
                            child: const Text('查看'),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openLeaveModal() async {
    final t = context.almanacTheme;
    var year = DateTime.now().year;
    if (year != 2026 && year != 2027) year = 2026;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final hSet = year == 2027 ? _holidays2027 : _holidays2026;
          final plans = LeaveOptimizer.compute(year: year, holidayDates: hSet);
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            builder: (ctx, sc) => ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '連假請假攻略（${UserSettings.regionLabels[_loadedRegion] ?? _loadedRegion}）',
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 2026, label: Text('2026')),
                        ButtonSegment(value: 2027, label: Text('2027')),
                      ],
                      selected: {year},
                      onSelectionChanged: (s) => setS(() => year = s.first),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: LeaveOptimizer.formatForLine(year, plans)),
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已複製請假攻略文字')),
                      );
                    },
                    icon: const Icon(Icons.copy_outlined, size: 16),
                    label: const Text('複製攻略給同事'),
                  ),
                ),
                const SizedBox(height: 6),
                ...plans.map((p) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: t.yiBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          p.label,
                          style: TextStyle(color: t.yiColor, fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(
                        '${p.startDate.month}/${p.startDate.day} – ${p.endDate.month}/${p.endDate.day}',
                      ),
                      subtitle: Text(
                        '請假：${p.leaveDates.map((d) => '${d.month}/${d.day}').join('、')}',
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openFastingModal() async {
    final t = context.almanacTheme;
    final year = DateTime.now().year;
    final selected = {FastingKind.firstFifteenth, FastingKind.tianshe};

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final items = FastingFilter.filterYear(year, selectedKinds: selected);
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            builder: (ctx, sc) => ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text('$year 年度拜拜與齋期清單', style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: FastingKind.values.map((k) {
                    final on = selected.contains(k);
                    return FilterChip(
                      label: Text(k.label),
                      selected: on,
                      onSelected: (_) => setS(() {
                        if (on) {
                          selected.remove(k);
                        } else {
                          selected.add(k);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text('共 ${items.length} 天')),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final ics = IcsExporter.buildIcs(
                          items
                              .map((e) => IcsEvent(
                                    uid: 'goodday-fast-${e.day.solarDate.toIso8601String()}@goodday.local',
                                    summary: e.tag,
                                    date: e.day.solarDate,
                                    description: '農曆${e.day.lunarDateText}',
                                  ))
                              .toList(),
                          calendarName: '看好日齋期與拜拜',
                        );
                        await _deliverTextFile(
                          'goodday-fasting-$year.ics',
                          ics,
                          'text/calendar;charset=utf-8',
                          '已複製 .ics 內容（存為 .ics 檔即可匯入行事曆）',
                        );
                      },
                      icon: const Icon(Icons.event_available_outlined, size: 16),
                      label: const Text('匯出 .ics'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ...items.take(40).map((e) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${e.day.solarDateText}｜${e.tag}'),
                      subtitle: Text('農曆${e.day.lunarDateText} · ${e.day.weekdayText}'),
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          widget.onJumpToDate(e.day.solarDate);
                        },
                        child: const Text('查看'),
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openImportJsonDialog(BuildContext parentCtx, VoidCallback refresh) async {
    final t = context.almanacTheme;
    final inputCtrl = TextEditingController();
    ImportPreview? preview;
    var strategy = ImportMergeStrategy.addOnly;

    await showDialog<void>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (dCtx, setD) => AlertDialog(
          backgroundColor: t.surface,
          title: const Text('匯入自訂節日 JSON'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: inputCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: '貼上看好日匯出的 JSON 內容…',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    setD(() {
                      preview = CustomFestivalStore.validateImport(
                        inputCtrl.text,
                        _customData,
                      );
                    });
                  },
                  child: const Text('驗證並預覽'),
                ),
                if (preview != null) ...[
                  const SizedBox(height: 8),
                  if (!preview!.valid)
                    Text(
                      preview!.error ?? '格式錯誤',
                      style: TextStyle(color: t.jiColor, fontSize: 12),
                    )
                  else ...[
                    Text(
                      '可匯入：新增分類 ${preview!.newCategories}、新增日期 ${preview!.newDates}、ID 衝突 ${preview!.conflicts}',
                      style: TextStyle(color: t.yiColor, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<ImportMergeStrategy>(
                      initialValue: strategy,
                      decoration: const InputDecoration(
                        labelText: '衝突合併策略',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: ImportMergeStrategy.addOnly,
                          child: Text('僅新增（保留既有）'),
                        ),
                        DropdownMenuItem(
                          value: ImportMergeStrategy.overwrite,
                          child: Text('合併覆蓋（依 ID 更新）'),
                        ),
                        DropdownMenuItem(
                          value: ImportMergeStrategy.skipDuplicates,
                          child: Text('忽略重複'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setD(() => strategy = v);
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('取消'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: t.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: (preview?.valid == true && preview?.parsed != null)
                  ? () async {
                      final merged = CustomFestivalStore.merge(
                        _customData,
                        preview!.parsed!,
                        strategy,
                      );
                      await CustomFestivalStore.save(merged);
                      if (!mounted) return;
                      setState(() => _customData = merged);
                      refresh();
                      if (dCtx.mounted) Navigator.pop(dCtx);
                    }
                  : null,
              child: const Text('確認匯入'),
            ),
          ],
        ),
      ),
    );
    inputCtrl.dispose();
  }

  Future<void> _openLunarIcsModal() async {
    final t = context.almanacTheme;
    final titleCtrl = TextEditingController(text: '農曆生日提醒');
    var month = widget.selectedDay.lunarMonth;
    var day = widget.selectedDay.lunarDay;
    var isLeap = false;
    var years = 10;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final startYear = DateTime.now().year;
          final previewEvents = IcsExporter.expandLunarYears(
            title: titleCtrl.text.trim().isEmpty ? '農曆提醒' : titleCtrl.text.trim(),
            lunarMonth: month,
            lunarDay: day,
            startYear: startYear,
            years: years,
            isLeapMonth: isLeap,
          );
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            builder: (ctx, sc) => ListView(
              controller: sc,
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                24 + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              children: [
                Text('未來 N 年農曆轉 .ics 匯出器', style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: '事件標題（例：外婆農曆生日／忌日）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setS(() {}),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    DropdownButton<int>(
                      value: month,
                      items: List.generate(12, (i) => i + 1)
                          .map((m) => DropdownMenuItem(value: m, child: Text('農曆 $m 月')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setS(() => month = v);
                      },
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: day,
                      items: List.generate(30, (i) => i + 1)
                          .map((d) => DropdownMenuItem(value: d, child: Text('$d 日')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setS(() => day = v);
                      },
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: years,
                      items: const [3, 5, 10, 20]
                          .map((y) => DropdownMenuItem(value: y, child: Text('未來 $y 年')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setS(() => years = v);
                      },
                    ),
                  ],
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('僅比對閏月（若該年無此閏月會自動略過）'),
                  value: isLeap,
                  onChanged: (v) => setS(() => isLeap = v ?? false),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: t.accent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: previewEvents.isEmpty
                      ? null
                      : () async {
                          final ics = IcsExporter.buildIcs(
                            previewEvents,
                            calendarName: titleCtrl.text.trim(),
                          );
                          await _deliverTextFile(
                            'goodday-lunar-$month-$day.ics',
                            ics,
                            'text/calendar;charset=utf-8',
                            '已複製未來 $years 年 .ics 內容（存成 .ics 檔即可匯入行事曆）',
                          );
                        },
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: Text('匯出 ${previewEvents.length} 筆 .ics'),
                ),
                const SizedBox(height: 10),
                ...previewEvents.map((e) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}'),
                      subtitle: Text(e.description.isEmpty ? e.summary : e.description),
                    )),
              ],
            ),
          );
        },
      ),
    );
    titleCtrl.dispose();
  }

  Future<void> _openCustomModal() async {
    final t = context.almanacTheme;
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final catCtrl = TextEditingController();
    var calType = 'lunar';
    var repeat = true;
    var pinned = true;
    var isLeap = false;
    var month = widget.selectedDay.lunarMonth;
    var day = widget.selectedDay.lunarDay;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          builder: (ctx, sc) => ListView(
            controller: sc,
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              24 + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            children: [
              Text('自訂節日與極簡手帳', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: '標題（例如：外婆生日／牙醫回診）',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: '簡短備註（選填）',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'lunar', label: Text('農曆')),
                        ButtonSegment(value: 'solar', label: Text('國曆')),
                      ],
                      selected: {calType},
                      onSelectionChanged: (s) => setS(() => calType = s.first),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: month,
                    items: List.generate(12, (i) => i + 1)
                        .map((m) => DropdownMenuItem(value: m, child: Text('$m 月')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setS(() => month = v);
                    },
                  ),
                  const SizedBox(width: 4),
                  DropdownButton<int>(
                    value: day,
                    items: List.generate(30, (i) => i + 1)
                        .map((d) => DropdownMenuItem(value: d, child: Text('$d 日')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setS(() => day = v);
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('每年重複'),
                      value: repeat,
                      onChanged: (v) => setS(() => repeat = v ?? true),
                    ),
                  ),
                  Expanded(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('釘選倒數'),
                      value: pinned,
                      onChanged: (v) => setS(() => pinned = v ?? false),
                    ),
                  ),
                ],
              ),
              if (calType == 'lunar')
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('農曆閏月'),
                  value: isLeap,
                  onChanged: (v) => setS(() => isLeap = v ?? false),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: t.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      final entry = CustomFestivalEntry(
                        id: 'evt-${DateTime.now().microsecondsSinceEpoch}',
                        categoryId: repeat ? 'cat-family' : 'cat-memo',
                        title: title,
                        calendarType: calType,
                        year: repeat ? null : widget.selectedDay.solarDate.year,
                        month: month,
                        day: day,
                        repeatYearly: repeat,
                        isLeapMonth: calType == 'lunar' && isLeap,
                        pinned: pinned,
                        note: noteCtrl.text.trim(),
                      );
                      final updated = CustomFestivalData(
                        categories: _customData.categories,
                        dates: [..._customData.dates, entry],
                      );
                      await CustomFestivalStore.save(updated);
                      if (!mounted) return;
                      setState(() => _customData = updated);
                      setS(() {
                        titleCtrl.clear();
                        noteCtrl.clear();
                      });
                    },
                    child: const Text('新增紀錄'),
                  ),
                  OutlinedButton(
                    onPressed: () => _deliverTextFile(
                      'goodday-custom-festivals.json',
                      CustomFestivalStore.exportJson(_customData),
                      'application/json;charset=utf-8',
                      '已複製自訂資料 JSON（可備份或分享）',
                    ),
                    child: const Text('匯出 JSON'),
                  ),
                  OutlinedButton(
                    onPressed: () => _openImportJsonDialog(ctx, () => setS(() {})),
                    child: const Text('匯入 JSON'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: catCtrl,
                      decoration: const InputDecoration(
                        labelText: '新增自訂類別',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () async {
                      final name = catCtrl.text.trim();
                      if (name.isEmpty) return;
                      final cat = CustomCategory(
                        id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
                        name: name,
                        colorToken: 'accent',
                        updatedAt: DateTime.now().toIso8601String(),
                      );
                      final updated = CustomFestivalData(
                        categories: [..._customData.categories, cat],
                        dates: _customData.dates,
                      );
                      await CustomFestivalStore.save(updated);
                      if (!mounted) return;
                      setState(() => _customData = updated);
                      setS(() => catCtrl.clear());
                    },
                    child: const Text('加入類別'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _customData.categories.map((cat) {
                  return FilterChip(
                    label: Text(cat.name),
                    selected: cat.visible,
                    onSelected: (val) async {
                      final updatedCats = _customData.categories
                          .map((c) => c.id == cat.id
                              ? CustomCategory(
                                  id: c.id,
                                  name: c.name,
                                  colorToken: c.colorToken,
                                  visible: val,
                                  updatedAt: DateTime.now().toIso8601String(),
                                )
                              : c)
                          .toList();
                      final updated = CustomFestivalData(
                        categories: updatedCats,
                        dates: _customData.dates,
                      );
                      await CustomFestivalStore.save(updated);
                      if (!mounted) return;
                      setState(() => _customData = updated);
                      setS(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text('已儲存 ${_customData.dates.length} 筆', style: Theme.of(ctx).textTheme.titleSmall),
              ..._customData.dates.map((item) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${item.pinned ? '📌 ' : ''}${item.title}'),
                    subtitle: Text(
                      '${item.calendarType == 'lunar' ? (item.isLeapMonth ? '農曆閏' : '農曆') : '國曆'} ${item.month}/${item.day}'
                      '${item.note.isNotEmpty ? ' · ${item.note}' : ''}',
                    ),
                    trailing: IconButton(
                      tooltip: '刪除',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () async {
                        final updated = CustomFestivalData(
                          categories: _customData.categories,
                          dates: _customData.dates.where((d) => d.id != item.id).toList(),
                        );
                        await CustomFestivalStore.save(updated);
                        if (!mounted) return;
                        setState(() => _customData = updated);
                        setS(() {});
                      },
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    noteCtrl.dispose();
    catCtrl.dispose();
  }

  Future<void> _openSunModal() async {
    final t = context.almanacTheme;
    var cityId = widget.settings.selectedCityId;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final city = _cities.firstWhere(
            (c) => c.id == cityId,
            orElse: () => CityCoord.taipei,
          );
          final sun = SunTimesCalc.compute(widget.selectedDay.solarDate, city);
          final tide = SunTimesCalc.tideHint(widget.selectedDay.lunarDay);
          final seasonal = SunTimesCalc.seasonalNote(
            widget.selectedDay.solarTerm,
            widget.selectedDay.lunarMonth,
          );
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('戶外與生活節奏（零 GPS）', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: city.id,
                    decoration: const InputDecoration(
                      labelText: '選擇參考城市（免定位權限）',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: _cities
                        .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Text('${c.name}（${c.region}）'),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setS(() => cityId = v);
                      widget.onSettingsChanged(
                        widget.settings.copyWith(selectedCityId: v),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _InfoRow('日出 / 日落', '${sun.sunrise}  /  ${sun.sunset}'),
                  _InfoRow('日照長度', sun.daylightText),
                  _InfoRow('清晨黃金時刻', sun.morningGolden),
                  _InfoRow('傍晚黃金時刻', sun.eveningGolden),
                  _InfoRow('月相', widget.selectedDay.moonPhase),
                  _InfoRow('簡易潮汐參考', tide),
                  _InfoRow('節氣與時令', seasonal),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openEraModal() async {
    final t = context.almanacTheme;
    var year = widget.selectedDay.solarDate.year;
    final ctrl = TextEditingController(text: '$year');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final era = EraConverter.fromSolarYear(year);
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                24 + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('文史年代雙向換算', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '輸入西元年份（1900–2100）',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      final parsed = int.tryParse(v.trim());
                      if (parsed != null && parsed >= 1900 && parsed <= 2100) {
                        setS(() => year = parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  _InfoRow('西元年', '${era.solarYear} 年'),
                  _InfoRow('民國紀年', era.rocText),
                  _InfoRow('干支紀年', '${era.ganZhiYear}（生肖${era.zodiac}）'),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: t.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      widget.onJumpToDate(DateTime(era.solarYear, 1, 1));
                    },
                    child: Text('跳轉至 ${era.solarYear} 年萬年曆'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;
    final colophons = ColophonFormatter.buildFormats(widget.selectedDay);
    final countdowns = CountdownService.upcoming(
      today: DateTime.now(),
      festivals: _festivals,
      enabledCategories: widget.settings.enabledFestivalCategories,
      customDates: _customData.dates.map((e) => e.toRef()).toList(),
      maxItems: 5,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '萬能快捷搜尋（離線）',
                icon: Icons.search,
                color: t.headingColor,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: _runSearch,
                decoration: InputDecoration(
                  hintText: '試試：搬家 週末、開市 排除虎、中秋、下個初一',
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 20, color: t.accent),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            _runSearch('');
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_searchHits.isNotEmpty) ...[
                const SizedBox(height: 8),
                ..._searchHits.take(5).map((h) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(h.title),
                      subtitle: Text(h.subtitle),
                      trailing: TextButton(
                        onPressed: () => widget.onJumpToDate(h.date),
                        child: const Text('前往'),
                      ),
                    )),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: '查詢與規劃',
          icon: Icons.explore_outlined,
          color: t.saturdayColor,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.event_available_outlined,
                title: '吉日查詢',
                subtitle: '排除生肖・LINE',
                accentColor: t.saturdayColor,
                onTap: _openAuspiciousModal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.beach_access_outlined,
                title: '連假攻略',
                subtitle: '請 X 休 Y',
                accentColor: t.holidayColor,
                onTap: _openLeaveModal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: '信仰與生活手帳',
          icon: Icons.auto_awesome_outlined,
          color: t.festivalColor,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.self_improvement_outlined,
                title: '拜拜齋期',
                subtitle: '天赦・六齋・.ics',
                accentColor: t.festivalColor,
                onTap: _openFastingModal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.bookmark_add_outlined,
                title: '自訂手帳',
                subtitle: '生日・備忘・JSON',
                accentColor: t.customColor,
                onTap: _openCustomModal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: '天文節氣與文史',
          icon: Icons.wb_twilight_outlined,
          color: t.solarTermColor,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.wb_twilight_outlined,
                title: '戶外節奏',
                subtitle: '日出落・潮汐提示',
                accentColor: t.solarTermColor,
                onTap: _openSunModal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.history_edu_outlined,
                title: '年代換算',
                subtitle: '西元・民國・干支',
                accentColor: t.headingColor,
                onTap: _openEraModal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: '匯出與社群分享',
          icon: Icons.share_outlined,
          color: t.makeupColor,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.cake_outlined,
                title: '農曆 .ics',
                subtitle: '未來 N 年生日匯出',
                accentColor: t.customColor,
                onTap: _openLunarIcsModal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.style_outlined,
                title: '美圖分享卡',
                subtitle: 'IG 9:16／LINE 1:1',
                accentColor: t.accent,
                onTap: () => showShareCardModal(context, widget.selectedDay),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '近期節日與紀念日倒數',
                icon: Icons.hourglass_bottom_outlined,
                color: t.sundayColor,
              ),
              const SizedBox(height: 8),
              if (countdowns.isEmpty)
                Text('目前無即將到來項目，可至「設定」開啟節慶分類。', style: tt.bodySmall)
              else
                ...countdowns.map((c) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${c.pinned ? '📌 ' : ''}${c.title}'),
                      subtitle: Text(c.subtitle),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.daysLeft == 0 ? t.holidayColor : t.yiBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: c.daysLeft == 0
                                ? t.holidayColor
                                : t.yiColor.withValues(alpha: 0.35),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          c.daysLeft == 0 ? '就是今天' : '還有 ${c.daysLeft} 天',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.daysLeft == 0 ? Colors.white : t.yiColor,
                          ),
                        ),
                      ),
                      onTap: () => widget.onJumpToDate(c.date),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SectionHeader(
                      title: '書畫落款產生器（${widget.selectedDay.lunarDateText}）',
                      subtitle: '單行預覽・三浣・月相・節日・雅稱・署名',
                      icon: Icons.draw_outlined,
                      color: t.accent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ColophonPage(
                            initialDay: widget.selectedDay,
                            onDateSelected: widget.onJumpToDate,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.tune, size: 16),
                    label: const Text('自定格式'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: colophons.map((text) {
                  return ActionChip(
                    backgroundColor: t.headerTint.withValues(alpha: 0.65),
                    side: BorderSide(color: t.border, width: t.borderWidth),
                    avatar: Icon(Icons.copy_outlined, size: 14, color: t.accent),
                    label: Text(text, style: TextStyle(color: t.textPrimary)),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: text));
                      messenger.showSnackBar(
                        SnackBar(content: Text('已複製落款：$text')),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? accentColor;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final c = accentColor ?? t.accent;
    return InkWell(
      borderRadius: BorderRadius.circular(t.cardRadius),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(t.cardRadius),
          border: Border.all(
            color: c.withValues(alpha: t.isDark ? 0.42 : 0.28),
            width: t.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.withValues(alpha: t.isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: c, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: t.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: t.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
