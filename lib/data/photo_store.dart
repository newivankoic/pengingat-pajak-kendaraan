import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Menyalin foto STNK ke folder dokumen aplikasi. Yang disimpan di data
/// kendaraan hanya path relatif, misalnya `stnk/<id>_<timestamp>.jpg`.
class PhotoStore {
  late final String _docsPath;

  Future<void> init() async {
    _docsPath = (await getApplicationDocumentsDirectory()).path;
  }

  Future<String> save(String vehicleId, XFile picked) async {
    final dir = Directory('$_docsPath/stnk');
    if (!dir.existsSync()) await dir.create(recursive: true);
    final rel = 'stnk/${vehicleId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy('$_docsPath/$rel');
    return rel;
  }

  File resolve(String relativePath) => File('$_docsPath/$relativePath');

  Future<void> delete(String? relativePath) async {
    if (relativePath == null) return;
    final f = resolve(relativePath);
    if (f.existsSync()) await f.delete();
  }
}
