import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/property.dart';
import '../../data/models/property_media.dart';
import '../../services/share_service.dart';

String _bytes(int b) {
  if (b < 1024 * 1024) return '${(b / 1024).round()} KB';
  return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Lets the broker choose what to share, then opens the system share sheet.
Future<void> showShareSheet(
  BuildContext context, {
  required Property property,
  required List<PropertyMedia> media,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);

  // Nothing to attach: share the text straight away.
  if (media.isEmpty) {
    await ShareService.share(property, null, ShareMode.textOnly);
    return;
  }

  final plan = ShareService.plan(media);
  final choice = await showModalBottomSheet<(ShareMode, bool)>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true, // lets the sheet be as tall as its content
    useSafeArea: true,
    backgroundColor: AppColors.white,
    builder: (_) => _ShareSheet(planFuture: plan),
  );
  if (choice == null || !context.mounted) return;
  final (mode, caption) = choice;

  // Small progress dialog while files are prepared and the share sheet opens.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator(color: Colors.white)),
    ),
  );
  try {
    final copied = await ShareService.share(property, await plan, mode, includeCaption: caption);
    if (copied) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          duration: Duration(seconds: 8),
          content: Text('Details copied. Long-press the message box to paste them as the caption.'),
        ));
    }
  } catch (e) {
    messenger.showSnackBar(const SnackBar(content: Text('Could not open the share sheet')));
  } finally {
    navigator.pop();
  }
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.planFuture});
  final Future<SharePlan> planFuture;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  bool _caption = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: FutureBuilder<SharePlan>(
          future: widget.planFuture,
          builder: (context, snap) {
            final plan = snap.data;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Share property', style: t.titleLarge),
                const SizedBox(height: 2),
                Text('The owner\'s phone number is never shared.', style: t.bodySmall),
                const SizedBox(height: 12),
                _tile(
                  context,
                  icon: Icons.text_snippet_outlined,
                  title: 'Details only',
                  subtitle: 'Price, location, map link and description',
                  mode: ShareMode.textOnly,
                ),
                if (plan == null)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator(color: AppColors.g)),
                  )
                else ...[
                  if (plan.photos.isNotEmpty)
                    _tile(
                      context,
                      icon: Icons.photo_library_outlined,
                      title: 'Details + photos',
                      subtitle: plan.photosCapped
                          ? 'First ${plan.photos.length} of ${plan.totalPhotos} photos · ${_bytes(plan.photoBytes)}'
                          : '${plan.photos.length} photo${plan.photos.length == 1 ? '' : 's'} · ${_bytes(plan.photoBytes)}',
                      mode: ShareMode.photos,
                    ),
                  if (plan.videos.isNotEmpty)
                    _tile(
                      context,
                      icon: Icons.video_library_outlined,
                      title: plan.photos.isEmpty ? 'Details + videos' : 'Details + photos + videos',
                      subtitle: plan.videosAllowed
                          ? '${plan.videos.length} video${plan.videos.length == 1 ? '' : 's'} · ${_bytes(plan.photoBytes + plan.videoBytes)} in total'
                          : 'Too large (${_bytes(plan.photoBytes + plan.videoBytes)}). Share the videos from your gallery instead.',
                      mode: ShareMode.photosAndVideos,
                      enabled: plan.videosAllowed,
                    ),
                  if (plan.photos.isNotEmpty || plan.videos.isNotEmpty)
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      value: _caption,
                      activeThumbColor: AppColors.g,
                      title: const Text('Add details as caption'),
                      subtitle: const Text(
                        'Off (best for WhatsApp): photos go alone and the details are copied to paste. '
                        'On: sent together, but some apps drop the photos.',
                      ),
                      onChanged: (v) => setState(() => _caption = v),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required ShareMode mode,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: enabled ? AppColors.gpal : AppColors.bg,
        borderRadius: BorderRadius.circular(AppColors.radius),
        child: ListTile(
          enabled: enabled,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radius)),
          leading: Icon(icon, color: enabled ? AppColors.g : AppColors.muted),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.pop(context, (mode, _caption)),
        ),
      ),
    );
  }
}
