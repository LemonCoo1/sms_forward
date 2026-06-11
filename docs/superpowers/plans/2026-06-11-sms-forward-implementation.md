# 短信转发 APP 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 构建一个 Flutter 跨平台 APP，监控包含指定关键字的短信并触发 Bark 推送

**Architecture:** 单 APP 架构，Android 通过 Platform Channel 监听短信广播，iOS 通过 App Intents 接收 Shortcuts 传入的短信内容。业务逻辑层在 Dart 中共享，平台差异仅在桥接层。

**Tech Stack:** Flutter, Riverpod, Hive, Dio, MethodChannel/EventChannel, App Intents

---

## 文件结构

```
lib/
├── main.dart
├── app.dart                          # MaterialApp + 路由
├── models/
│   ├── keyword.dart                  # Keyword 数据模型
│   ├── push_record.dart              # PushRecord + PushStatus 枚举
│   └── app_settings.dart             # AppSettings 数据模型
├── services/
│   ├── storage_service.dart          # SharedPreferences + Hive 存储
│   ├── sms_match_service.dart        # 关键字匹配逻辑
│   ├── bark_push_service.dart        # Bark 推送 + 重试
│   └── sms_bridge_service.dart       # 平台桥接（Android/iOS）
├── providers/
│   ├── settings_provider.dart        # 设置状态管理
│   ├── keyword_provider.dart         # 关键字列表状态管理
│   ├── push_record_provider.dart     # 推送记录状态管理
│   └── sms_processor_provider.dart   # 短信处理流程
├── pages/
│   ├── home_page.dart                # 首页（监控控制）
│   ├── keyword_list_page.dart        # 关键字管理页
│   ├── keyword_edit_page.dart        # 关键字编辑/添加页
│   ├── history_page.dart             # 历史记录页
│   └── test_page.dart                # 测试页
└── widgets/
    ├── monitoring_switch_card.dart    # 监控开关卡片
    ├── bark_config_card.dart         # Bark 配置卡片
    └── push_record_tile.dart         # 推送记录列表项

android/app/src/main/kotlin/
└── com/example/sms_forward/
    ├── MainActivity.kt               # 主 Activity + MethodChannel 注册
    └── SmsReceiver.kt                # 短信广播接收器

ios/Runner/
├── ForwardSMSIntent.swift            # App Intent 定义
└── Info.plist                        # URL Scheme 配置

test/
├── models/
│   ├── keyword_test.dart
│   ├── push_record_test.dart
│   └── app_settings_test.dart
├── services/
│   ├── storage_service_test.dart
│   ├── sms_match_service_test.dart
│   └── bark_push_service_test.dart
└── providers/
    ├── settings_provider_test.dart
    ├── keyword_provider_test.dart
    └── sms_processor_provider_test.dart
```

---

### Task 1: Flutter 项目脚手架

**Files:**
- Create: `pubspec.yaml`
- Create: `lib/main.dart`

- [ ] **Step 1: 创建 Flutter 项目**

```bash
cd /Users/xucong/Documents/projects/sms_forward
flutter create --org com.example --project-name sms_forward .
```

Expected: 项目创建成功，包含默认 Flutter 模板

- [ ] **Step 2: 配置 pubspec.yaml 依赖**

替换 `pubspec.yaml` 内容：

```yaml
name: sms_forward
description: 短信转发 APP - 监控指定关键字短信并推送到 Bark
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.2
  dio: ^5.4.0
  uuid: ^4.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  mockito: ^5.4.4
  build_runner: ^2.4.7
  riverpod_generator: ^2.3.9

flutter:
  uses-material-design: true
```

- [ ] **Step 3: 安装依赖**

```bash
flutter pub get
```

Expected: 依赖安装成功，无报错

- [ ] **Step 4: 创建基础 main.dart**

```dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  runApp(const SmsForwardApp());
}

class SmsForwardApp extends StatelessWidget {
  const SmsForwardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '短信转发',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('短信转发')),
      ),
    );
  }
}
```

- [ ] **Step 5: 验证项目可运行**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: 初始化 Flutter 项目脚手架"
```

---

### Task 2: 数据模型

**Files:**
- Create: `lib/models/keyword.dart`
- Create: `lib/models/push_record.dart`
- Create: `lib/models/app_settings.dart`
- Create: `test/models/keyword_test.dart`
- Create: `test/models/push_record_test.dart`
- Create: `test/models/app_settings_test.dart`

- [ ] **Step 1: 编写 Keyword 模型测试**

```dart
// test/models/keyword_test.dart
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
```

- [ ] **Step 2: 运行测试确认失败**

```bash
flutter test test/models/keyword_test.dart
```

Expected: FAIL — `Keyword` 未定义

- [ ] **Step 3: 实现 Keyword 模型**

```dart
// lib/models/keyword.dart
class Keyword {
  final String id;
  final String name;
  final String pattern;
  final bool enabled;
  final DateTime createdAt;

  const Keyword({
    required this.id,
    required this.name,
    required this.pattern,
    required this.enabled,
    required this.createdAt,
  });

