import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// The downloaded and imported text of a rule, and an imported rule-set's bytes. A list can hold hundreds of thousands of lines, so
/// they are files, not rows. The service never reads these: the app reads one to put it in a snapshot.
class ListFiles {
  ListFiles(this.dir);
  final Directory dir;

  File _text(String id) => File(p.join(dir.path, '$id.txt'));
  File _data(String id) => File(p.join(dir.path, '$id.srs'));

  String? text(String id) {
    final f = _text(id);
    return f.existsSync() ? f.readAsStringSync() : null;
  }

  Uint8List? data(String id) {
    final f = _data(id);
    return f.existsSync() ? f.readAsBytesSync() : null;
  }

  /// Written to a temp file and renamed: a crash leaves the old text or the new, never half of one.
  Future<void> writeText(String id, String text) => _write(_text(id), (f) => f.writeAsString(text));
  Future<void> writeData(String id, List<int> data) => _write(_data(id), (f) => f.writeAsBytes(data));

  Future<void> _write(File f, Future<void> Function(File) w) async {
    await dir.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await w(tmp);
    await tmp.rename(f.path);
  }

  Future<void> remove(String id) async {
    for (final f in [_text(id), _data(id)]) {
      if (f.existsSync()) await f.delete();
    }
  }
}
