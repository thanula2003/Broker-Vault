/// Static option lists used across the app.
class AppConstants {
  AppConstants._();

  static const appName = 'Broker Vault';

  // ---------------- Property types ----------------

  static const residentialTypes = <String, String>{
    'house': 'House',
    'apartment': 'Apartment',
    'bungalow': 'Bungalow',
    'villa': 'Villa',
    'studio': 'Studio / Bedsit',
    'annex': 'Annex',
    'boarding_room': 'Room / Boarding Place',
  };

  static const landTypes = <String, String>{
    'bare_land': 'Bare Land',
    'land_with_house': 'Land with House',
    'beachfront_land': 'Beachfront Land',
    'waterfront_land': 'Waterfront Land',
    'coconut_land': 'Coconut Land',
    'tea_land': 'Tea Land',
    'rubber_land': 'Rubber Land',
    'cinnamon_land': 'Cinnamon Land',
    'paddy_land': 'Paddy (Rice) Land',
    'cultivated_land': 'General Cultivated Land',
  };

  static const commercialTypes = <String, String>{
    'office_space': 'Office Space',
    'commercial_building': 'Commercial Building',
    'shop': 'Shop / Retail Space',
    'warehouse': 'Warehouse / Storage',
    'hotel': 'Hotel / Guest House',
  };

  /// Group id -> label (order = display order).
  static const propertyGroups = <String, String>{
    'residential': 'Residential',
    'land': 'Land',
    'commercial': 'Commercial',
  };

  static const typeGroups = <String, Map<String, String>>{
    'residential': residentialTypes,
    'land': landTypes,
    'commercial': commercialTypes,
  };

  /// Every type key -> label.
  static const propertyTypes = <String, String>{
    ...residentialTypes,
    ...landTypes,
    ...commercialTypes,
  };

  /// Pure land (no building) — hides floor area / rooms in the form.
  static bool isLandType(String key) => landTypes.containsKey(key);

  /// Bedrooms / bathrooms make sense for homes, land with a house and hotels.
  static bool showRooms(String key) =>
      residentialTypes.containsKey(key) || key == 'land_with_house' || key == 'hotel';

  static bool showFloorArea(String key) => !isLandType(key) || key == 'land_with_house';

  static bool showLandSize(String key) =>
      !const {'apartment', 'studio', 'boarding_room', 'office_space', 'shop'}.contains(key);

  // ---------------- Other options ----------------

  static const listingTypes = <String, String>{
    'sale': 'For Sale',
    'rent': 'For Rent',
    'lease': 'For Lease',
  };

  static const priceUnits = <String, String>{
    'total': 'Total',
    'per_perch': 'Per perch',
    'per_month': 'Per month',
    'per_acre': 'Per acre',
  };

  static const landUnits = <String, String>{
    'perches': 'Perches',
    'acres': 'Acres',
  };

  static const statuses = <String, String>{
    'available': 'Available',
    'reserved': 'Reserved',
    'sold': 'Sold / Rented',
  };

  /// All 25 districts of Sri Lanka.
  static const districts = <String>[
    'Ampara', 'Anuradhapura', 'Badulla', 'Batticaloa', 'Colombo', 'Galle',
    'Gampaha', 'Hambantota', 'Jaffna', 'Kalutara', 'Kandy', 'Kegalle',
    'Kilinochchi', 'Kurunegala', 'Mannar', 'Matale', 'Matara', 'Monaragala',
    'Mullaitivu', 'Nuwara Eliya', 'Polonnaruwa', 'Puttalam', 'Ratnapura',
    'Trincomalee', 'Vavuniya',
  ];

  /// Limits to keep device storage under control.
  static const maxImagesPerProperty = 20;
  static const maxVideosPerProperty = 3;
  static const maxVideoDuration = Duration(seconds: 90);
}
