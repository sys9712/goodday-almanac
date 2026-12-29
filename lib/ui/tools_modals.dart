import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auspicious_finder.dart';
import '../core/era_converter.dart';
import '../core/fasting_filter.dart';
import '../core/ics_exporter.dart';
import '../core/leave_optimizer.dart';
import '../core/sun_times_calc.dart';
import '../data/custom_festival_store.dart';
import '../models/day_almanac.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';
import '../utils/date_format.dart';

/// 交付文字檔至 Web 下載，原生端則自動改複製剪貼簿並提示。
typedef TextFileDeliverFn = Future<void> Function(
  String filename,
  String content,
  String mimeType,
  String fallbackMsg,
);

/// 開啟外部 Google Calendar 深連結。
typedef GoogleCalendarOpenFn = Future<void> Function(
  String title,
  DateTime date,
  String details,
);

/// 大眾版吉日查詢底部彈窗（含快取、補班日排除、截斷提示與 Google 日曆深連結）
Future<void> showAuspiciousModal({
  required BuildContext context,
  required Set<String> holidayDates,
  required Set<String> makeupDates,
  required GoogleCalendarOpenFn onOpenGoogleCalendar,
  required ValueChanged<DateTime> onJumpToDate,
}) {
  final t = context.almanacTheme;
  var event = AuspiciousFinder.commonEvents.first;
  String? excludeZodiac;
  var weekendOnly = false;
  var months = 2;

  String lastKey = '';
  List<DayAlmanac> cachedResults = const [];
  AuspiciousQuery? lastQuery;

  void ensureResults() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final key = '${formatIsoDate(start)}|$event|${excludeZodiac ?? ''}|$weekendOnly|$months';
    if (key == lastKey) return;
    lastKey = key;
    final query = AuspiciousQuery(
      event: event,
      startDate: start,
      endDate: addCalendarDays(start, months * 30),
      excludeZodiac: excludeZodiac,
      weekendOrHolidayOnly: weekendOnly,
    );
    lastQuery = query;
    cachedResults = AuspiciousFinder.find(
      query,
      holidayDates: holidayDates,
      makeupDates: makeupDates,
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        ensureResults();
        final results = cachedResults;
        final query = lastQuery!;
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
                  return ChoiceChip(
                    label: Text(e),
                    selected: event == e,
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
                title: const Text('僅顯示週末／國定假日（自動排除補班日）'),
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
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(
                        ClipboardData(
                          text: AuspiciousFinder.formatForLine(query, results),
                        ),
                      );
                      if (!context.mounted) return;
                      messenger.showSnackBar(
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
                          onPressed: () => onOpenGoogleCalendar(
                            '${query.event}吉日',
                            d.solarDate,
                            '農曆${d.lunarDateText}｜${d.chongSha}',
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onJumpToDate(d.solarDate);
                          },
                          child: const Text('查看'),
                        ),
                      ],
                    ),
                  )),
              if (results.length > 30)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '僅顯示前 30 天（共 ${results.length} 天），建議縮小區間或排除生肖再查詢。',
                    style: TextStyle(color: t.textSecondary, fontSize: 12),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

