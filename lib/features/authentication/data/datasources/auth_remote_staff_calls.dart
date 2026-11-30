part of 'auth_remote_data_source.dart';

/// Profile, guest, scanner and admin calls.
extension AuthRemoteStaffCalls on AuthRemoteDataSourceImpl {
  Future<AuthResponseModel> _updateClientProfileImpl({
    String? name,
    String? email,
    String? phone,
    String? companyName,
  }) async {
    final response = await apiConsumer.put(
      Endpoints.clientUpdateProfile,
      body: {
        'name': ?name,
        'email': ?email,
        'phone': ?phone,
        'company_name': ?companyName,
      },
    );
    return AuthResponseModel.fromJson(response);
  }

  Future<AuthResponseModel> _uploadClientAvatarImpl(String filePath) async {
    final response = await apiConsumer.post(
      Endpoints.clientProfileAvatar,
      body: {
        'avatar': await MultipartFile.fromFile(
          filePath,
          filename: filePath.split(RegExp(r'[\\/]')).last,
        ),
      },
    );
    return AuthResponseModel.fromJson(response);
  }

  Future<AuthResponseModel> _guestSendOtpImpl(String phone) async {
    final response = await apiConsumer.post(
      Endpoints.guestSendOtp,
      body: {'phone': phone},
    );
    return AuthResponseModel.fromJson(response);
  }

  Future<AuthResponseModel> _guestVerifyOtpImpl(String phone, String otp) async {
    final response = await apiConsumer.post(
      Endpoints.guestVerifyOtp,
      body: {
        'phone': phone,
        'otp': otp,
      },
    );
    return AuthResponseModel.fromJson(response);
  }

  Future<AuthResponseModel> _scannerLoginImpl(String email, String password) async {
    final response = await apiConsumer.post(
      Endpoints.scannerLogin,
      body: {
        'email': email,
        'password': password,
      },
    );
    return AuthResponseModel.fromJson(response);
  }

  Future<ScannerUserModel> _getScannerProfileImpl() async {
    final response = await apiConsumer.get(Endpoints.scannerProfile);
    final data = response['data'] ?? response;
    return ScannerUserModel.fromJson(data['user'] ?? data);
  }

  Future<AuthResponseModel> _adminLoginImpl(String email, String password) async {
    final response = await apiConsumer.post(
      Endpoints.adminLogin,
      body: {
        'email': email,
        'password': password,
      },
    );
    return AuthResponseModel.fromJson(response);
  }

  Future<AdminUserModel> _getAdminProfileImpl() async {
    final response = await apiConsumer.get(Endpoints.adminProfile);
    final data = response['data'] ?? response;
    return AdminUserModel.fromJson(data['user'] ?? data);
  }
}
