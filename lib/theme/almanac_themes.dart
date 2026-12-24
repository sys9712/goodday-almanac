import 'package:material_ui/material_ui.dart';

/// 好日（GoodDay Almanac）六套主題識別碼（直接任選，無雙預設模式）
enum AlmanacThemeId {
  paper,
  dark,
  glass,
  highContrast,
  celadon,
  warmGold,
}

/// 全域去 Material 化設計變數（Design Tokens）
/// 嚴禁在 UI 寫死色碼或套用厚重陰影。
@immutable
class AlmanacTheme extends ThemeExtension<AlmanacTheme> {
  final AlmanacThemeId id;
  final String displayName;
  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color yiColor;
  final Color yiBg;
  final Color jiColor;
  final Color jiBg;
  final double borderWidth;
  final double cardRadius;
  final bool enablePaperTexture;
  final bool enableBlurSurface;

  const AlmanacTheme({
    required this.id,
    required this.displayName,
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.yiColor,
    required this.yiBg,
    required this.jiColor,
    required this.jiBg,
    required this.borderWidth,
    required this.cardRadius,
    required this.enablePaperTexture,
    required this.enableBlurSurface,
  });

  static const paper = AlmanacTheme(
    id: AlmanacThemeId.paper,
    displayName: '宣紙極簡',
    background: Color(0xFFF8F5EE),
    surface: Color(0xFFFDFBF7),
    border: Color(0xFFE2DDD2),
    textPrimary: Color(0xFF1E1E1E),
    textSecondary: Color(0xFF5F5B53),
    accent: Color(0xFFB83B3B),
    yiColor: Color(0xFF2F5D50),
    yiBg: Color(0xFFEAF2EF),
    jiColor: Color(0xFFB83B3B),
    jiBg: Color(0xFFFAECEC),
    borderWidth: 0.8,
    cardRadius: 12.0,
    enablePaperTexture: true,
    enableBlurSurface: false,
  );

