import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../domain/entities/payment_funder.dart';

/// "Paid from abroad or by a funder?": closed until asked for, as on the
/// portal. Every field is optional.
class PaymentFunderFields extends StatefulWidget {
  const PaymentFunderFields({super.key, required this.onChanged, this.enabled = true});

  final ValueChanged<PaymentFunder> onChanged;
  final bool enabled;

  @override
  State<PaymentFunderFields> createState() => _PaymentFunderFieldsState();
}

class _PaymentFunderFieldsState extends State<PaymentFunderFields> {
  final _name = TextEditingController();
  final _country = TextEditingController();
  final _reference = TextEditingController();
  String? _route;
  String? _payerType;
  bool _open = false;

  @override
  void dispose() {
    _name.dispose();
    _country.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _report() => widget.onChanged(PaymentFunder(
        route: _route,
        payerType: _payerType,
        payerName: _name.text,
        payerCountry: _country.text,
        reference: _reference.text,
      ));

  Widget _choice(String label, String? value, List<String> options, String prefix, ValueChanged<String?> onPick) {
    return DropdownButtonFormField<String?>(
      // Chosen values read like typed ones (not the bold title style).
      style: Theme.of(context).textTheme.bodyLarge,
      key: Key('funder_$prefix'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('—')),
        for (final option in options)
          DropdownMenuItem<String?>(
            value: option,
            child: Text(context.tr('funder_${prefix}_$option'), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: widget.enabled
          ? (picked) {
              onPick(picked);
              _report();
            }
          : null,
    );
  }

  Widget _text(String key, TextEditingController controller) => TextField(
        key: Key(key),
        controller: controller,
        enabled: widget.enabled,
        decoration: InputDecoration(labelText: context.tr(key)),
        onChanged: (_) => _report(),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const Key('funder_toggle'),
            borderRadius: AppSpacing.borderRadiusMd,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.public, size: 20, color: context.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('funder_title'),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.textPrimary),
                        ),
                        Text(
                          context.tr('funder_hint'),
                          style: TextStyle(fontSize: 12.5, height: 1.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(_open ? Icons.expand_less : Icons.expand_more, color: context.textSecondary),
                ],
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _choice(context.tr('funder_route'), _route, PaymentFunder.routes, 'route', (v) => _route = v),
                  const SizedBox(height: AppSpacing.md),
                  _choice(context.tr('funder_payer'), _payerType, PaymentFunder.payerTypes, 'payer', (v) => _payerType = v),
                  const SizedBox(height: AppSpacing.md),
                  _text('funder_payer_name', _name),
                  const SizedBox(height: AppSpacing.md),
                  _text('funder_payer_country', _country),
                  const SizedBox(height: AppSpacing.md),
                  _text('funder_reference', _reference),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.tr('funder_reference_hint'),
                    style: TextStyle(fontSize: 12, height: 1.5, color: context.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
