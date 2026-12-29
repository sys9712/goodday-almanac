import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../theme/almanac_themes.dart';

/// 全域統一的無陰影細線卡片容器（取代各頁面重複實作的 `_card` / `_sectionCard`）
///
/// 依照專案設計規範，只使用 `ThemeExtension<AlmanacTheme>` 的邊框、圓角與背景色，
/// 並於雲霧玻璃等啟用 `enableBlurSurface` 的主題選擇性套用毛玻璃模糊。
class AlmanacCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool allowBlur;

  const AlmanacCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.allowBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.cardRadius),
        border: Border.all(color: t.border, width: t.borderWidth),
      ),
      child: child,
    );
    if (!allowBlur || !t.enableBlurSurface) return box;
    return ClipRRect(
      borderRadius: BorderRadius.circular(t.cardRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: box,
      ),
    );
  }
}
