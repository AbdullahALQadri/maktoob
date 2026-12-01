part of 'qr_scanner_screen.dart';

/// The door's menu and what follows a scan.
extension _QrScannerActions on _QRScannerViewState {
  void _showGuestScannedDialog(CheckInGuestEntity guest, {bool manual = false}) {
    final cubit = context.read<ScannerCubit>();
    // Picked from the list: the event-day rule first, as a scan does (a
    // refused guest never sees "Verified").
    final event = _door.event;
    final blocker = manual && event != null ? DoorRules.eventBlocker(event, DateTime.now().toUtc()) : null;
    if (blocker != null) {
      final t = AppLocalizations.of(context)!;
      AppSnackBar.showError(context, message: DoorTexts.reason(t, blocker, validOn: event!.validOn));
      return;
    }
    // Came in earlier today and the QR is still valid: let back in.
    if (guest.checkedIn && guest.canCheckIn) {
      _showReturning(guest);
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => GuestVerifiedDialog(
        guest: guest,
        gate: _door.gate,
        validOn: _door.event?.validOn,
        onClose: () {
          Navigator.of(dialogContext).pop();
          cubit.clearScannedGuest();
        },
        onCheckIn: (companions) {
          Navigator.of(dialogContext).pop();
          cubit.checkInGuest(guest.id, companions: companions, manual: manual);
        },
      ),
    );
  }

  Future<void> _onAction(_DoorAction action) async {
    final t = AppLocalizations.of(context)!;
    final status = context.read<DoorStatusCubit>();
    switch (action) {
      case _DoorAction.manage:
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoorAdminScreen(session: widget.session)));
        await status.syncNow();
      case _DoorAction.hub:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(value: status, child: const DoorHubScreen()),
          ),
        );
      case _DoorAction.join:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => QRCameraScreen(
              onQRCodeScanned: (code) async {
                final ok = await status.joinHub(code);
                if (!mounted) return;
                ok
                    ? AppSnackBar.showSuccess(context, message: t.translate('door_join_ok'))
                    : AppSnackBar.showError(context, message: t.translate('door_join_bad'));
              },
            ),
          ),
        );
      case _DoorAction.leaveHub:
        await status.leaveHub();
      case _DoorAction.sync:
        await status.syncNow();
      case _DoorAction.leaveStaff:
        widget.onLeaveStaffMode?.call();
    }
  }

  Widget _menu() {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<DoorStatusCubit, DoorStatus>(
      builder: (context, s) {
        final joined = s.session?.lanJoin != null;
        return PopupMenuButton<_DoorAction>(
          key: const Key('door_menu'),
          icon: const Icon(Icons.more_vert, color: AppColors.white),
          onSelected: _onAction,
          itemBuilder: (_) => [
            if (widget.session.kind == DoorSessionKind.client)
              PopupMenuItem(value: _DoorAction.manage, child: Text(t.translate('door_menu_manage'))),
            PopupMenuItem(
              value: _DoorAction.hub,
              enabled: s.hasPack,
              child: Text(t.translate(s.hubRunning ? 'door_menu_hub_running' : 'door_menu_hub')),
            ),
            if (widget.session.kind != DoorSessionKind.lan)
              PopupMenuItem(
                value: joined ? _DoorAction.leaveHub : _DoorAction.join,
                child: Text(t.translate(joined ? 'door_menu_leave_hub' : 'door_menu_join')),
              ),
            if (s.session?.hasServer ?? false)
              PopupMenuItem(value: _DoorAction.sync, child: Text(t.translate('door_menu_sync'))),
            if (widget.onLeaveStaffMode != null)
              PopupMenuItem(value: _DoorAction.leaveStaff, child: Text(t.translate('door_staff_leave'))),
          ],
        );
      },
    );
  }

  /// "وضع الجهاز الذاتي": opens the unattended door screen. The switch stays
  /// on while it is open and turns off when staff exit it (long-press + confirm).
  Widget _buildKioskToggle() {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: context.borderColor, width: 1),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsetsDirectional.zero,
        value: _kioskOn,
        activeTrackColor: AppColors.primaryColor,
        title: Text(t.translate('kiosk_mode')),
        subtitle: Text(t.translate('kiosk_mode_desc')),
        onChanged: (on) => on ? _openKiosk() : null,
      ),
    );
  }

  Future<void> _openKiosk() async {
    final cubit = context.read<ScannerCubit>();
    final status = context.read<DoorStatusCubit>();
    _change(() => _kioskOn = true);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: status),
          ],
          child: const KioskScannerScreen(),
        ),
      ),
    );
    if (!mounted) return;
    _change(() => _kioskOn = false);
    cubit.clearScannedGuest();
    cubit.loadGuestList();
  }

  void _handleStateChange(BuildContext context, ScannerState state) {
    final t = AppLocalizations.of(context)!;
    if (state is GuestScanned) {
      _stopScanAnimation();
      _showGuestScannedDialog(state.guest);
    } else if (state is GuestCheckedIn) {
      // Another door had let them in first: they came back.
      state.guest.returning ? _showReturning(state.guest) : _showCheckInSuccessSnackBar(state.guest);
    } else if (state is ScannerError) {
      _stopScanAnimation();
      final text = state.code == null && state.message.isEmpty
          ? t.translate('door_reason_refused')
          : DoorTexts.reason(
              t,
              state.code,
              message: state.message,
              maxCompanions: state.maxCompanions,
              validOn: _door.event?.validOn,
            );
      AppSnackBar.showError(context, message: text);
    } else if (state is ScannerInitial) {
      _stopScanAnimation();
    }
  }
}
