class ApiEndpoints {
  static const String baseUrl = 'http://10.79.6.38:8000/api/v1';

  static const String health = '/health';

  // Authentication

  static const String register = '/auth/register';

  static const String login = '/auth/login';

  static const String me = '/auth/me';

  static const String logout = '/auth/logout';

  // Devices

  static const String devices = '/devices';

  static String deviceHeartbeat(int deviceId) {
    return '/devices/$deviceId/heartbeat';
  }

  static String deviceLocation(int deviceId) {
    return '/devices/$deviceId/location';
  }

  static String deviceLocations(int deviceId) {
    return '/devices/$deviceId/locations';
  }

  static String enableLostMode(int deviceId) {
    return '/devices/$deviceId/lost-mode';
  }

  static String disableLostMode(int deviceId) {
    return '/devices/$deviceId/lost-mode';
  }

  static const String recovery = '/devices/recovery';
}
