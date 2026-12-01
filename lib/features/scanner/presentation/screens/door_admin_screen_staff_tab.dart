part of 'door_admin_screen.dart';

class _StaffTab extends StatelessWidget {
  const _StaffTab();

  Future<void> _newCode(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<DoorAdminCubit>();
    final label = TextEditingController();
    int? gateId;
    var devices = 5;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) => AlertDialog(
          title: Text(t.translate('door_code_new')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.translate('door_code_new_desc'), style: TextStyle(color: context.textSecondary)),
              TextField(
                controller: label,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: t.translate('door_code_label'),
                  hintText: t.translate('door_code_label_hint'),
                ),
              ),
              DropdownButtonFormField<int?>(
                // Chosen values read like typed ones (not the bold title style).
                style: Theme.of(context).textTheme.bodyLarge,
                initialValue: gateId,
                decoration: InputDecoration(labelText: t.translate('door_gate')),
                items: [
                  DropdownMenuItem<int?>(value: null, child: Text(t.translate('door_gate_none'))),
                  for (final g in cubit.state.gates) DropdownMenuItem<int?>(value: g.id, child: Text(g.name)),
                ],
                onChanged: (v) => setState(() => gateId = v),
              ),
              Row(
                children: [
                  Expanded(child: Text(t.translate('door_code_devices').replaceAll('{count}', '$devices'))),
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: devices > 1 ? () => setState(() => devices--) : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: devices < 50 ? () => setState(() => devices++) : null,
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(t.translate('common_cancel'))),
            TextButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(t.translate('door_code_create'))),
          ],
        ),
      ),
    );
    if (ok == true) await cubit.createCode(label: label.text.trim(), gateId: gateId, maxDevices: devices);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = context.watch<DoorAdminCubit>().state;
    final gates = {for (final g in s.gates) g.id: g.name};
    final devices = s.summary?.devices ?? const <DoorDevice>[];
    return Scaffold(
      floatingActionButton: s.canManage
          ? FloatingActionButton.extended(
              key: const Key('door_code_new'),
              onPressed: () => _newCode(context),
              icon: const Icon(Icons.key_outlined),
              label: Text(t.translate('door_code_new')),
            )
          : null,
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
        children: [
          Text(t.translate('door_staff_intro'), style: TextStyle(color: context.textSecondary, height: 1.5)),
          AppSpacing.verticalSpace16,
          Text(t.translate('door_codes_title'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          AppSpacing.verticalSpace8,
          if (s.codes.isEmpty) Text(t.translate('door_codes_empty'), style: TextStyle(color: context.iconSecondary)),
          for (final c in s.codes)
            _Row(
              title: c.label ?? t.translate('door_code_unnamed'),
              subtitle: [
                '…${c.hint}',
                if (c.gateId != null) gates[c.gateId] ?? '',
                t
                    .translate('door_code_used')
                    .replaceAll('{used}', '${c.usedCount}')
                    .replaceAll('{max}', '${c.maxDevices}'),
                if (c.revoked) t.translate('door_code_cancelled') else if (!c.usable) t.translate('door_code_unusable'),
              ].where((p) => p.isNotEmpty).join(' · '),
              actions: s.canManage && !c.revoked
                  ? [
                      IconButton(
                        icon: const Icon(Icons.block, color: AppColors.red500),
                        tooltip: t.translate('door_code_cancel'),
                        onPressed: () async {
                          if (await _confirm(context, t.translate('door_code_cancel_confirm'))) {
                            if (context.mounted) await context.read<DoorAdminCubit>().cancelCode(c.id);
                          }
                        },
                      ),
                    ]
                  : const [],
            ),
          AppSpacing.verticalSpace24,
          Text(t.translate('door_devices_title'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          AppSpacing.verticalSpace8,
          if (devices.isEmpty)
            Text(t.translate('door_devices_empty'), style: TextStyle(color: context.iconSecondary)),
          for (final d in devices)
            _Row(
              title: d.name,
              subtitle: [
                t.translate('door_device_kind_${d.kind}'),
                if (d.gateId != null) gates[d.gateId] ?? '',
                t.translate('door_device_seen').replaceAll('{time}', DoorTexts.ago(t, d.lastSeenAt)),
                if (d.pending > 0) t.translate('door_pending').replaceAll('{count}', '${d.pending}'),
                t.translateCount('door_device_check_ins', d.checkIns),
                if (d.revoked) t.translate('door_device_removed'),
              ].where((p) => p.isNotEmpty).join(' · '),
              actions: s.canManage && d.kind == 'paired' && !d.revoked
                  ? [
                      IconButton(
                        icon: const Icon(Icons.phonelink_erase_outlined, color: AppColors.red500),
                        tooltip: t.translate('door_device_remove'),
                        onPressed: () async {
                          if (await _confirm(context, t.translate('door_device_remove_confirm'))) {
                            if (context.mounted) await context.read<DoorAdminCubit>().removeDevice(d.id);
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

Future<bool> _confirm(BuildContext context, String text) async {
  final t = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(t.translate('common_cancel'))),
            TextButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(t.translate('common_confirm'))),
          ],
        ),
      ) ??
      false;
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final bool alert;

  const _Stat({required this.label, required this.value, this.alert = false});

  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    padding: const EdgeInsetsDirectional.all(AppSpacing.smd),
    decoration: BoxDecoration(
      color: context.cardBg,
      borderRadius: AppSpacing.borderRadiusMd,
      border: Border.all(color: alert ? AppColors.amber200 : context.borderColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: alert ? AppColors.amber700 : context.textPrimary,
          ),
        ),
        Text(label, style: TextStyle(color: context.textSecondary, fontSize: 12.5)),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailing;
  final List<Widget> actions;

  const _Row({required this.title, this.subtitle, this.trailing, this.actions = const []});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.sm),
    decoration: BoxDecoration(
      color: context.cardBg,
      borderRadius: AppSpacing.borderRadiusMd,
      border: Border.all(color: context.borderColor),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, style: TextStyle(color: context.textSecondary, fontSize: 12.5)),
            ],
          ),
        ),
        if (trailing != null) Text(trailing!, style: TextStyle(color: context.textTertiary)),
        ...actions,
      ],
    ),
  );
}
