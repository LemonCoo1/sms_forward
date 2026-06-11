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
