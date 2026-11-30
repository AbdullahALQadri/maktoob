import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../domain/entities/guest_group.dart';

/// Someone in the group: the name, the number, how the client knows them
/// and their note. A tap edits the last two.
class GroupGuestRow extends StatelessWidget {
  const GroupGuestRow({super.key, required this.guest, this.relation, this.onEdit, this.onRemove});

  final GroupGuest guest;
  final GroupRelation? relation;

  /// Null while saving, and for someone not saved yet.
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final relationName = relation?.name(arabic: context.languageCode == 'ar') ?? '';
    final note = guest.note ?? '';
    return InkWell(
      key: guest.id == null ? null : Key('group_guest_${guest.id}'),
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guest.name,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: context.textPrimary),
                  ),
                  if (guest.phone != null)
                    Text(
                      guest.phone!,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 13, color: context.textSecondary),
                    ),
                  if (relationName.isNotEmpty || note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 2),
                      child: Text(
                        [relationName, note].where((part) => part.isNotEmpty).join(' · '),
                        style: TextStyle(fontSize: 13, height: 1.5, color: context.primaryText),
                      ),
                    ),
                ],
              ),
            ),
            if (guest.id != null)
              IconButton(
                key: Key('group_remove_${guest.id}'),
                tooltip: context.tr('groups_remove'),
                onPressed: onRemove,
                icon: const Icon(Icons.person_remove_outlined),
              ),
          ],
        ),
      ),
    );
  }
}
