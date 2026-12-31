import 'package:flutter_map/flutter_map.dart';

/// The map images of OpenStreetMap, used as its tile usage policy asks:
/// https://operations.osmfoundation.org/policies/tiles/
class MapTiles {
  const MapTiles({this._cache});

  static const urlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const maxZoom = 19.0;
  static final Uri copyrightPage = Uri.https(
    'www.openstreetmap.org',
    'copyright',
  );

  static const _userAgent = 'UcuzPark (io.github.ztrahmet.ucuzpark)';
  static const int _maxCacheSizeInBytes = 100 * 1000 * 1000;

  /// Where to keep tiles. The default is a folder that the phone may empty.
  final MapCachingProvider? _cache;

  /// Creates a provider for one map. It loads visible tiles only, and keeps
  /// them for as long as the server allows.
  TileProvider createProvider() {
    return NetworkTileProvider(
      headers: {'User-Agent': _userAgent},
      // Without internet, the car parks are still shown on an empty map.
      silenceExceptions: true,
      cachingProvider:
          _cache ??
          BuiltInMapCachingProvider.getOrCreateInstance(
            maxCacheSize: _maxCacheSizeInBytes,
          ),
    );
  }
}
