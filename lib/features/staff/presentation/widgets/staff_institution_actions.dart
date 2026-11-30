import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';
import '../../domain/entities/staff_detail_entities.dart';
import '../../domain/entities/staff_review_entities.dart';
import '../screens/staff_detail_scaffold.dart';
import 'staff_credits_sheet.dart';
import 'staff_facts.dart';
import 'staff_text_dialog.dart';

/// What staff run on an institution's file once it was decided: the edits
/// waiting for review, the discount, the credits, a suspension.
class StaffInstitutionActions extends StatelessWidget {
  const StaffInstitutionActions({super.key, required this.institution, required this.busy, required this.onChange});

  final StaffInstitution institution;
  final bool busy;
  final void Function(StaffInstitutionChange change) onChange;

  int get _id => institution.id;

  Future<void> _reason(
    BuildContext context,
    String titleKey,
    StaffInstitutionChange Function(String reason) change,
  ) async {
    final reason = await showStaffTextDialog(
      context,
      title: context.tr(titleKey),
      label: context.tr('staff_reason_label'),
      action: context.tr(titleKey),
      danger: true,
    );
    if (reason != null) onChange(change(reason));
  }

  Future<void> _discount(BuildContext context) async {
    final typed = await showStaffTextDialog(
      context,
      title: context.tr('staff_institution_discount'),
      label: context.tr('staff_institution_discount_label'),
      action: context.tr('groups_save'),
      initial: _percent(institution.discountPercent),
      number: true,
    );
    final percent = double.tryParse(typed ?? '');
    if (percent != null && percent >= 0 && percent <= 100) onChange(StaffInstitutionChange.pricing(_id, percent));
  }

  Future<void> _credits(BuildContext context) async {
    final change = await showStaffCreditsSheet(context, institution);
    if (change != null) onChange(change);
  }

  static String _percent(double value) => value == value.roundToDouble() ? '${value.round()}' : '$value';

  Widget _button(String key, String label, VoidCallback onPressed, {bool danger = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OutlinedButton(
          key: Key(key),
          onPressed: busy ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: danger ? AppColors.red500 : null,
          ),
          child: Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (institution.isSuspended) StaffWarning(context.tr('staff_institution_suspended_note')),
        if (institution.isSuspended) StaffFact('staff_reason_label', institution.suspensionReason),
        if (institution.hasPendingChanges) ...[
          StaffSectionTitle(context.tr('staff_institution_changes')),
          for (final entry in institution.pendingChanges.entries) StaffFact('staff_change_${entry.key}', entry.value),
          if (institution.pendingLogo) StaffFact('staff_change_logo', context.tr('staff_change_logo_new')),
          _button(
            'staff_changes_approve',
            context.tr('staff_changes_approve'),
            () => onChange(StaffInstitutionChange.approveChanges(_id)),
          ),
          _button(
            'staff_changes_reject',
            context.tr('staff_changes_reject'),
            () => _reason(context, 'staff_changes_reject', (reason) => StaffInstitutionChange.rejectChanges(_id, reason)),
            danger: true,
          ),
        ],
        if (institution.isApproved) ...[
          StaffSectionTitle(context.tr('staff_institution_pricing')),
          StaffFact('staff_institution_discount', '${_percent(institution.discountPercent)}%', ltr: true),
          _button('staff_discount_edit', context.tr('staff_institution_discount_edit'), () => _discount(context)),
          StaffFact('staff_institution_credits', '${institution.credits}', ltr: true),
          _button('staff_credits_add', context.tr('staff_institution_credits_add'), () => _credits(context)),
          const SizedBox(height: 8),
          _button(
            'staff_suspend',
            context.tr('staff_institution_suspend'),
            () => _reason(context, 'staff_institution_suspend', (reason) => StaffInstitutionChange.suspend(_id, reason)),
            danger: true,
          ),
        ],
        if (institution.isSuspended)
          _button(
            'staff_reinstate',
            context.tr('staff_institution_reinstate'),
            () => onChange(StaffInstitutionChange.reinstate(_id)),
          ),
      ],
    );
  }
}
