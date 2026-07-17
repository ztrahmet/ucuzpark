import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';

/// Empty map images, so tests never use the network.
class FakeMapTiles implements MapTiles {
  const FakeMapTiles();

  @override
  TileProvider createProvider() => _EmptyTileProvider();
}

class _EmptyTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(TileProvider.transparentImage);
  }
}
