import 'package:flutter/material.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';

/// "Remove {name}?" before a guest leaves the event (as the portal's
/// delete asks first). True when the host confirmed.
Future<bool> confirmGuestRemoval(BuildContext context, String name) async {
  final t = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(t.translate('guest_sheet_remove')),
      content: Text(t.translate('guest_sheet_remove_confirm').replaceAll('{name}', name)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: Text(t.translate('common_cancel'))),
        TextButton(
          key: const Key('guest_remove_confirm'),
          style: TextButton.styleFrom(foregroundColor: AppColors.red500),
          onPressed: () => Navigator.pop(d, true),
          child: Text(t.translate('guest_sheet_remove')),
        ),
      ],
    ),
  );
  return confirmed == true;
}
