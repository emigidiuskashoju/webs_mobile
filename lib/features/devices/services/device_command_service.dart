import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import 'device_identity_service.dart';

class DeviceCommandService {
  final ApiClient _apiClient;
  final SecureStorage _storage;
  final DeviceIdentityService _identityService;

  DeviceCommandService({
    ApiClient? apiClient,
    SecureStorage? storage,
    DeviceIdentityService? identityService,
  }) : _apiClient = apiClient ?? ApiClient(),
       _storage = storage ?? SecureStorage(),
       _identityService = identityService ?? DeviceIdentityService();

  Future<List<Map<String, dynamic>>> getPendingCommands({
    required int deviceId,
  }) async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You must be logged in.');
    }

    final secret = await _identityService.getDeviceSecret();

    final response = await _apiClient.get(
      '/devices/$deviceId/commands',
      token: token,
      deviceSecret: secret,
    );

    final commands = response['commands'];

    if (commands is! List) {
      return [];
    }

    return commands
        .map((command) => Map<String, dynamic>.from(command))
        .toList();
  }

  Future<Map<String, dynamic>> createCommand({
    required int deviceId,
    required String command,
    Map<String, dynamic>? payload,
  }) async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You must be logged in.');
    }

    final response = await _apiClient.post(
      '/devices/$deviceId/commands',
      token: token,
      body: {'command': command, 'payload': payload ?? {}},
    );

    return Map<String, dynamic>.from(response['command'] ?? response);
  }

  Future<Map<String, dynamic>> acknowledgeCommand({
    required int deviceId,
    required int commandId,
    required String status,
    String? errorMessage,
  }) async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You must be logged in.');
    }

    final secret = await _identityService.getDeviceSecret();

    final response = await _apiClient.post(
      '/devices/$deviceId/commands/$commandId/ack',
      token: token,
      deviceSecret: secret,
      body: {
        'status': status,
        if (errorMessage != null) 'error_message': errorMessage,
      },
    );

    return Map<String, dynamic>.from(response['command'] ?? response);
  }
}
