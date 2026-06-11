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
