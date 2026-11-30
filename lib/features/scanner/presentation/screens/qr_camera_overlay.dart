part of 'qr_camera_screen.dart';

/// What is drawn over the camera: the bar, the frame and the hint.
extension _QrCameraOverlay on _QRCameraScreenState {
  Widget _buildTopBar(BuildContext context, AppLocalizations t) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.dynamicWidth(0.04), vertical: context.dynamicHeight(0.02)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Close button
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ),
            // Title
            Text(
              t.translate('scanner_scan_qr_short'),
              style: TextStyle(color: Colors.white, fontSize: context.dynamicWidth(0.045), fontWeight: FontWeight.bold),
            ),
            // Torch button
            GestureDetector(
              onTap: _toggleTorch,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _isTorchOn ? AppColors.primaryColor : Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(_isTorchOn ? Icons.flash_on : Icons.flash_off, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final scanAreaSize = context.dynamicWidth(0.701);

    return Stack(
      children: [
        // Dark overlay with transparent center
        ColorFiltered(
          colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.6), BlendMode.srcOut),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: const BoxDecoration(color: Colors.black, backgroundBlendMode: BlendMode.dstOut),
              ),
              Center(
                child: Container(
                  width: scanAreaSize,
                  height: scanAreaSize,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                ),
              ),
            ],
          ),
        ),
        // Scan frame corners
        Center(
          child: SizedBox(
            width: scanAreaSize,
            height: scanAreaSize,
            child: Stack(
              children: [
                // Corner decorations
                _buildCorner(alignment: Alignment.topLeft, rotation: 0),
                _buildCorner(alignment: Alignment.topRight, rotation: 90),
                _buildCorner(alignment: Alignment.bottomRight, rotation: 180),
                _buildCorner(alignment: Alignment.bottomLeft, rotation: 270),
                // Scanning line animation
                AnimatedBuilder(
                  animation: _scanLineAnimation,
                  builder: (context, child) {
                    return Positioned(
                      top: _scanLineAnimation.value * (scanAreaSize - 4),
                      left: 20,
                      right: 20,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppColors.primaryColor,
                              AppColors.tertiaryColor,
                              AppColors.primaryColor,
                              Colors.transparent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withValues(alpha: 0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCorner({required Alignment alignment, required double rotation}) {
    return Align(
      alignment: alignment,
      child: Transform.rotate(
        angle: rotation * 3.14159 / 180,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.primaryColor, width: 4),
              left: BorderSide(color: AppColors.primaryColor, width: 4),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomInstruction(BuildContext context, AppLocalizations t) {
    return Positioned(
      bottom: context.dynamicHeight(0.119),
      left: 0,
      right: 0,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.dynamicWidth(0.061),
              vertical: context.dynamicHeight(0.015),
            ),
            margin: EdgeInsets.symmetric(horizontal: context.dynamicWidth(0.101)),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.qr_code, color: Colors.white.withValues(alpha: 0.9), size: context.dynamicWidth(0.051)),
                SizedBox(width: context.dynamicWidth(0.021)),
                Text(
                  t.translate('scanner_place_qr'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: context.dynamicWidth(0.035),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
