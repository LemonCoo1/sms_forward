import 'package:flutter_test/flutter_test.dart';
import 'package:sms_forward/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('默认值', () {
      const settings = AppSettings();
      expect(settings.barkHost, '');
      expect(settings.barkKey, '');
      expect(settings.monitoringEnabled, false);
    });

    test('自定义值', () {
      const settings = AppSettings(
        barkHost: 'https://api.day.app',
        barkKey: 'test-key',
        monitoringEnabled: true,
      );
      expect(settings.barkHost, 'https://api.day.app');
      expect(settings.barkKey, 'test-key');
      expect(settings.monitoringEnabled, true);
    });

    test('copyWith 创建副本并修改指定字段', () {
      const settings = AppSettings(
        barkHost: 'https://api.day.app',
        barkKey: 'test-key',
        monitoringEnabled: false,
      );
      final copy = settings.copyWith(monitoringEnabled: true);
      expect(copy.barkHost, 'https://api.day.app');
      expect(copy.barkKey, 'test-key');
      expect(copy.monitoringEnabled, true);
    });

    test('toMap 和 fromMap 序列化/反序列化', () {
      const settings = AppSettings(
        barkHost: 'https://api.day.app',
        barkKey: 'test-key',
        monitoringEnabled: true,
      );
      final map = settings.toMap();
      final restored = AppSettings.fromMap(map);
      expect(restored.barkHost, settings.barkHost);
      expect(restored.barkKey, settings.barkKey);
      expect(restored.monitoringEnabled, settings.monitoringEnabled);
    });

    test('barkUrl 组合完整 URL', () {
      const settings = AppSettings(
        barkHost: 'https://api.day.app',
        barkKey: 'test-key',
      );
      expect(settings.barkUrl, 'https://api.day.app/test-key');
    });

    test('barkUrl 未配置时返回空', () {
      const settings = AppSettings();
      expect(settings.barkUrl, '');
    });

    test('isConfigured 检查配置完整性', () {
      const unconfigured = AppSettings();
      expect(unconfigured.isConfigured, false);

      const partial = AppSettings(barkHost: 'https://api.day.app');
      expect(partial.isConfigured, false);

      const configured = AppSettings(
        barkHost: 'https://api.day.app',
        barkKey: 'test-key',
      );
      expect(configured.isConfigured, true);
    });
  });
}
