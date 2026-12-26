import 'file_download_stub.dart' if (dart.library.js_interop) 'file_download_web.dart';

/// 下載文字檔（Web 直接觸發瀏覽器下載；原生端回傳 false 由呼叫端改複製剪貼簿）
bool downloadTextFile({
  required String filename,
  required String content,
  String mimeType = 'text/plain;charset=utf-8',
}) =>
    saveTextFile(filename: filename, content: content, mimeType: mimeType);

/// 開啟外部網址（Web 開新分頁；原生端回傳 false 由呼叫端改複製網址）
bool openExternalUrl(String url) => openUrlImpl(url);
