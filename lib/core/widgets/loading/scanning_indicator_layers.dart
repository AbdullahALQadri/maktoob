part of 'scanning_indicator.dart';

/// The layers of the scanning animation.
extension _ScanningIndicatorLayers on _ScanningIndicatorState {
  Widget _buildRotatingRing() {
    return AnimatedBuilder(
      animation: _rotationController,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationController.value * 2 * math.pi,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _RotatingRingPainter(
              gradientColors: _gradientColors,
              strokeWidth: 4,
            ),
          ),
        );
      },
    );
  }

  Widget _buildScanningArea() {
    return Container(
      width: widget.size * 0.75,
      height: widget.size * 0.75,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _gradientColors.first.withValues(alpha: 0.3),
          width: 2,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _gradientColors.first.withValues(alpha: 0.05),
            _gradientColors.last.withValues(alpha: 0.05),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterIcon() {
    return Container(
      width: widget.size * 0.35,
      height: widget.size * 0.35,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: _gradientColors.first.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.qr_code_scanner,
        color: Colors.white,
        size: widget.size * 0.18,
      ),
    );
  }

  Widget _buildScanLine() {
    return AnimatedBuilder(
      animation: _scanLineAnimation,
      builder: (context, child) {
        return Positioned(
          top: widget.size * 0.125 + (_scanLineAnimation.value * widget.size * 0.75),
          left: widget.size * 0.125,
          right: widget.size * 0.125,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _gradientColors.first,
                  _gradientColors.last,
                  Colors.transparent,
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: _gradientColors.first.withValues(alpha: 0.8),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessage() {
    return AnimatedOpacity(
      opacity: widget.isScanning ? 1.0 : 0.5,
      duration: const Duration(milliseconds: 300),
      child: Column(
        children: [
          Text(
            widget.message!,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: context.textTertiary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              return _AnimatedDot(
                delay: Duration(milliseconds: index * 200),
                color: _gradientColors.first,
              );
            }),
          ),
        ],
      ),
    );
  }
}
