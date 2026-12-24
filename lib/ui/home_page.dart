import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/almanac_engine.dart';
import '../data/yi_ji_dict.dart';
import '../models/day_almanac.dart';
import '../models/user_settings.dart';
import '../theme/almanac_themes.dart';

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
  late DateTime _selectedDate;
  late DayAlmanac _almanac;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _almanac = AlmanacEngine.getDay(_selectedDate);
  }

  void _selectDate(DateTime date) {
    try {
      final next = AlmanacEngine.getDay(date);
      HapticFeedback.lightImpact();
      setState(() {
        _selectedDate = next.solarDate;
        _almanac = next;
      });
    } on AlmanacRangeException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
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

  Future<void> _openSolarPicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(AlmanacEngine.minYear, 1, 1),
      lastDate: DateTime(AlmanacEngine.maxYear, 12, 31),
    );
    if (picked != null) _selectDate(picked);
  }

  void _openSettingsSheet() {
    final t = context.almanacTheme;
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
              Text(
                '模式與外觀設定',
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '雙預設模式',
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _ChoiceChipButton(
                    label: '現代模式（年輕人／一般）',
                    selected: !widget.settings.isElderMode,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.switchProfile(AlmanacProfileMode.modern),
                      );
                      Navigator.pop(ctx);
                    },
                  ),
                  _ChoiceChipButton(
                    label: '長輩模式（大字高對比）',
                    selected: widget.settings.isElderMode,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.switchProfile(AlmanacProfileMode.elder),
                      );
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '主題（只換皮不換骨）',
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AlmanacThemeId.values.map((id) {
                  final theme = AlmanacTheme.byId(id);
                  return _ChoiceChipButton(
                    label: theme.displayName,
                    selected: widget.settings.themeId == id,
                    onTap: () {
                      widget.onSettingsChanged(
                        widget.settings.copyWith(themeId: id),
                      );
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                '字體大小',
                style: TextStyle(color: t.textSecondary, fontSize: 13),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel({required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.all(18)}) {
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
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: box,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final isElder = widget.settings.isElderMode;
    final d = _almanac;
    final today = DateTime.now();
    final isToday = _selectedDate.year == today.year &&
        _selectedDate.month == today.month &&
        _selectedDate.day == today.day;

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
            if (!isElder) ...[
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
        actions: [
          if (!isToday)
            TextButton(
              onPressed: () => _selectDate(today),
              child: Text('今', style: TextStyle(color: t.accent, fontWeight: FontWeight.w700)),
            ),
          Semantics(
            label: '切換國曆日期',
            button: true,
            child: IconButton(
              tooltip: '切換日期',
              onPressed: _openSolarPicker,
              icon: const Icon(Icons.calendar_today_outlined, size: 20),
            ),
          ),
          Semantics(
            label: '切換模式與主題設定',
            button: true,
            child: IconButton(
              tooltip: '模式與外觀',
              onPressed: _openSettingsSheet,
              icon: const Icon(Icons.tune_rounded, size: 22),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: '前一天',
                            onPressed: () => _selectDate(
                              _selectedDate.subtract(const Duration(days: 1)),
                            ),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              '${d.solarDateText} · ${d.weekdayText}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: t.textSecondary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: '後一天',
                            onPressed: () => _selectDate(
                              _selectedDate.add(const Duration(days: 1)),
                            ),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.lunarDateText,
                                  style: TextStyle(
                                    color: t.textPrimary,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${d.yearGanZhi}（${d.zodiac}）· ${d.monthGanZhi} · ${d.dayGanZhi}',
                                  style: TextStyle(color: t.textSecondary),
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
                              style: TextStyle(
                                color: t.accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetaPill(label: '沖煞', value: d.chongSha),
                          _MetaPill(label: '節氣', value: d.nextSolarTermHint),
                          if (!isElder) _MetaPill(label: '月相', value: d.moonPhase),
                        ],
                      ),
                      Divider(height: 28, color: t.border, thickness: t.borderWidth),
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
                                  isElder ? '展開詳細黃曆與時辰' : '詳細黃曆與十二時辰',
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
                                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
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
                                    ...d.hours.map((h) {
                                      final lucky = h.fortune == '吉';
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: t.border,
                                            width: t.borderWidth,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 58,
                                              child: Text(
                                                '${h.hourBranch}時',
                                                style: TextStyle(
                                                  color: t.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                '${h.timeRange} · ${h.ganZhi}',
                                                style: TextStyle(
                                                  color: t.textSecondary,
                                                  fontSize: 12,
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: lucky ? t.yiBg : t.jiBg,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                h.fortune,
                                                style: TextStyle(
                                                  color: lucky ? t.yiColor : t.jiColor,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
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
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChipButton({
    required this.label,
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
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? t.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? t.accent : t.border,
            width: t.borderWidth,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : t.textPrimary,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
