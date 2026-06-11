import 'package:flutter_test/flutter_test.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/services/sms_match_service.dart';

void main() {
  late SmsMatchService service;

  setUp(() {
    service = SmsMatchService();
  });

  group('matchKeywords', () {
    test('命中单个关键字', () {
      final keywords = [
        Keyword(id: '1', name: '违停', pattern: '违停', enabled: true, createdAt: DateTime(2026, 6, 11)),
      ];
      final result = service.matchKeywords('您的车辆于xx路违停，请尽快驶离', keywords);
      expect(result, isNotNull);
      expect(result!.pattern, '违停');
    });

    test('命中多个关键字时返回第一个匹配的', () {
      final keywords = [
        Keyword(id: '1', name: '违停', pattern: '违停', enabled: true, createdAt: DateTime(2026, 6, 11)),
        Keyword(id: '2', name: '违法', pattern: '违法', enabled: true, createdAt: DateTime(2026, 6, 11)),
      ];
      final result = service.matchKeywords('您的车辆于xx路违停，请尽快驶离', keywords);
      expect(result, isNotNull);
      expect(result!.pattern, '违停');
    });

    test('未命中返回 null', () {
      final keywords = [
        Keyword(id: '1', name: '违停', pattern: '违停', enabled: true, createdAt: DateTime(2026, 6, 11)),
      ];
      final result = service.matchKeywords('您的话费余额不足', keywords);
      expect(result, isNull);
    });

    test('忽略已禁用的关键字', () {
      final keywords = [
        Keyword(id: '1', name: '违停', pattern: '违停', enabled: false, createdAt: DateTime(2026, 6, 11)),
      ];
      final result = service.matchKeywords('您的车辆于xx路违停，请尽快驶离', keywords);
      expect(result, isNull);
    });

    test('空关键字列表返回 null', () {
      final result = service.matchKeywords('任何短信内容', []);
      expect(result, isNull);
    });

    test('不区分大小写', () {
      final keywords = [
        Keyword(id: '1', name: 'test', pattern: 'TEST', enabled: true, createdAt: DateTime(2026, 6, 11)),
      ];
      final result = service.matchKeywords('this is a test message', keywords);
      expect(result, isNotNull);
    });
  });
}