  Keyword copyWith({
    String? id,
    String? name,
    String? pattern,
    bool? enabled,
    DateTime? createdAt,
  }) {
    return Keyword(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'pattern': pattern,
      'enabled': enabled,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Keyword.fromMap(Map<String, dynamic> map) {
    return Keyword(
      id: map['id'] as String,
      name: map['name'] as String,
      pattern: map['pattern'] as String,
      enabled: map['enabled'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
```

- [ ] **Step 4: 运行测试确认通过**

```bash
flutter test test/models/keyword_test.dart
```

Expected: PASS

- [ ] **Step 5: 编写 PushRecord 模型测试**

```dart
// test/models/push_record_test.dart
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
```

- [ ] **Step 6: 运行测试确认失败**

```bash
flutter test test/models/push_record_test.dart
```

Expected: FAIL — `PushRecord` 未定义

- [ ] **Step 7: 实现 PushRecord 模型**

```dart
// lib/models/push_record.dart
enum PushStatus { success, failed, retrying }

class PushRecord {
  final String id;
  final String sender;
  final String body;
  final String keyword;
  final PushStatus status;
  final DateTime pushedAt;

  const PushRecord({
    required this.id,
    required this.sender,
    required this.body,
    required this.keyword,
    required this.status,
    required this.pushedAt,
  });

  PushRecord copyWith({
    String? id,
    String? sender,
    String? body,
    String? keyword,
    PushStatus? status,
    DateTime? pushedAt,
  }) {
    return PushRecord(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      keyword: keyword ?? this.keyword,
      status: status ?? this.status,
      pushedAt: pushedAt ?? this.pushedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'body': body,
      'keyword': keyword,
      'status': status.name,
      'pushedAt': pushedAt.toIso8601String(),
    };
  }

  factory PushRecord.fromMap(Map<String, dynamic> map) {
    return PushRecord(
      id: map['id'] as String,
      sender: map['sender'] as String,
      body: map['body'] as String,
      keyword: map['keyword'] as String,
      status: PushStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PushStatus.failed,
      ),
      pushedAt: DateTime.parse(map['pushedAt'] as String),
    );
  }
}
```

- [ ] **Step 8: 运行测试确认通过**

```bash
flutter test test/models/push_record_test.dart
```

Expected: PASS

- [ ] **Step 9: 编写 AppSettings 模型测试**

```dart
// test/models/app_settings_test.dart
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
```

- [ ] **Step 10: 运行测试确认失败**

```bash
flutter test test/models/app_settings_test.dart
```

Expected: FAIL — `AppSettings` 未定义

- [ ] **Step 11: 实现 AppSettings 模型**

```dart
// lib/models/app_settings.dart
class AppSettings {
  final String barkHost;
  final String barkKey;
  final bool monitoringEnabled;

  const AppSettings({
    this.barkHost = '',
    this.barkKey = '',
    this.monitoringEnabled = false,
  });

  String get barkUrl {
    if (barkHost.isEmpty || barkKey.isEmpty) return '';
    return '$barkHost/$barkKey';
  }

  bool get isConfigured => barkHost.isNotEmpty && barkKey.isNotEmpty;

  AppSettings copyWith({
    String? barkHost,
    String? barkKey,
    bool? monitoringEnabled,
  }) {
    return AppSettings(
      barkHost: barkHost ?? this.barkHost,
      barkKey: barkKey ?? this.barkKey,
      monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'barkHost': barkHost,
      'barkKey': barkKey,
      'monitoringEnabled': monitoringEnabled,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      barkHost: map['barkHost'] as String? ?? '',
      barkKey: map['barkKey'] as String? ?? '',
      monitoringEnabled: map['monitoringEnabled'] as bool? ?? false,
    );
  }
}
```

- [ ] **Step 12: 运行测试确认通过**

```bash
flutter test test/models/app_settings_test.dart
```

Expected: PASS

- [ ] **Step 13: 运行所有模型测试**

```bash
flutter test test/models/
```

Expected: 全部 PASS

- [ ] **Step 14: Commit**

```bash
git add lib/models/ test/models/
git commit -m "feat: 添加数据模型 (Keyword, PushRecord, AppSettings)"
```

---

### Task 3: 存储服务

**Files:**
- Create: `lib/services/storage_service.dart`
- Create: `test/services/storage_service_test.dart`

- [ ] **Step 1: 编写 StorageService 测试**

```dart
// test/services/storage_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/models/app_settings.dart';
import 'package:sms_forward/services/storage_service.dart';

void main() {
  late StorageService storageService;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Hive.initFlutter();
    storageService = StorageService();
    await storageService.init();
  });

  tearDown(() async {
    await storageService.dispose();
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
```

- [ ] **Step 2: 运行测试确认失败**

```bash
flutter test test/services/storage_service_test.dart
```

Expected: FAIL — `StorageService` 未定义

- [ ] **Step 3: 实现 StorageService**

```dart
// lib/services/storage_service.dart
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/models/app_settings.dart';

class StorageService {
  static const _settingsKey = 'app_settings';
  static const _keywordsBox = 'keywords';
  static const _recordsBox = 'push_records';

  late SharedPreferences _prefs;
  late Box<String> _keywordsHive;
  late Box<String> _recordsHive;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _keywordsHive = await Hive.openBox<String>(_keywordsBox);
    _recordsHive = await Hive.openBox<String>(_recordsBox);
  }

  Future<void> dispose() async {
    await _keywordsHive.close();
    await _recordsHive.close();
  }

  // Settings
  AppSettings getSettings() {
    final json = _prefs.getString(_settingsKey);
    if (json == null) return const AppSettings();
    return AppSettings.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_settingsKey, jsonEncode(settings.toMap()));
  }

  // Keywords
  List<Keyword> getKeywords() {
    return _keywordsHive.values
        .map((json) => Keyword.fromMap(jsonDecode(json) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveKeyword(Keyword keyword) async {
    await _keywordsHive.put(keyword.id, jsonEncode(keyword.toMap()));
  }

  Future<void> deleteKeyword(String id) async {
    await _keywordsHive.delete(id);
  }

  // Push Records
  List<PushRecord> getPushRecords() {
    final records = _recordsHive.values
        .map((json) => PushRecord.fromMap(jsonDecode(json) as Map<String, dynamic>))
        .toList();
    records.sort((a, b) => b.pushedAt.compareTo(a.pushedAt));
    return records;
  }

  Future<void> savePushRecord(PushRecord record) async {
    await _recordsHive.put(record.id, jsonEncode(record.toMap()));
  }

  Future<void> clearPushRecords() async {
    await _recordsHive.clear();
  }
}
```

- [ ] **Step 4: 运行测试确认通过**

```bash
flutter test test/services/storage_service_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/services/storage_service.dart test/services/storage_service_test.dart
git commit -m "feat: 添加 StorageService 存储服务"
```

---

### Task 4: 短信匹配服务

**Files:**
- Create: `lib/services/sms_match_service.dart`
- Create: `test/services/sms_match_service_test.dart`

- [ ] **Step 1: 编写 SmsMatchService 测试**

```dart
// test/services/sms_match_service_test.dart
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
        Keyword(
          id: '1',
          name: '违停',
          pattern: '违停',
          enabled: true,
          createdAt: DateTime(2026, 6, 11),
        ),
      ];

      final result = service.matchKeywords(
        '您的车辆于xx路违反禁停标志指示停车',
        keywords,
      );

      expect(result, isNotNull);
      expect(result!.pattern, '违停');
    });

    test('命中多个关键字时返回第一个匹配的', () {
      final keywords = [
        Keyword(
          id: '1',
          name: '违停',
          pattern: '违停',
          enabled: true,
          createdAt: DateTime(2026, 6, 11),
        ),
        Keyword(
          id: '2',
          name: '违法',
          pattern: '违法',
          enabled: true,
          createdAt: DateTime(2026, 6, 11),
        ),
      ];

      final result = service.matchKeywords(
        '您的车辆于xx路违反禁停标志指示停车',
        keywords,
      );

      expect(result, isNotNull);
      expect(result!.pattern, '违停');
    });

    test('未命中返回 null', () {
      final keywords = [
        Keyword(
          id: '1',
          name: '违停',
          pattern: '违停',
          enabled: true,
          createdAt: DateTime(2026, 6, 11),
        ),
      ];

      final result = service.matchKeywords(
        '您的话费余额不足',
        keywords,
      );

      expect(result, isNull);
    });

    test('忽略已禁用的关键字', () {
      final keywords = [
        Keyword(
          id: '1',
          name: '违停',
          pattern: '违停',
          enabled: false,
          createdAt: DateTime(2026, 6, 11),
        ),
      ];

      final result = service.matchKeywords(
        '您的车辆于xx路违反禁停标志指示停车',
        keywords,
      );

      expect(result, isNull);
    });

    test('空关键字列表返回 null', () {
      final result = service.matchKeywords('任何短信内容', []);
      expect(result, isNull);
    });

    test('不区分大小写', () {
      final keywords = [
        Keyword(
          id: '1',
          name: 'test',
          pattern: 'TEST',
          enabled: true,
          createdAt: DateTime(2026, 6, 11),
        ),
      ];

      final result = service.matchKeywords('this is a test message', keywords);
      expect(result, isNotNull);
    });
  });
}
```

- [ ] **Step 2: 运行测试确认失败**

```bash
flutter test test/services/sms_match_service_test.dart
```

Expected: FAIL — `SmsMatchService` 未定义

- [ ] **Step 3: 实现 SmsMatchService**

```dart
// lib/services/sms_match_service.dart
import 'package:sms_forward/models/keyword.dart';

class SmsMatchService {
  /// 匹配短信内容，返回第一个命中的关键字，未命中返回 null
  Keyword? matchKeywords(String smsBody, List<Keyword> keywords) {
    final enabledKeywords = keywords.where((k) => k.enabled);
    for (final keyword in enabledKeywords) {
      if (smsBody.toLowerCase().contains(keyword.pattern.toLowerCase())) {
        return keyword;
      }
    }
    return null;
  }
}
```

- [ ] **Step 4: 运行测试确认通过**

```bash
flutter test test/services/sms_match_service_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/services/sms_match_service.dart test/services/sms_match_service_test.dart
git commit -m "feat: 添加 SmsMatchService 短信匹配服务"
```

---

### Task 5: Bark 推送服务

**Files:**
- Create: `lib/services/bark_push_service.dart`
- Create: `test/services/bark_push_service_test.dart`

- [ ] **Step 1: 编写 BarkPushService 测试**

```dart
// test/services/bark_push_service_test.dart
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
        retryDelay: Duration.zero, // 测试时跳过延迟
      );

      expect(result, false);
      verify(mockDio.get(any)).called(3); // 1 次初始 + 2 次重试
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
```

- [ ] **Step 2: 运行测试确认失败**

```bash
flutter test test/services/bark_push_service_test.dart
```

Expected: FAIL — `BarkPushService` 未定义

- [ ] **Step 3: 实现 BarkPushService**

```dart
// lib/services/bark_push_service.dart
import 'package:dio/dio.dart';

