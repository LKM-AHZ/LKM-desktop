import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

import 'package:island/core/mock/fixtures.dart';
import 'package:island/core/mock/mock_config.dart';

/// Answers every request from [mockRoutes] instead of dialing out.
///
/// Added to a Dio only when [kMockApiEnabled] is set. It resolves the request
/// in `onRequest`, which means no interceptor further down the chain runs and
/// no socket is opened — important because the mock token is unsigned and a
/// real server would reject it outright.
///
/// Unmatched paths are answered with an empty success envelope and logged, so
/// a screen that needs data still renders (empty states, loading skeletons)
/// rather than showing an error, and the log names the endpoint to add.
Interceptor buildMockInterceptor() {
  return InterceptorsWrapper(
    onRequest: (options, handler) async {
      if (kMockDelayMs > 0) {
        await Future<void>.delayed(Duration(milliseconds: kMockDelayMs));
      }

      final path = _relativePath(options);
      final route = _match(options.method, path);

      if (route == null) {
        Logger.root.warning(
          '[mock] no fixture for ${options.method} $path '
          '— answering with an empty envelope',
        );
        if (!kMockLenient) {
          return handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 404,
                data: <String, dynamic>{
                  'code': 9,
                  'message': 'mock: no fixture for ${options.method} $path',
                },
              ),
            ),
            true,
          );
        }
        return handler.resolve(
          _response(options, MockFixtures.envelope(null), 200, null),
        );
      }

      final body = route.bare
          ? route.body()
          : MockFixtures.envelope(route.body());
      handler.resolve(
        _response(options, body, route.statusCode, route.totalHeader),
      );
    },
  );
}

/// Path with the Dio base URL and the `/api/v1` prefix stripped.
///
/// Fixtures are written relative to the service root (`/stargate/accounts/me`)
/// so they stay readable and do not have to know which host or gateway port a
/// run happens to use.
String _relativePath(RequestOptions options) {
  final uri = options.uri;
  var path = uri.path;
  for (final prefix in const ['/api/v1', '/stargate/api/v1']) {
    if (path.startsWith(prefix)) {
      path = path.substring(prefix.length);
      break;
    }
  }
  return path.isEmpty ? '/' : path;
}

MockRoute? _match(String method, String path) {
  for (final route in mockRoutes) {
    if (route.matches(method, path)) return route;
  }
  return null;
}

/// Builds a [Response] that respects the request's `responseType`.
///
/// `ApiClient.getBytes` asks for `ResponseType.bytes` and reads `response.data`
/// as `List<int>`; handing it a decoded Map instead would throw a cast error
/// deep inside the file viewer. Encoding here keeps every response type
/// consistent with what a real adapter would produce.
Response<dynamic> _response(
  RequestOptions options,
  Object? body,
  int statusCode,
  String? totalHeader,
) {
  final headers = Headers.fromMap(<String, List<String>>{
    'content-type': const ['application/json'],
    if (totalHeader != null) 'x-total': [totalHeader],
  });

  final data = switch (options.responseType) {
    ResponseType.bytes => Uint8List.fromList(utf8.encode(jsonEncode(body))),
    ResponseType.stream => Stream<List<int>>.fromIterable([
      utf8.encode(jsonEncode(body)),
    ]),
    _ => body,
  };

  return Response<dynamic>(
    requestOptions: options,
    statusCode: statusCode,
    data: data,
    headers: headers,
  );
}
