import 'tray_sync_stub.dart' if (dart.library.js_interop) 'tray_sync_web.dart';

/// 將今日農曆與宜忌摘要同步至單檔 Web 啟動器系統列（非該環境時靜默略過）
Future<void> syncTrayInfo({
  required String tooltip,
  required String summary,
}) =>
    postTrayInfo(tooltip: tooltip, summary: summary);
