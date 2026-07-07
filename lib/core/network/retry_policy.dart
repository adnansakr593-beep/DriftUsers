import 'dart:math';
import '../logging/app_logger.dart';

class RetryPolicy {
  final int maxAttempts;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Duration maxDelay;
  final bool addJitter;

  const RetryPolicy({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 500),
    this.backoffMultiplier = 2.0,
    this.maxDelay = const Duration(seconds: 16),
    this.addJitter = true,
  });

  static const RetryPolicy standard = RetryPolicy();
  static const RetryPolicy aggressive = RetryPolicy(
    maxAttempts: 5,
    initialDelay: Duration(milliseconds: 300),
    maxDelay: Duration(seconds: 30),
  );
  static const RetryPolicy oneShot = RetryPolicy(maxAttempts: 1);

  Future<T> execute<T>(
    Future<T> Function() operation, {
    bool Function(Object)? retryIf,
    void Function(int attempt, Object error)? onRetry,
  }) async {
    var attempt = 0;
    var delay = initialDelay;

    while (true) {
      try {
        return await operation();
      } catch (e) {
        attempt++;
        if (attempt >= maxAttempts) {
          AppLogger.e('RetryPolicy: max attempts ($maxAttempts) reached', e);
          rethrow;
        }
        if (retryIf != null && !retryIf(e)) {
          AppLogger.w('RetryPolicy: non-retryable error, aborting', e);
          rethrow;
        }
        onRetry?.call(attempt, e);
        AppLogger.w(
            'RetryPolicy: attempt $attempt failed, retrying in ${delay.inMilliseconds}ms',
            e);
        await Future.delayed(_computeDelay(delay));
        delay = _nextDelay(delay);
      }
    }
  }

  Duration _computeDelay(Duration base) {
    if (!addJitter) return base;
    final jitter = (Random().nextDouble() * 0.3 - 0.15);
    final ms = (base.inMilliseconds * (1 + jitter)).round();
    return Duration(milliseconds: max(0, ms));
  }

  Duration _nextDelay(Duration current) {
    final next = Duration(
        milliseconds: (current.inMilliseconds * backoffMultiplier).round());
    return next > maxDelay ? maxDelay : next;
  }
}