class BarkPushService {
  final Dio _dio;

  BarkPushService({Dio? dio}) : _dio = dio ?? Dio();

  /// 推送消息到 Bark
  /// 返回 true 表示成功，false 表示全部重试失败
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
        // 网络错误，准备重试
      }

      if (attempt < maxRetries) {
        await Future.delayed(retryDelay);
      }
    }

    return false;
  }
}
```

- [ ] **Step 4: 运行测试确认通过**

```bash
flutter test test/services/bark_push_service_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/services/bark_push_service.dart test/services/bark_push_service_test.dart
git commit -m "feat: 添加 BarkPushService 推送服务（含重试）"
```

---

### Task 6: Riverpod Providers

**Files:**
- Create: `lib/providers/settings_provider.dart`
- Create: `lib/providers/keyword_provider.dart`
- Create: `lib/providers/push_record_provider.dart`
- Create: `lib/providers/sms_processor_provider.dart`

- [ ] **Step 1: 实现 SettingsProvider**

```dart
// lib/providers/settings_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/app_settings.dart';
import 'package:sms_forward/services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('请在 main.dart 中覆盖此 provider');
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final StorageService _storage;

  SettingsNotifier(this._storage) : super(_storage.getSettings());

  Future<void> updateBarkHost(String host) async {
    state = state.copyWith(barkHost: host);
    await _storage.saveSettings(state);
  }

  Future<void> updateBarkKey(String key) async {
    state = state.copyWith(barkKey: key);
    await _storage.saveSettings(state);
  }

  Future<void> toggleMonitoring(bool enabled) async {
    state = state.copyWith(monitoringEnabled: enabled);
    await _storage.saveSettings(state);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(ref.watch(storageServiceProvider)),
);
```

- [ ] **Step 2: 实现 KeywordProvider**

```dart
// lib/providers/keyword_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/services/storage_service.dart';
import 'package:uuid/uuid.dart';

