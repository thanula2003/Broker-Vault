import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../core/constants.dart';
import '../data/models/property_media.dart';

/// Picks, compresses and stores media files inside the app's private folder.
/// The database only keeps paths relative to the documents directory.
class MediaService {
  MediaService._();
  static final MediaService instance = MediaService._();

  final _picker = ImagePicker();
  final _uuid = const Uuid();
  String? _docsPath;

  Future<String> get docsPath async =>
      _docsPath ??= (await getApplicationDocumentsDirectory()).path;

  /// Absolute path for a stored relative path. Call [docsPath] once at startup
  /// (done in main.dart) so this can be synchronous in widgets.
  String absolute(String relativePath) => p.join(_docsPath ?? '', relativePath);

  Future<List<XFile>> pickImages() => _picker.pickMultiImage(imageQuality: 100);

  Future<XFile?> takePhoto() =>
      _picker.pickImage(source: ImageSource.camera, imageQuality: 100);

  Future<XFile?> pickVideo({bool camera = false}) => _picker.pickVideo(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxDuration: AppConstants.maxVideoDuration,
      );

  /// Copies a picked file into media/<propertyId>/ and returns a new
  /// [PropertyMedia] (not yet saved to the database).
  Future<PropertyMedia> store({
    required XFile source,
    required String propertyId,
    required MediaType type,
    required int sortOrder,
  }) async {
    final id = _uuid.v4();
    final folder = Directory(p.join(await docsPath, 'media', propertyId));
    if (!await folder.exists()) await folder.create(recursive: true);

    late String relative;
    if (type == MediaType.image) {
      relative = p.join('media', propertyId, '$id.jpg');
      final target = p.join(await docsPath, relative);
      final result = await FlutterImageCompress.compressAndGetFile(
        source.path,
        target,
        minWidth: 1600,
        minHeight: 1600,
        quality: 80,
        format: CompressFormat.jpeg,
      );
      // Fallback: copy original if compression is not supported for the file.
      if (result == null) await File(source.path).copy(target);
    } else {
      final ext = p.extension(source.path).isEmpty ? '.mp4' : p.extension(source.path);
      relative = p.join('media', propertyId, '$id$ext');
      await File(source.path).copy(p.join(await docsPath, relative));
    }

    return PropertyMedia(
      id: id,
      propertyId: propertyId,
      type: type,
      filePath: relative,
      sortOrder: sortOrder,
      isCover: false,
      createdAt: DateTime.now(),
    );
  }

  Future<void> deleteFile(String relativePath) async {
    final f = File(p.join(await docsPath, relativePath));
    if (await f.exists()) await f.delete();
  }

  Future<void> deletePropertyFolder(String propertyId) async {
    final dir = Directory(p.join(await docsPath, 'media', propertyId));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Total bytes used by stored media (shown in Profile).
  Future<int> storageUsedBytes() async {
    final dir = Directory(p.join(await docsPath, 'media'));
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is File) total += await e.length();
    }
    return total;
  }
}
