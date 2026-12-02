import 'package:latlong2/latlong.dart';

/// Map settings. Uses OpenStreetMap tiles (free, no API key).
///
/// NOTE: the public OSM tile server is meant for light use. Before a
/// large public launch, switch [tileUrl] to a commercial tile provider
/// (MapTiler, Stadia, Mapbox...) — only this one line needs to change.
class MapConfig {
  MapConfig._();

  static const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Must match the Android applicationId (OSM requires an identifying agent).
  static const userAgent = 'com.thanula.broker_vault';

  /// Centre of Sri Lanka, used before a location is chosen.
  static const defaultCenter = LatLng(7.8731, 80.7718);
  static const defaultZoom = 7.4;
}