class KeywordNotifier extends StateNotifier<List<Keyword>> {
  final StorageService _storage;
  static const _uuid = Uuid();

  KeywordNotifier(this._storage) : super(_storage.getKeywords());

  Future<void> add(String name, String pattern) async {
    final keyword = Keyword(
      id: _uuid.v4(),
      name: name,
      pattern: pattern,
      enabled: true,
      createdAt: DateTime.now(),
    );
    await _storage.saveKeyword(keyword);
    state = _storage.getKeywords();
  }

  Future<void> update(Keyword keyword) async {
    await _storage.saveKeyword(keyword);
    state = _storage.getKeywords();
  }

  Future<void> toggle(String id, bool enabled) async {
    final keyword = state.firstWhere((k) => k.id == id);
    await _storage.saveKeyword(keyword.copyWith(enabled: enabled));
    state = _storage.getKeywords();
  }

  Future<void> remove(String id) async {
    await _storage.deleteKeyword(id);
    state = _storage.getKeywords();
  }

  int get enabledCount => state.where((k) => k.enabled).length;
}

final keywordProvider =
    StateNotifierProvider<KeywordNotifier, List<Keyword>>(
  (ref) => KeywordNotifier(ref.watch(storageServiceProvider)),
);
```

- [ ] **Step 3: 实现 PushRecordProvider**

```dart
// lib/providers/push_record_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/services/storage_service.dart';
import 'package:uuid/uuid.dart';

class PushRecordNotifier extends StateNotifier<List<PushRecord>> {
  final StorageService _storage;
  static const _uuid = Uuid();

  PushRecordNotifier(this._storage) : super(_storage.getPushRecords());

  Future<void> add(PushRecord record) async {
    await _storage.savePushRecord(record);
    state = _storage.getPushRecords();
  }

  Future<PushRecord> create({
    required String sender,
    required String body,
    required String keyword,
    required PushStatus status,
  }) async {
    final record = PushRecord(
      id: _uuid.v4(),
      sender: sender,
      body: body,
      keyword: keyword,
      status: status,
      pushedAt: DateTime.now(),
    );
    await _storage.savePushRecord(record);
    state = _storage.getPushRecords();
    return record;
  }

  Future<void> updateStatus(String id, PushStatus status) async {
    final record = state.firstWhere((r) => r.id == id);
    await _storage.savePushRecord(record.copyWith(status: status));
    state = _storage.getPushRecords();
  }

  Future<void> clearAll() async {
    await _storage.clearPushRecords();
    state = [];
  }
}

final pushRecordProvider =
    StateNotifierProvider<PushRecordNotifier, List<PushRecord>>(
  (ref) => PushRecordNotifier(ref.watch(storageServiceProvider)),
);
```

- [ ] **Step 4: 实现 SmsProcessorProvider**

```dart
// lib/providers/sms_processor_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/push_record_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/services/bark_push_service.dart';
import 'package:sms_forward/services/sms_match_service.dart';

final smsMatchServiceProvider = Provider<SmsMatchService>((ref) {
  return SmsMatchService();
});

final barkPushServiceProvider = Provider<BarkPushService>((ref) {
  return BarkPushService();
});

/// 处理短信：匹配关键字 → 推送 Bark → 记录历史
/// 返回匹配到的关键字名称，未匹配返回 null
Future<String?> processSms({
  required WidgetRef ref,
  required String sender,
  required String body,
}) async {
  final settings = ref.read(settingsProvider);
  final keywords = ref.read(keywordProvider);
  final matchService = ref.read(smsMatchServiceProvider);
  final pushService = ref.read(barkPushServiceProvider);
  final recordNotifier = ref.read(pushRecordProvider.notifier);

  // 匹配关键字
  final matched = matchService.matchKeywords(body, keywords);
  if (matched == null) return null;

  // 检查 Bark 配置
  if (!settings.isConfigured) {
    await recordNotifier.create(
      sender: sender,
      body: body,
      keyword: matched.pattern,
      status: PushStatus.failed,
    );
    return matched.name;
  }

  // 推送
  final success = await pushService.push(
    barkUrl: settings.barkUrl,
    title: '短信转发',
    body: body,
  );

  // 记录
  await recordNotifier.create(
    sender: sender,
    body: body,
    keyword: matched.pattern,
    status: success ? PushStatus.success : PushStatus.failed,
  );

  return matched.name;
}
```

- [ ] **Step 5: Commit**

```bash
git add lib/providers/
git commit -m "feat: 添加 Riverpod providers 状态管理"
```

---

### Task 7: APP Shell（导航 + 主题）

**Files:**
- Create: `lib/app.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: 实现 App Shell**

```dart
// lib/app.dart
import 'package:flutter/material.dart';

class SmsForwardApp extends StatelessWidget {
  const SmsForwardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '短信转发',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  // 页面将在后续 Task 中实现，先用占位
  static const _pages = <Widget>[
    Center(child: Text('首页')),
    Center(child: Text('历史')),
    Center(child: Text('测试')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '历史',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science),
            label: '测试',
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: 更新 main.dart 使用 App Shell**

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sms_forward/app.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final storageService = StorageService();
  await storageService.init();

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const SmsForwardApp(),
    ),
  );
}
```

- [ ] **Step 3: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 4: Commit**

```bash
git add lib/app.dart lib/main.dart
git commit -m "feat: 添加 APP Shell（底部导航 + 主题）"
```

---

### Task 8: 首页 UI

**Files:**
- Create: `lib/pages/home_page.dart`
- Create: `lib/widgets/monitoring_switch_card.dart`
- Create: `lib/widgets/bark_config_card.dart`
- Modify: `lib/app.dart`

- [ ] **Step 1: 实现 MonitoringSwitchCard**

