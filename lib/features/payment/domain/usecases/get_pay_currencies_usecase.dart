import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/pay_currency.dart';
import '../repositories/pay_currency_repository.dart';

class GetPayCurrenciesUseCase {
  GetPayCurrenciesUseCase(this.repository);

  final PayCurrencyRepository repository;

  Future<Either<Failure, PayCurrencies>> call(String eventId, {String? endpoint}) =>
      repository.currenciesFor(eventId, endpoint: endpoint);
}
