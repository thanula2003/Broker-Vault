import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/map_config.dart';
import '../../core/theme/app_colors.dart';
import '../../services/location_service.dart';
import '../../widgets/location_feedback.dart';
import '../../l10n/l10n_ext.dart';

/// Full-screen map: drag the map so the fixed red pin sits on the property,
/// then tap "Confirm location". Pops with the chosen [LatLng].
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  /// Existing pin to start from (null = whole of Sri Lanka).
  final LatLng? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  late final ValueNotifier<LatLng> _center =
      ValueNotifier(widget.initial ?? MapConfig.defaultCenter);
  bool _locating = false;

  @override
  void dispose() {
    _center.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _goToMyLocation() async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService.current();
      final target = LatLng(pos.latitude, pos.longitude);
      _map.move(target, 17);
      _center.value = target; // programmatic moves don't report as gestures
    } on LocationException catch (e) {
      if (mounted) showLocationError(context, e);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.pickLocation)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _center.value,
                    initialZoom: widget.initial != null ? 17 : MapConfig.defaultZoom,
                    minZoom: 5,
                    maxZoom: 19,
                    backgroundColor: AppColors.gpal,
                    onPositionChanged: (camera, hasGesture) {
                      if (hasGesture) _center.value = camera.center;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: MapConfig.tileUrl,
                      userAgentPackageName: MapConfig.userAgent,
                    ),
                    const SimpleAttributionWidget(
                      source: Text('© OpenStreetMap contributors',
                          style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
                // Fixed pin: its tip sits exactly on the map centre.
                const IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 44),
                      child: Icon(Icons.location_on_rounded, size: 44, color: AppColors.danger),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppColors.radius),
                      boxShadow: AppColors.shadow,
                    ),
                    child: Row(children: [
                      const Icon(Icons.open_with_rounded, size: 18, color: AppColors.g),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.dragMap,
                          style: const TextStyle(color: AppColors.soft, fontSize: 13),
                        ),
                      ),
                    ]),
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 28,
                  child: FloatingActionButton.small(
                    heroTag: 'my_location',
                    onPressed: _locating ? null : _goToMyLocation,
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.g,
                    child: _locating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.g),
                          )
                        : const Icon(Icons.my_location_rounded),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.bdr)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: ValueListenableBuilder<LatLng>(
                  valueListenable: _center,
                  builder: (context, c, _) {
                    final untouched = widget.initial == null && c == MapConfig.defaultCenter;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.place_outlined, size: 18, color: AppColors.g),
                          const SizedBox(width: 6),
                          Text(
                            untouched
                                ? l.moveMapHint
                                : '${c.latitude.toStringAsFixed(6)}, ${c.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(
                                color: AppColors.soft, fontWeight: FontWeight.w600),
                          ),
                        ]),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: untouched ? null : () => Navigator.pop(context, c),
                            icon: const Icon(Icons.check_rounded),
                            label: Text(l.confirmLocation),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
