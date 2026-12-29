/// 日期格式化與時區安全計算共用工具
///
/// 集中處理 YYYY-MM-DD / YYYYMMDD 格式化與不受夏令時間（DST）影響的
/// 跨日步進、天數差計算，避免各模組重複實作或於 DST 地區出現重複日／少算一天。
library;

/// 將日期格式化為 `YYYY-MM-DD`（補零至固定長度，供假日 JSON key 與文字顯示使用）。
String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// 將日期格式化為 `YYYYMMDD`（供 `.ics` 與 Google Calendar URL 使用）。
String formatCompactDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y$m$d';
}

/// 以日曆日為單位安全加減天數，避免 `Duration(days: n)` 在 DST 轉換日產生偏移。
DateTime addCalendarDays(DateTime date, int days) {
  return DateTime(date.year, date.month, date.day + days);
}

/// 計算 `target` 相對 `base` 的日曆天數差（`target - base`），
/// 透過 UTC 午夜相減，避免春季少 1 小時導致 `.inDays` 無條件捨去。
int calendarDaysBetween(DateTime base, DateTime target) {
  final utcBase = DateTime.utc(base.year, base.month, base.day);
  final utcTarget = DateTime.utc(target.year, target.month, target.day);
  return utcTarget.difference(utcBase).inDays;
}
