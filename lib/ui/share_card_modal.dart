import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/day_almanac.dart';
import '../theme/almanac_themes.dart';
import '../utils/date_format.dart';
import '../utils/file_download.dart';

/// IG 限動（9:16）與 LINE 群組（1:1）美圖分享卡預覽與渲染
Future<void> showShareCardModal(BuildContext context, DayAlmanac day) {
  final t = context.almanacTheme;
  final boundaryKey = GlobalKey();
  var aspect = 1.0; // 1.0 = LINE 1:1, 9/16 = IG 限動
  var cardThemeId = t.id;
  String? renderStatus;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.cardRadius)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final ct = AlmanacTheme.byId(cardThemeId);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          maxChildSize: 0.95,
          builder: (ctx, sc) => ListView(
            controller: sc,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Text('美圖分享卡', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 10),
              SegmentedButton<double>(
                segments: const [
                  ButtonSegment(value: 1.0, label: Text('LINE 方圖 1:1')),
                  ButtonSegment(value: 9 / 16, label: Text('IG 限動 9:16')),
                ],
                selected: {aspect},
                onSelectionChanged: (s) => setS(() {
                  aspect = s.first;
                  renderStatus = null;
                }),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AlmanacThemeId.paper,
                  AlmanacThemeId.dark,
                  AlmanacThemeId.glass,
                  AlmanacThemeId.warmGold,
                ].map((id) {
                  final th = AlmanacTheme.byId(id);
                  return ChoiceChip(
                    label: Text(th.displayName),
                    selected: cardThemeId == id,
                    onSelected: (_) => setS(() => cardThemeId = id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: AspectRatio(
                    aspectRatio: aspect,
                    child: RepaintBoundary(
                      key: boundaryKey,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: ct.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ct.border, width: 1.2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/icons/app_icon_192.png',
                                  width: 24,
                                  height: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '看好日 GoodDay',
                                  style: TextStyle(
                                    color: ct.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${day.solarDateText} · ${day.weekdayText}',
                                  style: TextStyle(
                                    color: ct.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  day.lunarDateText,
                                  style: TextStyle(
                                    color: ct.textPrimary,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${day.yearGanZhi} · ${day.monthGanZhi} · ${day.dayGanZhi}｜${day.chongSha}',
                                  style: TextStyle(
                                    color: ct.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: ct.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: ct.border, width: 0.8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '宜：${day.yi.take(4).join("、")}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ct.yiColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '忌：${day.ji.take(3).join("、")}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ct.jiColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (renderStatus != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    renderStatus!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.yiColor, fontSize: 12),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final txt =
                            '【看好日 GoodDay】\n${day.solarDateText}（${day.weekdayText}）\n農曆：${day.lunarDateText}\n干支：${day.yearGanZhi} · ${day.monthGanZhi} · ${day.dayGanZhi}\n沖煞：${day.chongSha}\n宜：${day.yi.join("、")}\n忌：${day.ji.join("、")}';
                        await Clipboard.setData(ClipboardData(text: txt));
                        if (!context.mounted) return;
                        messenger.showSnackBar(
                          const SnackBar(content: Text('已複製純文字分享內容')),
                        );
                      },
                      icon: const Icon(Icons.copy_outlined, size: 16),
                      label: const Text('複製文字'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: t.accent,
                        foregroundColor: AlmanacTheme.contrastOn(t.accent),
                      ),
                      onPressed: () async {
                        try {
                          final boundary = boundaryKey.currentContext
                              ?.findRenderObject() as RenderRepaintBoundary?;
                          if (boundary == null) return;
                          final img = await boundary.toImage(pixelRatio: 3.0);
                          final bytes = await img.toByteData(
                            format: ui.ImageByteFormat.png,
                          );
                          if (!ctx.mounted) return;
                          if (bytes != null) {
                            final pngBytes = bytes.buffer.asUint8List();
                            final kb = (pngBytes.lengthInBytes / 1024).round();
                            final downloaded = downloadBytesFile(
                              filename:
                                  'goodday-${formatIsoDate(day.solarDate)}.png',
                              bytes: pngBytes,
                              mimeType: 'image/png',
                            );
                            setS(
                              () => renderStatus = downloaded
                                  ? '已產生並開始下載 PNG 圖卡（約 $kb KB）。'
                                  : '已產生高解析 PNG（約 $kb KB），目前環境不支援直接存檔，請截圖分享。',
                            );
                          }
                        } catch (_) {
                          if (!ctx.mounted) return;
                          setS(() => renderStatus = '圖卡已就緒，可直接截圖分享。');
                        }
                      },
                      icon: const Icon(Icons.image_outlined, size: 16),
                      label: const Text('匯出圖卡'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
