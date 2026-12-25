/// Production environment configuration management for RemoteCare.
/// Manages API URLs, session timeouts, token lifetimes, and feature flags
/// without hardcoding secrets.
class EnvConfig {
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.remotecare.io/api/v1',
  );

  static const int sessionTimeoutMinutes = int.fromEnvironment(
    'SESSION_TIMEOUT_MIN',
    defaultValue: 30,
  );

  static const int accessTokenExpiryMinutes = int.fromEnvironment(
    'ACCESS_TOKEN_EXPIRY_MIN',
    defaultValue: 15,
  );

  static const int maxFailedLoginAttempts = int.fromEnvironment(
    'MAX_LOGIN_ATTEMPTS',
    defaultValue: 5,
  );

  static const int lockoutDurationMinutes = int.fromEnvironment(
    'LOCKOUT_DURATION_MIN',
    defaultValue: 15,
  );

  static const bool enableMlAnomalyDetection = bool.fromEnvironment(
    'ENABLE_ML_ANOMALY',
    defaultValue: true,
  );

  static const bool enableCircuitBreaker = bool.fromEnvironment(
    'ENABLE_CIRCUIT_BREAKER',
    defaultValue: true,
  );

  static const bool enableFhirInteroperability = bool.fromEnvironment(
    'ENABLE_FHIR',
    defaultValue: true,
  );

  static const bool isProduction = environment == 'production';
  static const bool isDevelopment = environment == 'development';
  static const bool isTesting = environment == 'test';
}
