import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../domain/entities/staff_detail_entities.dart';
import '../../domain/entities/staff_review_entities.dart';

/// Adds or corrects an institution's invitation credits, as the dashboard
/// does: a top-up is money received (what was paid and how), an adjustment
/// needs its reason. Null when closed without sending.
Future<StaffInstitutionChange?> showStaffCreditsSheet(BuildContext context, StaffInstitution institution) {
  return showModalBottomSheet<StaffInstitutionChange>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CreditsSheet(institution: institution),
  );
}

class _CreditsSheet extends StatefulWidget {
  const _CreditsSheet({required this.institution});

  final StaffInstitution institution;

  @override
  State<_CreditsSheet> createState() => _CreditsSheetState();
}

class _CreditsSheetState extends State<_CreditsSheet> {
  final _amount = TextEditingController();
  final _paid = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  bool _topUp = true;
  late String? _method = widget.institution.paymentMethods.firstOrNull;

  @override
  void dispose() {
    _amount.dispose();
    _paid.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _count => int.tryParse(_amount.text.trim()) ?? 0;
  double get _money => double.tryParse(_paid.text.trim()) ?? 0;

  /// A top-up adds invitations for money; a correction may also take away.
  bool get _ready => _topUp ? _count > 0 && _money > 0 && _method != null : _count != 0 && _note.text.trim().isNotEmpty;

  void _send() => Navigator.of(context).pop(StaffInstitutionChange.credits(
        widget.institution.id,
        amount: _count,
        topUp: _topUp,
        paidAmount: _topUp ? _money : null,
        paymentMethod: _topUp ? _method : null,
        reference: _reference.text,
        note: _note.text,
      ));

  Widget _field(String key, TextEditingController controller, {bool number = false, bool signed = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          key: Key(key),
          controller: controller,
          keyboardType: number ? TextInputType.numberWithOptions(decimal: !signed, signed: signed) : TextInputType.text,
          textDirection: number ? TextDirection.ltr : null,
          decoration: InputDecoration(labelText: context.tr(key)),
          onChanged: (_) => setState(() {}),
        ),
      );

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
              context.tr('staff_credits_title', {'count': widget.institution.credits}),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.textPrimary),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(context.tr('staff_credits_topup'))),
                ButtonSegment(value: false, label: Text(context.tr('staff_credits_adjustment'))),
              ],
              selected: {_topUp},
              onSelectionChanged: (picked) => setState(() => _topUp = picked.first),
            ),
            const SizedBox(height: 16),
            _field('staff_credits_amount', _amount, number: true, signed: !_topUp),
            if (_topUp) ...[
              _field('staff_credits_paid', _paid, number: true),
              DropdownButtonFormField<String>(
                // Chosen values read like typed ones (not the bold title style).
                style: Theme.of(context).textTheme.bodyLarge,
                key: const Key('staff_credits_method'),
                initialValue: _method,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.tr('staff_fact_method')),
                items: [
                  for (final method in widget.institution.paymentMethods)
                    DropdownMenuItem(value: method, child: Text(context.tr('staff_method_$method'))),
                ],
                onChanged: (picked) => setState(() => _method = picked),
              ),
              const SizedBox(height: 12),
              _field('staff_credits_reference', _reference),
            ] else
              _field('staff_credits_note', _note),
            const SizedBox(height: 4),
            PrimaryButton(
              key: const Key('staff_credits_save'),
              text: context.tr('groups_save'),
              onPressed: _ready ? _send : null,
            ),
          ],
        ),
      ),
    );
  }
}
