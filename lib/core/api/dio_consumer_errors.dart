part of 'dio_consumer.dart';

/// Turns a failed request into the app's own exceptions.
extension DioConsumerErrors on DioConsumer {
  dynamic _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        throw const FetchDataException();

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final responseData = error.response?.data;

        String? message;
        String? errorCode;
        var fieldErrors = const <String, List<String>>{};
        var blockers = const <String>[];
        if (responseData != null) {
          try {
            final json = jsonDecode(responseData.toString());
            message = json['message'] as String?;
            errorCode = json['code']?.toString();

            // Laravel 422 responses carry per-field details under 'errors'
            // (e.g. {amount: ["The amount field is required."]}). Surface the
            // first error of each field so the actual validation failure is
            // visible instead of the generic "The given data was invalid."
            final errors = json['errors'];
            fieldErrors = DioConsumer.parseValidationErrors(errors);
            final rawBlockers = json['blockers'];
            if (rawBlockers is List) {
              blockers = rawBlockers.map((b) => b.toString()).toList();
            }
            if (errors is Map && errors.isNotEmpty) {
              final parts = <String>[];
              errors.forEach((_, value) {
                if (value is List && value.isNotEmpty) {
                  parts.add(value.first.toString());
                } else if (value != null) {
                  parts.add(value.toString());
                }
              });
              if (parts.isNotEmpty) {
                message = [
                  if (message != null && message.isNotEmpty) message,
                  ...parts,
                ].join('\n');
              }
            }
          } catch (_) {}
        }

        switch (statusCode) {
          case StatusCode.badRequest:
            throw BadRequestException(message: message);
          case StatusCode.forbidden:
            if (errorCode == 'institution_not_approved') {
              throw InstitutionNotApprovedException(message: message);
            }
            throw UnauthorizedException(message: message);
          case StatusCode.unauthorized:
            throw UnauthorizedException(message: message);
          case StatusCode.notFound:
            throw NotFoundException(message: message);
          case StatusCode.conflict:
            throw ConflictException(message: message);
          case StatusCode.unprocessableEntity:
            throw ValidationException(
              message: message,
              code: statusCode,
              errors: fieldErrors,
              blockers: blockers,
            );
          case StatusCode.internalServerError:
            throw InternalServerErrorException(message: message);
          default:
            throw ServerException(message: message ?? "Unexpected error: $statusCode");
        }

      case DioExceptionType.cancel:
        throw const RequestCancelledException();

      case DioExceptionType.unknown:
      case DioExceptionType.connectionError:
        throw const NoInternetConnectionException();

      case DioExceptionType.badCertificate:
        throw const ServerException(message: "Invalid certificate");
    }
  }
}
