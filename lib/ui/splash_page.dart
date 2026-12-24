import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// 有底圖的開機頁（預設 3 秒，可於設定調整 0–5 秒，點擊可立即略過）
class SplashPage extends StatefulWidget {
  final int durationSeconds;
  final VoidCallback onFinished;

  const SplashPage({
    super.key,
    required this.durationSeconds,
    required this.onFinished,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;
  bool _finished = false;
  late int _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.durationSeconds;
    if (_remaining <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remaining <= 1) {
        timer.cancel();
        _finish();
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/splash_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFF8F5EE)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x22F8F5EE),
                    Color(0x66F8F5EE),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  Image.asset(
                    'assets/icons/app_icon_512.png',
                    width: 112,
                    height: 112,
                    semanticLabel: '看好日圖示',
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '看好日',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 6,
                      color: Color(0xFF1E1E1E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'GoodDay Almanac',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 1.8,
                      color: Color(0xFF5F5B53),
                    ),
                  ),
                  const Spacer(flex: 4),
                  Semantics(
                    button: true,
                    label: '略過開機頁面',
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xB3FFFFFF),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFE2DDD2)),
                      ),
                      child: Text(
                        '點擊略過 · $_remaining 秒',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5F5B53),
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
