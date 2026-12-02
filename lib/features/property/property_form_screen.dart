import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/property.dart';
import '../../data/models/property_media.dart';
import '../../data/repositories/property_repository.dart';
import '../../services/media_service.dart';
import '../../state/data_changes.dart';
import '../../widgets/common.dart';
import 'package:latlong2/latlong.dart';

import '../../core/utils/formatters.dart';
import '../../services/location_service.dart';
import '../../widgets/location_feedback.dart';
import '../../widgets/map_preview.dart';
import '../../widgets/type_picker.dart';
import '../map/location_picker_screen.dart';
import 'media_viewers.dart';

/// Add (existing == null) or edit a property. Pops `true` when saved.
class PropertyFormScreen extends StatefulWidget {
  const PropertyFormScreen({
    super.key,
    required this.userUid,
    this.existing,
    this.existingMedia = const [],
  });

  final String userUid;
  final Property? existing;
  final List<PropertyMedia> existingMedia;

  @override
  State<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends State<PropertyFormScreen> {
  final _form = GlobalKey<FormState>();
  final _media = MediaService.instance;

  late final String _id = widget.existing?.id ?? const Uuid().v4();
  bool get _isEdit => widget.existing != null;

  // Text fields
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _price = TextEditingController(text: _num(widget.existing?.price));
  late final _landSize = TextEditingController(text: _num(widget.existing?.landSize));
  late final _floorArea = TextEditingController(text: _num(widget.existing?.floorAreaSqft));
  late final _bedrooms = TextEditingController(text: widget.existing?.bedrooms?.toString());
  late final _bathrooms = TextEditingController(text: widget.existing?.bathrooms?.toString());
  late final _city = TextEditingController(text: widget.existing?.city);
  late final _address = TextEditingController(text: widget.existing?.address);
  late final _ownerName = TextEditingController(text: widget.existing?.ownerName);
  late final _ownerPhone = TextEditingController(text: widget.existing?.ownerPhone);
  late final _ownerPhone2 = TextEditingController(text: widget.existing?.ownerPhone2);
  late final _description = TextEditingController(text: widget.existing?.description);

  // Choice fields
  late String _propertyType = widget.existing?.propertyType ?? 'bare_land';
  late String _listingType = widget.existing?.listingType ?? 'sale';
  late String _priceUnit = widget.existing?.priceUnit ?? 'total';
  late String _landUnit = widget.existing?.landUnit ?? 'perches';
  late String _status = widget.existing?.status ?? 'available';
  late String? _district = (widget.existing?.district.isNotEmpty ?? false) ? widget.existing!.district : null;
  late bool _negotiable = widget.existing?.negotiable ?? false;

  // Media
  late final List<PropertyMedia> _items = [...widget.existingMedia];
  final List<PropertyMedia> _addedThisSession = [];
  final List<PropertyMedia> _removedExisting = [];
  bool _busy = false;
  bool _dirty = false;

  // Map pin
  late double? _lat = widget.existing?.latitude;
  late double? _lng = widget.existing?.longitude;
  bool _locating = false;

  static String? _num(double? v) {
    if (v == null) return null;
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  }

  static double? _parseD(String s) => double.tryParse(s.replaceAll(',', '').trim());
  static int? _parseI(String s) => int.tryParse(s.trim());

  bool get _showRooms => AppConstants.showRooms(_propertyType);

  @override
  void dispose() {
    for (final c in [
      _title, _price, _landSize, _floorArea, _bedrooms, _bathrooms, _city,
      _address, _ownerName, _ownerPhone, _ownerPhone2, _description,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------------- Media ----------------

  int get _imageCount => _items.where((m) => !m.isVideo).length;
  int get _videoCount => _items.where((m) => m.isVideo).length;

  Future<void> _addMedia() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: AppColors.g),
            title: const Text('Photos from gallery'),
            onTap: () => Navigator.pop(ctx, 'gallery'),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined, color: AppColors.g),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(ctx, 'camera'),
          ),
          ListTile(
            leading: const Icon(Icons.video_library_outlined, color: AppColors.g),
            title: const Text('Video from gallery'),
            onTap: () => Navigator.pop(ctx, 'video'),
          ),
          ListTile(
            leading: const Icon(Icons.videocam_outlined, color: AppColors.g),
            title: const Text('Record a video'),
            onTap: () => Navigator.pop(ctx, 'record'),
          ),
        ]),
      ),
    );
    if (choice == null) return;

    final isVideo = choice == 'video' || choice == 'record';
    if (isVideo && _videoCount >= AppConstants.maxVideosPerProperty) {
      return _snack('Maximum ${AppConstants.maxVideosPerProperty} videos per property');
    }
    if (!isVideo && _imageCount >= AppConstants.maxImagesPerProperty) {
      return _snack('Maximum ${AppConstants.maxImagesPerProperty} photos per property');
    }

    List<XFile> files;
    try {
      switch (choice) {
        case 'gallery':
          files = await _media.pickImages();
          final room = AppConstants.maxImagesPerProperty - _imageCount;
          if (files.length > room) {
            files = files.take(room).toList();
            _snack('Only $room more photos allowed — extra ones skipped');
          }
        case 'camera':
          final f = await _media.takePhoto();
          files = f == null ? [] : [f];
        default:
          final f = await _media.pickVideo(camera: choice == 'record');
          files = f == null ? [] : [f];
      }
    } on PlatformException catch (e) {
      return _snack('Could not open ${isVideo ? 'video' : 'camera/gallery'}: ${e.message ?? e.code}');
    }
    if (files.isEmpty) return;

    setState(() => _busy = true);
    try {
      for (final f in files) {
        final m = await _media.store(
          source: f,
          propertyId: _id,
          type: isVideo ? MediaType.video : MediaType.image,
          sortOrder: _items.length,
        );
        _addedThisSession.add(m);
        _items.add(m);
      }
      _dirty = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _mediaOptions(int index) async {
    final m = _items[index];
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (!m.isVideo)
            ListTile(
              leading: const Icon(Icons.star_outline_rounded, color: AppColors.gold),
              title: const Text('Set as cover photo'),
              onTap: () => Navigator.pop(ctx, 'cover'),
            ),
          ListTile(
            leading: const Icon(Icons.visibility_outlined, color: AppColors.g),
            title: const Text('View'),
            onTap: () => Navigator.pop(ctx, 'view'),
          ),
          if (index > 0)
            ListTile(
              leading: const Icon(Icons.arrow_back_rounded, color: AppColors.g),
              title: const Text('Move left'),
              onTap: () => Navigator.pop(ctx, 'left'),
            ),
          if (index < _items.length - 1)
            ListTile(
              leading: const Icon(Icons.arrow_forward_rounded, color: AppColors.g),
              title: const Text('Move right'),
              onTap: () => Navigator.pop(ctx, 'right'),
            ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            title: const Text('Remove', style: TextStyle(color: AppColors.danger)),
            onTap: () => Navigator.pop(ctx, 'remove'),
          ),
        ]),
      ),
    );
    if (action == null || !mounted) return;

    switch (action) {
      case 'cover':
        setState(() {
          for (var i = 0; i < _items.length; i++) {
            _items[i] = _items[i].copyWith(isCover: i == index);
          }
          // Move cover to the front so it also leads the gallery.
          _items.insert(0, _items.removeAt(index));
          _dirty = true;
        });
      case 'view':
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => m.isVideo
              ? VideoPlayerScreen(relativePath: m.filePath)
              : ImageViewerScreen(images: [m]),
        ));
      case 'left':
      case 'right':
        setState(() {
          final to = action == 'left' ? index - 1 : index + 1;
          final item = _items.removeAt(index);
          _items.insert(to, item);
          _dirty = true;
        });
      case 'remove':
        setState(() {
          _items.removeAt(index);
          final before = _addedThisSession.length;
          _addedThisSession.removeWhere((e) => e.id == m.id);
          if (_addedThisSession.length < before) {
            _media.deleteFile(m.filePath); // never saved, delete right away
          } else {
            _removedExisting.add(m); // delete file only after Save
          }
          _dirty = true;
        });
    }
  }

  // ---------------- Save / discard ----------------

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      return _snack('Please fix the highlighted fields');
    }
    setState(() => _busy = true);
    final now = DateTime.now();
    final property = Property(
      id: _id,
      userUid: widget.userUid,
      title: _title.text.trim(),
      propertyType: _propertyType,
      listingType: _listingType,
      price: _parseD(_price.text),
      priceUnit: _priceUnit,
      negotiable: _negotiable,
      landSize: AppConstants.showLandSize(_propertyType) ? _parseD(_landSize.text) : null,
      landUnit: _landUnit,
      floorAreaSqft: AppConstants.showFloorArea(_propertyType) ? _parseD(_floorArea.text) : null,
      bedrooms: _showRooms ? _parseI(_bedrooms.text) : null,
      bathrooms: _showRooms ? _parseI(_bathrooms.text) : null,
      district: _district ?? '',
      city: _city.text.trim(),
      address: _address.text.trim(),
      latitude: _lat,
      longitude: _lng,
      ownerName: _ownerName.text.trim(),
      ownerPhone: _ownerPhone.text.trim(),
      ownerPhone2: _ownerPhone2.text.trim(),
      description: _description.text.trim(),
      status: _status,
      isFavorite: widget.existing?.isFavorite ?? false,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    // Ensure exactly one cover image (first image if none chosen).
    final hasCover = _items.any((m) => m.isCover && !m.isVideo);
    final firstImage = _items.indexWhere((m) => !m.isVideo);
    final media = [
      for (var i = 0; i < _items.length; i++)
        _items[i].copyWith(isCover: hasCover ? (_items[i].isCover && !_items[i].isVideo) : i == firstImage),
    ];

    try {
      await context.read<PropertyRepository>().save(property, media, removedMedia: _removedExisting);
      if (!mounted) return;
      context.read<DataChanges>().notify();
      _snack(_isEdit ? 'Property updated' : 'Property saved');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _snack('Could not save: $e');
      }
    }
  }

  Future<void> _handleBack() async {
    if (_busy) return;
    if (_dirty) {
      final discard = await confirmDialog(
        context,
        title: 'Discard changes?',
        message: 'Your unsaved changes will be lost.',
        confirmText: 'Discard',
      );
      if (!discard || !mounted) return;
    }
    // Remove files added during this session that were never saved.
    for (final m in _addedThisSession) {
      _media.deleteFile(m.filePath);
    }
    if (!_isEdit && _addedThisSession.isNotEmpty) _media.deletePropertyFolder(_id);
    if (mounted) Navigator.of(context).pop(false);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------- Type & location ----------------

  Future<void> _pickType() async {
    final t = await showPropertyTypePicker(context, _propertyType);
    if (t != null && mounted) {
      setState(() {
        _propertyType = t;
        _dirty = true;
      });
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService.current();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _dirty = true;
      });
      _snack('Location saved (accuracy about ${pos.accuracy.round()} m)');
    } on LocationException catch (e) {
      if (mounted) showLocationError(context, e);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _pickOnMap() async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initial: (_lat != null && _lng != null) ? LatLng(_lat!, _lng!) : null,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _lat = result.latitude;
        _lng = result.longitude;
        _dirty = true;
      });
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? 'Edit property' : 'Add property'),
          leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: _handleBack),
        ),
        body: AbsorbPointer(
          absorbing: _busy,
          child: Form(
            key: _form,
            onChanged: () => _dirty = true,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                _section('Photos & videos', Icons.photo_library_outlined, _mediaGrid()),
                _section('Basic info', Icons.info_outline_rounded, _basicInfo()),
                _section('Price & size', Icons.sell_outlined, _priceSize()),
                _section('Location', Icons.location_on_outlined, _location()),
                _section('Owner', Icons.person_outline_rounded, _owner()),
                _section('Description', Icons.notes_rounded, TextFormField(
                  controller: _description,
                  maxLines: 6,
                  minLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Road access, water, electricity, nearby town, deeds…',
                    alignLabelWithHint: true,
                  ),
                )),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isEdit ? 'Save changes' : 'Save property'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, IconData icon, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
          Row(children: [
            Icon(icon, color: AppColors.g, size: 20),
            const SizedBox(width: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
          ]),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _gap() => const SizedBox(height: 12);

  Widget _mediaGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8,
          ),
          itemCount: _items.length + 1,
          itemBuilder: (_, i) {
            if (i == _items.length) {
              return InkWell(
                onTap: _busy ? null : _addMedia,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.gpal,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gmid),
                  ),
                  child: _busy
                      ? const Center(child: CircularProgressIndicator(color: AppColors.g))
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: AppColors.g),
                            SizedBox(height: 4),
                            Text('Add', style: TextStyle(color: AppColors.g, fontWeight: FontWeight.w600)),
                          ],
                        ),
                ),
              );
            }
            final m = _items[i];
            final isCover = m.isCover || (!_items.any((e) => e.isCover) && i == _items.indexWhere((e) => !e.isVideo));
            return GestureDetector(
              onTap: () => _mediaOptions(i),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(fit: StackFit.expand, children: [
                  m.isVideo ? const VideoTile(small: true) : LocalImage(relativePath: m.filePath, cacheWidth: 300),
                  if (isCover && !m.isVideo)
                    const Positioned(
                      left: 6, top: 6,
                      child: Pill(text: 'COVER', bg: AppColors.gold, fg: Colors.white),
                    ),
                ]),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          '$_imageCount/${AppConstants.maxImagesPerProperty} photos · $_videoCount/${AppConstants.maxVideosPerProperty} videos · tap an item for options',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _chips(Map<String, String> options, String value, ValueChanged<String> onChanged) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final e in options.entries)
        ChoiceChip(
          label: Text(e.value),
          selected: value == e.key,
          showCheckmark: false,
          onSelected: (_) => setState(() {
            onChanged(e.key);
            _dirty = true;
          }),
        ),
    ]);
  }

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(s, style: const TextStyle(color: AppColors.soft, fontWeight: FontWeight.w600, fontSize: 13)),
      );

  Widget _basicInfo() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextFormField(
        controller: _title,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Title *', hintText: 'e.g. 20P bare land near Kurunegala town'),
        validator: (v) => (v == null || v.trim().length < 3) ? 'Enter a title (min 3 characters)' : null,
      ),
      _gap(),
      _label('Listing type'),
      _chips(AppConstants.listingTypes, _listingType, (v) => _listingType = v),
      _gap(),
      InkWell(
        onTap: _pickType,
        borderRadius: BorderRadius.circular(AppColors.radius),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Property type *',
            suffixIcon: Icon(Icons.arrow_drop_down_rounded, color: AppColors.g),
          ),
          child: Text(
            Fmt.type(_propertyType),
            style: const TextStyle(color: AppColors.txt, fontSize: 16),
          ),
        ),
      ),
      _gap(),
      _label('Status'),
      _chips(AppConstants.statuses, _status, (v) => _status = v),
    ]);
  }

  Widget _priceSize() {
    const numeric = TextInputType.numberWithOptions(decimal: true);
    final numFormat = [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: _price,
            keyboardType: numeric,
            inputFormatters: numFormat,
            decoration: const InputDecoration(labelText: 'Price (Rs.)', prefixText: 'Rs. '),
            validator: (v) => (v != null && v.trim().isNotEmpty && _parseD(v) == null) ? 'Invalid number' : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            initialValue: _priceUnit,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Unit'),
            items: [
              for (final e in AppConstants.priceUnits.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _priceUnit = v ?? 'total'),
          ),
        ),
      ]),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: _negotiable,
        activeThumbColor: AppColors.g,
        title: const Text('Price negotiable'),
        onChanged: (v) => setState(() {
          _negotiable = v;
          _dirty = true;
        }),
      ),
      if (AppConstants.showLandSize(_propertyType))
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: _landSize,
              keyboardType: numeric,
              inputFormatters: numFormat,
              decoration: const InputDecoration(labelText: 'Land size'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              initialValue: _landUnit,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Unit'),
              items: [
                for (final e in AppConstants.landUnits.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _landUnit = v ?? 'perches'),
            ),
          ),
        ]),
      if (AppConstants.showFloorArea(_propertyType)) ...[
        _gap(),
        TextFormField(
          controller: _floorArea,
          keyboardType: numeric,
          inputFormatters: numFormat,
          decoration: const InputDecoration(labelText: 'Floor area (sqft)'),
        ),
      ],
      if (_showRooms) ...[
        _gap(),
        Row(children: [
          Expanded(
            child: TextFormField(
              controller: _bedrooms,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Bedrooms'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              controller: _bathrooms,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Bathrooms'),
            ),
          ),
        ]),
      ],
    ]);
  }

  Widget _location() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButtonFormField<String>(
        initialValue: _district,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'District'),
        items: [
          for (final d in AppConstants.districts) DropdownMenuItem(value: d, child: Text(d)),
        ],
        onChanged: (v) => setState(() => _district = v),
      ),
      _gap(),
      TextFormField(
        controller: _city,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'City / town', hintText: 'e.g. Kurunegala'),
      ),
      _gap(),
      TextFormField(
        controller: _address,
        textCapitalization: TextCapitalization.words,
        maxLines: 2,
        minLines: 1,
        decoration: const InputDecoration(labelText: 'Address / directions'),
      ),
      const SizedBox(height: 18),
      _mapLocation(),
    ]);
  }

  Widget _mapLocation() {
    final has = _lat != null && _lng != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label('Map location'),
      if (has) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: MapPreview(lat: _lat!, lng: _lng!, height: 170),
        ),
        const SizedBox(height: 8),
        Text(
          '${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ] else
        Text(
          'No pin yet. Add one so you can open the exact spot later.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _locating ? null : _useCurrentLocation,
            icon: _locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.g),
                  )
                : const Icon(Icons.my_location_rounded),
            label: const Text('My location'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: _pickOnMap,
            icon: const Icon(Icons.map_outlined),
            label: Text(has ? 'Adjust pin' : 'Pick on map'),
          ),
        ),
      ]),
      if (has)
        TextButton.icon(
          onPressed: () => setState(() {
            _lat = null;
            _lng = null;
            _dirty = true;
          }),
          icon: const Icon(Icons.location_off_outlined, size: 18, color: AppColors.danger),
          label: const Text('Remove pin', style: TextStyle(color: AppColors.danger)),
        ),
    ]);
  }

  Widget _owner() {
    String? phoneValidator(String? v, {bool required = false}) {
      final s = (v ?? '').replaceAll(RegExp(r'[^\d+]'), '');
      if (s.isEmpty) return required ? 'Enter the owner phone number' : null;
      if (s.length < 9 || s.length > 15) return 'Enter a valid phone number';
      return null;
    }

    return Column(children: [
      TextFormField(
        controller: _ownerName,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Owner name', prefixIcon: Icon(Icons.person_outline_rounded)),
      ),
      _gap(),
      TextFormField(
        controller: _ownerPhone,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          labelText: 'Owner phone *',
          hintText: '07X XXX XXXX',
          prefixIcon: Icon(Icons.phone_outlined),
        ),
        validator: (v) => phoneValidator(v, required: true),
      ),
      _gap(),
      TextFormField(
        controller: _ownerPhone2,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Second phone (optional)', prefixIcon: Icon(Icons.phone_outlined)),
        validator: phoneValidator,
      ),
    ]);
  }
}