```dart
// lib/widgets/monitoring_switch_card.dart
import 'package:flutter/material.dart';

class MonitoringSwitchCard extends StatelessWidget {
  final bool isMonitoring;
  final int enabledKeywordCount;
  final ValueChanged<bool> onToggle;

  const MonitoringSwitchCard({
    super.key,
    required this.isMonitoring,
    required this.enabledKeywordCount,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              isMonitoring ? Icons.notifications_active : Icons.notifications_off,
              size: 48,
              color: isMonitoring ? colorScheme.primary : colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              isMonitoring ? '监控中' : '已暂停',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isMonitoring ? colorScheme.primary : colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '已启用 $enabledKeywordCount 个关键字',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Switch(
              value: isMonitoring,
              onChanged: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: 实现 BarkConfigCard**

```dart
// lib/widgets/bark_config_card.dart
import 'package:flutter/material.dart';

class BarkConfigCard extends StatelessWidget {
  final String barkHost;
  final String barkKey;
  final ValueChanged<String> onHostChanged;
  final ValueChanged<String> onKeyChanged;

  const BarkConfigCard({
    super.key,
    required this.barkHost,
    required this.barkKey,
    required this.onHostChanged,
    required this.onKeyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bark 推送配置',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: barkHost,
              decoration: const InputDecoration(
                labelText: 'Bark 服务器地址',
                hintText: 'https://api.day.app',
                border: OutlineInputBorder(),
              ),
              onChanged: onHostChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: barkKey,
              decoration: const InputDecoration(
                labelText: '推送 Key',
                hintText: '输入你的 Bark Key',
                border: OutlineInputBorder(),
              ),
              onChanged: onKeyChanged,
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: 实现 HomePage**

```dart
// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/widgets/bark_config_card.dart';
import 'package:sms_forward/widgets/monitoring_switch_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final keywords = ref.watch(keywordProvider);
    final enabledCount = keywords.where((k) => k.enabled).length;

    return Scaffold(
      appBar: AppBar(title: const Text('短信转发')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MonitoringSwitchCard(
            isMonitoring: settings.monitoringEnabled,
            enabledKeywordCount: enabledCount,
            onToggle: (value) {
              if (value && !settings.isConfigured) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先配置 Bark 推送地址')),
                );
                return;
              }
              ref.read(settingsProvider.notifier).toggleMonitoring(value);
            },
          ),
          const SizedBox(height: 16),
          BarkConfigCard(
            barkHost: settings.barkHost,
            barkKey: settings.barkKey,
            onHostChanged: (value) {
              ref.read(settingsProvider.notifier).updateBarkHost(value);
            },
            onKeyChanged: (value) {
              ref.read(settingsProvider.notifier).updateBarkKey(value);
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.list),
              title: const Text('关键字管理'),
              subtitle: Text('当前 $enabledCount 个已启用'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // 跳转关键字管理页，Task 9 实现
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: 更新 app.dart 使用 HomePage**

```dart
// lib/app.dart
import 'package:flutter/material.dart';
import 'package:sms_forward/pages/home_page.dart';
import 'package:sms_forward/pages/history_page.dart';
import 'package:sms_forward/pages/test_page.dart';

class SmsForwardApp extends StatelessWidget {
  const SmsForwardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '短信转发',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    HomePage(),
    HistoryPage(),
    TestPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '历史',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science),
            label: '测试',
          ),
        ],
      ),
    );
  }
}
```

注意：HistoryPage 和 TestPage 尚未实现，需要先创建占位文件。

- [ ] **Step 5: 创建占位页面**

```dart
// lib/pages/history_page.dart
import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推送历史')),
      body: const Center(child: Text('暂无记录')),
    );
  }
}
```

```dart
// lib/pages/test_page.dart
import 'package:flutter/material.dart';

class TestPage extends StatelessWidget {
  const TestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推送测试')),
      body: const Center(child: Text('测试功能')),
    );
  }
}
```

- [ ] **Step 6: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 7: Commit**

```bash
git add lib/pages/home_page.dart lib/pages/history_page.dart lib/pages/test_page.dart lib/widgets/ lib/app.dart
git commit -m "feat: 添加首页 UI（监控开关 + Bark 配置）"
```

---

### Task 9: 关键字管理页面 UI

**Files:**
- Create: `lib/pages/keyword_list_page.dart`
- Create: `lib/pages/keyword_edit_page.dart`
- Modify: `lib/pages/home_page.dart` (添加跳转)

- [ ] **Step 1: 实现 KeywordListPage**

```dart
// lib/pages/keyword_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/pages/keyword_edit_page.dart';
import 'package:sms_forward/providers/keyword_provider.dart';

class KeywordListPage extends ConsumerWidget {
  const KeywordListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keywords = ref.watch(keywordProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('关键字管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToEdit(context, null),
          ),
        ],
      ),
      body: keywords.isEmpty
          ? const Center(
              child: Text(
                '暂无关键字，点击右上角添加',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: keywords.length,
              itemBuilder: (context, index) {
                final keyword = keywords[index];
                return _KeywordTile(
                  keyword: keyword,
                  onToggle: (enabled) {
                    ref.read(keywordProvider.notifier).toggle(keyword.id, enabled);
                  },
                  onTap: () => _navigateToEdit(context, keyword),
                  onDelete: () => _confirmDelete(context, ref, keyword),
                );
              },
            ),
    );
  }

  void _navigateToEdit(BuildContext context, Keyword? keyword) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KeywordEditPage(keyword: keyword),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Keyword keyword) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除关键字'),
        content: Text('确定删除"${keyword.name}"？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              ref.read(keywordProvider.notifier).remove(keyword.id);
              Navigator.pop(context);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}

