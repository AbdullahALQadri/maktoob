import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../core/design/window_size.dart';
import '../../domain/entities/payment_funder.dart';
import '../cubit/pay_currency_cubit.dart';
import '../cubit/pay_currency_state.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import '../widgets/pay_currency_picker.dart';
import '../widgets/payment_content.dart';
import '../widgets/payment_funder_fields.dart';
import '../widgets/widgets.dart';

/// Manual payment for Gaza (no card gateways): cash in person, bank transfer
/// (IBAN) or a local wallet. The admin confirms in the dashboard and the
/// event activates.
class PaymentUploadScreen extends StatefulWidget {
  final String? eventId;
  final VoidCallback? onComplete;

  /// The event's invoice total in ₪ (shown and put in the WhatsApp message).
  final double? amount;

  /// Used in the WhatsApp message when there is no event id.
  final String? eventTitle;

  /// Submit to this path instead of `/payment-requests` (e.g. paying for
  /// extra services added after the event was paid).
  final String? endpoint;

  const PaymentUploadScreen({super.key, this.eventId, this.onComplete, this.amount, this.eventTitle, this.endpoint});

  @override
  State<PaymentUploadScreen> createState() => _PaymentUploadScreenState();
}

class _PaymentUploadScreenState extends State<PaymentUploadScreen> {
  PaymentChoice? _choice;
  PaymentFunder? _funder;

  @override
  void initState() {
    super.initState();
    context.read<PaymentCubit>().loadBankDetails();
    // The event, more invitations or extra services: each has its own quote.
    context.read<PayCurrencyCubit>().load(widget.eventId ?? '', endpoint: widget.endpoint);
  }

  /// Another currency may have an account of its own: show that one.
  void _onCurrency(String code) {
    final currencies = context.read<PayCurrencyCubit>()..select(code);
    context.read<PaymentCubit>().loadBankDetails(currency: currencies.state.currencyToSend);
  }

  void _handleSubmit(PaymentState state) {
    if (state is UploadSuccess) {
      widget.onComplete?.call();
      return;
    }
    final choice = _choice;
    if (choice == null) return;
    context.read<PaymentCubit>().uploadInvoice(
      eventId: widget.eventId ?? '',
      method: choice.method,
      walletProvider: choice.wallet?.providerName,
      endpoint: widget.endpoint,
      currency: context.read<PayCurrencyCubit>().state.currencyToSend,
      funder: _funder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentCubit, PaymentState>(
      listener: (context, state) {
        if (state is UploadError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.red500));
        }
      },
      // A plain page, as on the portal: the bar, then flat cards in a
      // readable column on every width.
      child: Scaffold(
        backgroundColor: context.scaffoldBg,
        appBar: AppBar(
          backgroundColor: context.scaffoldBg,
          surfaceTintColor: Colors.transparent,
          title: Text(context.tr('payment_header_title')),
        ),
        body: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(context.pageGutter, AppSpacing.md, context.pageGutter, 0),
              child: BlocBuilder<PayCurrencyCubit, PayCurrencyState>(
                builder: (context, pay) => BlocBuilder<PaymentCubit, PaymentState>(
                  builder: (context, state) {
                    final choices = PaymentChoice.available(state.bankDetails);
                    final choice = choices.contains(_choice) ? _choice : null;
                    final busy = state is Uploading || state is UploadSuccess;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state is! UploadSuccess) ...[
                          Text(
                            context.tr('payment_header_subtitle'),
                            style: TextStyle(fontSize: 14, height: 1.6, color: context.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (pay.hasChoice && state is! UploadSuccess)
                          PayCurrencyPicker(
                            currencies: pay.currencies!,
                            selectedCode: pay.selectedCode,
                            onChanged: busy ? null : _onCurrency,
                          ),
                        PaymentContent(
                          state: state,
                          choices: choices,
                          choice: choice,
                          amount: widget.amount ?? pay.currencies?.ilsTotal,
                          currency: pay.selected,
                          eventLabel: (widget.eventId?.isNotEmpty ?? false)
                              ? widget.eventId!
                              : (widget.eventTitle ?? ''),
                          onChoice: (c) => setState(() => _choice = c),
                          onSubmit: () => _handleSubmit(state),
                          onSkip: widget.onComplete,
                          extra: PaymentFunderFields(enabled: !busy, onChanged: (f) => _funder = f),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
