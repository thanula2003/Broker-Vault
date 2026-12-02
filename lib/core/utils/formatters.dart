import 'package:intl/intl.dart';

import '../constants.dart';

class Fmt {
  Fmt._();

  static final _full = NumberFormat.decimalPattern('en_US');

  /// 12500000 -> "Rs. 12.5M", 850000 -> "Rs. 850K" (for cards)
  static String priceShort(double? v) {
    if (v == null || v <= 0) return 'Price on request';
    if (v >= 1e9) return 'Rs. ${_trim(v / 1e9)}B';
    if (v >= 1e6) return 'Rs. ${_trim(v / 1e6)}M';
    if (v >= 1e3) return 'Rs. ${_trim(v / 1e3)}K';
    return 'Rs. ${v.toStringAsFixed(0)}';
  }

  /// 12500000 -> "Rs. 12,500,000" (for details)
  static String priceFull(double? v) {
    if (v == null || v <= 0) return 'Price on request';
    return 'Rs. ${_full.format(v.round())}';
  }

  static String priceUnitSuffix(String unit) {
    switch (unit) {
      case 'per_perch':
        return ' / perch';
      case 'per_month':
        return ' / month';
      case 'per_acre':
        return ' / acre';
      default:
        return '';
    }
  }

  static String label(Map<String, String> map, String key) => map[key] ?? key;

  static String type(String key) => label(AppConstants.propertyTypes, key);
  static String listing(String key) => label(AppConstants.listingTypes, key);
  static String status(String key) => label(AppConstants.statuses, key);

  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);

  static String number(double v) => _trim(v);

  static String _trim(double v) {
    final s = v.toStringAsFixed(v >= 100 ? 0 : 1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
