import 'package:material_ui/material_ui.dart';

/// 好日（GoodDay Almanac）十二套主題識別碼（8 套亮色 + 4 套暗色，全部四個中文字）
enum AlmanacThemeId {
  // 8 套亮色主題
  paper,
  glass,
  highContrast,
  celadon,
  warmGold,
  sakura,
  forest,
  wisteria,
  // 4 套暗色主題（在主題列排成最下方一列）
  dark,
  darkInk,
  darkAmber,
  darkPlum,
}

/// 全域去 Material 化設計變數（Design Tokens）與 UI/UX Pro Max 色彩／字體層級
@immutable
class AlmanacTheme extends ThemeExtension<AlmanacTheme> {
  final AlmanacThemeId id;
  final String displayName;
  final bool isDark;
  final Color background;
  final Color surface;
  final Color headerTint;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color headingColor;
  final Color accent;
  final Color yiColor;
  final Color yiBg;
  final Color jiColor;
  final Color jiBg;
  final Color saturdayColor;
  final Color sundayColor;
  final Color holidayColor;
  final Color holidayBg;
  final Color makeupColor;
  final Color makeupBg;
  final Color solarTermColor;
  final Color festivalColor;
  final Color customColor;
  final double borderWidth;
  final double cardRadius;
  final bool enablePaperTexture;
  final bool enableBlurSurface;

  const AlmanacTheme({
    required this.id,
    required this.displayName,
    required this.isDark,
    required this.background,
    required this.surface,
    required this.headerTint,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.headingColor,
    required this.accent,
    required this.yiColor,
    required this.yiBg,
    required this.jiColor,
    required this.jiBg,
    required this.saturdayColor,
    required this.sundayColor,
    required this.holidayColor,
    required this.holidayBg,
    required this.makeupColor,
    required this.makeupBg,
    required this.solarTermColor,
    required this.festivalColor,
    required this.customColor,
    required this.borderWidth,
    required this.cardRadius,
    required this.enablePaperTexture,
    required this.enableBlurSurface,
  });

  static const List<AlmanacThemeId> lightIds = [
    AlmanacThemeId.paper,
    AlmanacThemeId.glass,
    AlmanacThemeId.highContrast,
    AlmanacThemeId.celadon,
    AlmanacThemeId.warmGold,
    AlmanacThemeId.sakura,
    AlmanacThemeId.forest,
    AlmanacThemeId.wisteria,
  ];

  static const List<AlmanacThemeId> darkIds = [
    AlmanacThemeId.dark,
    AlmanacThemeId.darkInk,
    AlmanacThemeId.darkAmber,
    AlmanacThemeId.darkPlum,
  ];

  // --- 亮色主題（8）：加強底紙／卡片層次對比與鮮明語意色彩 ---

  static const paper = AlmanacTheme(
    id: AlmanacThemeId.paper,
    displayName: '宣紙極簡',
    isDark: false,
    background: Color(0xFFF3ECE0),
    surface: Color(0xFFFFFCF6),
    headerTint: Color(0xFFEAE0CE),
    border: Color(0xFFD6C8B0),
    textPrimary: Color(0xFF1B1917),
    textSecondary: Color(0xFF554D42),
    headingColor: Color(0xFF6E2C1B),
    accent: Color(0xFFB82E2E),
    yiColor: Color(0xFF1F6E4A),
    yiBg: Color(0xFFE3F3EA),
    jiColor: Color(0xFFB52B2B),
    jiBg: Color(0xFFFBE8E6),
    saturdayColor: Color(0xFF1E5B9A),
    sundayColor: Color(0xFFC62828),
    holidayColor: Color(0xFFB71C1C),
    holidayBg: Color(0xFFFCE6E6),
    makeupColor: Color(0xFFA85400),
    makeupBg: Color(0xFFFDF0DF),
    solarTermColor: Color(0xFF16695D),
    festivalColor: Color(0xFF63398F),
    customColor: Color(0xFF1D5F9C),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: true,
    enableBlurSurface: false,
  );

