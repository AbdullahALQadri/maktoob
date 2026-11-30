import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../domain/entities/guest_group.dart';
import 'group_relation_field.dart';

/// Adds one person to a group: a name, a mobile number when there is one,
/// and (as on the portal) how the client knows them and a note.
class GroupGuestForm extends StatefulWidget {
  const GroupGuestForm({super.key, required this.busy, required this.onAdd, this.relations = const []});

  final bool busy;
  final List<GroupRelation> relations;

  /// Answers true when the guest was saved (the fields are then cleared).
  final Future<bool> Function(String name, String phone, {int? relationId, String? note}) onAdd;

  @override
  State<GroupGuestForm> createState() => _GroupGuestFormState();
}

class _GroupGuestFormState extends State<GroupGuestForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();
  int? _relationId;

  /// Rebuilds the relation picker empty after a guest is added.
  int _round = 0;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final note = _note.text.trim();
    final saved = await widget.onAdd(
      name,
      _phone.text.trim(),
      relationId: _relationId,
      note: note.isEmpty ? null : note,
    );
    if (!saved || !mounted) return;
    _name.clear();
    _phone.clear();
    _note.clear();
    setState(() {
      _relationId = null;
      _round++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('group_guest_name'),
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: context.tr('groups_guest_name'), isDense: true),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('group_guest_phone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: context.tr('groups_guest_phone'), isDense: true),
          ),
          if (widget.relations.isNotEmpty) ...[
            const SizedBox(height: 10),
            GroupRelationField(
              key: ValueKey('group_guest_relation_$_round'),
              relations: widget.relations,
              value: _relationId,
              onChanged: widget.busy ? null : (id) => _relationId = id,
            ),
          ],
          const SizedBox(height: 10),
          TextField(
            key: const Key('group_guest_note'),
            controller: _note,
            maxLength: 500,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(labelText: context.tr('groups_note'), isDense: true, counterText: ''),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('group_guest_add'),
            onPressed: widget.busy ? null : _add,
            icon: const Icon(Icons.person_add_alt_outlined, size: 18),
            label: Text(context.tr('groups_add_guest')),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
        ],
      ),
    );
  }
}
