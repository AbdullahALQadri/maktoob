part of 'splash_screen.dart';

/// The opening scene around the pass: the glow, the name, the captions.
extension _SplashScene on _SplashScreenState {
  Widget _scene(BuildContext context, double s,
      String Function(String, String) tr) {
    final t = _c.value * _SplashScreenState._baseline;

    final words = _seg(4.1, 4.8, Curves.easeOutCubic);
    final tag = _seg(4.25, 4.9);
    final aud = _seg(4.55, 5.1);

    final cap1 = _window(t, 0.95, 2.1);
    final cap2 = _window(t, 2.1, 3.1);
    final cap3 = _window(t, 3.1, 4.0);

    final ticket = _ticket(s, t);

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Opacity(
            opacity: _seg(0.1, 1.3),
            child: Container(
              width: s * 3,
              height: s * 3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.34),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.72],
                ),
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: s,
                height: s,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size(s, s),
                      painter: _BurstPainter(t),
                    ),
                    ticket,
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 150,
                child: Column(
                  children: [
                    Opacity(
                      opacity: words,
                      child: Transform.translate(
                        offset: Offset(0, 18 * (1 - words)),
                        child: Text(
                          tr('app_name', 'مكتوب'),
                          style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Opacity(
                      opacity: tag,
                      child: Text(
                        tr('splash_tagline', 'من الدعوة إلى الباب'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF9CD3F0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Opacity(
                      opacity: aud,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            for (final (i, k) in const [
                              ('splash_aud_1', 'للأفراد'),
                              ('splash_aud_2', 'للمؤسسات والشركات'),
                              ('splash_aud_3', 'لكل مكان'),
                            ].indexed) ...[
                              if (i > 0) const _Diamond(),
                              Text(
                                tr(k.$1, k.$2),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // story captions, one at a time
        Positioned(
          left: 0,
          right: 0,
          bottom: math.max(64.0, MediaQuery.sizeOf(context).height * 0.12),
          height: 28,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _Caption(tr('splash_cap_1', 'دعوة خاصة لكل ضيف'), cap1),
              _Caption(tr('splash_cap_2', 'رمز QR لا يشبه غيره'), cap2),
              _Caption(tr('splash_cap_3', 'تم تأكيد الحضور'), cap3),
            ],
          ),
        ),
        // ripples on confirmation
        IgnorePointer(
          child: Center(
            child: CustomPaint(
              size: Size(s, s),
              painter: _RipplePainter(t, s * 0.61),
            ),
          ),
        ),
      ],
    );
  }
}
