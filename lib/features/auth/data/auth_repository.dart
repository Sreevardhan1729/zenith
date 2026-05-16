import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/storage/secure_storage.dart';
import 'models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final SecureStorageService _secureStorage;

  AuthRepository(this._apiClient, this._secureStorage);

  Future<UserModel> register(String email, String password) async {
    final response = await _apiClient.post(
      ApiEndpoints.register,
      data: {'email': email, 'password': password},
    );

    final data = response['data'];
    await _secureStorage.saveTokens(
      accessToken: data['accessToken'],
      refreshToken: data['refreshToken'],
    );

    return UserModel.fromJson(data['user']);
  }

  Future<UserModel> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    final data = response['data'];
    await _secureStorage.saveTokens(
      accessToken: data['accessToken'],
      refreshToken: data['refreshToken'],
    );

    return UserModel.fromJson(data['user']);
  }

  Future<UserModel> getCurrentUser() async {
    final response = await _apiClient.get(ApiEndpoints.me);
    return UserModel.fromJson(response['data']['user']);
  }

  Future<void> logout() async {
    await _secureStorage.clearTokens();
  }

  Future<bool> isAuthenticated() async {
    return _secureStorage.hasTokens();
  }
}
