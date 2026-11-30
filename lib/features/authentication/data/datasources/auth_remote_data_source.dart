import 'package:dio/dio.dart' show MultipartFile;
import '../../../../core/api/api_consumer.dart';
import '../../../../core/api/end_points.dart';
import '../models/auth_response_model.dart';

part 'auth_remote_staff_calls.dart';

part 'auth_remote_data_source_impl.dart';

/// Abstract interface for authentication data source
abstract class AuthRemoteDataSource {
  // Client Authentication
  Future<AuthResponseModel> clientLogin(String login, String password);
  Future<AuthResponseModel> clientRegister({
    required String name,
    required String phone,
    required String password,
    String? email,
    String? companyName,
    String? userType,
    String? governorate,
    String? location,
    Map<String, dynamic>? institutionFields,
    String? logoPath,
  });
  Future<AuthResponseModel> clientVerifyOtp(String login, String otp);
  Future<AuthResponseModel> clientForgotPassword(String login);
  Future<void> clientLogout();
  Future<ClientModel> getClientProfile();

  // Client — Additional Operations
  Future<AuthResponseModel> clientResendOtp(String login, {String? purpose});
  Future<AuthResponseModel> clientResetPassword(
      String login, String code, String password);
  Future<void> clientChangePassword(
      String currentPassword, String newPassword);
  Future<void> clientAcceptLegal();
  Future<AuthResponseModel> updateClientProfile({
    String? name,
    String? email,
    String? phone,
    String? companyName,
  });
  Future<AuthResponseModel> uploadClientAvatar(String filePath);
  Future<AuthResponseModel> deleteClientAvatar();
  Future<void> updateFcmToken(String fcmToken);
  Future<void> deleteAccount();

  // Guest Authentication (OTP-based)
  Future<AuthResponseModel> guestSendOtp(String phone);
  Future<AuthResponseModel> guestVerifyOtp(String phone, String otp);
  Future<void> guestLogout();
  Future<GuestUserModel> getGuestProfile();

  // Scanner Authentication
  Future<AuthResponseModel> scannerLogin(String email, String password);
  Future<void> scannerLogout();
  Future<ScannerUserModel> getScannerProfile();

  // Admin Authentication
  Future<AuthResponseModel> adminLogin(String email, String password);
  Future<void> adminLogout();
  Future<AdminUserModel> getAdminProfile();
}
