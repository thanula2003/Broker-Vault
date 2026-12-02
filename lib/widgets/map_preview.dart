import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/map_config.dart';
import '../core/theme/app_colors.dart';

/// Small non-interactive map with a pin. Needs internet to load tiles;
/// offline it shows a plain green background (the coordinates still work).
class MapPreview extends StatelessWidget {
  const MapPreview({
    super.key,
    required this.lat,
    required this.lng,
    this.height = 160,
    this.zoom = 15.5,
  });

  final double lat;
  final double lng;
  final double height;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(lat, lng);
    return SizedBox(
      height: height,
      child: IgnorePointer(
        child: FlutterMap(
          key: ValueKey('$lat,$lng'),
          options: MapOptions(
            initialCenter: point,
            initialZoom: zoom,
            backgroundColor: AppColors.gpal,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            TileLayer(
              urlTemplate: MapConfig.tileUrl,
              userAgentPackageName: MapConfig.userAgent,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.location_on_rounded, color: AppColors.danger, size: 44),
                ),
              ],
            ),
                    const SimpleAttributionWidget(
                        source: Text('© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10)),
          ),
          ],
        ),
      ),
    );
  }
}
