import 'dart:io';
import 'dart:math';

import 'package:sqlite3/sqlite3.dart';

// Converts latitude/longitude to slippy map X/Y tile numbers
Point<int> latLngToTile(double lat, double lon, int zoom) {
  final n = pow(2, zoom);
  final x = ((lon + 180.0) / 360.0 * n).floor();
  final latRad = lat * pi / 180.0;
  final y = ((1.0 - log(tan(latRad) + 1.0 / cos(latRad)) / pi) / 2.0 * n)
      .floor();
  return Point(x, y);
}

Future<void> main() async {
  Directory('assets').createSync(recursive: true);
  final outFile = File('assets/cambodia.mbtiles');
  if (outFile.existsSync()) outFile.deleteSync();

  final db = sqlite3.open(outFile.path);

  // Create standard MBTiles 1.3 tables
  db.execute('''
    CREATE TABLE metadata (name TEXT, value TEXT);
    CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER, tile_row INTEGER, tile_data BLOB);
    CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row);
  ''');

  db.execute(
    "INSERT INTO metadata VALUES ('name', 'Cambodia Hiking Offline');",
  );
  db.execute("INSERT INTO metadata VALUES ('format', 'png');");
  db.execute("INSERT INTO metadata VALUES ('bounds', '102.3,9.9,107.7,14.7');");

  // Trail centers: Phnom Kulen, Bokor Hill, and Phnom Penh
  final trailCenters = [
    (13.5635, 104.1012), // Phnom Kulen
    (10.6380, 104.0330), // Bokor
    (11.5564, 104.9282), // Phnom Penh
  ];

  final client = HttpClient();
  client.userAgent = 'CambodiaHikingAppMilestone2/1.0';
  final insertStmt = db.prepare(
    'INSERT OR IGNORE INTO tiles (zoom_level, tile_column, tile_row) VALUES (?, ?, ?)',
  );
  final insertFullStmt = db.prepare(
    'INSERT OR IGNORE INTO tiles (zoom_level, tile_column, tile_row, tile_data) VALUES (?, ?, ?, ?)',
  );

  int count = 0;

  for (int z = 11; z <= 14; z++) {
    for (final center in trailCenters) {
      final centerTile = latLngToTile(center.$1, center.$2, z);
      for (int dx = -2; dx <= 2; dx++) {
        for (int dy = -2; dy <= 2; dy++) {
          final x = centerTile.x + dx;
          final y = centerTile.y + dy;
          // MBTiles uses TMS Y-axis (flipped)
          final tmsY = (pow(2, z).toInt() - 1) - y;

          final url = Uri.parse('https://openstreetmap.org');

          try {
            final req = await client.getUrl(url);
            final res = await req.close();
            if (res.statusCode == 200) {
              final bytes = await res.fold<List<int>>(
                [],
                (a, b) => a..addAll(b),
              );
              insertFullStmt.execute([z, x, tmsY, bytes]);
              count++;
              stdout.write('\rSaved $count offline tiles...');
            }
          } catch (_) {}
          await Future.delayed(const Duration(milliseconds: 120));
        }
      }
    }
  }

  insertStmt.dispose();
  insertFullStmt.dispose();
  db.dispose();
  client.close();
  print('\nDone! Created assets/cambodia.mbtiles ($count tiles).');
}
