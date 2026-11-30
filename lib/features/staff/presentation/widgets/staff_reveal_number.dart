import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/usecases/staff_detail_usecases.dart';

/// "Show the full number": asked for on purpose, because the server records
/// who asked. The number is shown here and kept nowhere on the phone.
class StaffRevealNumber extends StatefulWidget {
  const StaffRevealNumber({super.key, required this.identityId, this.reveal});

  final int identityId;

  /// Given in tests; the app's own use case otherwise.
  final RevealStaffIdentityNumberUseCase? reveal;

  @override
  State<StaffRevealNumber> createState() => _StaffRevealNumberState();
}

class _StaffRevealNumberState extends State<StaffRevealNumber> {
  String? _number;
  bool _busy = false;

  Future<void> _ask() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(context.tr('staff_reveal_confirm'), style: const TextStyle(fontSize: 15, height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(context.tr('common_cancel'))),
          TextButton(
            key: const Key('staff_reveal_yes'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(context.tr('staff_reveal')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    setState(() => _busy = true);
    final result = await (widget.reveal ?? di.sl<RevealStaffIdentityNumberUseCase>())(widget.identityId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _number = result.fold((_) => null, (number) => number.isEmpty ? null : number);
    });
    if (_number == null) {
      AppSnackBar.showError(context, message: context.tr(result.fold((f) => f.message ?? '', (_) => 'staff_load_failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = _number;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: number != null
          ? SelectableText(
              number,
              key: const Key('staff_revealed_number'),
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: context.textPrimary),
            )
          : OutlinedButton.icon(
              key: const Key('staff_reveal'),
              onPressed: _busy ? null : _ask,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(context.tr('staff_reveal')),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
    );
  }
}
