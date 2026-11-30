import '../../../../core/api/api_consumer.dart';
import '../../../../core/api/end_points.dart';
import '../../domain/entities/pay_currency.dart';
import '../models/pay_currency_model.dart';

abstract class PayCurrencyRemoteDataSource {
  /// [endpoint]: where the payment will be sent; it tells what is paid.
  Future<PayCurrencies> currenciesFor(String eventId, {String? endpoint});
}

/// What to quote: the event itself, more invitations (the upgrade path
/// carries its target) or the extra services waiting for payment.
Map<String, dynamic> payCurrencyQuery(String eventId, String? endpoint) {
  final uri = endpoint == null ? null : Uri.tryParse(endpoint);
  final path = uri?.path ?? '';
  return {
    'event_id': eventId,
    if (path.endsWith('/payment-requests/upgrade')) ...{'kind': 'upgrade', ...uri!.queryParameters},
    if (path.endsWith('/add-ons/pay')) 'kind': 'services',
  };
}

class PayCurrencyRemoteDataSourceImpl implements PayCurrencyRemoteDataSource {
  PayCurrencyRemoteDataSourceImpl({required this.apiConsumer});

  final ApiConsumer apiConsumer;

  @override
  Future<PayCurrencies> currenciesFor(String eventId, {String? endpoint}) async {
    final response = await apiConsumer.get(
      Endpoints.paymentRequestCurrencies,
      queryParameters: payCurrencyQuery(eventId, endpoint),
    );
    return PayCurrencyModel.listFromJson(response);
  }
}
