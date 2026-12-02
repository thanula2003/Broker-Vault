import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/contact.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/property.dart';
import '../../data/models/property_media.dart';
import '../../data/repositories/property_repository.dart';
import '../../state/data_changes.dart';
import '../../widgets/common.dart';
import '../../widgets/map_preview.dart';
import 'media_viewers.dart';
import 'property_form_screen.dart';
import 'share_sheet.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({super.key, required this.propertyId});
  final String propertyId;

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  Property? _p;
  List<PropertyMedia> _media = [];
  bool _loading = true;
  int _page = 0;

  PropertyRepository get _repo => context.read<PropertyRepository>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await _repo.getById(widget.propertyId);
    final media = await _repo.getMedia(widget.propertyId);
    if (!mounted) return;
    setState(() {
      _p = p;
      _media = media;
      _loading = false;
      if (_page >= media.length) _page = 0;
    });
  }

  void _changed() => context.read<DataChanges>().notify();

  Future<void> _toggleFavorite() async {
    final p = _p!;
    await _repo.setFavorite(p.id, !p.isFavorite);
    setState(() => _p = p.copyWith(isFavorite: !p.isFavorite));
    _changed();
  }

  Future<void> _setStatus(String status) async {
    await _repo.setStatus(_p!.id, status);
    setState(() => _p = _p!.copyWith(status: status));
    _changed();
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PropertyFormScreen(userUid: _p!.userUid, existing: _p, existingMedia: _media),
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Delete property?',
      message: '"${_p!.title}" and all its photos and videos will be permanently removed from this device.',
    );
    if (!ok || !mounted) return;
    await _repo.delete(_p!.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    _changed();
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Property deleted')));
  }

  Future<void> _share() => showShareSheet(context, property: _p!, media: _media);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.g)));
    }
    final p = _p;
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Property not found',
          message: 'It may have been deleted.',
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            actions: [
              IconButton(
                onPressed: _toggleFavorite,
                icon: Icon(p.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded),
              ),
              IconButton(onPressed: _share, icon: const Icon(Icons.share_rounded)),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') _edit();
                  if (v == 'delete') _delete();
                  if (v.startsWith('status:')) _setStatus(v.substring(7));
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit'))),
                  for (final s in AppConstants.statuses.entries)
                    if (s.key != p.status)
                      PopupMenuItem(
                        value: 'status:${s.key}',
                        child: ListTile(leading: const Icon(Icons.flag_outlined), title: Text('Mark ${s.value}')),
                      ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                      title: Text('Delete', style: TextStyle(color: AppColors.danger)),
                    ),
                  ),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(background: _gallery()),
          ),
          SliverToBoxAdapter(child: _content(p)),
        ],
      ),
      bottomNavigationBar: p.ownerPhone.isEmpty ? null : _contactBar(p),
    );
  }

  Widget _gallery() {
    if (_media.isEmpty) return const ImagePlaceholder();
    final images = _media.where((m) => !m.isVideo).toList();
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: _media.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) {
            final m = _media[i];
            return GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => m.isVideo
                    ? VideoPlayerScreen(relativePath: m.filePath)
                    : ImageViewerScreen(images: images, initialIndex: images.indexOf(m)),
              )),
              child: m.isVideo ? const VideoTile() : LocalImage(relativePath: m.filePath, cacheWidth: 1400),
            );
          },
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: Pill(
            text: '${_page + 1} / ${_media.length}',
            bg: Colors.black54,
            fg: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _content(Property p) {
    final t = Theme.of(context).textTheme;
    final facts = <(IconData, String, String)>[
      (Icons.category_outlined, 'Type', Fmt.type(p.propertyType)),
      if (p.landSize != null) (Icons.straighten_rounded, 'Land size', '${Fmt.number(p.landSize!)} ${p.landUnit}'),
      if (p.floorAreaSqft != null) (Icons.square_foot_rounded, 'Floor area', '${Fmt.number(p.floorAreaSqft!)} sqft'),
      if (p.bedrooms != null) (Icons.bed_outlined, 'Bedrooms', '${p.bedrooms}'),
      if (p.bathrooms != null) (Icons.bathtub_outlined, 'Bathrooms', '${p.bathrooms}'),
      (Icons.event_outlined, 'Added', Fmt.date(p.createdAt)),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Pill(text: Fmt.listing(p.listingType), bg: AppColors.gpal, fg: AppColors.gdk),
            const SizedBox(width: 8),
            StatusBadge(p.status),
          ]),
          const SizedBox(height: 12),
          Text(p.title, style: t.headlineSmall),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 18, color: AppColors.glt),
            const SizedBox(width: 4),
            Expanded(child: Text(p.locationLabel, style: t.bodyLarge?.copyWith(color: AppColors.soft))),
          ]),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.goldp,
              borderRadius: BorderRadius.circular(AppColors.radius),
              border: Border.all(color: AppColors.gold.withValues(alpha: .35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Price', style: TextStyle(color: AppColors.soft, fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                  '${Fmt.priceFull(p.price)}${Fmt.priceUnitSuffix(p.priceUnit)}',
                  style: const TextStyle(color: AppColors.gold, fontSize: 24, fontWeight: FontWeight.w800),
                ),
                if (p.negotiable)
                  const Text('Negotiable', style: TextStyle(color: AppColors.soft, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            'Key details',
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3.2,
              children: [
                for (final f in facts)
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(color: AppColors.gpal, borderRadius: BorderRadius.circular(10)),
                      child: Icon(f.$1, size: 18, color: AppColors.g),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(f.$2, style: t.bodySmall),
                          Text(f.$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.txt)),
                        ],
                      ),
                    ),
                  ]),
              ],
            ),
          ),
          if (p.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            _card('Description', Text(p.description, style: t.bodyLarge?.copyWith(height: 1.5))),
          ],
          const SizedBox(height: 14),
          _card(
            'Location',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.latitude != null && p.longitude != null) ...[
                  GestureDetector(
                    onTap: () => Contact.openMap(lat: p.latitude, lng: p.longitude),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: MapPreview(lat: p.latitude!, lng: p.longitude!, height: 180),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (p.address.isNotEmpty) Text(p.address, style: t.bodyLarge),
                Text(p.locationLabel, style: t.bodyMedium),
                const SizedBox(height: 12),
                if (p.latitude != null && p.longitude != null)
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Contact.openMap(lat: p.latitude, lng: p.longitude),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Open map'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Contact.directions(lat: p.latitude!, lng: p.longitude!),
                        icon: const Icon(Icons.directions_rounded),
                        label: const Text('Directions'),
                      ),
                    ),
                  ])
                else
                  OutlinedButton.icon(
                    onPressed: () => Contact.openMap(
                      query: [p.address, p.city, p.district, 'Sri Lanka']
                          .where((e) => e.isNotEmpty)
                          .join(', '),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Search in Google Maps'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _card(
            'Owner',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ownerRow(Icons.person_outline_rounded, p.ownerName.isEmpty ? 'Not set' : p.ownerName),
                if (p.ownerPhone.isNotEmpty) _ownerRow(Icons.phone_outlined, p.ownerPhone, phone: p.ownerPhone),
                if (p.ownerPhone2.isNotEmpty) _ownerRow(Icons.phone_outlined, p.ownerPhone2, phone: p.ownerPhone2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ownerRow(IconData icon, String text, {String? phone}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Icon(icon, size: 20, color: AppColors.g),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15, color: AppColors.txt))),
        if (phone != null) ...[
          IconButton(
            tooltip: 'SMS',
            onPressed: () => Contact.sms(phone),
            icon: const Icon(Icons.sms_outlined, color: AppColors.soft),
          ),
          IconButton(
            tooltip: 'Call',
            onPressed: () => Contact.call(phone),
            icon: const Icon(Icons.call_rounded, color: AppColors.g),
          ),
        ],
      ]),
    );
  }

  Widget _card(String title, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppColors.radius),
        border: Border.all(color: AppColors.bdr),
        boxShadow: AppColors.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _contactBar(Property p) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.bdr)),
        ),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Contact.whatsApp(p.ownerPhone, message: 'Hi, regarding your property: ${p.title}'),
              icon: const Icon(Icons.chat_rounded),
              label: const Text('WhatsApp'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => Contact.call(p.ownerPhone),
              icon: const Icon(Icons.call_rounded),
              label: const Text('Call owner'),
            ),
          ),
        ]),
      ),
    );
  }
}
