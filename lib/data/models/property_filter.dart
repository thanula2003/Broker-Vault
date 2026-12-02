enum SortOption { newest, oldest, priceLow, priceHigh }

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.newest:
        return 'Newest first';
      case SortOption.oldest:
        return 'Oldest first';
      case SortOption.priceLow:
        return 'Price: low to high';
      case SortOption.priceHigh:
        return 'Price: high to low';
    }
  }
}

class PropertyFilter {
  final String query;

  /// One exact type (e.g. 'tea_land').
  final String? propertyType;

  /// A whole group: 'residential' | 'land' | 'commercial' (home screen chips).
  final String? propertyGroup;
  final String? listingType;
  final String? district;
  final String? status;
  final double? minPrice;
  final double? maxPrice;
  final int? minBedrooms;
  final bool favoritesOnly;
  final SortOption sort;

  const PropertyFilter({
    this.query = '',
    this.propertyType,
    this.propertyGroup,
    this.listingType,
    this.district,
    this.status,
    this.minPrice,
    this.maxPrice,
    this.minBedrooms,
    this.favoritesOnly = false,
    this.sort = SortOption.newest,
  });

  /// Number of filters set in the filter sheet (excludes search text, group chip and sort).
  int get activeCount => [
        propertyType,
        listingType,
        district,
        status,
        minPrice,
        maxPrice,
        minBedrooms,
      ].where((e) => e != null).length;

  PropertyFilter copyWith({
    String? query,
    String? Function()? propertyType,
    String? Function()? propertyGroup,
    String? Function()? listingType,
    String? Function()? district,
    String? Function()? status,
    double? Function()? minPrice,
    double? Function()? maxPrice,
    int? Function()? minBedrooms,
    bool? favoritesOnly,
    SortOption? sort,
  }) =>
      PropertyFilter(
        query: query ?? this.query,
        propertyType: propertyType != null ? propertyType() : this.propertyType,
        propertyGroup: propertyGroup != null ? propertyGroup() : this.propertyGroup,
        listingType: listingType != null ? listingType() : this.listingType,
        district: district != null ? district() : this.district,
        status: status != null ? status() : this.status,
        minPrice: minPrice != null ? minPrice() : this.minPrice,
        maxPrice: maxPrice != null ? maxPrice() : this.maxPrice,
        minBedrooms: minBedrooms != null ? minBedrooms() : this.minBedrooms,
        favoritesOnly: favoritesOnly ?? this.favoritesOnly,
        sort: sort ?? this.sort,
      );

  PropertyFilter clearSheetFilters() => PropertyFilter(
        query: query,
        propertyGroup: propertyGroup,
        favoritesOnly: favoritesOnly,
        sort: sort,
      );
}
