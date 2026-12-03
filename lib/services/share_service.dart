import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../core/constants.dart';
import '../core/utils/formatters.dart';
import '../l10n/l10n_ext.dart';
import '../data/models/property.dart';
import '../data/models/property_media.dart';
import 'media_service.dart';

enum ShareMode { textOnly, photos, photosAndVideos }

/// What would be shared, with sizes — computed from file lengths only
/// (nothing is read into memory).
class SharePlan {
  const SharePlan({
    required this.photos,
    required this.totalPhotos,
    required this.videos,
    required this.photoBytes,
    required this.videoBytes,
  });

  /// Photos that will be sent (cover first, capped at [ShareService.maxPhotos]).
  final List<PropertyMedia> photos;

  /// Photos the property has in total.
  final int totalPhotos;
  final List<PropertyMedia> videos;
  final int photoBytes;
  final int videoBytes;

  bool get photosCapped => totalPhotos > photos.length;

  /// Videos are only offered while everything stays under the size limit,
  /// so the share sheet opens quickly and apps don't reject the upload.
  bool get videosAllowed => photoBytes + videoBytes <= ShareService.maxTotalBytes;
}

class ShareService {
  ShareService._();

  /// Photos are already compressed (about 300-500 KB each); 10 is plenty and
  /// is a safe limit for most apps.
  static const maxPhotos = 10;

  /// Upper bound for photos + videos in one share.
  static const maxTotalBytes = 100 * 1024 * 1024;

  /// Plain-text summary. The owner's phone number is intentionally left out.
  static String buildText(Property p, AppStrings l) {
    final lines = [
      p.title,
      '${l.listing(p.listingType)} · ${l.type(p.propertyType)}',
      '💰 ${Fmt.priceFull(p.price, l)}${l.priceSuffix(p.priceUnit)}',
      '📍 ${l.locationLabel(p)}',
      if (p.landSize != null) '📐 ${Fmt.number(p.landSize!)} ${l.landUnit(p.landUnit)}',
      if (p.floorAreaSqft != null) '🏠 ${l.sqftValue(Fmt.number(p.floorAreaSqft!))}',
      if (p.bedrooms != null) '🛏 ${l.shareBedrooms(p.bedrooms!)}',
      if (p.bathrooms != null) '🚿 ${l.shareBathrooms(p.bathrooms!)}',
      if (p.latitude != null && p.longitude != null)
        '🗺 https://www.google.com/maps/search/?api=1&query=${p.latitude},${p.longitude}',
      if (p.description.isNotEmpty) '\n${p.description}',
      '\n${l.sharedVia(AppConstants.appName)}',
    ];
    return lines.join('\n');
  }

  static Future<int> _length(PropertyMedia m) async {
    try {
      final f = File(MediaService.instance.absolute(m.filePath));
      return await f.length();
    } catch (_) {
      return -1; // file missing: skipped
    }
  }

  /// [media] must be ordered cover-first (the repository already does this).
  static Future<SharePlan> plan(List<PropertyMedia> media) async {
    final allPhotos = media.where((m) => !m.isVideo).toList();
    final videos = media.where((m) => m.isVideo).toList();
    final photoCandidates = allPhotos.take(maxPhotos).toList();

    final photoSizes = await Future.wait(photoCandidates.map(_length));
    final videoSizes = await Future.wait(videos.map(_length));

    final photos = <PropertyMedia>[];
    var photoBytes = 0;
    for (var i = 0; i < photoCandidates.length; i++) {
      if (photoSizes[i] >= 0) {
        photos.add(photoCandidates[i]);
        photoBytes += photoSizes[i];
      }
    }
    final okVideos = <PropertyMedia>[];
    var videoBytes = 0;
    for (var i = 0; i < videos.length; i++) {
      if (videoSizes[i] >= 0) {
        okVideos.add(videos[i]);
        videoBytes += videoSizes[i];
      }
    }

    return SharePlan(
      photos: photos,
      totalPhotos: allPhotos.length,
      videos: okVideos,
      photoBytes: photoBytes,
      videoBytes: videoBytes,
    );
  }

  static String _mime(PropertyMedia m) {
    if (!m.isVideo) return 'image/jpeg';
    switch (p.extension(m.filePath).toLowerCase()) {
      case '.mov':
        return 'video/quicktime';
      case '.3gp':
        return 'video/3gpp';
      case '.mkv':
        return 'video/x-matroska';
      case '.webm':
        return 'video/webm';
      default:
        return 'video/mp4';
    }
  }

  /// Shares the property. Returns true when the details text was copied to the
  /// clipboard instead of being attached (so the UI can tell the user).
  ///
  /// Some apps drop the photos when text is attached to the same share, so by
  /// default files go out on their own and the text is put on the clipboard.
  /// Pass [includeCaption] to attach the text anyway (works in Telegram etc.).
  static Future<bool> share(
    Property property,
    SharePlan? plan,
    ShareMode mode,
    AppStrings l, {
    bool includeCaption = false,
  }) async {
    final text = buildText(property, l);

    if (mode == ShareMode.textOnly || plan == null) {
      await Share.share(text, subject: property.title);
      return false;
    }

    final items = <PropertyMedia>[
      if (mode != ShareMode.textOnly) ...plan.photos,
      if (mode == ShareMode.photosAndVideos) ...plan.videos,
    ];
    if (items.isEmpty) {
      await Share.share(text, subject: property.title);
      return false;
    }

    // Files are passed by path; share_plus streams them natively.
    final files = [
      for (final m in items)
        XFile(MediaService.instance.absolute(m.filePath), mimeType: _mime(m)),
    ];
    if (includeCaption) {
      await Share.shareXFiles(files, text: text, subject: property.title);
      return false;
    }
    await Clipboard.setData(ClipboardData(text: text));
    await Share.shareXFiles(files, subject: property.title);
    return true;
  }
}
