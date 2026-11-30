import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/pay_currency.dart';

abstract class PayCurrencyRepository {
  /// The currencies a payment can be made in, each already quoted.
  /// [endpoint] is where the payment goes (null = the event itself).
  Future<Either<Failure, PayCurrencies>> currenciesFor(String eventId, {String? endpoint});
}
