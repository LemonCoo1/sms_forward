import 'package:sms_forward/models/keyword.dart';

class SmsMatchService {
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
