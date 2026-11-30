import 'package:logger/logger.dart';

/// Pretty logger used by [ApiClient] for request / response logs.
class ApiLogger {
  ApiLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 72,
    ),
  );

  static void request(String method, Uri url, {Object? body}) {
    _logger.i('→ $method $url${body != null ? '\n$body' : ''}');
  }

  static void response(int statusCode, Uri url, String body) {
    if (statusCode >= 200 && statusCode < 300) {
      _logger.d('← $statusCode $url\n$body');
    } else {
      _logger.w('← $statusCode $url\n$body');
    }
  }

  static void error(String message, [Object? error]) {
    _logger.e(message, error: error);
  }
}
