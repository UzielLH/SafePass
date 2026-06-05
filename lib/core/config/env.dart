/// Centralized environment / runtime config.
/// Override at build time with --dart-define=API_BASE_URL=https://...
class Env {
  Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.safepass.local/v1',
  );

  /// When true, services return in-memory mock data instead of hitting the
  /// network. Default true for the design kit; switch off to wire the real API.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: true,
  );

  static const Duration apiTimeout = Duration(seconds: 20);
}
