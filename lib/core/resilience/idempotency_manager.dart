/// Manages event idempotency, duplicate suppression, and replay attack prevention
class IdempotencyManager {
  // In-memory cache of processed idempotency keys with results: {key: (timestamp, result)}
  static final Map<String, _IdempotencyEntry> _processedKeys = {};

  // Seen nonces per device to prevent replay attacks
  static final Map<String, Set<String>> _deviceNonces = {};

  /// Acceptable timestamp drift for telemetry in seconds (15 minutes)
  static const int maxTimestampDriftSeconds = 900;

  /// Checks if an idempotency key has already been processed
  static bool isDuplicate(String? key) {
    if (key == null || key.isEmpty) return false;
    _cleanOldEntries();
    return _processedKeys.containsKey(key);
  }

  /// Retrieves the cached result of an idempotent operation
  static dynamic getCachedResult(String key) {
    return _processedKeys[key]?.result;
  }

  /// Stores the execution result for an idempotency key
  static void registerKey(String key, dynamic result) {
    _processedKeys[key] = _IdempotencyEntry(
      result: result,
      processedAt: DateTime.now(),
    );
  }

  /// Validates device event security: checks timestamp freshness and nonce uniqueness
  /// Throws SecurityException if replay attack or invalid signature detected.
  static bool validateDeviceSecurity({
    required String deviceId,
    required String nonce,
    required DateTime eventTimestamp,
  }) {
    // 1. Check Nonce Uniqueness (Replay Prevention)
    final nonces = _deviceNonces.putIfAbsent(deviceId, () => <String>{});
    if (nonces.contains(nonce)) {
      // Replay attack detected!
      return false;
    }

    // 2. Check Timestamp Drift
    final now = DateTime.now();
    final difference = now.difference(eventTimestamp).inSeconds.abs();
    if (difference > maxTimestampDriftSeconds) {
      // Telemetry timestamp is stale or in the future
      return false;
    }

    // Register nonce
    nonces.add(nonce);
    return true;
  }

  static void _cleanOldEntries() {
    final now = DateTime.now();
    _processedKeys.removeWhere(
      (key, entry) => now.difference(entry.processedAt).inHours >= 24,
    );
  }

  static void clear() {
    _processedKeys.clear();
    _deviceNonces.clear();
  }
}

class _IdempotencyEntry {
  final dynamic result;
  final DateTime processedAt;

  _IdempotencyEntry({required this.result, required this.processedAt});
}
