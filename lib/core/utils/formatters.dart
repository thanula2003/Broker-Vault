import 'package:intl/intl.dart';

import '../../l10n/l10n_ext.dart';

class Fmt {
  Fmt._();

  static final _full = NumberFormat.decimalPattern('en_US');

  /// English: 12500000 -> "Rs. 12.5M". Sinhala/Tamil use lakh / crore, the way
  /// prices are spoken in Sri Lanka: "රු. 25 ලක්ෂ", "ரூ. 25 லட்சம்".
  static String priceShort(double? v, AppStrings l) {
    if (v == null || v <= 0) return l.priceOnRequest;
    if (l.isEn) {
      if (v >= 1e9) return '${l.rs} ${_trim(v / 1e9)}B';
      if (v >= 1e6) return '${l.rs} ${_trim(v / 1e6)}M';
      if (v >= 1e3) return '${l.rs} ${_trim(v / 1e3)}K';
      return '${l.rs} ${v.toStringAsFixed(0)}';
    }
    if (v >= 1e7) return '${l.rs} ${_trim(v / 1e7)} ${l.crore}';
    if (v >= 1e5) return '${l.rs} ${_trim(v / 1e5)} ${l.lakh}';
    return '${l.rs} ${_full.format(v.round())}';
  }

  /// 12500000 -> "Rs. 12,500,000" (for details)
  static String priceFull(double? v, AppStrings l) {
    if (v == null || v <= 0) return l.priceOnRequest;
    return '${l.rs} ${_full.format(v.round())}';
  }

  static String date(DateTime d, AppStrings l) {
    try {
      return DateFormat('d MMM yyyy', l.locale.languageCode).format(d);
    } catch (_) {
      return DateFormat('d MMM yyyy', 'en').format(d);
    }
  }

  static String number(double v) => _trim(v);

  static String _trim(double v) {
    final s = v.toStringAsFixed(v >= 100 ? 0 : 1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
