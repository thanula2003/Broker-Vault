import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../services/media_service.dart';
import '../l10n/l10n_ext.dart';

/// Shows a stored (relative-path) image, with a green placeholder fallback.
class LocalImage extends StatelessWidget {
  const LocalImage({
    super.key,
    required this.relativePath,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final String? relativePath;
  final BoxFit fit;

  /// Decode at a smaller size for list thumbnails (saves a lot of memory).
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    if (relativePath == null) return const ImagePlaceholder();
    return Image.file(
      File(MediaService.instance.absolute(relativePath!)),
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const ImagePlaceholder(),
    );
  }
}

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.icon = Icons.home_work_outlined});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.gpal,
      alignment: Alignment.center,
      child: Icon(icon, size: 40, color: AppColors.gmid),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'sold' => (AppColors.danger, Colors.white),
      'reserved' => (AppColors.gold, Colors.white),
      _ => (AppColors.g, Colors.white),
    };
    return Pill(text: context.l10n.status(status), bg: bg, fg: fg);
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.text, required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w700)),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(color: AppColors.gpal, shape: BoxShape.circle),
              child: Icon(icon, size: 44, color: AppColors.g),
            ),
            const SizedBox(height: 18),
            Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmText,
  bool danger = true,
}) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radius)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: AppColors.danger, minimumSize: const Size(0, 40)) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText ?? l.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}