class _KeywordTile extends StatelessWidget {
  final Keyword keyword;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _KeywordTile({
    required this.keyword,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(keyword.name),
      subtitle: Text(keyword.pattern),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: keyword.enabled,
            onChanged: onToggle,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
```

- [ ] **Step 2: 实现 KeywordEditPage**

```dart
// lib/pages/keyword_edit_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/providers/keyword_provider.dart';

class KeywordEditPage extends ConsumerStatefulWidget {
  final Keyword? keyword;

  const KeywordEditPage({super.key, this.keyword});

  @override
  ConsumerState<KeywordEditPage> createState() => _KeywordEditPageState();
}

class _KeywordEditPageState extends ConsumerState<KeywordEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _patternController;

  bool get isEditing => widget.keyword != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.keyword?.name ?? '');
    _patternController = TextEditingController(text: widget.keyword?.pattern ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _patternController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑关键字' : '添加关键字'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '名称',
                  hintText: '例如：违停通知',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _patternController,
                decoration: const InputDecoration(
                  labelText: '匹配文本',
                  hintText: '例如：违停',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入匹配文本';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isEditing ? '保存' : '添加'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final pattern = _patternController.text.trim();

    if (isEditing) {
      ref.read(keywordProvider.notifier).update(
            widget.keyword!.copyWith(name: name, pattern: pattern),
          );
    } else {
      ref.read(keywordProvider.notifier).add(name, pattern);
    }

    Navigator.pop(context);
  }
}
```

- [ ] **Step 3: 更新 HomePage 添加跳转**

在 `lib/pages/home_page.dart` 中，修改 `onTap` 回调：

```dart
onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const KeywordListPage()),
  );
},
```

同时在文件顶部添加 import：

```dart
import 'package:sms_forward/pages/keyword_list_page.dart';
```

- [ ] **Step 4: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 5: Commit**

```bash
git add lib/pages/keyword_list_page.dart lib/pages/keyword_edit_page.dart lib/pages/home_page.dart
git commit -m "feat: 添加关键字管理页面 UI"
```

---

### Task 10: 历史记录页面 UI

**Files:**
- Modify: `lib/pages/history_page.dart`
- Create: `lib/widgets/push_record_tile.dart`

- [ ] **Step 1: 实现 PushRecordTile**

```dart
// lib/widgets/push_record_tile.dart
import 'package:flutter/material.dart';
import 'package:sms_forward/models/push_record.dart';

class PushRecordTile extends StatelessWidget {
  final PushRecord record;

