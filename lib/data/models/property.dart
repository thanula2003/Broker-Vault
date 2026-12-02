class Property {
  final String id;
  final String userUid;
  final String title;
  final String propertyType; // land | house | apartment | commercial | annex | other
  final String listingType; // sale | rent | lease
  final double? price;
  final String priceUnit; // total | per_perch | per_month | per_acre
  final bool negotiable;
  final double? landSize;
  final String landUnit; // perches | acres
  final double? floorAreaSqft;
  final int? bedrooms;
  final int? bathrooms;
  final String district;
  final String city;
  final String address;
  final double? latitude;
  final double? longitude;
  final String ownerName;
  final String ownerPhone;
  final String ownerPhone2;
  final String description;
  final String status; // available | reserved | sold
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// 0 = local only. Reserved for the paid cloud backup phase.
  final int syncStatus;

  /// Joined from property_media (not a column of properties).
  final String? coverPath;

  const Property({
    required this.id,
    required this.userUid,
    required this.title,
    required this.propertyType,
    required this.listingType,
    this.price,
    this.priceUnit = 'total',
    this.negotiable = false,
    this.landSize,
    this.landUnit = 'perches',
    this.floorAreaSqft,
    this.bedrooms,
    this.bathrooms,
    this.district = '',
    this.city = '',
    this.address = '',
    this.latitude,
    this.longitude,
    this.ownerName = '',
    this.ownerPhone = '',
    this.ownerPhone2 = '',
    this.description = '',
    this.status = 'available',
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.syncStatus = 0,
    this.coverPath,
  });

  String get locationLabel {
    final parts = [city, district].where((e) => e.trim().isNotEmpty).toList();
    return parts.isEmpty ? 'Location not set' : parts.join(', ');
  }

  Property copyWith({bool? isFavorite, String? status, DateTime? updatedAt}) =>
      Property.fromMap({
        ...toMap(),
        if (isFavorite != null) 'is_favorite': isFavorite ? 1 : 0,
        if (status != null) 'status': status,
        if (updatedAt != null) 'updated_at': updatedAt.millisecondsSinceEpoch,
        'cover_path': coverPath,
      });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_uid': userUid,
        'title': title,
        'property_type': propertyType,
        'listing_type': listingType,
        'price': price,
        'price_unit': priceUnit,
        'negotiable': negotiable ? 1 : 0,
        'land_size': landSize,
        'land_unit': landUnit,
        'floor_area_sqft': floorAreaSqft,
        'bedrooms': bedrooms,
        'bathrooms': bathrooms,
        'district': district,
        'city': city,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'owner_name': ownerName,
        'owner_phone': ownerPhone,
        'owner_phone2': ownerPhone2,
        'description': description,
        'status': status,
        'is_favorite': isFavorite ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
        'deleted_at': deletedAt?.millisecondsSinceEpoch,
        'sync_status': syncStatus,
      };

  factory Property.fromMap(Map<String, Object?> m) {
    double? d(Object? v) => v == null ? null : (v as num).toDouble();
    DateTime? t(Object? v) =>
        v == null ? null : DateTime.fromMillisecondsSinceEpoch(v as int);

    return Property(
      id: m['id'] as String,
      userUid: m['user_uid'] as String,
      title: m['title'] as String,
      propertyType: m['property_type'] as String,
      listingType: m['listing_type'] as String,
      price: d(m['price']),
      priceUnit: (m['price_unit'] as String?) ?? 'total',
      negotiable: (m['negotiable'] as int? ?? 0) == 1,
      landSize: d(m['land_size']),
      landUnit: (m['land_unit'] as String?) ?? 'perches',
      floorAreaSqft: d(m['floor_area_sqft']),
      bedrooms: m['bedrooms'] as int?,
      bathrooms: m['bathrooms'] as int?,
      district: (m['district'] as String?) ?? '',
      city: (m['city'] as String?) ?? '',
      address: (m['address'] as String?) ?? '',
      latitude: d(m['latitude']),
      longitude: d(m['longitude']),
      ownerName: (m['owner_name'] as String?) ?? '',
      ownerPhone: (m['owner_phone'] as String?) ?? '',
      ownerPhone2: (m['owner_phone2'] as String?) ?? '',
      description: (m['description'] as String?) ?? '',
      status: (m['status'] as String?) ?? 'available',
      isFavorite: (m['is_favorite'] as int? ?? 0) == 1,
      createdAt: t(m['created_at'])!,
      updatedAt: t(m['updated_at'])!,
      deletedAt: t(m['deleted_at']),
      syncStatus: (m['sync_status'] as int?) ?? 0,
      coverPath: m['cover_path'] as String?,
    );
  }
}
