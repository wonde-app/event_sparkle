import 'dart:async';
import 'dart:math';

class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 400),
  });

  final int maxAttempts;
  final Duration initialDelay;

  Future<T> run<T>(Future<T> Function() action) async {
    var attempt = 0;
  Object? lastError;

    while (attempt < maxAttempts) {
      try {
        return await action();
      } catch (error) {
        lastError = error;
        attempt++;
        if (attempt >= maxAttempts) break;
        final delayMs = initialDelay.inMilliseconds * pow(2, attempt - 1);
        await Future<void>.delayed(Duration(milliseconds: delayMs.round()));
      }
    }

    throw lastError ?? Exception('Retry failed');
  }
}
