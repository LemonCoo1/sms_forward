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