  /// 霧藍底襯托 94% 不透明白玻璃卡，避免與底層內容混色
  static const glass = AlmanacTheme(
    id: AlmanacThemeId.glass,
    displayName: '雲霧玻璃',
    isDark: false,
    background: Color(0xFFD7E2EE),
    surface: Color(0xF0FFFFFF),
    headerTint: Color(0xFFDCE8F5),
    border: Color(0xFFBACADF),
    textPrimary: Color(0xFF132033),
    textSecondary: Color(0xFF475A72),
    headingColor: Color(0xFF18437A),
    accent: Color(0xFFC43C4B),
    yiColor: Color(0xFF0F766E),
    yiBg: Color(0xFFE0F4F1),
    jiColor: Color(0xFFBE2E42),
    jiBg: Color(0xFFFCE9EC),
    saturdayColor: Color(0xFF1D4ED8),
    sundayColor: Color(0xFFDC2626),
    holidayColor: Color(0xFFB91C1C),
    holidayBg: Color(0xFFFDE8E8),
    makeupColor: Color(0xFFB45309),
    makeupBg: Color(0xFFFEF2E0),
    solarTermColor: Color(0xFF047857),
    festivalColor: Color(0xFF6D28D9),
    customColor: Color(0xFF0369A1),
    borderWidth: 1.0,
    cardRadius: 16.0,
    enablePaperTexture: false,
    enableBlurSurface: true,
  );

