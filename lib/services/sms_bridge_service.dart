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