  static const dark = AlmanacTheme(
    id: AlmanacThemeId.dark,
    displayName: '黛藍墨夜',
    background: Color(0xFF151922),
    surface: Color(0xFF1E2430),
    border: Color(0xFF30394A),
    textPrimary: Color(0xFFECE7DD),
    textSecondary: Color(0xFFA7B0C0),
    accent: Color(0xFFD16A63),
    yiColor: Color(0xFF7BB8A4),
    yiBg: Color(0xFF1E332D),
    jiColor: Color(0xFFE07A73),
    jiBg: Color(0xFF382325),
    borderWidth: 0.8,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const glass = AlmanacTheme(
    id: AlmanacThemeId.glass,
    displayName: '毛玻璃現代',
    background: Color(0xFFECEFF4),
    surface: Color(0xB3FFFFFF),
    border: Color(0x99FFFFFF),
    textPrimary: Color(0xFF1D222C),
    textSecondary: Color(0xFF566070),
    accent: Color(0xFFC24949),
    yiColor: Color(0xFF28725D),
    yiBg: Color(0x1F28725D),
    jiColor: Color(0xFFC24949),
    jiBg: Color(0x1FC24949),
    borderWidth: 1.0,
    cardRadius: 16.0,
    enablePaperTexture: false,
    enableBlurSurface: true,
  );

  static const highContrast = AlmanacTheme(
    id: AlmanacThemeId.highContrast,
    displayName: '高對比長輩',
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFF111111),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF222222),
    accent: Color(0xFFA00000),
    yiColor: Color(0xFF004D2A),
    yiBg: Color(0xFFE6F4EC),
    jiColor: Color(0xFF990000),
    jiBg: Color(0xFFFDEAEA),
    borderWidth: 1.5,
    cardRadius: 8.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const celadon = AlmanacTheme(
    id: AlmanacThemeId.celadon,
    displayName: '青瓷水墨',
    background: Color(0xFFEDF2F0),
    surface: Color(0xFFF7FAF9),
    border: Color(0xFFCBD8D3),
    textPrimary: Color(0xFF1D2B27),
    textSecondary: Color(0xFF4F6560),
    accent: Color(0xFF2C6B5E),
    yiColor: Color(0xFF235D4F),
    yiBg: Color(0xFFE0EFEA),
    jiColor: Color(0xFFA94A4A),
    jiBg: Color(0xFFF8E8E8),
    borderWidth: 0.8,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const warmGold = AlmanacTheme(
    id: AlmanacThemeId.warmGold,
    displayName: '赤金暖韻',
    background: Color(0xFFFAF2E6),
    surface: Color(0xFFFFFAF2),
    border: Color(0xFFE5D2B5),
    textPrimary: Color(0xFF2D2118),
    textSecondary: Color(0xFF6B5644),
    accent: Color(0xFFB56E22),
    yiColor: Color(0xFF2F634F),
    yiBg: Color(0xFFE8F1EC),
    jiColor: Color(0xFFB23B32),
    jiBg: Color(0xFFFAEAE7),
    borderWidth: 0.8,
    cardRadius: 12.0,
    enablePaperTexture: true,
    enableBlurSurface: false,
  );

  static AlmanacTheme byId(AlmanacThemeId id) {
    return switch (id) {
      AlmanacThemeId.paper => paper,
      AlmanacThemeId.dark => dark,
      AlmanacThemeId.glass => glass,
      AlmanacThemeId.highContrast => highContrast,
      AlmanacThemeId.celadon => celadon,
      AlmanacThemeId.warmGold => warmGold,
    };
  }

  /// 系統預設字型優先（零額外 CJK 字型包體負擔）
  ThemeData toThemeData() {
    final isDark = id == AlmanacThemeId.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: accent,
        onPrimary: Colors.white,
        secondary: yiColor,
        onSecondary: Colors.white,
        error: jiColor,
        onError: Colors.white,
        surface: surface,
        onSurface: textPrimary,
      ),
      scaffoldBackgroundColor: background,
      dividerTheme: DividerThemeData(
        color: border,
        thickness: borderWidth,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: accent.withValues(alpha: 0.14),
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? accent : textSecondary);
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[this],
    );
  }

  @override
  AlmanacTheme copyWith({
    AlmanacThemeId? id,
    String? displayName,
    Color? background,
    Color? surface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? yiColor,
    Color? yiBg,
    Color? jiColor,
    Color? jiBg,
    double? borderWidth,
    double? cardRadius,
    bool? enablePaperTexture,
    bool? enableBlurSurface,
  }) {
    return AlmanacTheme(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      yiColor: yiColor ?? this.yiColor,
      yiBg: yiBg ?? this.yiBg,
      jiColor: jiColor ?? this.jiColor,
      jiBg: jiBg ?? this.jiBg,
      borderWidth: borderWidth ?? this.borderWidth,
      cardRadius: cardRadius ?? this.cardRadius,
      enablePaperTexture: enablePaperTexture ?? this.enablePaperTexture,
      enableBlurSurface: enableBlurSurface ?? this.enableBlurSurface,
    );
  }

  @override
  AlmanacTheme lerp(ThemeExtension<AlmanacTheme>? other, double t) {
    if (other is! AlmanacTheme) return this;
    return AlmanacTheme(
      id: t < 0.5 ? id : other.id,
      displayName: t < 0.5 ? displayName : other.displayName,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      yiColor: Color.lerp(yiColor, other.yiColor, t)!,
      yiBg: Color.lerp(yiBg, other.yiBg, t)!,
      jiColor: Color.lerp(jiColor, other.jiColor, t)!,
      jiBg: Color.lerp(jiBg, other.jiBg, t)!,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      enablePaperTexture: t < 0.5 ? enablePaperTexture : other.enablePaperTexture,
      enableBlurSurface: t < 0.5 ? enableBlurSurface : other.enableBlurSurface,
    );
  }
}

extension AlmanacThemeContext on BuildContext {
  AlmanacTheme get almanacTheme =>
      Theme.of(this).extension<AlmanacTheme>() ?? AlmanacTheme.paper;
}