/// 連假請假攻略底部彈窗（支援動態年份與補班日扣除）
Future<void> showLeaveModal({
  required BuildContext context,
  required String loadedRegion,
  required List<int> years,
  required Map<int, Set<String>> holidaysByYear,
  required Map<int, Set<String>> makeupByYear,
}) {
  final t = context.almanacTheme;
  var year = years.first;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final plans = LeaveOptimizer.compute(
          year: year,
          holidayDates: holidaysByYear[year] ?? const {},
          makeupDates: makeupByYear[year] ?? const {},
        );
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
                      '連假請假攻略（${UserSettings.regionLabels[loadedRegion] ?? loadedRegion}）',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  SegmentedButton<int>(
                    segments: years
                        .map((y) => ButtonSegment(value: y, label: Text('$y')))
                        .toList(),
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
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      ClipboardData(
                        text: LeaveOptimizer.formatForLine(year, plans),
                      ),
                    );
                    if (!context.mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('已複製請假攻略文字')),
                    );
                  },
                  icon: const Icon(Icons.copy_outlined, size: 16),
                  label: const Text('複製攻略給同事'),
                ),
              ),
              const SizedBox(height: 6),
              if (plans.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '尚未載入 $year 年的國定假日資料。',
                    style: TextStyle(color: t.textSecondary, fontSize: 13),
                  ),
                )
              else
                ...plans.map((p) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: t.yiBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          p.label,
                          style: TextStyle(
                            color: t.yiColor,
                            fontWeight: FontWeight.w700,
                          ),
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

/// 年度拜拜與齋期清單底部彈窗（含篩選快取與截斷提示）
Future<void> showFastingModal({
  required BuildContext context,
  required TextFileDeliverFn onDeliverTextFile,
  required ValueChanged<DateTime> onJumpToDate,
}) {
  final t = context.almanacTheme;
  final year = DateTime.now().year;
  final selected = {FastingKind.firstFifteenth, FastingKind.tianshe};
  String lastKey = '';
  List<FastingEntry> cachedItems = const [];

  void ensureItems() {
    final key = (selected.map((e) => e.index).toList()..sort()).join(',');
    if (key == lastKey) return;
    lastKey = key;
    cachedItems = FastingFilter.filterYear(year, selectedKinds: selected);
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        ensureItems();
        final items = cachedItems;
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
                    onPressed: items.isEmpty
                        ? null
                        : () async {
                            final ics = IcsExporter.buildIcs(
                              items
                                  .map((e) => IcsEvent(
                                        uid:
                                            'goodday-fast-${formatCompactDate(e.day.solarDate)}@goodday.local',
                                        summary: e.tag,
                                        date: e.day.solarDate,
                                        description: '農曆${e.day.lunarDateText}',
                                      ))
                                  .toList(),
                              calendarName: '看好日齋期與拜拜',
                            );
                            await onDeliverTextFile(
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
                    subtitle:
                        Text('農曆${e.day.lunarDateText} · ${e.day.weekdayText}'),
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onJumpToDate(e.day.solarDate);
                      },
                      child: const Text('查看'),
                    ),
                  )),
              if (items.length > 40)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '僅顯示前 40 天（共 ${items.length} 天），完整清單請按上方「匯出 .ics」。',
                    style: TextStyle(color: t.textSecondary, fontSize: 12),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

/// 匯入自訂節日 JSON 驗證與預覽對話框
Future<void> _showImportJsonDialog({
  required BuildContext context,
  required CustomFestivalData currentData,
  required ValueChanged<CustomFestivalData> onMerged,
}) async {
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
                      currentData,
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
              foregroundColor: AlmanacTheme.contrastOn(t.accent),
            ),
            onPressed: (preview?.valid == true && preview?.parsed != null)
                ? () async {
                    final merged = CustomFestivalStore.merge(
                      currentData,
                      preview!.parsed!,
                      strategy,
                    );
                    await CustomFestivalStore.save(merged);
                    onMerged(merged);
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

/// 未來 N 年農曆生日／忌日轉 `.ics` 匯出彈窗
Future<void> showLunarIcsModal({
  required BuildContext context,
  required DayAlmanac selectedDay,
  required TextFileDeliverFn onDeliverTextFile,
}) async {
  final t = context.almanacTheme;
  final titleCtrl = TextEditingController(text: '農曆生日提醒');
  var month = selectedDay.lunarMonth;
  var day = selectedDay.lunarDay;
  var isLeap = selectedDay.isLeapMonth;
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
        final effectiveTitle =
            titleCtrl.text.trim().isEmpty ? '農曆提醒' : titleCtrl.text.trim();
        final startYear = DateTime.now().year;
        final previewEvents = IcsExporter.expandLunarYears(
          title: effectiveTitle,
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
              Text('未來 N 年農曆轉 .ics 匯出器',
                  style: Theme.of(ctx).textTheme.titleMedium),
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
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text('農曆 $m 月')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setS(() => month = v);
                    },
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: day,
                    items: List.generate(30, (i) => i + 1)
                        .map((d) =>
                            DropdownMenuItem(value: d, child: Text('$d 日')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setS(() => day = v);
                    },
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: years,
                    items: const [3, 5, 10, 20]
                        .map((y) =>
                            DropdownMenuItem(value: y, child: Text('未來 $y 年')))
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
                  foregroundColor: AlmanacTheme.contrastOn(t.accent),
                ),
                onPressed: previewEvents.isEmpty
                    ? null
                    : () async {
                        final ics = IcsExporter.buildIcs(
                          previewEvents,
                          calendarName: effectiveTitle,
                        );
                        await onDeliverTextFile(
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
                    title: Text(formatIsoDate(e.date)),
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

/// 自訂節日與極簡手帳彈窗（支援國曆 31 日與指派自訂類別）
Future<void> showCustomFestivalModal({
  required BuildContext context,
  required DayAlmanac selectedDay,
  required CustomFestivalData initialData,
  required ValueChanged<CustomFestivalData> onDataChanged,
  required TextFileDeliverFn onDeliverTextFile,
}) async {
  final t = context.almanacTheme;
  final titleCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final catCtrl = TextEditingController();
  var data = initialData;
  var calType = 'lunar';
  var repeat = true;
  var pinned = true;
  var isLeap = false;
  var month = selectedDay.lunarMonth;
  var day = selectedDay.lunarDay;
  String selectedCategoryId = data.categories.isNotEmpty
      ? data.categories.first.id
      : 'cat-family';

  int maxDayForSelection() {
    if (calType == 'lunar') return 30;
    final refYear = repeat ? 2024 : selectedDay.solarDate.year; // 2024 含 2/29
    return DateTime(refYear, month + 1, 0).day;
  }

  String categoryName(String id) {
    for (final c in data.categories) {
      if (c.id == id) return c.name;
    }
    return '未分類';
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
        final maxDay = maxDayForSelection();
        if (day > maxDay) day = maxDay;
        final validCatIds = data.categories.map((c) => c.id).toSet();
        if (!validCatIds.contains(selectedCategoryId) &&
            data.categories.isNotEmpty) {
          selectedCategoryId = data.categories.first.id;
        }
        return DraggableScrollableSheet(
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
              if (data.categories.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('cat-$selectedCategoryId-${data.categories.length}'),
                    initialValue: selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: '所屬類別',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: data.categories
                        .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setS(() => selectedCategoryId = v);
                    },
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'lunar', label: Text('農曆')),
                        ButtonSegment(value: 'solar', label: Text('國曆')),
                      ],
                      selected: {calType},
                      onSelectionChanged: (s) => setS(() {
                        calType = s.first;
                        final limit = maxDayForSelection();
                        if (day > limit) day = limit;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: month,
                    items: List.generate(12, (i) => i + 1)
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text('$m 月')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setS(() {
                          month = v;
                          final limit = maxDayForSelection();
                          if (day > limit) day = limit;
                        });
                      }
                    },
                  ),
                  const SizedBox(width: 4),
                  DropdownButton<int>(
                    value: day,
                    items: List.generate(maxDay, (i) => i + 1)
                        .map((d) =>
                            DropdownMenuItem(value: d, child: Text('$d 日')))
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
                      onChanged: (v) => setS(() {
                        repeat = v ?? true;
                        final limit = maxDayForSelection();
                        if (day > limit) day = limit;
                        final targetId = repeat ? 'cat-family' : 'cat-memo';
                        if (data.categories.any((c) => c.id == targetId)) {
                          selectedCategoryId = targetId;
                        }
                      }),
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
                      foregroundColor: AlmanacTheme.contrastOn(t.accent),
                    ),
                    onPressed: () async {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      final entry = CustomFestivalEntry(
                        id: 'evt-${DateTime.now().microsecondsSinceEpoch}-${data.dates.length}',
                        categoryId: selectedCategoryId,
                        title: title,
                        calendarType: calType,
                        year: repeat ? null : selectedDay.solarDate.year,
                        month: month,
                        day: day,
                        repeatYearly: repeat,
                        isLeapMonth: calType == 'lunar' && isLeap,
                        pinned: pinned,
                        note: noteCtrl.text.trim(),
                      );
                      final updated = CustomFestivalData(
                        categories: data.categories,
                        dates: [...data.dates, entry],
                      );
                      await CustomFestivalStore.save(updated);
                      data = updated;
                      onDataChanged(updated);
                      if (!ctx.mounted) return;
                      setS(() {
                        titleCtrl.clear();
                        noteCtrl.clear();
                      });
                    },
                    child: const Text('新增紀錄'),
                  ),
                  OutlinedButton(
                    onPressed: () => onDeliverTextFile(
                      'goodday-custom-festivals.json',
                      CustomFestivalStore.exportJson(data),
                      'application/json;charset=utf-8',
                      '已複製自訂資料 JSON（可備份或分享）',
                    ),
                    child: const Text('匯出 JSON'),
                  ),
                  OutlinedButton(
                    onPressed: () => _showImportJsonDialog(
                      context: ctx,
                      currentData: data,
                      onMerged: (merged) {
                        data = merged;
                        onDataChanged(merged);
                        if (ctx.mounted) setS(() {});
                      },
                    ),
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
                        id: 'cat-${DateTime.now().microsecondsSinceEpoch}-${data.categories.length}',
                        name: name,
                        colorToken: 'accent',
                        updatedAt: DateTime.now().toIso8601String(),
                      );
                      final updated = CustomFestivalData(
                        categories: [...data.categories, cat],
                        dates: data.dates,
                      );
                      await CustomFestivalStore.save(updated);
                      data = updated;
                      selectedCategoryId = cat.id;
                      onDataChanged(updated);
                      if (!ctx.mounted) return;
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
                children: data.categories.map((cat) {
                  return FilterChip(
                    label: Text(cat.name),
                    selected: cat.visible,
                    onSelected: (val) async {
                      final updatedCats = data.categories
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
                        dates: data.dates,
                      );
                      await CustomFestivalStore.save(updated);
                      data = updated;
                      onDataChanged(updated);
                      if (ctx.mounted) setS(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text('已儲存 ${data.dates.length} 筆',
                  style: Theme.of(ctx).textTheme.titleSmall),
              ...data.dates.map((item) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${item.pinned ? '📌 ' : ''}${item.title}'),
                    subtitle: Text(
                      '[${categoryName(item.categoryId)}] '
                      '${item.calendarType == 'lunar' ? (item.isLeapMonth ? '農曆閏' : '農曆') : '國曆'} ${item.month}/${item.day}'
                      '${item.note.isNotEmpty ? ' · ${item.note}' : ''}',
                    ),
                    trailing: IconButton(
                      tooltip: '刪除',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () async {
                        final updated = CustomFestivalData(
                          categories: data.categories,
                          dates:
                              data.dates.where((d) => d.id != item.id).toList(),
                        );
                        await CustomFestivalStore.save(updated);
                        data = updated;
                        onDataChanged(updated);
                        if (ctx.mounted) setS(() {});
                      },
                    ),
                  )),
            ],
          ),
        );
      },
    ),
  );
  titleCtrl.dispose();
  noteCtrl.dispose();
  catCtrl.dispose();
}

