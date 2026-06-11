import 'package:dio/dio.dart';

class BarkPushService {
  final Dio _dio;

  BarkPushService({Dio? dio}) : _dio = dio ?? Dio();

  Future<bool> push({
    required String barkUrl,
    required String title,
    required String body,
    int maxRetries = 2,
    Duration retryDelay = const Duration(seconds: 3),
  }) async {
    final encodedTitle = Uri.encodeComponent(title);
    final encodedBody = Uri.encodeComponent(body);
    final url = '$barkUrl/$encodedTitle/$encodedBody';

    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await _dio.get(url);
        if (response.statusCode == 200) {
          return true;
        }
      } on DioException {
        // Network error, prepare to retry
      }

      if (attempt < maxRetries) {
        await Future.delayed(retryDelay);
      }
    }

    return false;
  }
}
