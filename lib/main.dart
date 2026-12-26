import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'data/settings_store.dart';
import 'data/yi_ji_dict.dart';
import 'models/user_settings.dart';
import 'theme/almanac_themes.dart';
import 'ui/home_page.dart';
import 'ui/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStore.load();
  final dict = await YiJiDict.load();
  runApp(GoodDayApp(initialSettings: settings, yiJiDict: dict));
}

class GoodDayApp extends StatefulWidget {
  final UserSettings initialSettings;
  final YiJiDict yiJiDict;

  const GoodDayApp({
    super.key,
    required this.initialSettings,
    required this.yiJiDict,
  });

  @override
  State<GoodDayApp> createState() => _GoodDayAppState();
}

class _GoodDayAppState extends State<GoodDayApp> {
  late UserSettings _settings = widget.initialSettings;
  late bool _showSplash = widget.initialSettings.splashSeconds > 0;

  void _updateSettings(UserSettings next) {
    setState(() => _settings = next);
    SettingsStore.save(next);
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = AlmanacTheme.byId(_settings.themeId);
    final Locale? resolvedLocale = switch (_settings.localeMode) {
      'zh_CN' => const Locale('zh', 'CN'),
      'auto' => null,
      _ => const Locale('zh', 'TW'),
    };
    return MaterialApp(
      title: '看好日 GoodDay Almanac',
      debugShowCheckedModeBanner: false,
      locale: resolvedLocale,
      supportedLocales: const [
        Locale('zh', 'TW'),
        Locale('zh', 'CN'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: activeTheme.toThemeData(),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(_settings.fontScale.factor),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _showSplash
          ? SplashPage(
              durationSeconds: _settings.splashSeconds,
              onFinished: () => setState(() => _showSplash = false),
            )
          : HomePage(
              settings: _settings,
              yiJiDict: widget.yiJiDict,
              onSettingsChanged: _updateSettings,
            ),
    );
  }
}
