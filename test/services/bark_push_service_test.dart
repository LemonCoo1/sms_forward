import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:sms_forward/services/bark_push_service.dart';

@GenerateMocks([Dio])
import 'bark_push_service_test.mocks.dart';

void main() {
  late BarkPushService service;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    service = BarkPushService(dio: mockDio);
  });

  group('push', () {
    test('成功推送返回 true', () async {
      when(mockDio.get(any)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
          data: {'code': 200, 'message': 'success'},
        ),
      );
      final result = await service.push(
        barkUrl: 'https://api.day.app/test-key',
        title: '短信转发',
        body: '您的车辆于xx路违停',
      );
      expect(result, true);
      verify(mockDio.get(any)).called(1);
    });

    test('推送失败重试 2 次', () async {
      when(mockDio.get(any)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 500,
          data: {'code': 500, 'message': 'error'},
        ),
      );
      final result = await service.push(
        barkUrl: 'https://api.day.app/test-key',
        title: '短信转发',
        body: 'test',
        maxRetries: 2,
        retryDelay: Duration.zero,
      );
      expect(result, false);
      verify(mockDio.get(any)).called(3);
    });

    test('第一次失败后重试成功返回 true', () async {
      var callCount = 0;
      when(mockDio.get(any)).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.connectionTimeout,
          );
        }
        return Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
          data: {'code': 200, 'message': 'success'},
        );
      });
      final result = await service.push(
        barkUrl: 'https://api.day.app/test-key',
        title: '短信转发',
        body: 'test',
        maxRetries: 2,
        retryDelay: Duration.zero,
      );
      expect(result, true);
      verify(mockDio.get(any)).called(2);
    });

    test('URL 编码短信内容', () async {
      when(mockDio.get(any)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
          data: {'code': 200, 'message': 'success'},
        ),
      );
      await service.push(
        barkUrl: 'https://api.day.app/test-key',
        title: '短信转发',
        body: '包含特殊字符 & / ?',
      );
      final captured = verify(mockDio.get(captureAny)).captured;
      final url = captured.first as String;
      expect(url, contains(Uri.encodeComponent('包含特殊字符 & / ?')));
    });
  });
}
