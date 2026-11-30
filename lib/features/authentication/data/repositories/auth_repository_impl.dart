import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/storage/shared_preferences.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response_model.dart';

part 'auth_repository_account.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SharedPrefController sharedPrefController;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.sharedPrefController,
  });

  @override
  Future<Either<Failure, UserEntity>> login({
    required String login,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.clientLogin(login, password);

      if (response.success && response.token != null) {
        // Save token
        await sharedPrefController.save(token: response.token!);

        // Parse user from response data
        final user = _parseUserFromResponse(response);
        return Right(user);
      } else {
        return Left(AuthenticationFailure(message: response.message));
      }
    } on UnauthorizedException catch (e) {
      return Left(AuthenticationFailure(message: e.message ?? 'Invalid credentials'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Server error'));
    } on NoInternetConnectionException {
      return const Left(NetworkFailure(message: 'No internet connection'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? userType,
    String? governorate,
    String? location,
    Map<String, dynamic>? institutionFields,
    String? logoPath,
  }) async {
    try {
      final response = await remoteDataSource.clientRegister(
        name: name,
        email: email,
        phone: phone,
        password: password,
        userType: userType,
        governorate: governorate,
        location: location,
        institutionFields: institutionFields,
        logoPath: logoPath,
      );

      // Check for validation errors in the response (e.g., 422 responses)
      final data = response.data;
      final hasErrors = data is Map<String, dynamic> && data.containsKey('errors');

      if (hasErrors) {
        return Left(ValidationFailure(message: response.message));
      }

      // Registration succeeded — save token if provided
      if (response.token != null) {
        await sharedPrefController.save(token: response.token!);
      }

      final user = _parseUserFromResponse(response);
      return Right(user);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message ?? 'Validation error'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Server error'));
    } on NoInternetConnectionException {
      return const Left(NetworkFailure(message: 'No internet connection'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    try {
      final clientModel = await remoteDataSource.getClientProfile();
      final user = clientModel.toEntity();
      return Right(user);
    } on UnauthorizedException catch (e) {
      return Left(AuthenticationFailure(message: e.message ?? 'Session expired'));
    } on FetchDataException {
      // Connect/send/receive timeout: the network is the problem, not the session.
      return const Left(NetworkFailure(message: 'Connection timeout'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Server error'));
    } on NoInternetConnectionException {
      return const Left(NetworkFailure(message: 'No internet connection'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.clientLogout();
      await sharedPrefController.clear();
      return const Right(null);
    } catch (e) {
      // Even if API fails, clear local data
      await sharedPrefController.clear();
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String login,
    required String otp,
  }) => _verifyOtpImpl(login: login, otp: otp);

  @override
  Future<Either<Failure, void>> forgotPassword({required String login}) => _forgotPasswordImpl(login: login);

  @override
  Future<Either<Failure, void>> resendOtp({
    required String login,
    String? purpose,
  }) => _resendOtpImpl(login: login, purpose: purpose);

  @override
  Future<Either<Failure, void>> resetPassword({
    required String login,
    required String code,
    required String newPassword,
  }) => _resetPasswordImpl(login: login, code: code, newPassword: newPassword);

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _changePasswordImpl(currentPassword: currentPassword, newPassword: newPassword);

  @override
  Future<Either<Failure, void>> acceptLegal() async {
    try {
      await remoteDataSource.clientAcceptLegal();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Server error'));
    } on NoInternetConnectionException {
      return const Left(NetworkFailure(message: 'No internet connection'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? companyName,
  }) => _updateProfileImpl(name: name, email: email, phone: phone, companyName: companyName);

  @override
  Future<Either<Failure, UserEntity>> uploadAvatar(String filePath) =>
      _avatarCall(() => remoteDataSource.uploadClientAvatar(filePath));

  @override
  Future<Either<Failure, UserEntity>> removeAvatar() =>
      _avatarCall(remoteDataSource.deleteClientAvatar);

  @override
  Future<Either<Failure, void>> updateFcmToken(String fcmToken) async {
    try {
      await remoteDataSource.updateFcmToken(fcmToken);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Server error'));
    } on NoInternetConnectionException {
      return const Left(NetworkFailure(message: 'No internet connection'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() => _deleteAccountImpl();

  @override
  Future<bool> isLoggedIn() async {
    if (!sharedPrefController.loggedIn) return false;
    final token = await sharedPrefController.getTokenAsync();
    return token != null && token.isNotEmpty;
  }

  /// Parse user entity from auth response
  UserEntity _parseUserFromResponse(AuthResponseModel response) {
    final data = response.data;

    if (data is Map<String, dynamic>) {
      final client = data['client'] ?? data['user'] ?? data;
      if (client is Map) {
        return ClientModel.fromJson(Map<String, dynamic>.from(client)).toEntity();
      }
    }

    // Return default user if parsing fails
    return const UserEntity(
      id: 0,
      name: 'User',
      email: '',
    );
  }
}
