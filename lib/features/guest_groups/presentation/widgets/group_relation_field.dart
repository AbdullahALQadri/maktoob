import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../domain/entities/guest_group.dart';

/// "Relation": how the client knows the guest. Optional.
class GroupRelationField extends StatelessWidget {
  const GroupRelationField({super.key, required this.relations, required this.value, required this.onChanged});

  final List<GroupRelation> relations;
  final int? value;

  /// Null while saving.
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final arabic = context.languageCode == 'ar';
    return DropdownButtonFormField<int?>(
      // Chosen values read like typed ones (not the bold title style).
      style: Theme.of(context).textTheme.bodyLarge,
      // A relation retired by the team is shown as "none", never a crash.
      initialValue: relations.any((r) => r.id == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: context.tr('groups_relation'), isDense: true),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('—')),
        for (final relation in relations)
          DropdownMenuItem<int?>(
            value: relation.id,
            child: Text(relation.name(arabic: arabic), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
