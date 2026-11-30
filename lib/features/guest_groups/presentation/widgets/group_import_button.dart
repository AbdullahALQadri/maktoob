import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';

/// "Import from Excel": the portal's upload, with the same columns.
class GroupImportButton extends StatelessWidget {
  const GroupImportButton({super.key, required this.onPicked});

  /// Null while saving. Gets the file's path and name.
  final void Function(String path, String name)? onPicked;

  Future<void> _pick(BuildContext context) async {
    try {
      // The system picker grants access to the chosen file: no permission.
      final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['xlsx', 'xls', 'csv']);
      final path = picked?.path;
      if (path != null) onPicked?.call(path, picked!.name);
    } catch (_) {
      if (context.mounted) AppSnackBar.showError(context, message: context.tr('invitation_error_loading_file'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('group_import'),
          onPressed: onPicked == null ? null : () => _pick(context),
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(context.tr('groups_import')),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
        const SizedBox(height: 6),
        Text(
          context.tr('groups_import_hint'),
          style: TextStyle(fontSize: 12.5, height: 1.5, color: context.textSecondary),
        ),
      ],
    );
  }
}
