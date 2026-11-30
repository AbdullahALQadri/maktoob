import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';

part 'splash_ticket.dart';
part 'splash_scene.dart';

part 'splash_qr_painter.dart';

/// Opening scene — the same story as the web home page:
///
///  1. an entry pass builds itself out of a QR      ("an invitation for every guest")
///  2. a beam scans it                               ("a code that is only theirs")
///  3. it becomes a confirmation tick                ("attendance confirmed")
///  4. the tick turns into the Maktoob mark + name   (from invitation to the door)
///
/// One controller drives everything; times below are seconds on a 5.6 s
/// baseline that is played back in [_total]. Tap anywhere or "Skip" to leave.
/// With animations disabled by the system it shows the final frame briefly.
///
/// The whole story plays once per install; later launches play only its
/// closing beat (confirmation → mark + name, ~1.5 s).
class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 4600);
  static const _baseline = 5.6;
  static const _seenKey = 'splash_story_seen';

  /// Where the short version starts (baseline seconds): the coin is formed and
  /// the tick is drawing.
  static const _shortFrom = 3.8;
  double _from = 0;

  late final AnimationController _c =
      AnimationController(vsync: this, duration: _total);
  bool _finished = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _begin();
  }

  Future<void> _begin() async {
    var seen = false;
    try {
      seen = (await SharedPreferences.getInstance()).getBool(_seenKey) ?? false;
    } catch (_) {}
    if (!mounted) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _c.value = 0.8; // settled frame: mark + name
      Future.delayed(const Duration(milliseconds: 900), _finish);
    } else {
      _from = seen ? _shortFrom / _baseline : 0;
      _c.forward(from: _from);
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    SharedPreferences.getInstance()
        .then((p) => p.setBool(_seenKey, true))
        .catchError((_) => false);
    widget.onFinished();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0..1 progress of the window [a, b] (baseline seconds), eased.
  double _seg(double a, double b, [Curve curve = Curves.easeOut]) {
    final t = _c.value * _baseline;
    return curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    String tr(String key, String fallback) =>
        loc?.translate(key) ?? fallback;

    final width = MediaQuery.sizeOf(context).width;
    final s = math.min(216.0, width * 0.56); // pass edge

    return Scaffold(
      backgroundColor: AppColors.tertiaryColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 0.1),
              radius: 1.25,
              colors: [Color(0xFF0A3C78), AppColors.tertiaryColor, AppColors.darkBg],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (context, _) => _scene(context, s, tr),
              ),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + 14,
                end: 18,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => Opacity(
                    opacity: _from > 0 ? 1 : _seg(0.8, 1.3),
                    child: TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        shape: StadiumBorder(
                          side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.22)),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 6),
                      ),
                      child: Text(tr('common_skip', 'Skip')),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.bottomStart,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => FractionallySizedBox(
                    widthFactor: ((_c.value - _from) / (1 - _from)).clamp(0.0, 1.0),
                    child: Container(
                      height: 3,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primaryColor, Color(0xFF9CD3F0)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 0..1 visibility of a caption between [a, b], fading in/out over 0.35 s.
  double _window(double t, double a, double b) {
    const f = 0.35;
    if (t < a || t > b) return 0;
    return math.min(1.0, math.min((t - a) / f, (b - t) / f));
  }
}

class _Caption extends StatelessWidget {
  final String text;
  final double visible;
  const _Caption(this.text, this.visible);

  @override
  Widget build(BuildContext context) {
    if (visible <= 0) return const SizedBox.shrink();
    return Opacity(
      opacity: visible,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - visible)),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withValues(alpha: 0.86),
          ),
        ),
      ),
    );
  }
}

class _Diamond extends StatelessWidget {
  const _Diamond();

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: math.pi / 4,
        child: Container(width: 5, height: 5, color: AppColors.primaryColor),
      );
}
