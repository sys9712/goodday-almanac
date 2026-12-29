import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

bool _triggerBlobDownload(web.Blob blob, String filename) {
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  anchor.click();
  web.URL.revokeObjectURL(url);
  return true;
}

bool saveTextFile({
  required String filename,
  required String content,
  required String mimeType,
}) {
  try {
    final blob = web.Blob(
      [content.toJS].toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    return _triggerBlobDownload(blob, filename);
  } catch (_) {
    return false;
  }
}

bool saveBytesFile({
  required String filename,
  required Uint8List bytes,
  required String mimeType,
}) {
  try {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    return _triggerBlobDownload(blob, filename);
  } catch (_) {
    return false;
  }
}

bool openUrlImpl(String url) {
  try {
    web.window.open(url, '_blank');
    return true;
  } catch (_) {
    return false;
  }
}
