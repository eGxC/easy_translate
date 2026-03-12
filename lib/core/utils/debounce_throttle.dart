import 'dart:async';

/// Debounce utility - delays execution until input stops changing
/// Useful for: speech recognition partial results, text input, search
class Debounce<T> {
  final Duration delay;
  Timer? _timer;
  final void Function(T) callback;

  Debounce({
    required this.delay,
    required this.callback,
  });

  /// Call this every time input changes
  void call(T value) {
    _timer?.cancel();
    _timer = Timer(delay, () => callback(value));
  }

  /// Manually trigger the debounced callback
  void force(T value) {
    _timer?.cancel();
    callback(value);
  }

  /// Cancel pending callback
  void cancel() {
    _timer?.cancel();
  }

  /// Clean up resources
  void dispose() {
    _timer?.cancel();
  }
}

/// Throttle utility - limits execution frequency
/// Useful for: API requests, rapid button clicks, scroll events
class Throttle<T> {
  final Duration delay;
  DateTime? _lastCall;
  Timer? _pendingTimer;
  final void Function(T) callback;
  T? _lastValue;

  Throttle({
    required this.delay,
    required this.callback,
  });

  /// Call this for every input - only executes at max frequency
  void call(T value) {
    _lastValue = value;
    final now = DateTime.now();
    final timeSinceLastCall = now.difference(_lastCall ?? DateTime(1970));

    if (timeSinceLastCall >= delay) {
      // Enough time has passed - execute immediately
      _lastCall = now;
      _pendingTimer?.cancel();
      _pendingTimer = null;
      callback(value);
    } else {
      // Still within throttle period - schedule for later
      _pendingTimer?.cancel();
      final remainingDelay = delay - timeSinceLastCall;
      _pendingTimer = Timer(remainingDelay, () {
        if (_lastValue != null) {
          _lastCall = DateTime.now();
          callback(_lastValue as T);
        }
      });
    }
  }

  /// Cancel pending callback
  void cancel() {
    _pendingTimer?.cancel();
    _pendingTimer = null;
  }

  /// Clean up resources
  void dispose() {
    _pendingTimer?.cancel();
  }
}

/// Helper class for managing multiple debounced callbacks
class DebounceManager {
  final Map<String, Debounce> _debounces = {};

  /// Get or create a debounce for a key
  Debounce<T> get<T>({
    required String key,
    required Duration delay,
    required void Function(T) callback,
  }) {
    if (_debounces.containsKey(key)) {
      return _debounces[key] as Debounce<T>;
    }

    final debounce = Debounce<T>(
      delay: delay,
      callback: callback,
    );
    _debounces[key] = debounce;
    return debounce;
  }

  /// Cancel a specific debounce
  void cancel(String key) {
    _debounces[key]?.cancel();
  }

  /// Cancel all debounces
  void cancelAll() {
    for (final debounce in _debounces.values) {
      debounce.cancel();
    }
  }

  /// Dispose all debounces
  void dispose() {
    for (final debounce in _debounces.values) {
      debounce.dispose();
    }
    _debounces.clear();
  }
}
