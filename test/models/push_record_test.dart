import 'package:flutter_test/flutter_test.dart';
import 'package:sms_forward/models/push_record.dart';

void main() {
  group('PushRecord', () {
    test('创建 PushRecord 实例', () {
      final record = PushRecord(
        id: 'test-id',
        sender: '12123',
        body: '您的车辆于xx路违停',
        keyword: '违停',
        status: PushStatus.success,
        pushedAt: DateTime(2026, 6, 11, 14, 30),
      );
      expect(record.id, 'test-id');
      expect(record.sender, '12123');
      expect(record.body, '您的车辆于xx路违停');
      expect(record.keyword, '违停');
      expect(record.status, PushStatus.success);
    });

    test('toMap 和 fromMap 序列化/反序列化', () {
      final record = PushRecord(
        id: 'test-id',
        sender: '12123',
        body: '您的车辆于xx路违停',
        keyword: '违停',
        status: PushStatus.failed,
        pushedAt: DateTime(2026, 6, 11, 14, 30),
      );
      final map = record.toMap();
      final restored = PushRecord.fromMap(map);
      expect(restored.id, record.id);
      expect(restored.sender, record.sender);
      expect(restored.body, record.body);
      expect(restored.keyword, record.keyword);
      expect(restored.status, PushStatus.failed);
      expect(restored.pushedAt, record.pushedAt);
    });

    test('PushStatus 枚举值', () {
      expect(PushStatus.values.length, 3);
      expect(PushStatus.success.name, 'success');
      expect(PushStatus.failed.name, 'failed');
      expect(PushStatus.retrying.name, 'retrying');
    });
  });
}
