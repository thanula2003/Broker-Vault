enum MediaType { image, video }

class PropertyMedia {
  final String id;
  final String propertyId;
  final MediaType type;

  /// Path relative to the app documents directory (e.g. media/<propId>/abc.jpg).
  /// Stored relative so a future backup/restore can relocate files safely.
  final String filePath;
  final int sortOrder;
  final bool isCover;
  final DateTime createdAt;

  const PropertyMedia({
    required this.id,
    required this.propertyId,
    required this.type,
    required this.filePath,
    required this.sortOrder,
    required this.isCover,
    required this.createdAt,
  });

  bool get isVideo => type == MediaType.video;

  PropertyMedia copyWith({int? sortOrder, bool? isCover, String? propertyId}) =>
      PropertyMedia(
        id: id,
        propertyId: propertyId ?? this.propertyId,
        type: type,
        filePath: filePath,
        sortOrder: sortOrder ?? this.sortOrder,
        isCover: isCover ?? this.isCover,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'property_id': propertyId,
        'type': type.name,
        'file_path': filePath,
        'sort_order': sortOrder,
        'is_cover': isCover ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory PropertyMedia.fromMap(Map<String, Object?> m) => PropertyMedia(
        id: m['id'] as String,
        propertyId: m['property_id'] as String,
        type: (m['type'] as String) == 'video' ? MediaType.video : MediaType.image,
        filePath: m['file_path'] as String,
        sortOrder: (m['sort_order'] as int?) ?? 0,
        isCover: (m['is_cover'] as int? ?? 0) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
      );
}
