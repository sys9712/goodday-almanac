import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/countdown_service.dart';

enum ImportMergeStrategy { addOnly, overwrite, skipDuplicates }

class CustomCategory {
  final String id;
  final String name;
  final String colorToken;
  final bool visible;
  final String updatedAt;

  const CustomCategory({
    required this.id,
    required this.name,
    this.colorToken = 'accent',
    this.visible = true,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorToken': colorToken,
        'visible': visible,
        'updatedAt': updatedAt,
      };

  factory CustomCategory.fromJson(Map<String, dynamic> j) => CustomCategory(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '自訂分類',
        colorToken: j['colorToken'] as String? ?? 'accent',
        visible: j['visible'] != false,
        updatedAt: j['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
      );
}

class CustomFestivalEntry {
  final String id;
  final String categoryId;
  final String title;
  final String calendarType; // solar | lunar
  final int? year; // null = yearly repeating; set = single-day memo
  final int month;
  final int day;
  final bool repeatYearly;
  final bool isLeapMonth;
  final bool pinned;
  final int remindDaysBefore;
  final String note;

  const CustomFestivalEntry({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.calendarType,
    this.year,
    required this.month,
    required this.day,
    this.repeatYearly = true,
    this.isLeapMonth = false,
    this.pinned = false,
    this.remindDaysBefore = -1,
    this.note = '',
  });

  CustomDateRef toRef() => CustomDateRef(
        id: id,
        title: title,
        calendarType: calendarType,
        year: year,
        month: month,
        day: day,
        repeatYearly: repeatYearly,
        isLeapMonth: isLeapMonth,
        pinned: pinned,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'title': title,
        'calendarType': calendarType,
        'year': year,
        'month': month,
        'day': day,
        'repeatYearly': repeatYearly,
        'isLeapMonth': isLeapMonth,
        'pinned': pinned,
        'remindDaysBefore': remindDaysBefore,
        'note': note,
      };

  factory CustomFestivalEntry.fromJson(Map<String, dynamic> j) =>
      CustomFestivalEntry(
        id: j['id'] as String? ?? '',
        categoryId: j['categoryId'] as String? ?? 'cat-memo',
        title: j['title'] as String? ?? '',
        calendarType: j['calendarType'] as String? ?? 'solar',
        year: j['year'] as int?,
        month: j['month'] as int? ?? 1,
        day: j['day'] as int? ?? 1,
        repeatYearly: j['repeatYearly'] != false,
        isLeapMonth: j['isLeapMonth'] == true,
        pinned: j['pinned'] == true,
        remindDaysBefore: j['remindDaysBefore'] as int? ?? -1,
        note: j['note'] as String? ?? '',
      );
}

class CustomFestivalData {
  final List<CustomCategory> categories;
  final List<CustomFestivalEntry> dates;

  const CustomFestivalData({
    this.categories = const [],
    this.dates = const [],
  });

  static CustomFestivalData defaults() => CustomFestivalData(
        categories: [
          CustomCategory(
            id: 'cat-family',
            name: '家族生日與紀念日',
            colorToken: 'accent',
            updatedAt: DateTime.now().toIso8601String(),
          ),
          CustomCategory(
            id: 'cat-memo',
            name: '極簡手帳備忘',
            colorToken: 'yiColor',
            updatedAt: DateTime.now().toIso8601String(),
          ),
        ],
      );
}

class ImportPreview {
  final bool valid;
  final String? error;
  final int newCategories;
  final int newDates;
  final int conflicts;
  final CustomFestivalData? parsed;

  const ImportPreview({
    required this.valid,
    this.error,
    this.newCategories = 0,
    this.newDates = 0,
    this.conflicts = 0,
    this.parsed,
  });
}

/// 共用本機 JSON 儲存層：自訂節日、農曆生日與極簡單日手帳備忘
class CustomFestivalStore {
  static const _storageKey = 'almanac_custom_festivals_v2';
  static const formatTag = 'almanac_custom_festivals';
  static const schemaVersion = 2;

  static Future<CustomFestivalData> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return CustomFestivalData.defaults();
      final preview = validateImport(raw, const CustomFestivalData());
      return preview.valid && preview.parsed != null
          ? preview.parsed!
          : CustomFestivalData.defaults();
    } catch (_) {
      return CustomFestivalData.defaults();
    }
  }

