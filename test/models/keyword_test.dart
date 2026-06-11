import 'package:flutter_test/flutter_test.dart';
import 'package:sms_forward/models/keyword.dart';

void main() {
  group('Keyword', () {
    test('创建 Keyword 实例', () {
      final keyword = Keyword(
        id: 'test-id',
        name: '违停通知',
        pattern: '违停',
        enabled: true,
        createdAt: DateTime(2026, 6, 11),
      );
      expect(keyword.id, 'test-id');
      expect(keyword.name, '违停通知');
      expect(keyword.pattern, '违停');
      expect(keyword.enabled, true);
      expect(keyword.createdAt, DateTime(2026, 6, 11));
    });

    test('copyWith 创建副本并修改指定字段', () {
      final keyword = Keyword(
        id: 'test-id',
        name: '违停通知',
        pattern: '违停',
        enabled: true,
        createdAt: DateTime(2026, 6, 11),
      );
      final copy = keyword.copyWith(enabled: false);
      expect(copy.id, 'test-id');
      expect(copy.name, '违停通知');
      expect(copy.enabled, false);
    });

    test('toMap 和 fromMap 序列化/反序列化', () {
      final keyword = Keyword(
        id: 'test-id',
        name: '违停通知',
        pattern: '违停',
        enabled: true,
        createdAt: DateTime(2026, 6, 11),
      );
      final map = keyword.toMap();
      final restored = Keyword.fromMap(map);
      expect(restored.id, keyword.id);
      expect(restored.name, keyword.name);
      expect(restored.pattern, keyword.pattern);
      expect(restored.enabled, keyword.enabled);
      expect(restored.createdAt, keyword.createdAt);
    });
  });
}
