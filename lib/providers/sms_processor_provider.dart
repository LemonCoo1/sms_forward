import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/push_record.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/push_record_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/services/bark_push_service.dart';
import 'package:sms_forward/services/sms_bridge_service.dart';
import 'package:sms_forward/services/sms_match_service.dart';

final smsMatchServiceProvider = Provider<SmsMatchService>((ref) {
  return SmsMatchService();
});

final barkPushServiceProvider = Provider<BarkPushService>((ref) {
  return BarkPushService();
});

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

  final matched = matchService.matchKeywords(body, keywords);
  if (matched == null) return null;

  if (!settings.isConfigured) {
    await recordNotifier.create(
      sender: sender,
      body: body,
      keyword: matched.pattern,
      status: PushStatus.failed,
    );
    return matched.name;
  }

  final success = await pushService.push(
    barkUrl: settings.barkUrl,
    title: '短信转发',
    body: body,
  );

  await recordNotifier.create(
    sender: sender,
    body: body,
    keyword: matched.pattern,
    status: success ? PushStatus.success : PushStatus.failed,
  );

  return matched.name;
}

final smsBridgeServiceProvider = Provider<SmsBridgeService>((ref) {
  return SmsBridgeService();
});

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
