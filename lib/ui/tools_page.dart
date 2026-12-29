import 'dart:convert';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/colophon_formatter.dart';
import '../core/countdown_service.dart';
import '../core/ics_exporter.dart';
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
import 'tools_modals.dart';
import 'widgets/almanac_card.dart';
import 'widgets/section_header.dart';

/// Phase 2 & 3 工具中心：萬能搜尋、吉日查詢、連假攻略、拜拜齋期、自訂手帳、農曆生日 .ics、戶外節奏、年代換算、美圖分享卡、倒數與落款
class ToolsPage extends StatefulWidget {
  final DayAlmanac selectedDay;
  final UserSettings settings;
  final ValueChanged<DateTime> onJumpToDate;
  final ValueChanged<DateTime>? onSyncDate;
  final ValueChanged<UserSettings> onSettingsChanged;

  const ToolsPage({
    super.key,
    required this.selectedDay,
    required this.settings,
    required this.onJumpToDate,
    this.onSyncDate,
    required this.onSettingsChanged,
  });

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final _searchCtrl = TextEditingController();
  late final List<int> _holidayYears = [
    DateTime.now().year,
    DateTime.now().year + 1,
  ];

  List<FestivalItem> _festivals = const [];
  List<CityCoord> _cities = const [CityCoord.taipei];
  Map<int, Set<String>> _holidaysByYear = const {};
  Map<int, Set<String>> _makeupByYear = const {};
  String _loadedRegion = 'TW';
  CustomFestivalData _customData = const CustomFestivalData();
  List<CountdownItem> _countdowns = const [];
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
    } else if (!setEquals(
      oldWidget.settings.enabledFestivalCategories,
      widget.settings.enabledFestivalCategories,
    )) {
      _refreshCountdowns();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Set<String> _mergedOffDays() => {
        for (final s in _holidaysByYear.values) ...s,
      };

  Set<String> _mergedMakeupDays() => {
        for (final s in _makeupByYear.values) ...s,
      };

  void _refreshCountdowns() {
    _countdowns = CountdownService.upcoming(
      today: DateTime.now(),
      festivals: _festivals,
      enabledCategories: widget.settings.enabledFestivalCategories,
      customDates: _customData.dates.map((e) => e.toRef()).toList(),
      maxItems: 5,
    );
  }

  Future<void> _loadData() async {
    final region = widget.settings.primaryRegion;
    final fests = await HolidayRepository.loadFestivals();
    final holidaysMap = <int, Set<String>>{};
    final makeupMap = <int, Set<String>>{};
    for (final y in _holidayYears) {
      holidaysMap[y] = await HolidayRepository.offDaySet(region, y);
      makeupMap[y] = await HolidayRepository.makeupDaySet(region, y);
    }
    final custom = await CustomFestivalStore.load();
    List<CityCoord> cities = const [CityCoord.taipei];
    try {
      final raw = await rootBundle.loadString('assets/data/cities.json');
      cities = (jsonDecode(raw) as List<dynamic>)
          .map((e) => CityCoord.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {}
    if (!mounted || region != widget.settings.primaryRegion) return;
    setState(() {
      _loadedRegion = region;
      _festivals = fests;
      _cities = cities;
      _holidaysByYear = holidaysMap;
      _makeupByYear = makeupMap;
      _customData = custom;
      _refreshCountdowns();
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
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(fallbackMsg)));
  }

  Future<void> _openGoogleCalendar(
    String title,
    DateTime date,
    String details,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final url = IcsExporter.googleCalendarUrl(
      title: title,
      date: date,
      details: details,
    ).toString();
    final opened = openExternalUrl(url);
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('已複製 Google 日曆連結，貼到瀏覽器即可新增')),
      );
    }
  }

  void _runSearch(String q) {
    setState(() {
      _searchHits = QuickSearchEngine.search(
        query: q,
        today: DateTime.now(),
        festivals: _festivals,
        holidayDates: _mergedOffDays(),
        makeupDates: _mergedMakeupDays(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;
    final colophons = ColophonFormatter.buildFormats(widget.selectedDay);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        AlmanacCard(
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
                onTap: () => showAuspiciousModal(
                  context: context,
                  holidayDates: _mergedOffDays(),
                  makeupDates: _mergedMakeupDays(),
                  onOpenGoogleCalendar: _openGoogleCalendar,
                  onJumpToDate: widget.onJumpToDate,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.beach_access_outlined,
                title: '連假攻略',
                subtitle: '請 X 休 Y',
                accentColor: t.holidayColor,
                onTap: () => showLeaveModal(
                  context: context,
                  loadedRegion: _loadedRegion,
                  years: _holidayYears,
                  holidaysByYear: _holidaysByYear,
                  makeupByYear: _makeupByYear,
                ),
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
                onTap: () => showFastingModal(
                  context: context,
                  onDeliverTextFile: _deliverTextFile,
                  onJumpToDate: widget.onJumpToDate,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.bookmark_add_outlined,
                title: '自訂手帳',
                subtitle: '生日・備忘・JSON',
                accentColor: t.customColor,
                onTap: () => showCustomFestivalModal(
                  context: context,
                  selectedDay: widget.selectedDay,
                  initialData: _customData,
                  onDataChanged: (updated) {
                    if (!mounted) return;
                    setState(() {
                      _customData = updated;
                      _refreshCountdowns();
                    });
                  },
                  onDeliverTextFile: _deliverTextFile,
                ),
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
                onTap: () => showSunTimesModal(
                  context: context,
                  selectedDay: widget.selectedDay,
                  cities: _cities,
                  settings: widget.settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickTile(
                icon: Icons.history_edu_outlined,
                title: '年代換算',
                subtitle: '西元・民國・干支',
                accentColor: t.headingColor,
                onTap: () => showEraConverterModal(
                  context: context,
                  selectedDay: widget.selectedDay,
                  onJumpToDate: widget.onJumpToDate,
                ),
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
                onTap: () => showLunarIcsModal(
                  context: context,
                  selectedDay: widget.selectedDay,
                  onDeliverTextFile: _deliverTextFile,
                ),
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
        AlmanacCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: '近期節日與紀念日倒數',
                icon: Icons.hourglass_bottom_outlined,
                color: t.sundayColor,
              ),
              const SizedBox(height: 8),
              if (_countdowns.isEmpty)
                Text('目前無即將到來項目，可至「設定」開啟節慶分類。', style: tt.bodySmall)
              else
                ..._countdowns.map((c) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${c.pinned ? '📌 ' : ''}${c.title}'),
                      subtitle: Text(c.subtitle),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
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
                            color: c.daysLeft == 0
                                ? AlmanacTheme.contrastOn(t.holidayColor)
                                : t.yiColor,
                          ),
                        ),
                      ),
                      onTap: () => widget.onJumpToDate(c.date),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AlmanacCard(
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
                            onDateSelected: widget.onSyncDate,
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
                      if (!context.mounted) return;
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