  static const highContrast = AlmanacTheme(
    id: AlmanacThemeId.highContrast,
    displayName: '清晰高對',
    isDark: false,
    background: Color(0xFFF0F0F0),
    surface: Color(0xFFFFFFFF),
    headerTint: Color(0xFFE4E8F0),
    border: Color(0xFF111111),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF1F2937),
    headingColor: Color(0xFF000000),
    accent: Color(0xFFA40000),
    yiColor: Color(0xFF005A2B),
    yiBg: Color(0xFFE0F5E9),
    jiColor: Color(0xFFA40000),
    jiBg: Color(0xFFFDE4E4),
    saturdayColor: Color(0xFF003B99),
    sundayColor: Color(0xFFB30000),
    holidayColor: Color(0xFF990000),
    holidayBg: Color(0xFFFFE1E1),
    makeupColor: Color(0xFF8A4500),
    makeupBg: Color(0xFFFFF0D6),
    solarTermColor: Color(0xFF005B4F),
    festivalColor: Color(0xFF4B0082),
    customColor: Color(0xFF004499),
    borderWidth: 1.5,
    cardRadius: 8.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const celadon = AlmanacTheme(
    id: AlmanacThemeId.celadon,
    displayName: '青瓷水墨',
    isDark: false,
    background: Color(0xFFD9E7E3),
    surface: Color(0xFFF7FCFA),
    headerTint: Color(0xFFCEE0DB),
    border: Color(0xFFA9C5BC),
    textPrimary: Color(0xFF122622),
    textSecondary: Color(0xFF3E5C56),
    headingColor: Color(0xFF145249),
    accent: Color(0xFF0E7065),
    yiColor: Color(0xFF17694A),
    yiBg: Color(0xFFDDF1E8),
    jiColor: Color(0xFFB83A3A),
    jiBg: Color(0xFFFAE6E6),
    saturdayColor: Color(0xFF1D5A96),
    sundayColor: Color(0xFFC23434),
    holidayColor: Color(0xFFAD2727),
    holidayBg: Color(0xFFFCE5E5),
    makeupColor: Color(0xFFA65C00),
    makeupBg: Color(0xFFFBF0DD),
    solarTermColor: Color(0xFF0B6B5F),
    festivalColor: Color(0xFF6B3FA0),
    customColor: Color(0xFF1B6690),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const warmGold = AlmanacTheme(
    id: AlmanacThemeId.warmGold,
    displayName: '赤金暖韻',
    isDark: false,
    background: Color(0xFFF3E3CA),
    surface: Color(0xFFFFFBF3),
    headerTint: Color(0xFFEBD4B2),
    border: Color(0xFFD5B484),
    textPrimary: Color(0xFF2A1B0E),
    textSecondary: Color(0xFF63482E),
    headingColor: Color(0xFF8F4A0E),
    accent: Color(0xFFB85A0D),
    yiColor: Color(0xFF1E6B47),
    yiBg: Color(0xFFE3F2EA),
    jiColor: Color(0xFFB32E24),
    jiBg: Color(0xFFFBE7E4),
    saturdayColor: Color(0xFF1E5693),
    sundayColor: Color(0xFFC22727),
    holidayColor: Color(0xFFAE1E1E),
    holidayBg: Color(0xFFFCE5E3),
    makeupColor: Color(0xFF9A4D00),
    makeupBg: Color(0xFFFCEBD2),
    solarTermColor: Color(0xFF1B6E5C),
    festivalColor: Color(0xFF723285),
    customColor: Color(0xFF1C6291),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: true,
    enableBlurSurface: false,
  );

  static const sakura = AlmanacTheme(
    id: AlmanacThemeId.sakura,
    displayName: '櫻粉和風',
    isDark: false,
    background: Color(0xFFF5DEE2),
    surface: Color(0xFFFFF9FA),
    headerTint: Color(0xFFEED0D6),
    border: Color(0xFFDCB0B8),
    textPrimary: Color(0xFF2E1920),
    textSecondary: Color(0xFF69444E),
    headingColor: Color(0xFF912843),
    accent: Color(0xFFC1375B),
    yiColor: Color(0xFF1F6E57),
    yiBg: Color(0xFFE2F3EE),
    jiColor: Color(0xFFB92746),
    jiBg: Color(0xFFFBE6EB),
    saturdayColor: Color(0xFF235A9C),
    sundayColor: Color(0xFFC5223B),
    holidayColor: Color(0xFFB01C34),
    holidayBg: Color(0xFFFCE4E8),
    makeupColor: Color(0xFFA8530A),
    makeupBg: Color(0xFFFDEEE0),
    solarTermColor: Color(0xFF176E60),
    festivalColor: Color(0xFF6E3496),
    customColor: Color(0xFF1F5D99),
    borderWidth: 0.9,
    cardRadius: 14.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const forest = AlmanacTheme(
    id: AlmanacThemeId.forest,
    displayName: '松煙竹韻',
    isDark: false,
    background: Color(0xFFDFE6D7),
    surface: Color(0xFFFAFBF6),
    headerTint: Color(0xFFD0DAC5),
    border: Color(0xFFB0BFA1),
    textPrimary: Color(0xFF1C2619),
    textSecondary: Color(0xFF4A5844),
    headingColor: Color(0xFF2E5629),
    accent: Color(0xFF356B34),
    yiColor: Color(0xFF1E6B40),
    yiBg: Color(0xFFE0F2E6),
    jiColor: Color(0xFFB33A2E),
    jiBg: Color(0xFFFAE6E3),
    saturdayColor: Color(0xFF1E5C94),
    sundayColor: Color(0xFFBC2E28),
    holidayColor: Color(0xFFAA2420),
    holidayBg: Color(0xFFFCE5E3),
    makeupColor: Color(0xFFA35708),
    makeupBg: Color(0xFFFCF0DD),
    solarTermColor: Color(0xFF136B5E),
    festivalColor: Color(0xFF6A3D94),
    customColor: Color(0xFF1E638E),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const wisteria = AlmanacTheme(
    id: AlmanacThemeId.wisteria,
    displayName: '紫藤霧韻',
    isDark: false,
    background: Color(0xFFE6DDF0),
    surface: Color(0xFFFCFAFE),
    headerTint: Color(0xFFDAD0E8),
    border: Color(0xFFC0B1D4),
    textPrimary: Color(0xFF221830),
    textSecondary: Color(0xFF55476B),
    headingColor: Color(0xFF54328A),
    accent: Color(0xFF6D3FA8),
    yiColor: Color(0xFF1E6B59),
    yiBg: Color(0xFFE2F3EE),
    jiColor: Color(0xFFB52F52),
    jiBg: Color(0xFFFAE6EC),
    saturdayColor: Color(0xFF2056A3),
    sundayColor: Color(0xFFC42B47),
    holidayColor: Color(0xFFB1203B),
    holidayBg: Color(0xFFFCE4E9),
    makeupColor: Color(0xFFA45208),
    makeupBg: Color(0xFFFDEEE0),
    solarTermColor: Color(0xFF146B62),
    festivalColor: Color(0xFF6D2FA3),
    customColor: Color(0xFF1E5D9B),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  // --- 暗色主題（4）：高對比夜色層次與清晰冷暖色區分 ---

  static const dark = AlmanacTheme(
    id: AlmanacThemeId.dark,
    displayName: '黛藍墨夜',
    isDark: true,
    background: Color(0xFF0E131D),
    surface: Color(0xFF192231),
    headerTint: Color(0xFF222F45),
    border: Color(0xFF32435E),
    textPrimary: Color(0xFFF0EDE6),
    textSecondary: Color(0xFFA6B5CB),
    headingColor: Color(0xFFF2C97D),
    accent: Color(0xFFF07167),
    yiColor: Color(0xFF5BD0A0),
    yiBg: Color(0xFF16362C),
    jiColor: Color(0xFFF57B75),
    jiBg: Color(0xFF3D2126),
    saturdayColor: Color(0xFF6EB5FF),
    sundayColor: Color(0xFFFF7E79),
    holidayColor: Color(0xFFFF7272),
    holidayBg: Color(0xFF412127),
    makeupColor: Color(0xFFF6B256),
    makeupBg: Color(0xFF3E2D1A),
    solarTermColor: Color(0xFF5ED3BC),
    festivalColor: Color(0xFFC29BFF),
    customColor: Color(0xFF68C2F8),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const darkInk = AlmanacTheme(
    id: AlmanacThemeId.darkInk,
    displayName: '墨玉玄夜',
    isDark: true,
    background: Color(0xFF0C1513),
    surface: Color(0xFF162420),
    headerTint: Color(0xFF1F332E),
    border: Color(0xFF2E4A42),
    textPrimary: Color(0xFFEBF3EF),
    textSecondary: Color(0xFF9EB9B0),
    headingColor: Color(0xFF7AE0BE),
    accent: Color(0xFF4EC29C),
    yiColor: Color(0xFF5CD9A8),
    yiBg: Color(0xFF153A2E),
    jiColor: Color(0xFFF48078),
    jiBg: Color(0xFF3D2224),
    saturdayColor: Color(0xFF6DB8FF),
    sundayColor: Color(0xFFFF827A),
    holidayColor: Color(0xFFFF7570),
    holidayBg: Color(0xFF412224),
    makeupColor: Color(0xFFF6B65A),
    makeupBg: Color(0xFF3D2E1A),
    solarTermColor: Color(0xFF5FE0C2),
    festivalColor: Color(0xFFC49DFF),
    customColor: Color(0xFF68C8F5),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const darkAmber = AlmanacTheme(
    id: AlmanacThemeId.darkAmber,
    displayName: '琥珀燭夜',
    isDark: true,
    background: Color(0xFF140F0B),
    surface: Color(0xFF231B14),
    headerTint: Color(0xFF31251B),
    border: Color(0xFF4D3A2A),
    textPrimary: Color(0xFFF7EFE2),
    textSecondary: Color(0xFFC8B194),
    headingColor: Color(0xFFF7BE6D),
    accent: Color(0xFFE89B42),
    yiColor: Color(0xFF6CD19B),
    yiBg: Color(0xFF1B3626),
    jiColor: Color(0xFFF57E6B),
    jiBg: Color(0xFF40221E),
    saturdayColor: Color(0xFF72B8FF),
    sundayColor: Color(0xFFFF8170),
    holidayColor: Color(0xFFFF7363),
    holidayBg: Color(0xFF43221D),
    makeupColor: Color(0xFFFFBE5C),
    makeupBg: Color(0xFF423018),
    solarTermColor: Color(0xFF6AD5BC),
    festivalColor: Color(0xFFCCA0FF),
    customColor: Color(0xFF70C4FA),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static const darkPlum = AlmanacTheme(
    id: AlmanacThemeId.darkPlum,
    displayName: '暮紫宵夜',
    isDark: true,
    background: Color(0xFF140E1C),
    surface: Color(0xFF231A2F),
    headerTint: Color(0xFF302342),
    border: Color(0xFF4A3863),
    textPrimary: Color(0xFFF2ECF8),
    textSecondary: Color(0xFFBAA9CE),
    headingColor: Color(0xFFE0AEFF),
    accent: Color(0xFFDC7BB0),
    yiColor: Color(0xFF62CFAF),
    yiBg: Color(0xFF183630),
    jiColor: Color(0xFFF7828C),
    jiBg: Color(0xFF40212D),
    saturdayColor: Color(0xFF79B6FF),
    sundayColor: Color(0xFFFF8591),
    holidayColor: Color(0xFFFF7585),
    holidayBg: Color(0xFF44202D),
    makeupColor: Color(0xFFF6B661),
    makeupBg: Color(0xFF3E2D1C),
    solarTermColor: Color(0xFF66D8C0),
    festivalColor: Color(0xFFD2A2FF),
    customColor: Color(0xFF75C2FF),
    borderWidth: 0.9,
    cardRadius: 12.0,
    enablePaperTexture: false,
    enableBlurSurface: false,
  );

  static AlmanacTheme byId(AlmanacThemeId id) {
    return switch (id) {
      AlmanacThemeId.paper => paper,
      AlmanacThemeId.glass => glass,
      AlmanacThemeId.highContrast => highContrast,
      AlmanacThemeId.celadon => celadon,
      AlmanacThemeId.warmGold => warmGold,
      AlmanacThemeId.sakura => sakura,
      AlmanacThemeId.forest => forest,
      AlmanacThemeId.wisteria => wisteria,
      AlmanacThemeId.dark => dark,
      AlmanacThemeId.darkInk => darkInk,
      AlmanacThemeId.darkAmber => darkAmber,
      AlmanacThemeId.darkPlum => darkPlum,
    };
  }

  /// UI/UX Pro Max 8 層功能字體層級（標題色與內文色清晰區分）
  TextTheme _buildTextTheme() {
    const serifFallback = ['Songti TC', 'Noto Serif CJK TC', 'PMingLiU', 'serif'];
    const tabular = [FontFeature.tabularFigures()];
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        height: 1.15,
        color: headingColor,
        fontFamilyFallback: serifFallback,
      ),
      titleMedium: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.3,
        color: headingColor,
        fontFeatures: tabular,
      ),
      titleSmall: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.3,
        color: headingColor,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        height: 1.35,
        color: textSecondary,
        fontFeatures: tabular,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        height: 1.2,
        color: accent,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.25,
        color: textSecondary,
        fontFeatures: tabular,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.55,
        color: textPrimary,
      ),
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
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: accent,
        onPrimary: Colors.white,
        secondary: saturdayColor,
        onSecondary: Colors.white,
        tertiary: festivalColor,
        error: jiColor,
        onError: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        outline: border,
        outlineVariant: border.withValues(alpha: 0.6),
      ),
      scaffoldBackgroundColor: background,
      textTheme: _buildTextTheme(),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: borderWidth,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: headerTint.withValues(alpha: 0.45),
        selectedColor: accent,
        checkmarkColor: Colors.white,
        side: BorderSide(color: border, width: borderWidth),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        labelStyle: TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border, width: borderWidth),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: headingColor,
          side: BorderSide(color: border, width: borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: headerTint,
        foregroundColor: headingColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(
          bottom: BorderSide(color: border, width: borderWidth),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: headerTint,
        indicatorColor: accent.withValues(alpha: isDark ? 0.24 : 0.16),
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
    bool? isDark,
    Color? background,
    Color? surface,
    Color? headerTint,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? headingColor,
    Color? accent,
    Color? yiColor,
    Color? yiBg,
    Color? jiColor,
    Color? jiBg,
    Color? saturdayColor,
    Color? sundayColor,
    Color? holidayColor,
    Color? holidayBg,
    Color? makeupColor,
    Color? makeupBg,
    Color? solarTermColor,
    Color? festivalColor,
    Color? customColor,
    double? borderWidth,
    double? cardRadius,
    bool? enablePaperTexture,
    bool? enableBlurSurface,
  }) {
    return AlmanacTheme(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      headerTint: headerTint ?? this.headerTint,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      headingColor: headingColor ?? this.headingColor,
      accent: accent ?? this.accent,
      yiColor: yiColor ?? this.yiColor,
      yiBg: yiBg ?? this.yiBg,
      jiColor: jiColor ?? this.jiColor,
      jiBg: jiBg ?? this.jiBg,
      saturdayColor: saturdayColor ?? this.saturdayColor,
      sundayColor: sundayColor ?? this.sundayColor,
      holidayColor: holidayColor ?? this.holidayColor,
      holidayBg: holidayBg ?? this.holidayBg,
      makeupColor: makeupColor ?? this.makeupColor,
      makeupBg: makeupBg ?? this.makeupBg,
      solarTermColor: solarTermColor ?? this.solarTermColor,
      festivalColor: festivalColor ?? this.festivalColor,
      customColor: customColor ?? this.customColor,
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
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      headerTint: Color.lerp(headerTint, other.headerTint, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      headingColor: Color.lerp(headingColor, other.headingColor, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      yiColor: Color.lerp(yiColor, other.yiColor, t)!,
      yiBg: Color.lerp(yiBg, other.yiBg, t)!,
      jiColor: Color.lerp(jiColor, other.jiColor, t)!,
      jiBg: Color.lerp(jiBg, other.jiBg, t)!,
      saturdayColor: Color.lerp(saturdayColor, other.saturdayColor, t)!,
      sundayColor: Color.lerp(sundayColor, other.sundayColor, t)!,
      holidayColor: Color.lerp(holidayColor, other.holidayColor, t)!,
      holidayBg: Color.lerp(holidayBg, other.holidayBg, t)!,
      makeupColor: Color.lerp(makeupColor, other.makeupColor, t)!,
      makeupBg: Color.lerp(makeupBg, other.makeupBg, t)!,
      solarTermColor: Color.lerp(solarTermColor, other.solarTermColor, t)!,
      festivalColor: Color.lerp(festivalColor, other.festivalColor, t)!,
      customColor: Color.lerp(customColor, other.customColor, t)!,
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
