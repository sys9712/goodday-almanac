import 'package:material_ui/material_ui.dart';

import '../../theme/almanac_themes.dart';

/// 統一的分類標題元件：左側色條＋選填圖示底徽章，讓重要標題與分類一目了然
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color? color;
  final IconData? icon;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.color,
    this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.almanacTheme;
    final tt = Theme.of(context).textTheme;
    final c = color ?? t.headingColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: subtitle != null ? 30 : 18,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: 8),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.withValues(alpha: t.isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 14, color: c),
          ),
        ],
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: tt.titleSmall?.copyWith(
                  color: c,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: tt.bodySmall?.copyWith(color: t.textSecondary),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
