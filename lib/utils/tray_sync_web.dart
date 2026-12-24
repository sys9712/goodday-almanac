import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<void> postTrayInfo({
  required String tooltip,
  required String summary,
}) async {
  try {
    final init = web.RequestInit(
      method: 'POST',
      headers: {'Content-Type': 'application/json'}.jsify()! as web.HeadersInit,
      body: jsonEncode({'tooltip': tooltip, 'summary': summary}).toJS,
    );
    await web.window.fetch('/_tray'.toJS, init).toDart;
  } catch (_) {
    // 非單檔啟動器環境（如純靜態 PWA）時靜默略過
  }
}
