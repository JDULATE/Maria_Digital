import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;

/// Paquetes de mapa offline (.pmtiles) instalados en el teléfono.
///
/// El mapa es opcional: ningún paquete viene dentro de la app. Se instalan
/// fuera de un viaje y MapLibre los lee de disco; nunca se piden teselas a
/// Internet. El taxímetro funciona igual sin ningún paquete.
class MapPackStore {
  final Directory root; // .../maps
  MapPackStore(this.root);

  Directory get _packs => Directory(p.join(root.path, 'packs'));
  Directory get _glyphs => Directory(p.join(root.path, 'glyphs'));

  /// Paquetes instalados, ordenados por nombre.
  Future<List<File>> installed() async {
    if (!await _packs.exists()) return [];
    final files = await _packs
        .list()
        .where((e) => e is File && e.path.endsWith('.pmtiles'))
        .cast<File>()
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  Future<File> installFrom(File source) async {
    await _packs.create(recursive: true);
    final dest = File(p.join(_packs.path, p.basename(source.path)));
    return source.copy(dest.path);
  }

  Future<void> remove(File pack) async {
    if (await pack.exists()) await pack.delete();
  }

  /// Devuelve el estilo listo para MapLibre apuntando al paquete [pack], o
  /// null si el archivo no existe o no parece un PMTiles válido.
  Future<String?> styleFor(File pack) async {
    if (!await pack.exists() || !await isValidPack(pack)) return null;
    await _copyGlyphs();
    var style = await rootBundle.loadString('assets/map/style.json');
    style = style
        .replaceAll('__MAPFILE__', 'file://${pack.path}')
        .replaceAll('__GLYPHS__', 'file://${_glyphs.path}');
    return style;
  }

  /// Un PMTiles v3 empieza con "PMTiles" y el byte de versión 3.
  static Future<bool> isValidPack(File f) async {
    try {
      final raf = await f.open();
      final h = await raf.read(8);
      await raf.close();
      return h.length == 8 &&
          String.fromCharCodes(h.sublist(0, 7)) == 'PMTiles' &&
          h[7] == 3;
    } catch (_) {
      return false;
    }
  }

  Future<void> _copyGlyphs() async {
    final dir = Directory(p.join(_glyphs.path, 'Noto Sans Regular'));
    final f = File(p.join(dir.path, '0-255.pbf'));
    if (await f.exists()) return;
    await dir.create(recursive: true);
    final data =
        await rootBundle.load('assets/map/glyphs/Noto Sans Regular/0-255.pbf');
    await f.writeAsBytes(data.buffer.asUint8List(), flush: true);
  }
}