  const PushRecordTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _statusIcon,
                size: 16,
                color: _statusColor(colorScheme),
              ),
              const SizedBox(width: 8),
              Text(
                _formatTime(record.pushedAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  record.keyword,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '发件人: ${record.sender}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Text(
            record.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Divider(height: 24),
        ],
      ),
    );
  }

  IconData get _statusIcon {
    switch (record.status) {
      case PushStatus.success:
        return Icons.check_circle;
      case PushStatus.failed:
        return Icons.error;
      case PushStatus.retrying:
        return Icons.refresh;
    }
  }

  Color _statusColor(ColorScheme colorScheme) {
    switch (record.status) {
      case PushStatus.success:
        return colorScheme.primary;
      case PushStatus.failed:
        return colorScheme.error;
      case PushStatus.retrying:
        return colorScheme.tertiary;
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
```

- [ ] **Step 2: 实现 HistoryPage**

```dart
// lib/pages/history_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/providers/push_record_provider.dart';
import 'package:sms_forward/widgets/push_record_tile.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(pushRecordProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('推送历史'),
        actions: [
          if (records.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, ref),
              child: const Text('清空'),
            ),
        ],
      ),
      body: records.isEmpty
          ? const Center(
              child: Text(
                '暂无推送记录',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: records.length,
              itemBuilder: (context, index) {
                return PushRecordTile(record: records[index]);
              },
            ),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空历史'),
        content: const Text('确定清空所有推送记录？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              ref.read(pushRecordProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 4: Commit**

```bash
git add lib/pages/history_page.dart lib/widgets/push_record_tile.dart
git commit -m "feat: 添加历史记录页面 UI"
```

---

### Task 11: 测试页面 UI

**Files:**
- Modify: `lib/pages/test_page.dart`

- [ ] **Step 1: 实现 TestPage**

```dart
// lib/pages/test_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/providers/sms_processor_provider.dart';

class TestPage extends ConsumerStatefulWidget {
  const TestPage({super.key});

  @override
  ConsumerState<TestPage> createState() => _TestPageState();
}

class _TestPageState extends ConsumerState<TestPage> {
  final _bodyController = TextEditingController();
  final _senderController = TextEditingController(text: '12123');
  String? _testResult;
  bool _isLoading = false;

  @override
  void dispose() {
    _bodyController.dispose();
    _senderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推送测试')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _senderController,
            decoration: const InputDecoration(
              labelText: '模拟发件人',
              hintText: '12123',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bodyController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '模拟短信内容',
              hintText: '输入一条短信内容进行测试',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _testMatch,
                  child: const Text('测试匹配'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isLoading ? null : _testPush,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('测试推送'),
                ),
              ),
            ],
          ),
          if (_testResult != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '测试结果',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(_testResult!),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _testMatch() {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _testResult = '请输入短信内容');
      return;
    }

    final keywords = ref.read(keywordProvider);
    final matchService = ref.read(smsMatchServiceProvider);
    final matched = matchService.matchKeywords(body, keywords);

    setState(() {
      if (matched != null) {
        _testResult = '✓ 命中关键字: ${matched.name}\n匹配文本: ${matched.pattern}';
      } else {
        _testResult = '✗ 未命中任何关键字';
      }
    });
  }

  Future<void> _testPush() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _testResult = '请输入短信内容');
      return;
    }

    final settings = ref.read(settingsProvider);
    if (!settings.isConfigured) {
      setState(() => _testResult = '✗ 请先配置 Bark 推送地址');
      return;
    }

    setState(() {
      _isLoading = true;
      _testResult = null;
    });

    final sender = _senderController.text.trim();
    final result = await processSms(
      ref: ref,
      sender: sender.isEmpty ? '测试' : sender,
      body: body,
    );

    setState(() {
      _isLoading = false;
      if (result != null) {
        _testResult = '✓ 命中关键字: $result\n已发送 Bark 推送\n请检查是否收到通知';
      } else {
        _testResult = '✗ 未命中任何关键字，未推送';
      }
    });
  }
}
```

- [ ] **Step 2: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 3: Commit**

```bash
git add lib/pages/test_page.dart
git commit -m "feat: 添加测试页面 UI"
```

---

### Task 12: Android 短信监听（Platform Channel）

**Files:**
- Modify: `android/app/src/main/kotlin/com/example/sms_forward/MainActivity.kt`
- Create: `android/app/src/main/kotlin/com/example/sms_forward/SmsReceiver.kt`
- Modify: `android/app/src/main/AndroidManifest.xml`
- Create: `lib/services/sms_bridge_service.dart`

- [ ] **Step 1: 创建 SmsReceiver.kt**

```kotlin
// android/app/src/main/kotlin/com/example/sms_forward/SmsReceiver.kt
package com.example.sms_forward

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony

class SmsReceiver : BroadcastReceiver() {
    companion object {
        var eventSink: io.flutter.plugin.common.EventChannel.EventSink? = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
            for (message in messages) {
                val sender = message.displayOriginatingAddress ?: ""
                val body = message.messageBody ?: ""
                val data = mapOf("sender" to sender, "body" to body)
                eventSink?.success(data)
            }
        }
    }
}
```

- [ ] **Step 2: 更新 MainActivity.kt**

```kotlin
// android/app/src/main/kotlin/com/example/sms_forward/MainActivity.kt
package com.example.sms_forward

import android.content.IntentFilter
import android.provider.Telephony
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private val SMS_CHANNEL = "com.example.sms_forward/sms"
    private var smsReceiver: SmsReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    SmsReceiver.eventSink = events
                    registerSmsReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    SmsReceiver.eventSink = null
                    unregisterSmsReceiver()
                }
            })
    }

    private fun registerSmsReceiver() {
        if (smsReceiver == null) {
            smsReceiver = SmsReceiver()
            registerReceiver(
                smsReceiver,
                IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION)
            )
        }
    }

    private fun unregisterSmsReceiver() {
        smsReceiver?.let {
            unregisterReceiver(it)
            smsReceiver = null
        }
    }

    override fun onDestroy() {
        unregisterSmsReceiver()
        super.onDestroy()
    }
}
```

- [ ] **Step 3: 更新 AndroidManifest.xml 添加权限**

在 `<manifest>` 标签内添加：

```xml
<uses-permission android:name="android.permission.RECEIVE_SMS" />
<uses-permission android:name="android.permission.READ_SMS" />
```

- [ ] **Step 4: 实现 SmsBridgeService**

```dart
// lib/services/sms_bridge_service.dart
import 'dart:async';
import 'package:flutter/services.dart';

class SmsBridgeService {
  static const _channel = EventChannel('com.example.sms_forward/sms');

  Stream<Map<String, String>> get smsStream {
    return _channel.receiveBroadcastStream().map((event) {
      return Map<String, String>.from(event as Map);
    });
  }
}
```

- [ ] **Step 5: 创建 SmsProcessor 集成**

更新 `lib/providers/sms_processor_provider.dart`，添加 SMS 监听集成：

```dart
// 在 sms_processor_provider.dart 末尾添加

final smsBridgeServiceProvider = Provider<SmsBridgeService>((ref) {
  return SmsBridgeService();
});

/// 启动 SMS 监听，自动处理收到的短信
StreamSubscription<Map<String, String>> startSmsListening({
  required WidgetRef ref,
  required void Function(String keywordName)? onMatched,
}) {
  final bridge = ref.read(smsBridgeServiceProvider);
  return bridge.smsStream.listen((sms) async {
    final sender = sms['sender'] ?? '';
    final body = sms['body'] ?? '';
    if (body.isEmpty) return;

    final result = await processSms(ref: ref, sender: sender, body: body);
    if (result != null) {
      onMatched?.call(result);
    }
  });
}
```

同时在文件顶部添加 import：

```dart
import 'dart:async';
import 'package:sms_forward/services/sms_bridge_service.dart';
```

- [ ] **Step 6: 在 HomePage 集成 SMS 监听**

更新 `lib/pages/home_page.dart`，在监控开关打开时启动监听：

```dart
// 在 HomePage 的 build 方法开头添加 ref.listen
// 将 ConsumerWidget 改为 ConsumerStatefulWidget

// lib/pages/home_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/pages/keyword_list_page.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/providers/sms_processor_provider.dart';
import 'package:sms_forward/widgets/bark_config_card.dart';
import 'package:sms_forward/widgets/monitoring_switch_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  StreamSubscription<Map<String, String>>? _smsSubscription;

  @override
  void dispose() {
    _smsSubscription?.cancel();
    super.dispose();
  }

  void _startListening() {
    _smsSubscription?.cancel();
    _smsSubscription = startSmsListening(
      ref: ref,
      onMatched: (keywordName) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('命中关键字: $keywordName，已推送')),
          );
        }
      },
    );
  }

  void _stopListening() {
    _smsSubscription?.cancel();
    _smsSubscription = null;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final keywords = ref.watch(keywordProvider);
    final enabledCount = keywords.where((k) => k.enabled).length;

    // 监听开关状态变化
    ref.listen<bool>(
      settingsProvider.select((s) => s.monitoringEnabled),
      (previous, next) {
        if (next) {
          _startListening();
        } else {
          _stopListening();
        }
      },
    );

    return Scaffold(
      appBar: AppBar(title: const Text('短信转发')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MonitoringSwitchCard(
            isMonitoring: settings.monitoringEnabled,
            enabledKeywordCount: enabledCount,
            onToggle: (value) {
              if (value && !settings.isConfigured) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先配置 Bark 推送地址')),
                );
                return;
              }
              ref.read(settingsProvider.notifier).toggleMonitoring(value);
            },
          ),
          const SizedBox(height: 16),
          BarkConfigCard(
            barkHost: settings.barkHost,
            barkKey: settings.barkKey,
            onHostChanged: (value) {
              ref.read(settingsProvider.notifier).updateBarkHost(value);
            },
            onKeyChanged: (value) {
              ref.read(settingsProvider.notifier).updateBarkKey(value);
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.list),
              title: const Text('关键字管理'),
              subtitle: Text('当前 $enabledCount 个已启用'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const KeywordListPage()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 7: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 8: Commit**

```bash
git add android/app/src/main/kotlin/com/example/sms_forward/ android/app/src/main/AndroidManifest.xml lib/services/sms_bridge_service.dart lib/providers/sms_processor_provider.dart lib/pages/home_page.dart
git commit -m "feat: 添加 Android 短信监听（Platform Channel）"
```

---

### Task 13: iOS App Intents + Shortcuts

**Files:**
- Create: `ios/Runner/ForwardSMSIntent.swift`
- Modify: `ios/Runner/Info.plist`

- [ ] **Step 1: 创建 ForwardSMSIntent.swift**

```swift
// ios/Runner/ForwardSMSIntent.swift
import AppIntents

@available(iOS 16.0, *)
struct ForwardSMSIntent: AppIntent {
    static var title: LocalizedStringResource = "转发短信"
    static var description = IntentDescription("将短信内容转发到短信转发 APP 进行处理")

    @Parameter(title: "发件人")
    var sender: String

    @Parameter(title: "短信内容")
    var body: String

    func perform() async throws -> some IntentResult {
        // 通过 URL Scheme 将数据传给 Flutter APP
        let urlString = "smsforward://forward?sender=\(sender.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"

        if let url = URL(string: urlString) {
            await MainActor.run {
                UIApplication.shared.open(url)
            }
        }

        return .result()
    }
}

@available(iOS 16.0, *)
struct ForwardSMSAppShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ForwardSMSIntent(),
            phrases: [
                "转发短信",
                "Forward SMS",
            ],
            shortTitle: "转发短信",
            systemImageName: "message"
        )
    }
}
```

- [ ] **Step 2: 更新 Info.plist 添加 URL Scheme**

在 `ios/Runner/Info.plist` 的 `<dict>` 中添加：

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>smsforward</string>
        </array>
        <key>CFBundleURLName</key>
        <string>com.example.sms-forward</string>
    </dict>
</array>
```

