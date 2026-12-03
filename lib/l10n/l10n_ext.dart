import 'package:flutter/material.dart';

import '../data/models/property.dart';
import '../data/models/property_filter.dart';
import 'app_strings.dart';

export 'app_strings.dart';

extension L10nContext on BuildContext {
  AppStrings get l10n => AppStrings.of(this);
}

/// Translated labels for the option keys stored in the database
/// (the stored keys stay English; only the display text changes).
extension AppStringsLabels on AppStrings {
  String type(String key) => dyn('type_$key');
  /// Plural names, used only in the filter ("Coconut Lands").
  String typePlural(String key) => dyn('types_$key');
  String group(String key) => dyn('group_$key');
  String listing(String key) => dyn('listing_$key');
  String status(String key) => dyn('status_$key');
  String priceUnit(String key) => dyn('unit_$key');
  String landUnit(String key) => dyn('land_$key');
  String landUnitShort(String key) => dyn('landshort_$key');
  String priceSuffix(String key) => key == 'total' ? '' : dyn('suffix_$key');
  String districtName(String name) => dyn('district_$name');
  String sort(SortOption s) => dyn('sort_${s.name}');

  /// "Kurunegala, Kurunegala" in the app language. Falls back to the address,
  /// then to "Pinned on map" when only a map pin was set.
  String locationLabel(Property p) {
    final parts = <String>[
      if (p.city.trim().isNotEmpty) p.city.trim(),
      if (p.district.trim().isNotEmpty) districtName(p.district.trim()),
    ];
    if (parts.isNotEmpty) return parts.join(', ');
    if (p.address.trim().isNotEmpty) return p.address.trim();
    if (p.latitude != null && p.longitude != null) return locationPinned;
    return locationNotSet;
  }
}
