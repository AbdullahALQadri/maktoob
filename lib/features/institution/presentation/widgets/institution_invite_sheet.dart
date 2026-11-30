import 'package:flutter/material.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../../domain/entities/event_role.dart';
import '../../domain/entities/institution_entity.dart';

/// "Invite a member": a mobile number and the role they get. Answers
/// (phone, role), or nothing when closed.
class InstitutionInviteSheet extends StatefulWidget {
  const InstitutionInviteSheet({super.key});

  @override
  State<InstitutionInviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<InstitutionInviteSheet> {
  final _phone = TextEditingController();
  String _role = 'door_staff';

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // Scrolls: on a small phone, or with large text, the roles are taller
    // than the space the keyboard leaves.
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.md,
          end: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.translate('institution_invite_member'),
              style: AppTextStyles.titleMedium.copyWith(color: context.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('invite_phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: t.translate('auth_phone_number'),
                hintText: '059xxxxxxx',
                border: const OutlineInputBorder(borderRadius: AppSpacing.borderRadiusMd),
              ),
            ),
            const SizedBox(height: AppSpacing.smd),
            RadioGroup<String>(
              groupValue: _role,
              onChanged: (v) => setState(() => _role = v ?? _role),
              child: Column(
                children: [
                  for (final r in kInstitutionMemberRoles)
                    RadioListTile<String>(
                      value: r,
                      title: Text(t.translate(EventRole.fromString(r).labelKey)),
                      subtitle: Text(t.translate('institution_role_${r}_hint')),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            PrimaryButton(
              text: t.translate('institution_send_invite'),
              onPressed: () {
                final phone = _phone.text.trim();
                if (phone.length < 9) return;
                Navigator.pop(context, (phone, _role));
              },
            ),
          ],
        ),
      ),
    );
  }
}
