import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'env_config.dart';

/// Manages authentication tokens, password hashing, session expiration,
/// and brute-force account lockout protections.
class AuthManager {
  static final Map<String, int> _failedAttempts = {};
  static final Map<String, DateTime> _lockouts = {};

  /// Computes a secure salted SHA-256 hash for password storage/verification
  static String hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password:$salt');
    return sha256.convert(bytes).toString();
  }

  /// Verifies a password against a stored hash
  static bool verifyPassword(String inputPassword, String salt, String expectedHash) {
    final computed = hashPassword(inputPassword, salt);
    return computed == expectedHash;
  }

  /// Checks if an email is currently locked out due to repeated failed attempts
  static bool isAccountLocked(String email) {
    final clean = email.toLowerCase().trim();
    final lockedUntil = _lockouts[clean];
    if (lockedUntil == null) return false;

    if (DateTime.now().isAfter(lockedUntil)) {
      // Lockout expired, clean up
      _lockouts.remove(clean);
      _failedAttempts.remove(clean);
      return false;
    }
    return true;
  }

  /// Returns remaining lockout time in seconds
  static int getRemainingLockoutSeconds(String email) {
    final clean = email.toLowerCase().trim();
    final lockedUntil = _lockouts[clean];
    if (lockedUntil == null) return 0;
    final diff = lockedUntil.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  /// Records a failed authentication attempt and triggers lockout if threshold reached
  static void recordFailedAttempt(String email) {
    final clean = email.toLowerCase().trim();
    final attempts = (_failedAttempts[clean] ?? 0) + 1;
    _failedAttempts[clean] = attempts;

    if (attempts >= EnvConfig.maxFailedLoginAttempts) {
      _lockouts[clean] = DateTime.now().add(
        Duration(minutes: EnvConfig.lockoutDurationMinutes),
      );
    }
  }

  /// Resets failed attempts after a successful login
  static void recordSuccessfulLogin(String email) {
    final clean = email.toLowerCase().trim();
    _failedAttempts.remove(clean);
    _lockouts.remove(clean);
  }

  /// Generates simulated JWT access and refresh token pair
  static AuthTokenPair generateTokenPair(String userId, String role) {
    final now = DateTime.now();
    final accessExpiry = now.add(Duration(minutes: EnvConfig.accessTokenExpiryMinutes));
    final refreshExpiry = now.add(const Duration(days: 7));

    // Simulated signed JWT payload structure
    final accessPayload = base64Url.encode(utf8.encode(jsonEncode({
      'sub': userId,
      'role': role,
      'iat': now.millisecondsSinceEpoch ~/ 1000,
      'exp': accessExpiry.millisecondsSinceEpoch ~/ 1000,
      'iss': 'remotecare-auth-v1',
    })));

    final refreshPayload = base64Url.encode(utf8.encode(jsonEncode({
      'sub': userId,
      'type': 'refresh',
      'exp': refreshExpiry.millisecondsSinceEpoch ~/ 1000,
    })));

    return AuthTokenPair(
      accessToken: 'eyJhGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.$accessPayload.mock_sig',
      refreshToken: 'eyJhGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.$refreshPayload.mock_sig',
      accessTokenExpiresAt: accessExpiry,
      refreshTokenExpiresAt: refreshExpiry,
    );
  }

  /// Validates if an access token is still unexpired
  static bool isTokenValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      final exp = payload['exp'] as int?;
      if (exp == null) return false;
      final expiryTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isBefore(expiryTime);
    } catch (_) {
      return false;
    }
  }
}

class AuthTokenPair {
  final String accessToken;
  final String refreshToken;
  final DateTime accessTokenExpiresAt;
  final DateTime refreshTokenExpiresAt;

  const AuthTokenPair({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAt,
    required this.refreshTokenExpiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(accessTokenExpiresAt);
}
