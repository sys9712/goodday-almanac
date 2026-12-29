import 'dart:convert';
import 'dart:io';

/// 解析單行 RFC 4180 CSV（支援引號內逗號與跳脫雙引號 `""`）。
List<String> _parseCsvLine(String line) {
  final cols = <String>[];
  final buf = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '"') {
      if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
        buf.write('"');
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch == ',' && !inQuotes) {
      cols.add(buf.toString().trim());
      buf.clear();
    } else {
      buf.write(ch);
    }
  }
  cols.add(buf.toString().trim());
  return cols;
}

/// 台灣行政院人事行政總處 CSV → 專案統一假日 JSON 轉檔腳本
/// 用法：`dart run tools/convert_dgpa_holidays.dart <input.csv> <year> <output.json>`
void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln(
      '用法: dart run tools/convert_dgpa_holidays.dart <input.csv> <year> <output.json>',
    );
    exitCode = 64;
    return;
  }

  final inputPath = args[0];
  final year = int.parse(args[1]);
  final outputPath = args[2];
  final lines = File(inputPath).readAsLinesSync();
  final items = <Map<String, dynamic>>[];

  for (var i = 1; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    final cols = _parseCsvLine(line);
    if (cols.length < 4) continue;
    final rawDate = cols[0];
    if (!RegExp(r'^\d{8}$').hasMatch(rawDate)) continue;
    final formatted =
        '${rawDate.substring(0, 4)}-${rawDate.substring(4, 6)}-${rawDate.substring(6, 8)}';
    final isOff = cols[2] == '2' || cols[2] == '是';
    final note = cols[3];
    if (note.isEmpty) continue; // 略過一般例假日與無備註工作日
    final isMakeup = note.contains('補行上班') || note.contains('補班');
    items.add({
      'date': formatted,
      'name': note,
      'type': isMakeup ? 'makeup_work' : 'national_holiday',
      'isOffDay': isOff && !isMakeup,
    });
  }

  final payload = {
    'region': 'TW',
    'year': year,
    'source': 'dgpa',
    'items': items,
  };
  File(outputPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(payload));
  stdout.writeln('已轉換 ${items.length} 筆假日／補班資料 → $outputPath');
}
