
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:maplibre/maplibre.dart';

class OfflineMapService {
  static const String assetPath =
      'assets/offline/maps/kerala.pmtiles';

  static Future<String> _copyFonts(
    Directory directory,
  ) async {
    final fontDirectory = Directory(
      '${directory.path}/fonts/Noto Sans Regular',
    );

    await fontDirectory.create(recursive: true);

    final manifest =
        await AssetManifest.loadFromAssetBundle(rootBundle);

    const assetDirectory =
        'assets/offline/fonts/Noto Sans Regular/';

    final fontAssets = manifest
        .listAssets()
        .where((asset) => asset.startsWith(assetDirectory))
        .toList();

    if (fontAssets.isEmpty) {
      throw Exception('Noto Sans font assets were not found.');
    }

    for (final asset in fontAssets) {
      final relativePath =
          asset.substring(assetDirectory.length);

      final destination = File(
        '${fontDirectory.path}/$relativePath',
      );

      await destination.parent.create(recursive: true);

      final data = await rootBundle.load(asset);

      await destination.writeAsBytes(
        data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        ),
        flush: true,
      );
    }

    return fontDirectory.parent.path;
  }

  static Future<MapStyle> loadKeralaStyle() async {
    final directory =
        await getApplicationSupportDirectory();

    final archiveFile = File(
      '${directory.path}/kerala.pmtiles',
    );

    if (!await archiveFile.exists()) {
      final data = await rootBundle.load(assetPath);

      await archiveFile.parent.create(recursive: true);

      await archiveFile.writeAsBytes(
        data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        ),
        flush: true,
      );
    }

    final fontsPath = await _copyFonts(directory);

    final archiveUrl =
        'pmtiles://file://${archiveFile.path}';

    final styleJson = {
      'version': 8,

      'glyphs':
          'file://$fontsPath/{fontstack}/{range}.pbf',

      'sources': {
        'kerala': {
          'type': 'vector',
          'url': archiveUrl,
          'maxzoom': 15,
        },
      },

      'layers': [

        // BACKGROUND
        {
          'id': 'background',
          'type': 'background',
          'paint': {
            'background-color': '#dce8df',
          },
        },

        // EARTH
        {
          'id': 'earth',
          'type': 'fill',
          'source': 'kerala',
          'source-layer': 'earth',
          'paint': {
            'fill-color': '#e8e5dc',
          },
        },

        // LAND COVER
        {
          'id': 'landcover',
          'type': 'fill',
          'source': 'kerala',
          'source-layer': 'landcover',
          'paint': {
            'fill-color': '#dce8d3',
          },
        },

        // LAND USE
        {
          'id': 'landuse',
          'type': 'fill',
          'source': 'kerala',
          'source-layer': 'landuse',
          'paint': {
            'fill-color': '#e7e2d5',
            'fill-opacity': 0.8,
          },
        },

        // WATER BODIES
        {
          'id': 'water-fill',
          'type': 'fill',
          'source': 'kerala',
          'source-layer': 'water',
          'paint': {
            'fill-color': '#a9d6e5',
          },
        },

        // RIVERS AND WATER LINES
        {
          'id': 'water-lines',
          'type': 'line',
          'source': 'kerala',
          'source-layer': 'water',
          'paint': {
            'line-color': '#91c9df',
            'line-width': [
              'interpolate',
              ['linear'],
              ['zoom'],
              5, 0.5,
              10, 1.5,
              15, 3,
            ],
          },
        },

        // ROAD CASING
        {
          'id': 'road-casing',
          'type': 'line',
          'source': 'kerala',
          'source-layer': 'roads',
          'paint': {
            'line-color': '#c8bda9',
            'line-width': [
              'interpolate',
              ['linear'],
              ['zoom'],
              5, 1,
              10, 3,
              15, 9,
            ],
          },
        },

        // ROADS
        {
          'id': 'roads',
          'type': 'line',
          'source': 'kerala',
          'source-layer': 'roads',
          'paint': {
            'line-color': '#ffffff',
            'line-width': [
              'interpolate',
              ['linear'],
              ['zoom'],
              5, 0.5,
              10, 1.8,
              15, 5,
            ],
          },
        },

        // BUILDINGS
        {
          'id': 'buildings',
          'type': 'fill',
          'source': 'kerala',
          'source-layer': 'buildings',
          'minzoom': 11,
          'paint': {
            'fill-color': '#c9c2b7',
            'fill-outline-color': '#b8afa2',
            'fill-opacity': 0.85,
          },
        },

        // ADMINISTRATIVE BOUNDARIES
        {
          'id': 'boundaries',
          'type': 'line',
          'source': 'kerala',
          'source-layer': 'boundaries',
          'paint': {
            'line-color': '#b4a99a',
            'line-width': 0.8,
            'line-opacity': 0.65,
          },
        },

        // ROAD NAMES
        {
          'id': 'road-labels',
          'type': 'symbol',
          'source': 'kerala',
          'source-layer': 'roads',
          'layout': {
            'symbol-placement': 'line',
            'text-field': [
              'coalesce',
              ['get', 'name:en'],
              ['get', 'name'],
            ],
            'text-font': ['Noto Sans Regular'],
            'text-size': 10,
            'text-max-angle': 45,
          },
          'paint': {
            'text-color': '#665f55',
            'text-halo-color': '#ffffff',
            'text-halo-width': 1.2,
          },
        },

        // PLACE LABELS
        {
          'id': 'place-labels',
          'type': 'symbol',
          'source': 'kerala',
          'source-layer': 'places',
          'layout': {
            'text-field': [
              'coalesce',
              ['get', 'name:en'],
              ['get', 'name'],
            ],
            'text-font': ['Noto Sans Regular'],
            'text-size': [
              'interpolate',
              ['linear'],
              ['zoom'],
              5, 10,
              10, 13,
              15, 16,
            ],
            'text-allow-overlap': false,
          },
          'paint': {
            'text-color': '#263238',
            'text-halo-color': '#ffffff',
            'text-halo-width': 1.5,
          },
        },

        // POINTS OF INTEREST
        {
          'id': 'poi-labels',
          'type': 'symbol',
          'source': 'kerala',
          'source-layer': 'pois',
          'minzoom': 10,
          'layout': {
            'text-field': [
              'coalesce',
              ['get', 'name:en'],
              ['get', 'name'],
            ],
            'text-font': ['Noto Sans Regular'],
            'text-size': 10,
            'text-optional': true,
          },
          'paint': {
            'text-color': '#725b39',
            'text-halo-color': '#ffffff',
            'text-halo-width': 1,
          },
        },
      ],
    };

    return MapStyle.json(jsonEncode(styleJson));
  }
}
