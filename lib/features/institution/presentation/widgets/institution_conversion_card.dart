import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../core/widgets/page/page_kit.dart';

/// An individual's way to an institution account, as on the portal (My
/// account): what it gives, and a request our team approves after checking
/// the documents. The account keeps working as it is meanwhile.
class InstitutionConversionCard extends StatelessWidget {
  const InstitutionConversionCard({super.key, required this.onRequest});

  /// Opens the institution form; saving it sends the request.
  final VoidCallback? onRequest;

  @override
  Widget build(BuildContext context) {
    return PageCard(
      key: const Key('institution_conversion_card'),
      title: context.tr('institution_convert_title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('institution_convert_text'),
            style: TextStyle(fontSize: 14, height: 1.6, color: context.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('institution_convert'),
            onPressed: onRequest,
            icon: const Icon(Icons.apartment_outlined),
            label: Text(context.tr('institution_convert_button')),
          ),
        ],
      ),
    );
  }
}
