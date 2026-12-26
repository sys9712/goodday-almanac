import 'package:material_ui/material_ui.dart';

import '../../theme/almanac_themes.dart';

/// 書畫落款直排預覽元件（由上而下、由右而左）
class VerticalColophonPreview extends StatelessWidget {
  final String text;
  final int maxCharsPerColumn;
  final TextStyle? textStyle;
  final double columnSpacing;
  final double charSpacing;
  final String? sealChar;

  const VerticalColophonPreview({
    super.key,
    required this.text,
    this.maxCharsPerColumn = 8,
    this.textStyle,
    this.columnSpacing = 14,
    this.charSpacing = 4,
    this.sealChar,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = text.replaceAll(' ', '');
    final chars = trimmed.characters.toList();
    if (chars.isEmpty) return const SizedBox.shrink();

    final t = context.almanacTheme;
    final columns = <List<String>>[];
    for (var i = 0; i < chars.length; i += maxCharsPerColumn) {
      final end = (i + maxCharsPerColumn < chars.length)
          ? i + maxCharsPerColumn
          : chars.length;
      columns.add(chars.sublist(i, end));
    }

    final effectiveStyle = textStyle ??
        Theme.of(context).textTheme.headlineSmall?.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: t.textPrimary,
            );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: TextDirection.rtl,
        children: [
          for (var c = 0; c < columns.length; c++) ...[
            if (c > 0) SizedBox(width: columnSpacing),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var r = 0; r < columns[c].length; r++) ...[
                  if (r > 0) SizedBox(height: charSpacing),
                  Text(columns[c][r], style: effectiveStyle),
                ],
                if (c == columns.length - 1 &&
                    sealChar != null &&
                    sealChar!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: t.accent, width: 1.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      sealChar!.characters.first,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: t.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
