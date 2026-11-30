part of 'app_loader.dart';

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.pulsing) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Color> get _gradientColors =>
      widget.gradientColors ?? [AppColors.primaryColor, AppColors.tertiaryColor];

  @override
  Widget build(BuildContext context) {
    if (widget.fullScreen) {
      return _buildFullScreenLoader();
    }

    return _buildLoader();
  }

  Widget _buildFullScreenLoader() {
    return Container(
      color: widget.backgroundColor ?? AppColors.black.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLoader(),
              if (widget.message != null) ...[
                const SizedBox(height: 16),
                Text(
                  widget.message!,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoader() {
    switch (widget.type) {
      case LoaderType.circular:
        return _buildCircularLoader();
      case LoaderType.linear:
        return _buildLinearLoader();
      case LoaderType.dots:
        return _buildDotsLoader();
    }
  }

  Widget _buildCircularLoader() {
    Widget loader = SizedBox(
      width: widget.size,
      height: widget.size,
      child: MkSpinner(
        strokeWidth: widget.strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(_gradientColors.first),
      ),
    );

    // Add gradient effect using ShaderMask
    loader = ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: _gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        transform: const GradientRotation(0.5),
      ).createShader(bounds),
      child: loader,
    );

    if (widget.pulsing) {
      return AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: loader,
          );
        },
      );
    }

    return loader;
  }

  Widget _buildLinearLoader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _gradientColors.first.withValues(alpha: 0.2),
                  _gradientColors.last.withValues(alpha: 0.2),
                ],
              ),
            ),
            child: widget.progress != null
                ? FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: widget.progress!.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: _gradientColors),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  )
                : LinearProgressIndicator(
                    backgroundColor: AppColors.transparent,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_gradientColors.first),
                  ),
          ),
        ),
        if (widget.message != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.message!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDotsLoader() {
    return _DotsLoader(
      size: widget.size / 3,
      color: _gradientColors.first,
    );
  }
}

/// Type of loader to display.
enum LoaderType {
  circular,
  linear,
  dots,
}

/// A dots loading indicator.
class _DotsLoader extends StatefulWidget {
  final double size;
  final Color color;

  const _DotsLoader({
    required this.size,
    required this.color,
  });

  @override
  State<_DotsLoader> createState() => _DotsLoaderState();
}
