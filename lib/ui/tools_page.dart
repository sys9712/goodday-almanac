import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auspicious_finder.dart';
import '../core/colophon_formatter.dart';
import '../core/countdown_service.dart';
import '../core/fasting_filter.dart';
import '../core/ics_exporter.dart';
import '../core/leave_optimizer.dart';
import '../core/quick_search_engine.dart';
import '../core/variable_festival_calc.dart';
import '../data/custom_festival_store.dart';
import '../data/holiday_repository.dart';
import '../models/day_almanac.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';

/// Phase 2 工具中心：萬能搜尋、吉日查詢、連假攻略、節日倒數與拜拜齋期、落款、自訂節日與極簡手帳
class ToolsPage extends StatefulWidget {
  final DayAlmanac selectedDay;
  final UserSettings settings;
  final ValueChanged<DateTime> onJumpToDate;

  const ToolsPage({
    super.key,
    required this.selectedDay,
    required this.settings,
    required this.onJumpToDate,
  });

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final _searchCtrl = TextEditingController();
  List<FestivalItem> _festivals = const [];
  Set<String> _holidays2026 = const {};
  Set<String> _holidays2027 = const {};
  CustomFestivalData _customData = const CustomFestivalData();
  List<QuickSearchResult> _searchHits = const [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final fests = await HolidayRepository.loadFestivals();
    final h26 = await HolidayRepository.offDaySet('TW', 2026);
    final h27 = await HolidayRepository.offDaySet('TW', 2027);
    final custom = await CustomFestivalStore.load();
    if (!mounted) return;
    setState(() {
      _festivals = fests;
      _holidays2026 = h26;
      _holidays2027 = h27;
      _customData = custom;
    });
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
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          widget.onJumpToDate(d.solarDate);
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
                        '連假請假攻略（TW）',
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
                        await Clipboard.setData(ClipboardData(text: ics));
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('已複製 .ics 內容（可存為 .ics 匯入行事曆）')),
                        );
                      },
                      icon: const Icon(Icons.event_available_outlined, size: 16),
                      label: const Text('複製 .ics'),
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

  Future<void> _openCustomModal() async {
    final t = context.almanacTheme;
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var calType = 'lunar';
    var repeat = true;
    var pinned = true;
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
          initialChildSize: 0.82,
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
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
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
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: CustomFestivalStore.exportJson(_customData)),
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已複製自訂資料 JSON（可備份或分享）')),
                      );
                    },
                    child: const Text('匯出 JSON'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('已儲存 ${_customData.dates.length} 筆', style: Theme.of(ctx).textTheme.titleSmall),
              ..._customData.dates.map((item) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${item.pinned ? '📌 ' : ''}${item.title}'),
                    subtitle: Text(
                      '${item.calendarType == 'lunar' ? '農曆' : '國曆'} ${item.month}/${item.day}'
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
              Text('萬能快捷搜尋（離線）', style: tt.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _searchCtrl,
                onChanged: _runSearch,
                decoration: InputDecoration(
                  hintText: '試試：搬家 週末、開市 排除虎、中秋、下個初一',
                  isDense: true,
                  prefixIcon: const Icon(Icons.search, size: 20),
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
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.event_available_outlined,
                title: '吉日查詢',
                subtitle: '排除生肖・LINE',
                onTap: _openAuspiciousModal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.beach_access_outlined,
                title: '連假攻略',
                subtitle: '請 X 休 Y',
                onTap: _openLeaveModal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                icon: Icons.self_improvement_outlined,
                title: '拜拜齋期',
                subtitle: '天赦・六齋・.ics',
                onTap: _openFastingModal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.bookmark_add_outlined,
                title: '自訂手帳',
                subtitle: '生日・備忘・JSON',
                onTap: _openCustomModal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('近期節日與紀念日倒數', style: tt.titleSmall),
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
                          color: c.daysLeft == 0 ? t.accent : t.yiBg,
                          borderRadius: BorderRadius.circular(999),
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
              Text(
                '一鍵落款日期（${widget.selectedDay.lunarDateText}）',
                style: tt.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: colophons.map((text) {
                  return ActionChip(
                    avatar: const Icon(Icons.copy_outlined, size: 14),
                    label: Text(text),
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
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(t.cardRadius),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(t.cardRadius),
          border: Border.all(color: t.border, width: t.borderWidth),
        ),
        child: Row(
          children: [
            Icon(icon, color: t.accent, size: 22),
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
