import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../../../../injection_container.dart' as di;
import '../../../events/domain/entities/event_entity.dart';
import '../../data/door_engine.dart';
import '../../domain/entities/check_in_guest_entity.dart';
import '../../domain/entities/door_entities.dart';
import '../../domain/logic/door_rules.dart';
import '../cubit/door_status_cubit.dart';
import '../cubit/scanner_cubit.dart';
import '../cubit/scanner_state.dart';
import '../widgets/door_status_bar.dart';
import '../widgets/door_texts.dart';
import '../widgets/widgets.dart';
import 'door_admin_screen.dart';
import 'door_hub_screen.dart';
import 'kiosk_scanner_screen.dart';
import 'qr_camera_screen.dart';

part 'qr_scanner_actions.dart';

/// The door: scans, the guest list and the venue tools, for one event.
/// Works with no internet (the downloaded guest list) and syncs when it can.
class QRScannerScreen extends StatelessWidget {
  final DoorSession session;

  /// The host's event card, when opened from the events list.
  final EventEntity? event;
  final VoidCallback? onBack;

  /// Door-only mode (staff phone): offers "leave door mode" instead of back.
  final VoidCallback? onLeaveStaffMode;

  const QRScannerScreen({super.key, required this.session, this.event, this.onBack, this.onLeaveStaffMode});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoorStatusCubit(controls: di.sl<DoorEngine>()),
      child: _QRScannerView(session: session, event: event, onBack: onBack, onLeaveStaffMode: onLeaveStaffMode),
    );
  }
}

class _QRScannerView extends StatefulWidget {
  final DoorSession session;
  final EventEntity? event;
  final VoidCallback? onBack;
  final VoidCallback? onLeaveStaffMode;

  const _QRScannerView({required this.session, this.event, this.onBack, this.onLeaveStaffMode});

  @override
  State<_QRScannerView> createState() => _QRScannerViewState();
}

enum _DoorAction { manage, hub, join, leaveHub, sync, leaveStaff }

class _QRScannerViewState extends State<_QRScannerView> with SingleTickerProviderStateMixin {
  late AnimationController _scanAnimationController;
  late Animation<double> _scanAnimation;
  bool _showGuestList = false;

  @override
  void initState() {
    super.initState();
    _scanAnimationController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _scanAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _scanAnimationController, curve: Curves.easeInOut));
    context.read<ScannerCubit>().openSession(widget.session);
  }

  @override
  void dispose() {
    _scanAnimationController.dispose();
    super.dispose();
  }

  DoorStatus get _door => context.read<DoorStatusCubit>().state;

  void _startScanning() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => QRCameraScreen(onQRCodeScanned: _onQRCodeScanned)));
  }

  void _onQRCodeScanned(String qrCode) {
    _scanAnimationController.repeat();
    context.read<ScannerCubit>().processQRCode(qrCode);
  }

  void _stopScanAnimation() {
    _scanAnimationController.stop();
    _scanAnimationController.reset();
  }

  void _showCheckInSuccessSnackBar(CheckInGuestEntity guest) {
    final t = AppLocalizations.of(context)!;
    AppSnackBar.showSuccess(context, message: '${guest.name} ${t.translate('scanner_success')}');
    if (guest.declinedRsvp) {
      AppSnackBar.showWarning(context, message: guest.warning ?? t.translate('scanner_declined_warning'));
    }
  }

  /// The guest came in earlier today (stepped out, came back): let back in,
  /// with when and where they first came in. Nothing is recorded again.
  void _showReturning(CheckInGuestEntity guest) {
    final cubit = context.read<ScannerCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => ReturningGuestDialog(
        guest: guest,
        onClose: () {
          Navigator.of(dialogContext).pop();
          cubit.clearScannedGuest();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    return BlocListener<ScannerCubit, ScannerState>(
      listener: _handleStateChange,
      child: Scaffold(
        backgroundColor: context.overlayBg,
        body: SafeArea(
          child: Column(
            children: [
              BlocBuilder<DoorStatusCubit, DoorStatus>(
                buildWhen: (a, b) => a.event != b.event || a.session?.eventTitle != b.session?.eventTitle,
                builder: (context, s) => event != null
                    ? ScannerHeader.forEvent(event, onBack: widget.onBack, menu: _menu())
                    : ScannerHeader(
                        title: s.event?.title ?? widget.session.eventTitle,
                        venue: s.event?.venueName,
                        when: s.event?.validOn,
                        onBack: widget.onBack,
                        menu: _menu(),
                      ),
              ),
              Expanded(
                child: BlocBuilder<ScannerCubit, ScannerState>(
                  builder: (context, state) {
                    return SingleChildScrollView(
                      padding: EdgeInsetsDirectional.all(context.dynamicWidth(0.04)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DoorStatusBar(onGateTap: () => showGatePicker(context)),
                          SizedBox(height: context.dynamicHeight(0.02)),
                          _buildStatsGrid(state),
                          SizedBox(height: context.dynamicHeight(0.03)),
                          ScanButtonWidget(
                            isScanning: state is Scanning,
                            scanAnimation: _scanAnimation,
                            onTap: _startScanning,
                          ),
                          SizedBox(height: context.dynamicHeight(0.02)),
                          _buildKioskToggle(),
                          SizedBox(height: context.dynamicHeight(0.03)),
                          _buildGuestListSection(state),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _kioskOn = false;

  Widget _buildStatsGrid(ScannerState state) {
    final view = state is GuestListView ? state : null;
    return ScannerStatsGrid(
      expectedGuests: view?.expectedGuests ?? 0,
      checkedInGuests: view?.checkedInGuests ?? 0,
      pendingGuests: view?.pendingGuests ?? 0,
    );
  }

  Widget _buildGuestListSection(ScannerState state) {
    final view = state is GuestListView ? state : null;
    return GuestListWidget(
      guests: view?.filteredGuests ?? const [],
      searchQuery: view?.searchQuery ?? '',
      isExpanded: _showGuestList,
      onSearchChanged: (query) => context.read<ScannerCubit>().updateSearchQuery(query),
      onToggle: () => setState(() => _showGuestList = !_showGuestList),
      // Picked by name (no QR shown): same dialog, recorded as manual.
      onCheckIn: (guest) => _showGuestScannedDialog(guest, manual: true),
    );
  }

  /// Lets the parts of this screen kept in other files rebuild it.
  void _change(VoidCallback change) => setState(change);
}
