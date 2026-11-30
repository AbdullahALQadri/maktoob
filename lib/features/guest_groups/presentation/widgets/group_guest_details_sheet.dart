import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../domain/entities/guest_group.dart';
import 'group_relation_field.dart';

/// What the sheet answers: both may be empty (cleared).
typedef GroupGuestDetails = ({int? relationId, String? note});

/// Edits how the client knows [guest] in this group. Null when closed
/// without saving.
Future<GroupGuestDetails?> showGroupGuestDetails(
  BuildContext context, {
  required GroupGuest guest,
  required List<GroupRelation> relations,
}) {
  return showModalBottomSheet<GroupGuestDetails>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _Sheet(guest: guest, relations: relations),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.guest, required this.relations});

  final GroupGuest guest;
  final List<GroupRelation> relations;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late final _note = TextEditingController(text: widget.guest.note ?? '');
  late int? _relationId = widget.guest.relationId;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.guest.name,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.textPrimary),
            ),
            const SizedBox(height: 16),
            if (widget.relations.isNotEmpty) ...[
              GroupRelationField(
                key: const Key('group_details_relation'),
                relations: widget.relations,
                value: _relationId,
                onChanged: (id) => _relationId = id,
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const Key('group_details_note'),
              controller: _note,
              maxLength: 500,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(labelText: context.tr('groups_note'), counterText: ''),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              key: const Key('group_details_save'),
              text: context.tr('groups_save'),
              onPressed: () {
                final note = _note.text.trim();
                Navigator.of(context).pop((relationId: _relationId, note: note.isEmpty ? null : note));
              },
            ),
          ],
        ),
      ),
    );
  }
}
