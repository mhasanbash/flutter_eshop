import 'package:dio/dio.dart';
import 'package:app/functions/token_function.dart';

Future<bool>? _refreshInFlight;

/// Configures the single Dio instance used by every API service.
///
/// All repositories share one Dio. Configuring it exactly once (instead of
/// appending an interceptor for every request, which is what the old code did)
/// keeps requests fast and avoids stacking hundreds of interceptors during a
/// long shift.
void configureApiClient(Dio dio, {required String Function() baseUrl}) {
  dio.interceptors.clear();

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (!options.path.startsWith('http')) {
          options.path = '${baseUrl()}${options.path}';
        }

        final token = await getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'JWT $token';
        }
        options.headers['Connection'] = 'close';
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        final isUnauthorized = error.response?.statusCode == 401;
        final alreadyRetried =
            error.requestOptions.extra['authRetried'] == true;

        if (isUnauthorized && !alreadyRetried) {
          final refreshed = await _refreshAccessToken(baseUrl());
          if (refreshed) {
            final request = error.requestOptions;
            request.extra['authRetried'] = true;
            final token = await getAccessToken();
            if (token != null && token.isNotEmpty) {
              request.headers['Authorization'] = 'JWT $token';
            }
            try {
              final response = await dio.fetch<dynamic>(request);
              return handler.resolve(response);
            } catch (_) {
              // fall through and report the original error
            }
          }
        }
        return handler.next(error);
      },
    ),
  );
}

Future<bool> _refreshAccessToken(String baseUrl) {
  final pending = _refreshInFlight;
  if (pending != null) return pending;

  final future = _doRefresh(baseUrl);
  _refreshInFlight = future;
  future.whenComplete(() {
    _refreshInFlight = null;
  });
  return future;
}

Future<bool> _doRefresh(String baseUrl) async {
  final refresh = await getRefreshToken();
  if (refresh == null || refresh.isEmpty) return false;

  try {
    // A dedicated client, so a failed refresh can never re-enter the retry
    // interceptor of the shared client.
    final client = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      ),
    );
    final response = await client.post<dynamic>(
      '$baseUrl/auth/jwt/refresh/',
      data: {'refresh': refresh},
    );
    final access = response.data is Map ? response.data['access'] : null;
    if (response.statusCode == 200 && access != null) {
      await saveAccessToken(access.toString());
      return true;
    }
  } catch (_) {
    // Network error or invalid refresh token: caller reports the 401.
  }
  return false;
}
