import 'package:material_ui/material_ui.dart';

/// 好日（GoodDay Almanac）八套主題識別碼（全部四個中文字）
enum AlmanacThemeId {
  paper,
  dark,
  glass,
  highContrast,
  celadon,
  warmGold,
  sakura,
  forest,
}

/// 全域去 Material 化設計變數（Design Tokens）與 UI/UX Pro Max 字體層級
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

  /// 降低透明度至 92.5%（0xEC），搭配清晰細邊框，避免與底層內容混色
  static const glass = AlmanacTheme(
    id: AlmanacThemeId.glass,
    displayName: '雲霧玻璃',
    background: Color(0xFFE4E9F0),
    surface: Color(0xECFFFFFF),
    border: Color(0xFFD4DCE6),
    textPrimary: Color(0xFF1D222C),
    textSecondary: Color(0xFF566070),
    accent: Color(0xFFC24949),
    yiColor: Color(0xFF28725D),
    yiBg: Color(0xFFE7F2EE),
    jiColor: Color(0xFFC24949),
    jiBg: Color(0xFFF9ECEC),
    borderWidth: 1.0,
    cardRadius: 16.0,
    enablePaperTexture: false,
    enableBlurSurface: true,
  );

  static const highContrast = AlmanacTheme(
    id: AlmanacThemeId.highContrast,
    displayName: '清晰高對',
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

  static const sakura = AlmanacTheme(
    id: AlmanacThemeId.sakura,
    displayName: '櫻粉和風',
    background: Color(0xFFFBF2F3),
    surface: Color(0xFFFFFAFB),
    border: Color(0xFFEAD4D7),
    textPrimary: Color(0xFF2F2124),
    textSecondary: Color(0xFF6E575C),
    accent: Color(0xFFC05C6B),
    yiColor: Color(0xFF336658),
    yiBg: Color(0xFFEAF3F0),
    jiColor: Color(0xFFB84556),
    jiBg: Color(0xFFFBECED),
    borderWidth: 0.8,
    cardRadius: 14.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const forest = AlmanacTheme(
    id: AlmanacThemeId.forest,
    displayName: '松煙竹韻',
    background: Color(0xFFEFEFE9),
    surface: Color(0xFFF8F8F4),
    border: Color(0xFFD2D5C7),
    textPrimary: Color(0xFF242B22),
    textSecondary: Color(0xFF5A6356),
    accent: Color(0xFF4A6B46),
    yiColor: Color(0xFF326243),
    yiBg: Color(0xFFE5F0E8),
    jiColor: Color(0xFFA8473F),
    jiBg: Color(0xFFF7EAE8),
    borderWidth: 0.8,
    cardRadius: 12.0,
    enablePaperTexture: false,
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
      AlmanacThemeId.sakura => sakura,
      AlmanacThemeId.forest => forest,
    };
  }

  /// UI/UX Pro Max 8 層功能字體層級（零額外 CJK 字型包體，善用系統襯線／無襯線 fallback）
  TextTheme _buildTextTheme() {
    const serifFallback = ['Songti TC', 'Noto Serif CJK TC', 'PMingLiU', 'serif'];
    const tabular = [FontFeature.tabularFigures()];
    return TextTheme(
      // 農曆主日期（Display：襯線質感，大字醒目）
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        height: 1.15,
        color: textPrimary,
        fontFamilyFallback: serifFallback,
      ),
      // App 標題與月曆年月（Title）
      titleMedium: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.3,
        color: textPrimary,
        fontFeatures: tabular,
      ),
      // 區塊副標、詳細黃曆小標
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.3,
        color: textPrimary,
      ),
      // 國曆日期／干支副標
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.6,
        height: 1.35,
        color: textSecondary,
        fontFeatures: tabular,
      ),
      // 印章徽章 / 膠囊標籤
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        height: 1.2,
        color: accent,
      ),
      // 底部工作列與輔助說明
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        height: 1.25,
        color: textSecondary,
        fontFeatures: tabular,
      ),
      // 宜／忌白話說明內文
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.55,
        color: textPrimary,
      ),
      // 次要清單／提示內文
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.4,
        color: textSecondary,
      ),
    );
  }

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
      textTheme: _buildTextTheme(),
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
