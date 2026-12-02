import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Single SQLite database for the whole app.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'broker_vault.db';
  static const _dbVersion = 2;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, _dbName),
      version: _dbVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE properties (
        id              TEXT PRIMARY KEY,
        user_uid        TEXT NOT NULL,
        title           TEXT NOT NULL,
        property_type   TEXT NOT NULL,
        listing_type    TEXT NOT NULL,
        price           REAL,
        price_unit      TEXT NOT NULL DEFAULT 'total',
        negotiable      INTEGER NOT NULL DEFAULT 0,
        land_size       REAL,
        land_unit       TEXT NOT NULL DEFAULT 'perches',
        floor_area_sqft REAL,
        bedrooms        INTEGER,
        bathrooms       INTEGER,
        district        TEXT NOT NULL DEFAULT '',
        city            TEXT NOT NULL DEFAULT '',
        address         TEXT NOT NULL DEFAULT '',
        latitude        REAL,
        longitude       REAL,
        owner_name      TEXT NOT NULL DEFAULT '',
        owner_phone     TEXT NOT NULL DEFAULT '',
        owner_phone2    TEXT NOT NULL DEFAULT '',
        description     TEXT NOT NULL DEFAULT '',
        status          TEXT NOT NULL DEFAULT 'available',
        is_favorite     INTEGER NOT NULL DEFAULT 0,
        created_at      INTEGER NOT NULL,
        updated_at      INTEGER NOT NULL,
        deleted_at      INTEGER,
        sync_status     INTEGER NOT NULL DEFAULT 0
      )
    ''');

    batch.execute('''
      CREATE TABLE property_media (
        id          TEXT PRIMARY KEY,
        property_id TEXT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
        type        TEXT NOT NULL,
        file_path   TEXT NOT NULL,
        sort_order  INTEGER NOT NULL DEFAULT 0,
        is_cover    INTEGER NOT NULL DEFAULT 0,
        created_at  INTEGER NOT NULL
      )
    ''');

    batch.execute(
        'CREATE INDEX idx_prop_user_created ON properties(user_uid, deleted_at, created_at)');
    batch.execute('CREATE INDEX idx_prop_type ON properties(property_type)');
    batch.execute('CREATE INDEX idx_prop_district ON properties(district)');
    batch.execute('CREATE INDEX idx_prop_price ON properties(price)');
    batch.execute('CREATE INDEX idx_media_prop ON property_media(property_id, sort_order)');

    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v2: 22 detailed property types replace the 6 original ones.
      await db.execute('''
        UPDATE properties SET property_type = CASE property_type
          WHEN 'land' THEN 'bare_land'
          WHEN 'commercial' THEN 'commercial_building'
          WHEN 'other' THEN 'house'
          ELSE property_type
        END
      ''');
    }
  }
}
