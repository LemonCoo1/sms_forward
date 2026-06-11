import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/models/app_settings.dart';
import 'package:sms_forward/services/storage_service.dart';

void main() {
  late StorageService storageService;
  late Directory tempDir;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    storageService = StorageService();
    await storageService.init();
  });

  tearDown(() async {
    await storageService.dispose();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('Settings', () {
    test('初始设置为空', () {
      final settings = storageService.getSettings();
      expect(settings.barkHost, '');
      expect(settings.barkKey, '');
      expect(settings.monitoringEnabled, false);
    });

    test('保存并读取设置', () async {
      const settings = AppSettings(
        barkHost: 'https://api.day.app',
        barkKey: 'test-key',
        monitoringEnabled: true,
      );
      await storageService.saveSettings(settings);
      final loaded = storageService.getSettings();
      expect(loaded.barkHost, 'https://api.day.app');
      expect(loaded.barkKey, 'test-key');
      expect(loaded.monitoringEnabled, true);
    });
  });

  group('Keywords', () {
    test('初始关键字列表为空', () {
      final keywords = storageService.getKeywords();
      expect(keywords, isEmpty);
    });

    test('添加关键字', () async {
      final keyword = Keyword(
        id: 'test-id',
        name: '违停',
        pattern: '违停',
        enabled: true,
        createdAt: DateTime(2026, 6, 11),
      );
      await storageService.saveKeyword(keyword);
      final keywords = storageService.getKeywords();
      expect(keywords.length, 1);
      expect(keywords.first.name, '违停');
    });

    test('更新关键字', () async {
      final keyword = Keyword(
        id: 'test-id',
        name: '违停',
        pattern: '违停',
        enabled: true,
        createdAt: DateTime(2026, 6, 11),
      );
      await storageService.saveKeyword(keyword);
      await storageService.saveKeyword(keyword.copyWith(enabled: false));
      final keywords = storageService.getKeywords();
      expect(keywords.length, 1);
      expect(keywords.first.enabled, false);
    });

    test('删除关键字', () async {
      final keyword = Keyword(
        id: 'test-id',
        name: '违停',
        pattern: '违停',
        enabled: true,
        createdAt: DateTime(2026, 6, 11),
      );
      await storageService.saveKeyword(keyword);
      await storageService.deleteKeyword('test-id');
      final keywords = storageService.getKeywords();
      expect(keywords, isEmpty);
    });
  });

  group('PushRecords', () {
    test('初始记录为空', () {
      final records = storageService.getPushRecords();
      expect(records, isEmpty);
    });

    test('添加记录', () async {
      final record = PushRecord(
        id: 'test-id',
        sender: '12123',
        body: '违停通知',
        keyword: '违停',
        status: PushStatus.success,
        pushedAt: DateTime(2026, 6, 11, 14, 30),
      );
      await storageService.savePushRecord(record);
      final records = storageService.getPushRecords();
      expect(records.length, 1);
      expect(records.first.sender, '12123');
    });

    test('记录按时间倒序', () async {
      final record1 = PushRecord(
        id: '1',
        sender: '12123',
        body: 'first',
        keyword: '违停',
        status: PushStatus.success,
        pushedAt: DateTime(2026, 6, 11, 10, 0),
      );
      final record2 = PushRecord(
        id: '2',
        sender: '12123',
        body: 'second',
        keyword: '违停',
        status: PushStatus.success,
        pushedAt: DateTime(2026, 6, 11, 14, 0),
      );
      await storageService.savePushRecord(record1);
      await storageService.savePushRecord(record2);
      final records = storageService.getPushRecords();
      expect(records.first.body, 'second');
      expect(records.last.body, 'first');
    });

    test('清空记录', () async {
      final record = PushRecord(
        id: 'test-id',
        sender: '12123',
        body: '违停通知',
        keyword: '违停',
        status: PushStatus.success,
        pushedAt: DateTime(2026, 6, 11, 14, 30),
      );
      await storageService.savePushRecord(record);
      await storageService.clearPushRecords();
      final records = storageService.getPushRecords();
      expect(records, isEmpty);
    });
  });
}
