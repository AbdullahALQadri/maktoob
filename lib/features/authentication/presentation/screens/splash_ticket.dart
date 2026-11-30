part of 'splash_screen.dart';

/// The pass at the centre of the opening scene.
extension _SplashTicket on _SplashScreenState {
  /// The pass: it flies in, is scanned, folds into the coin and turns
  /// into the mark.
  Widget _ticket(double s, double t) {
    // pass entrance, collapse to the coin, back to white for the mark
    final enter = _seg(0.15, 1.05, Curves.easeOutBack);
    final enterOp = _seg(0.15, 0.6);
    final collapse = _seg(3.1, 3.75, Curves.easeInOutCubic);
    final toMark = _seg(4.0, 4.5);
    final size = s * (1 - 0.39 * collapse);
    final radius = 26 + (size / 2 - 26) * collapse;
    final color = Color.lerp(
      Color.lerp(Colors.white, AppColors.primaryColor, collapse),
      Colors.white,
      toMark,
    )!;

    final tick = _seg(3.5, 4.0, Curves.easeInOutCubic);
    final tickOp = (_seg(3.45, 3.6) * (1 - _seg(4.0, 4.25))).clamp(0.0, 1.0);
    final markT = _seg(4.05, 4.65, Curves.easeOutBack);
    final markOp = _seg(4.05, 4.4);

    final beamT = _seg(2.1, 3.05, Curves.easeInOut);
    final beamOp =
        (t > 2.1 && t < 3.05) ? math.min(1.0, math.min(beamT * 8, (1 - beamT) * 8)) : 0.0;

    final qrBox = s * 0.78;

    Widget ticket = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          if (collapse > 0)
            BoxShadow(
              color: (toMark < 0.5 ? AppColors.primaryColor : Colors.white)
                  .withValues(alpha: 0.22 * collapse),
              spreadRadius: 10,
              blurRadius: 0,
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 60,
            offset: const Offset(0, 30),
            spreadRadius: -14,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (collapse < 1)
            Opacity(
              opacity: 1 - collapse,
              child: SizedBox(
                width: qrBox,
                height: qrBox,
                child: CustomPaint(painter: _SplashQrPainter(t)),
              ),
            ),
          if (beamOp > 0)
            Positioned(
              left: 0,
              right: 0,
              top: -60 + (s + 70) * beamT,
              height: 46,
              child: Opacity(
                opacity: beamOp,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x003AA4DB),
                        Color(0x613AA4DB),
                        AppColors.primaryColor,
                      ],
                      stops: [0.1, 0.86, 1.0],
                    ),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF7CCBF0), width: 2),
                    ),
                  ),
                ),
              ),
            ),
          if (tickOp > 0)
            Opacity(
              opacity: tickOp,
              child: SizedBox(
                width: 76,
                height: 76,
                child: CustomPaint(painter: _TickPainter(tick)),
              ),
            ),
          if (markOp > 0)
            Opacity(
              opacity: markOp,
              child: Transform.rotate(
                angle: -0.2 * (1 - markT),
                child: Transform.scale(
                  scale: 0.4 + 0.6 * markT,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    // the pass flies in
    ticket = Opacity(
      opacity: enterOp,
      child: Transform.translate(
        offset: Offset(0, 26 * (1 - enter)),
        child: Transform.rotate(
          angle: -0.087 * (1 - enter),
          child: Transform.scale(scale: 0.86 + 0.14 * enter, child: ticket),
        ),
      ),
    );

    return ticket;
  }
}