- [ ] **Step 3: 在 Flutter 端处理 URL Scheme**

更新 `lib/app.dart`，添加 URL Scheme 处理：

```dart
// lib/app.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/pages/home_page.dart';
import 'package:sms_forward/pages/history_page.dart';
import 'package:sms_forward/pages/test_page.dart';
import 'package:sms_forward/providers/sms_processor_provider.dart';

class SmsForwardApp extends ConsumerStatefulWidget {
  const SmsForwardApp({super.key});

  @override
  ConsumerState<SmsForwardApp> createState() => _SmsForwardAppState();
}

class _SmsForwardAppState extends ConsumerState<SmsForwardApp> {
  // 简化实现：通过 MethodChannel 接收 iOS URL Scheme 数据
  // 实际项目中需要使用 uni_links 或 app_links 包
  static const _channel = MethodChannel('com.example.sms_forward/url');

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method == 'onUrlReceived') {
      final args = Map<String, String>.from(call.arguments);
      final sender = args['sender'] ?? '';
      final body = args['body'] ?? '';
      if (body.isNotEmpty) {
        await processSms(ref: ref, sender: sender, body: body);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '短信转发',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const AppShell(),
    );
  }
}
```

- [ ] **Step 4: 更新 MainActivity.swift 处理 URL**

在 `ios/Runner/AppDelegate.swift` 中添加 URL Scheme 处理：

```swift
// ios/Runner/AppDelegate.swift
import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        let controller = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(
            name: "com.example.sms_forward/url",
            binaryMessenger: controller.binaryMessenger
        )

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        if url.scheme == "smsforward" {
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            let sender = components?.queryItems?.first(where: { $0.name == "sender" })?.value ?? ""
            let body = components?.queryItems?.first(where: { $0.name == "body" })?.value ?? ""

            let controller = window?.rootViewController as! FlutterViewController
            let channel = FlutterMethodChannel(
                name: "com.example.sms_forward/url",
                binaryMessenger: controller.binaryMessenger
            )
            channel.invokeMethod("onUrlReceived", arguments: ["sender": sender, "body": body])
        }
        return true
    }
}
```

- [ ] **Step 5: 验证编译通过**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 6: Commit**

```bash
git add ios/Runner/ForwardSMSIntent.swift ios/Runner/Info.plist ios/Runner/AppDelegate.swift lib/app.dart
git commit -m "feat: 添加 iOS App Intents + Shortcuts 集成"
```

---

### Task 14: 权限处理 + 最终集成

**Files:**
- Modify: `lib/pages/home_page.dart` (添加权限检查)

- [ ] **Step 1: 添加权限检查到首页**

在 `lib/pages/home_page.dart` 中添加 Android 权限检查逻辑：

```dart
// 在 _HomePageState 中添加
import 'package:flutter/services.dart';

// 添加权限检查方法
Future<bool> _checkSmsPermission() async {
  try {
    const channel = MethodChannel('com.example.sms_forward/sms');
    final granted = await channel.invokeMethod<bool>('checkPermission') ?? false;
    return granted;
  } catch (e) {
    return false;
  }
}
```

在 Android 端 `MainActivity.kt` 中添加权限检查方法：

```kotlin
// 在 configureFlutterEngine 中添加 MethodChannel 处理
MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.example.sms_forward/sms")
    .setMethodCallHandler { call, result ->
        if (call.method == "checkPermission") {
            result.success(
                checkSelfPermission(android.Manifest.permission.RECEIVE_SMS) ==
                    android.content.pm.PackageManager.PERMISSION_GRANTED
            )
        } else {
            result.notImplemented()
        }
    }
```

- [ ] **Step 2: 完整验证**

```bash
flutter analyze && flutter test
```

Expected: 无错误，测试全部通过

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat: 添加权限处理和最终集成"
```

---

### Task 15: 最终提交

- [ ] **Step 1: 运行完整测试套件**

```bash
flutter test
```

Expected: 所有测试通过

- [ ] **Step 2: 运行代码分析**

```bash
flutter analyze
```

Expected: 无错误

- [ ] **Step 3: 最终 Commit**

```bash
git add -A
git commit -m "chore: 完成短信转发 APP 全部功能"
```
