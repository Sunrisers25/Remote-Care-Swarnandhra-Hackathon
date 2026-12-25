import 'dart:async';

/// Circuit Breaker states for protecting external dependencies and API calls
enum CircuitState {
  closed, // Normal operation, requests pass through
  open, // Failing, requests immediately fail fast or execute fallback
  halfOpen, // Testing recovery with a single canary request
}

class CircuitBreakerOpenException implements Exception {
  final String serviceName;
  final int retryAfterSeconds;

  const CircuitBreakerOpenException(this.serviceName, this.retryAfterSeconds);

  @override
  String toString() =>
      'CircuitBreakerOpenException: Service "$serviceName" is temporarily unavailable (Circuit OPEN). Retry in ${retryAfterSeconds}s.';
}

/// Production Circuit Breaker implementation for external services,
/// cellular device bridges, and notification gateways.
class CircuitBreaker {
  final String name;
  final int failureThreshold;
  final Duration resetTimeout;

  CircuitState _state = CircuitState.closed;
  int _consecutiveFailures = 0;
  DateTime? _lastFailureTime;
  int _totalTrippedCount = 0;

  CircuitBreaker({
    required this.name,
    this.failureThreshold = 3,
    this.resetTimeout = const Duration(seconds: 10),
  });

  CircuitState get state {
    if (_state == CircuitState.open && _lastFailureTime != null) {
      if (DateTime.now().difference(_lastFailureTime!) >= resetTimeout) {
        _state = CircuitState.halfOpen;
      }
    }
    return _state;
  }

  int get consecutiveFailures => _consecutiveFailures;
  int get totalTrippedCount => _totalTrippedCount;
  bool get isClosed => state == CircuitState.closed;
  bool get isOpen => state == CircuitState.open;
  bool get isHalfOpen => state == CircuitState.halfOpen;

  /// Executes an operation protected by the circuit breaker
  Future<T> execute<T>(
    Future<T> Function() operation, {
    Future<T> Function()? fallback,
  }) async {
    final currentState = state;

    if (currentState == CircuitState.open) {
      final remaining = resetTimeout.inSeconds -
          DateTime.now().difference(_lastFailureTime!).inSeconds;
      if (fallback != null) {
        return await fallback();
      }
      throw CircuitBreakerOpenException(name, remaining > 0 ? remaining : 1);
    }

    try {
      final result = await operation();
      _onSuccess();
      return result;
    } catch (e) {
      _onFailure();
      if (fallback != null) {
        return await fallback();
      }
      rethrow;
    }
  }

  void _onSuccess() {
    _consecutiveFailures = 0;
    _state = CircuitState.closed;
  }

  void _onFailure() {
    _consecutiveFailures++;
    _lastFailureTime = DateTime.now();

    if (_consecutiveFailures >= failureThreshold || _state == CircuitState.halfOpen) {
      _state = CircuitState.open;
      _totalTrippedCount++;
    }
  }

  /// Manually force state transition for resilience demonstrations
  void forceTripOpen() {
    _state = CircuitState.open;
    _consecutiveFailures = failureThreshold;
    _lastFailureTime = DateTime.now();
    _totalTrippedCount++;
  }

  void forceResetClosed() {
    _state = CircuitState.closed;
    _consecutiveFailures = 0;
    _lastFailureTime = null;
  }
}