/// 零定位戶外與生活節奏底部彈窗
Future<void> showSunTimesModal({
  required BuildContext context,
  required DayAlmanac selectedDay,
  required List<CityCoord> cities,
  required UserSettings settings,
  required ValueChanged<UserSettings> onSettingsChanged,
}) {
  final t = context.almanacTheme;
  var cityId = settings.selectedCityId;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final city = cities.firstWhere(
          (c) => c.id == cityId,
          orElse: () => CityCoord.taipei,
        );
        final sun = SunTimesCalc.compute(selectedDay.solarDate, city);
        final tide = SunTimesCalc.tideHint(selectedDay.lunarDay);
        final seasonal = SunTimesCalc.seasonalNote(
          selectedDay.solarTerm,
          selectedDay.lunarMonth,
        );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('戶外與生活節奏（零 GPS）',
                    style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: city.id,
                  decoration: const InputDecoration(
                    labelText: '選擇參考城市（免定位權限）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: cities
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.name}（${c.region}）'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setS(() => cityId = v);
                    onSettingsChanged(settings.copyWith(selectedCityId: v));
                  },
                ),
                const SizedBox(height: 14),
                _ModalInfoRow('日出 / 日落', '${sun.sunrise}  /  ${sun.sunset}'),
                _ModalInfoRow('日照長度', sun.daylightText),
                _ModalInfoRow('清晨黃金時刻', sun.morningGolden),
                _ModalInfoRow('傍晚黃金時刻', sun.eveningGolden),
                _ModalInfoRow('月相', selectedDay.moonPhase),
                _ModalInfoRow('簡易潮汐參考', tide),
                _ModalInfoRow('節氣與時令', seasonal),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// 文史年代雙向換算底部彈窗
Future<void> showEraConverterModal({
  required BuildContext context,
  required DayAlmanac selectedDay,
  required ValueChanged<DateTime> onJumpToDate,
}) async {
  final t = context.almanacTheme;
  var year = selectedDay.solarDate.year;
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
                _ModalInfoRow('西元年', '${era.solarYear} 年'),
                _ModalInfoRow('民國紀年', era.rocText),
                _ModalInfoRow('干支紀年', '${era.ganZhiYear}（生肖${era.zodiac}）'),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: t.accent,
                    foregroundColor: AlmanacTheme.contrastOn(t.accent),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onJumpToDate(DateTime(era.solarYear, 1, 1));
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

class _ModalInfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _ModalInfoRow(this.label, this.value);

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
