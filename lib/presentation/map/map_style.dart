import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// The look of the map: only water, green, roads, and the names of areas and
/// main roads. So prices are easy to see on it.
///
/// Written in the style language of MapLibre, for the layers of OpenMapTiles:
/// https://maplibre.org/maplibre-style-spec
String mapStyle(Brightness brightness) {
  final colors = brightness == .dark ? _dark : _light;

  return jsonEncode({
    'version': 8,
    'glyphs': '$_server/fonts/{fontstack}/{range}.pbf',
    'sources': {
      _source: {'type': 'vector', 'url': '$_server/planet'},
    },
    'layers': [
      {
        'id': 'land',
        'type': 'background',
        'paint': {'background-color': colors.land},
      },
      _area('green', 'landcover', colors.green, ['grass', 'wood']),
      _area('cemeteries', 'landuse', colors.green, ['cemetery']),
      _area('water', 'water', colors.water),
      _road('rails', _rails, colors.rail, minZoom: 13, width: _thin),
      _road('small roads', _small, colors.road, minZoom: 13, width: _thin),
      // The edges of all roads are below all roads, so crossings look right.
      _road(
        'medium road edges',
        _medium,
        colors.edge,
        minZoom: 12,
        width: _middle,
        edge: 1.6,
      ),
      _road(
        'large road edges',
        _large,
        colors.edge,
        minZoom: 9,
        width: _wide,
        edge: 1.8,
      ),
      _road(
        'medium roads',
        _medium,
        colors.mainRoad,
        minZoom: 12,
        width: _middle,
      ),
      _road('large roads', _large, colors.mainRoad, minZoom: 9, width: _wide),
      _names(
        'road names',
        'transportation_name',
        colors.smallText,
        colors.land,
        classes: [..._large, ..._medium],
        minZoom: 13,
        size: 11.5,
        isOnLine: true,
      ),
      _names(
        'water names',
        'water_name',
        colors.waterText,
        colors.land,
        minZoom: 9,
        size: 13,
        font: 'Noto Sans Italic',
      ),
      _names(
        'neighbourhoods',
        'place',
        colors.smallText,
        colors.land,
        classes: ['neighbourhood', 'quarter'],
        minZoom: 13,
        size: 12.5,
      ),
      _names(
        'districts',
        'place',
        colors.text,
        colors.land,
        classes: ['suburb', 'town', 'village'],
        minZoom: 10.5,
        size: 14.5,
        font: 'Noto Sans Bold',
      ),
    ],
  });
}

const _server = 'https://tiles.openfreemap.org';
const _source = 'openfreemap';

const _rails = ['rail', 'transit'];
const _small = ['minor'];
const _medium = ['secondary', 'tertiary'];
const _large = ['motorway', 'trunk', 'primary'];

// The widths of a line at the zoom levels 11, 13 and 15.
const _thin = (0.0, 0.8, 2.6);
const _middle = (0.8, 2.2, 5.5);
const _wide = (1.4, 3.6, 8.0);

typedef _MapColors = ({
  String land,
  String water,
  String green,
  String road,
  String mainRoad,
  String edge,
  String rail,
  String text,
  String smallText,
  String waterText,
});

final _MapColors _light = (
  land: _hex(AppColors.light.map),
  water: '#b9dcef',
  green: '#d3e8c8',
  road: '#ffffff',
  mainRoad: '#ffffff',
  edge: '#dedbd3',
  rail: '#cfcbc2',
  text: '#55554f',
  smallText: '#85857d',
  waterText: '#5a92b3',
);

final _MapColors _dark = (
  land: _hex(AppColors.dark.map),
  water: '#0d2a3c',
  green: '#1b2f22',
  road: '#2c2f34',
  mainRoad: '#42464d',
  edge: '#1a1c1f',
  rail: '#34373c',
  text: '#c9ccd1',
  smallText: '#878b92',
  waterText: '#4f86a5',
);

String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

Map<String, Object> _layer(String id, String type, String content) => {
  'id': id,
  'type': type,
  'source': _source,
  'source-layer': content,
};

List<Object> _isOneOf(List<String> classes) => [
  'in',
  ['get', 'class'],
  ['literal', classes],
];

Map<String, Object> _area(
  String id,
  String content,
  String color, [
  List<String>? classes,
]) => {
  ..._layer(id, 'fill', content),
  if (classes != null) 'filter': _isOneOf(classes),
  'paint': {'fill-color': color},
};

Map<String, Object> _road(
  String id,
  List<String> classes,
  String color, {
  required double minZoom,
  required (double, double, double) width,
  double edge = 0,
}) => {
  ..._layer(id, 'line', 'transportation'),
  'minzoom': minZoom,
  'filter': [
    'all',
    _isOneOf(classes),
    [
      '!=',
      ['get', 'brunnel'],
      'tunnel',
    ],
  ],
  'layout': {'line-cap': 'round', 'line-join': 'round'},
  'paint': {
    'line-color': color,
    'line-width': [
      'interpolate',
      ['exponential', 1.5],
      ['zoom'],
      ...[11, width.$1 + edge],
      ...[13, width.$2 + edge],
      ...[15, width.$3 + edge],
    ],
  },
};

Map<String, Object> _names(
  String id,
  String content,
  String color,
  String background, {
  required double minZoom,
  required double size,
  List<String>? classes,
  String font = 'Noto Sans Regular',
  bool isOnLine = false,
}) => {
  ..._layer(id, 'symbol', content),
  'minzoom': minZoom,
  if (classes != null) 'filter': _isOneOf(classes),
  'layout': {
    'text-field': [
      'coalesce',
      ['get', 'name'],
      '',
    ],
    'text-font': [font],
    'text-size': size,
    'text-max-width': 7,
    'text-padding': 14,
    if (isOnLine) 'symbol-placement': 'line',
    if (isOnLine) 'symbol-spacing': 520,
  },
  'paint': {
    'text-color': color,
    'text-halo-color': background,
    'text-halo-width': 1.6,
  },
};
