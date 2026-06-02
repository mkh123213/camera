import 'package:shelf/shelf.dart';

Middleware apiKeyAuth(String apiKey) {
  return (Handler handler) {
    return (Request request) {
      if (request.method == 'OPTIONS') return handler(request);
      if (request.url.path == 'api/status') return handler(request);

      final key = request.headers['x-api-key'] ??
          request.url.queryParameters['api_key'];

      if (key != apiKey) {
        return Response(401,
            body: '{"error": "Invalid or missing API key"}',
            headers: {'Content-Type': 'application/json'});
      }

      return handler(request);
    };
  };
}
