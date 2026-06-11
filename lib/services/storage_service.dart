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
