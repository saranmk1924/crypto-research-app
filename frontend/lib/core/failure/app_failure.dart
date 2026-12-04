/// Base type for every expected error in the app.
/// Repositories throw these; blocs catch them and show `message` in the UI.
abstract class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

class RateLimitFailure extends AppFailure {
  const RateLimitFailure([
    super.message = 'Too many requests. Please wait a minute and try again.',
  ]);
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.message = 'We could not find that coin.']);
}

class ServerFailure extends AppFailure {
  const ServerFailure([
    super.message = 'The server had a problem. Please try again.',
  ]);
}

class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}