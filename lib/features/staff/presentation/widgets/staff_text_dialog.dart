import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';

/// Asks staff for a line of text (a reason, a discount). Null when closed
/// without sending; [required] keeps an empty answer from being sent.
Future<String?> showStaffTextDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String initial = '',
  bool required = true,
  bool number = false,
  bool danger = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextDialog(
      title: title,
      label: label,
      action: action,
      initial: initial,
      required: required,
      number: number,
      danger: danger,
    ),
  );
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.action,
    required this.initial,
    required this.required,
    required this.number,
    required this.danger,
  });

  final String title;
  final String label;
  final String action;
  final String initial;
  final bool required;
  final bool number;
  final bool danger;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      content: TextField(
        key: const Key('staff_text'),
        controller: _text,
        autofocus: true,
        minLines: 1,
        maxLines: widget.number ? 1 : 4,
        keyboardType: widget.number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        textDirection: widget.number ? TextDirection.ltr : null,
        decoration: InputDecoration(labelText: widget.label),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('common_cancel'))),
        TextButton(
          key: const Key('staff_text_send'),
          onPressed: widget.required && _text.text.trim().isEmpty ? null : () => Navigator.of(context).pop(_text.text.trim()),
          child: Text(widget.action, style: TextStyle(color: widget.danger ? AppColors.red500 : null)),
        ),
      ],
    );
  }
}