  static Future<void> save(CustomFestivalData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, exportJson(data));
    } catch (_) {
      // 無痕模式或受限環境靜默降級
    }
  }

  static String exportJson(CustomFestivalData data) {
    final payload = {
      'format': formatTag,
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'categories': data.categories.map((e) => e.toJson()).toList(),
      'dates': data.dates.map((e) => e.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// 嚴格驗證匯入 JSON（損毀或格式錯誤時絕不覆寫既有本機資料）
  static ImportPreview validateImport(String raw, CustomFestivalData existing) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) {
        return const ImportPreview(valid: false, error: '匯入內容不是合法 JSON 物件。');
      }
      if (map['format'] != formatTag) {
        return const ImportPreview(valid: false, error: '檔案格式標記不符（非看好日匯出檔）。');
      }
      final ver = map['schemaVersion'];
      if (ver is! int || (ver != 1 && ver != 2)) {
        return const ImportPreview(valid: false, error: '不支援的 schemaVersion 版本。');
      }

      final rawCats = map['categories'];
      final rawDates = map['dates'];
      if ((rawCats != null && rawCats is! List) ||
          (rawDates != null && rawDates is! List)) {
        return const ImportPreview(valid: false, error: 'categories 或 dates 欄位格式錯誤。');
      }

      final cats = <CustomCategory>[];
      for (final e in (rawCats as List<dynamic>? ?? const [])) {
        if (e is! Map<String, dynamic>) {
          return const ImportPreview(valid: false, error: '分類項目格式錯誤。');
        }
        final c = CustomCategory.fromJson(e);
        if (c.id.isNotEmpty) cats.add(c);
      }

      final dates = <CustomFestivalEntry>[];
      for (final e in (rawDates as List<dynamic>? ?? const [])) {
        if (e is! Map<String, dynamic>) {
          return const ImportPreview(valid: false, error: '日期項目格式錯誤。');
        }
        final d = CustomFestivalEntry.fromJson(e);
        if (d.id.isEmpty || d.title.isEmpty) continue;
        if (d.calendarType != 'solar' && d.calendarType != 'lunar') {
          return ImportPreview(
            valid: false,
            error: '項目「${d.title}」的曆法類型無效（僅支援 solar / lunar）。',
          );
        }
        final maxDay = d.calendarType == 'lunar' ? 30 : 31;
        if (d.month < 1 || d.month > 12 || d.day < 1 || d.day > maxDay) {
          return ImportPreview(
            valid: false,
            error: '項目「${d.title}」的月日超出合法範圍（${d.month}/${d.day}）。',
          );
        }
        if (d.calendarType == 'solar' && d.year != null) {
          final realMax = DateTime(d.year!, d.month + 1, 0).day;
          if (d.day > realMax) {
            return ImportPreview(
              valid: false,
              error: '項目「${d.title}」的國曆日期不存在（${d.year}-${d.month}-${d.day}）。',
            );
          }
        }
        dates.add(d);
      }

      final existingCatIds = existing.categories.map((e) => e.id).toSet();
      final existingDateIds = existing.dates.map((e) => e.id).toSet();
      final newCats = cats.where((c) => !existingCatIds.contains(c.id)).length;
      final conflicts = dates.where((d) => existingDateIds.contains(d.id)).length;
      final newDates = dates.length - conflicts;

      return ImportPreview(
        valid: true,
        newCategories: newCats,
        newDates: newDates,
        conflicts: conflicts,
        parsed: CustomFestivalData(categories: cats, dates: dates),
      );
    } catch (_) {
      return const ImportPreview(valid: false, error: 'JSON 解析失敗，檔案可能已損毀。');
    }
  }

  static CustomFestivalData merge(
    CustomFestivalData existing,
    CustomFestivalData incoming,
    ImportMergeStrategy strategy,
  ) {
    final catMap = {for (final c in existing.categories) c.id: c};
    for (final c in incoming.categories) {
      if (!catMap.containsKey(c.id) || strategy == ImportMergeStrategy.overwrite) {
        catMap[c.id] = c;
      }
    }

    final dateMap = {for (final d in existing.dates) d.id: d};
    final nowStamp = DateTime.now().microsecondsSinceEpoch;
    var seq = 0;

    for (final d in incoming.dates) {
      if (!dateMap.containsKey(d.id)) {
        dateMap[d.id] = d;
      } else if (strategy == ImportMergeStrategy.overwrite) {
        dateMap[d.id] = d;
      } else if (strategy == ImportMergeStrategy.addOnly) {
        // 使用遞增序號並檢查碰撞，避免在 Web/JS 毫秒時鐘解析度下覆蓋同批匯入項目
        var candidateId = '${d.id}-$nowStamp-${seq++}';
        while (dateMap.containsKey(candidateId)) {
          candidateId = '${d.id}-$nowStamp-${seq++}';
        }
        final copy = CustomFestivalEntry(
          id: candidateId,
          categoryId: d.categoryId,
          title: d.title,
          calendarType: d.calendarType,
          year: d.year,
          month: d.month,
          day: d.day,
          repeatYearly: d.repeatYearly,
          isLeapMonth: d.isLeapMonth,
          pinned: d.pinned,
          remindDaysBefore: d.remindDaysBefore,
          note: d.note,
        );
        dateMap[copy.id] = copy;
      }
    }

    return CustomFestivalData(
      categories: catMap.values.toList(),
      dates: dateMap.values.toList(),
    );
  }
}
