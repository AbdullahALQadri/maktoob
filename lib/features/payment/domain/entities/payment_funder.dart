import 'package:equatable/equatable.dart';

/// "Paid from abroad or by a funder": how the money arrived and who sent
/// it. Printed on the receipt so a funder can match it in their audit.
class PaymentFunder extends Equatable {
  const PaymentFunder({this.route, this.payerType, this.payerName = '', this.payerCountry = '', this.reference = ''});

  /// How a transfer can arrive, as the server names them.
  static const routes = ['local', 'international', 'clearing'];

  /// Who can be the payer, as the server names them.
  static const payerTypes = ['self', 'headquarters', 'donor', 'partner'];

  final String? route;
  final String? payerType;
  final String payerName;
  final String payerCountry;

  /// Grant / project / purchase order number.
  final String reference;

  /// What goes with the payment: only what was filled.
  Map<String, String> get fields => {
        'bank_route': ?route,
        'payer_type': ?payerType,
        if (payerName.trim().isNotEmpty) 'payer_name': payerName.trim(),
        if (payerCountry.trim().isNotEmpty) 'payer_country': payerCountry.trim(),
        if (reference.trim().isNotEmpty) 'funding_reference': reference.trim(),
      };

  @override
  List<Object?> get props => [route, payerType, payerName, payerCountry, reference];
}
