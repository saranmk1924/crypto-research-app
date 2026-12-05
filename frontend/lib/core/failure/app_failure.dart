// lib/core/failure/app_failure.dart

/// Base type for every expected error in the app.
/// Repositories throw these; blocs catch them and show `message` in the UI.
/// Having one shared set means every feature reports errors the same way.
abstract class AppFailure implements Exception {
  const AppFailure(this.message);

  /// User-friendly text shown directly on screen.
  final String message;

  @override
  String toString() => message;
}

/// No internet, or the request timed out.
class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

/// Backend returned 429 (CoinGecko free-plan limit reached).
class RateLimitFailure extends AppFailure {
  const RateLimitFailure([
    super.message = 'Too many requests. Please wait a minute and try again.',
  ]);
}

/// Backend returned 404 (for example, an unknown coin id).
class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.message = 'We could not find that coin.']);
}

/// Backend returned any other error status (500, 502, ...).
class ServerFailure extends AppFailure {
  const ServerFailure([
    super.message = 'The server had a problem. Please try again.',
  ]);
}

/// Fallback for anything unexpected.
class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}