import 'dart:async';

import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../../config/locale/l10n_context.dart';
import '../../utils/app_colors.dart';

/// A wrapper widget that monitors connectivity and shows an offline banner.
///
/// "Offline" is shown only once a second check a few seconds later agrees:
/// a phone coming back to the app (from the browser, the lock screen)
/// often reports a lost connection for a moment, and the banner flashed.
class OfflineWrapper extends StatefulWidget {
  final Widget child;
  final Widget? offlineChild;
  final bool showOfflineBanner;

  /// How long a lost connection must last before the banner shows.
  final Duration confirmAfter;

  const OfflineWrapper({
    super.key,
    required this.child,
    this.offlineChild,
    this.showOfflineBanner = true,
    this.confirmAfter = const Duration(seconds: 4),
  });

  @override
  State<OfflineWrapper> createState() => _OfflineWrapperState();
}

class _OfflineWrapperState extends State<OfflineWrapper> {
  final _connection = InternetConnection();
  late StreamSubscription<InternetStatus> _subscription;
  Timer? _confirm;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _subscription = _connection.onStatusChange.listen((status) {
      if (status == InternetStatus.connected) return _set(true);
      _confirmOffline();
    });
  }

  void _confirmOffline() {
    _confirm?.cancel();
    _confirm = Timer(widget.confirmAfter, () async {
      final connected = await _connection.hasInternetAccess;
      _set(connected);
    });
  }

  void _set(bool connected) {
    if (connected) _confirm?.cancel();
    if (mounted && connected != _isConnected) setState(() => _isConnected = connected);
  }

  @override
  void dispose() {
    _confirm?.cancel();
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected && widget.offlineChild != null) {
      return widget.offlineChild!;
    }

    return Column(
      children: [
        if (!_isConnected && widget.showOfflineBanner) const _OfflineBanner(),
        Expanded(child: widget.child),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('offline_banner'),
      color: AppColors.red500,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, color: AppColors.white, size: 16),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.tr('offline_banner'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
