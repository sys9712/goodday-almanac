import 'dart:typed_data';

bool saveTextFile({
  required String filename,
  required String content,
  required String mimeType,
}) =>
    false;

bool saveBytesFile({
  required String filename,
  required Uint8List bytes,
  required String mimeType,
}) =>
    false;

bool openUrlImpl(String url) => false;
