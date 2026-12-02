import 'package:sqflite/sqflite.dart';

import '../../core/constants.dart';
import '../../services/media_service.dart';
import '../db/app_database.dart';
import '../models/property.dart';
import '../models/property_filter.dart';
import '../models/property_media.dart';

class PropertyRepository {
  PropertyRepository({AppDatabase? db, MediaService? media})
      : _dbProvider = db ?? AppDatabase.instance,
        _media = media ?? MediaService.instance;

  final AppDatabase _dbProvider;
  final MediaService _media;

  Future<Database> get _db => _dbProvider.database;

  static const _coverSubquery = '''
    (SELECT m.file_path FROM property_media m
      WHERE m.property_id = p.id AND m.type = 'image'
      ORDER BY m.is_cover DESC, m.sort_order ASC LIMIT 1) AS cover_path
  ''';

  /// Paginated, filtered list for the home screen.
  Future<List<Property>> fetch({
    required String userUid,
    PropertyFilter filter = const PropertyFilter(),
    int limit = 20,
    int offset = 0,
  }) async {
    final where = <String>['p.user_uid = ?', 'p.deleted_at IS NULL'];
    final args = <Object?>[userUid];

    final q = filter.query.trim();
    if (q.isNotEmpty) {
      // Every word must match at least one searchable column.
      for (final word in q.split(RegExp(r'\s+'))) {
        final like = '%${word.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
        where.add('''(
          p.title LIKE ? ESCAPE '\\' OR p.city LIKE ? ESCAPE '\\' OR
          p.district LIKE ? ESCAPE '\\' OR p.address LIKE ? ESCAPE '\\' OR
          p.description LIKE ? ESCAPE '\\' OR p.owner_name LIKE ? ESCAPE '\\' OR
          p.owner_phone LIKE ? ESCAPE '\\'
        )''');
        args.addAll(List.filled(7, like));
      }
    }
    if (filter.propertyType != null) {
      where.add('p.property_type = ?');
      args.add(filter.propertyType);
    }
    if (filter.propertyGroup != null) {
      final keys = AppConstants.typeGroups[filter.propertyGroup]?.keys.toList() ?? const <String>[];
      if (keys.isNotEmpty) {
        where.add('p.property_type IN (${List.filled(keys.length, '?').join(',')})');
        args.addAll(keys);
      }
    }
    if (filter.listingType != null) {
      where.add('p.listing_type = ?');
      args.add(filter.listingType);
    }
    if (filter.district != null) {
      where.add('p.district = ?');
      args.add(filter.district);
    }
    if (filter.status != null) {
      where.add('p.status = ?');
      args.add(filter.status);
    }
    if (filter.minPrice != null) {
      where.add('p.price >= ?');
      args.add(filter.minPrice);
    }
    if (filter.maxPrice != null) {
      where.add('p.price <= ?');
      args.add(filter.maxPrice);
    }
    if (filter.minBedrooms != null) {
      where.add('p.bedrooms >= ?');
      args.add(filter.minBedrooms);
    }
    if (filter.favoritesOnly) where.add('p.is_favorite = 1');

    final orderBy = switch (filter.sort) {
      SortOption.newest => 'p.created_at DESC',
      SortOption.oldest => 'p.created_at ASC',
      SortOption.priceLow => 'p.price IS NULL, p.price ASC',
      SortOption.priceHigh => 'p.price IS NULL, p.price DESC',
    };

    final rows = await (await _db).rawQuery('''
      SELECT p.*, $_coverSubquery
      FROM properties p
      WHERE ${where.join(' AND ')}
      ORDER BY $orderBy
      LIMIT ? OFFSET ?
    ''', [...args, limit, offset]);

    return rows.map(Property.fromMap).toList();
  }

  Future<Property?> getById(String id) async {
    final rows = await (await _db).rawQuery(
      'SELECT p.*, $_coverSubquery FROM properties p WHERE p.id = ? LIMIT 1',
      [id],
    );
    return rows.isEmpty ? null : Property.fromMap(rows.first);
  }

  Future<List<PropertyMedia>> getMedia(String propertyId) async {
    final rows = await (await _db).query(
      'property_media',
      where: 'property_id = ?',
      whereArgs: [propertyId],
      orderBy: 'is_cover DESC, sort_order ASC',
    );
    return rows.map(PropertyMedia.fromMap).toList();
  }

  /// Insert or update a property together with its full media list.
  /// [removedMedia] files are deleted from disk after the DB commit.
  Future<void> save(
    Property property,
    List<PropertyMedia> media, {
    List<PropertyMedia> removedMedia = const [],
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert(
        'properties',
        property.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete('property_media', where: 'property_id = ?', whereArgs: [property.id]);
      for (var i = 0; i < media.length; i++) {
        await txn.insert(
          'property_media',
          media[i].copyWith(sortOrder: i, propertyId: property.id).toMap(),
        );
      }
    });
    for (final m in removedMedia) {
      await _media.deleteFile(m.filePath);
    }
  }

  Future<void> setFavorite(String id, bool value) async {
    await (await _db).update(
      'properties',
      {'is_favorite': value ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setStatus(String id, String status) async {
    await (await _db).update(
      'properties',
      {'status': status, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Permanently removes the property, its media rows (cascade) and files.
  /// (Soft delete via deleted_at can be added later for a Trash screen / sync.)
  Future<void> delete(String id) async {
    await (await _db).delete('properties', where: 'id = ?', whereArgs: [id]);
    await _media.deletePropertyFolder(id);
  }

  Future<int> count(String userUid) async {
    final r = await (await _db).rawQuery(
      'SELECT COUNT(*) AS c FROM properties WHERE user_uid = ? AND deleted_at IS NULL',
      [userUid],
    );
    return Sqflite.firstIntValue(r) ?? 0;
  }
}
