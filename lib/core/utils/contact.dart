import 'package:url_launcher/url_launcher.dart';

/// Phone / WhatsApp / Maps helpers (Sri Lanka number format by default).
class Contact {
  Contact._();

  /// "077 123 4567" -> "+94771234567". Leaves already-international numbers alone.
  static String toInternational(String raw, {String countryCode = '94'}) {
    var n = raw.replaceAll(RegExp(r'[^\d+]'), '');
    if (n.startsWith('+')) return n;
    if (n.startsWith('00')) return '+${n.substring(2)}';
    if (n.startsWith(countryCode) && n.length > 10) return '+$n';
    if (n.startsWith('0')) n = n.substring(1);
    return '+$countryCode$n';
  }

  static Future<bool> call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: toInternational(phone)));

  static Future<bool> sms(String phone) =>
      launchUrl(Uri(scheme: 'sms', path: toInternational(phone)));

  static Future<bool> whatsApp(String phone, {String message = ''}) {
    final digits = toInternational(phone).replaceAll('+', '');
    final uri = Uri.https('wa.me', '/$digits', message.isEmpty ? null : {'text': message});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Opens turn-by-turn directions to the property in Google Maps.
  static Future<bool> directions({required double lat, required double lng}) {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$lat,$lng',
    });
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openMap({double? lat, double? lng, String? query}) {
    final q = (lat != null && lng != null) ? '$lat,$lng' : (query ?? '');
    final uri = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': q});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
