part of 'door_admin_screen.dart';

class _GatesTab extends StatelessWidget {
  const _GatesTab();

  Future<void> _edit(BuildContext context, {DoorGate? gate}) async {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<DoorAdminCubit>();
    final name = TextEditingController(text: gate?.name ?? '');
    var audience = gate?.audience ?? 'all';
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) => AlertDialog(
          title: Text(t.translate(gate == null ? 'door_gate_add' : 'door_gate_edit')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('door_gate_name'),
                controller: name,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: t.translate('door_gate_name'),
                  hintText: t.translate('door_gate_name_hint'),
                ),
              ),
              DropdownButtonFormField<String>(
                // Chosen values read like typed ones (not the bold title style).
                style: Theme.of(context).textTheme.bodyLarge,
                initialValue: audience,
                decoration: InputDecoration(labelText: t.translate('door_gate_audience')),
                items: [
                  for (final a in const ['all', 'men', 'women'])
                    DropdownMenuItem(value: a, child: Text(DoorTexts.audience(t, a))),
                ],
                onChanged: (v) => setState(() => audience = v ?? 'all'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(t.translate('common_cancel'))),
            TextButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(t.translate('common_save'))),
          ],
        ),
      ),
    );
    if (saved != true || name.text.trim().isEmpty) return;
    gate == null
        ? await cubit.addGate(name.text.trim(), audience)
        : await cubit.renameGate(gate.id, name.text.trim(), audience);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = context.watch<DoorAdminCubit>().state;
    return Scaffold(
      floatingActionButton: s.canManage
          ? FloatingActionButton.extended(
              key: const Key('door_gate_add'),
              onPressed: () => _edit(context),
              icon: const Icon(Icons.add),
              label: Text(t.translate('door_gate_add')),
            )
          : null,
      body: s.gates.isEmpty
          ? DoorAdminMessage(icon: Icons.door_front_door_outlined, text: t.translate('door_gates_empty'))
          : ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              children: [
                for (final g in s.gates)
                  _Row(
                    title: g.name,
                    subtitle: DoorTexts.audience(t, g.audience),
                    actions: s.canManage
                        ? [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _edit(context, gate: g),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.red500),
                              onPressed: () async {
                                if (await _confirm(context, t.translate('door_gate_delete_confirm'))) {
                                  if (context.mounted) await context.read<DoorAdminCubit>().deleteGate(g.id);
                                }
                              },
                            ),
                          ]
                        : const [],
                  ),
              ],
            ),
    );
  }
}
