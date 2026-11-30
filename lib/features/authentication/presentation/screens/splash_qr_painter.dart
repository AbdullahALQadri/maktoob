part of 'splash_screen.dart';

/// The pseudo-QR that builds itself from the centre outward, then dissolves.
class _SplashQrPainter extends CustomPainter {
  _SplashQrPainter(this.t);
  final double t; // baseline seconds

  static const _n = 21;
  static final List<_Cell> _cells = _makeCells();

  static List<_Cell> _makeCells() {
    final rnd = math.Random(2026);
    final out = <_Cell>[];
    for (var y = 0; y < _n; y++) {
      for (var x = 0; x < _n; x++) {
        if ((x < 8 && y < 8) || (x > 12 && y < 8) || (x < 8 && y > 12)) {
          continue;
        }
        if (rnd.nextInt(100) >= 48) continue;
        final d = math.sqrt(math.pow(x - 10, 2) + math.pow(y - 10, 2));
        out.add(_Cell(
          x,
          y,
          0.35 + d * 0.042 + rnd.nextInt(13) / 100,
          math.max(0.0, (14.5 - d) * 0.02),
        ));
      }
    }
    return out;
  }

  /// scale of an element that builds in at [inAt] (0.55 s) and leaves at
  /// 3.1 s + [outDelay] (0.4 s).
  double _scale(double inAt, double outDelay, double dur) {
    final built = Curves.easeOutBack.transform(((t - inAt) / dur).clamp(0.0, 1.0));
    final gone = ((t - (3.1 + outDelay)) / 0.4).clamp(0.0, 1.0);
    return (built * (1 - gone)).clamp(0.0, 1.3);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide / _n;
    final p = Paint()..color = AppColors.tertiaryColor;

    void cell(double x, double y, double sc) {
      if (sc <= 0.01) return;
      final c = Offset((x + 0.5) * u, (y + 0.5) * u);
      canvas.drawRect(
        Rect.fromCenter(center: c, width: u * sc, height: u * sc),
        p,
      );
    }

    for (final c in _cells) {
      cell(c.x.toDouble(), c.y.toDouble(), _scale(c.inAt, c.outAt, 0.55));
    }

    for (final o in const [
      [0, 0],
      [14, 0],
      [0, 14]
    ]) {
      final sc = _scale(0.08, 0.1, 0.7);
      if (sc <= 0.01) continue;
      final ctr = Offset((o[0] + 3.5) * u, (o[1] + 3.5) * u);
      canvas.save();
      canvas.translate(ctr.dx, ctr.dy);
      canvas.scale(sc);
      canvas.translate(-ctr.dx, -ctr.dy);
      final x = o[0] * u, y = o[1] * u;
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Rect.fromLTWH(x, y, 7 * u, 7 * u))
          ..addRect(Rect.fromLTWH(x + u, y + u, 5 * u, 5 * u)),
        p,
      );
      canvas.drawRect(Rect.fromLTWH(x + 2 * u, y + 2 * u, 3 * u, 3 * u), p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SplashQrPainter old) => old.t != t;
}

class _Cell {
  final int x, y;
  final double inAt, outAt;
  const _Cell(this.x, this.y, this.inAt, this.outAt);
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 64;
    final path = Path()
      ..moveTo(17 * k, 33.5 * k)
      ..lineTo(28 * k, 44.5 * k)
      ..lineTo(47.5 * k, 21 * k);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.progress != progress;
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.t, this.coin);
  final double t;
  final double coin; // coin diameter

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (final start in const [3.45, 3.7]) {
      final k = ((t - start) / 1.2).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      canvas.drawCircle(
        c,
        coin / 2 * (1 + 1.6 * Curves.easeOut.transform(k)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFF7CCBF0).withValues(alpha: 0.9 * (1 - k)),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t;
}

/// Little diamonds thrown outward when attendance is confirmed.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final k = ((t - 3.6) / 0.9).clamp(0.0, 1.0);
    if (k <= 0 || k >= 1) return;
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(k);
    const count = 14;
    for (var i = 0; i < count; i++) {
      final a = i * (2 * math.pi / count);
      final len = 92.0 + (i % 3) * 22;
      final sz = (5.0 + (i % 2) * 3) * (1 - 0.8 * k);
      final o = c + Offset(math.cos(a), math.sin(a)) * (len * e);
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(math.pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: sz, height: sz),
        Paint()
          ..color = (i % 3 == 0 ? Colors.white : const Color(0xFF7CCBF0))
              .withValues(alpha: 1 - k),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
