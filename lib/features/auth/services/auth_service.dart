import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/secure_storage.dart';

class AuthService {
  final ApiClient _apiClient;
  final SecureStorage _storage;

  AuthService({
    ApiClient? apiClient,
    SecureStorage? storage,
  })  : _apiClient =
            apiClient ?? ApiClient(),
        _storage =
            storage ?? SecureStorage();

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response =
        await _apiClient.post(
      ApiEndpoints.register,
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation':
            passwordConfirmation,
      },
    );

    return Map<String, dynamic>.from(
      response,
    );
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response =
        await _apiClient.post(
      ApiEndpoints.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    final data =
        Map<String, dynamic>.from(
      response,
    );

    final token =
        data['token']?.toString();

    if (token == null ||
        token.isEmpty) {
      throw Exception(
        'Login succeeded but no authentication token was returned.',
      );
    }

    await _storage.saveToken(
      token,
    );

    return data;
  }

  Future<Map<String, dynamic>> me() async {
    final token =
        await _storage.getToken();

    if (token == null ||
        token.isEmpty) {
      throw Exception(
        'You are not logged in.',
      );
    }

    final response =
        await _apiClient.get(
      ApiEndpoints.me,
      token: token,
    );

    return Map<String, dynamic>.from(
      response,
    );
  }

  Future<void> logout() async {
    final token =
        await _storage.getToken();

    try {
      if (token != null &&
          token.isNotEmpty) {
        await _apiClient.post(
          ApiEndpoints.logout,
          token: token,
        );
      }
    } finally {
      await _storage.deleteToken();
    }
  }
}