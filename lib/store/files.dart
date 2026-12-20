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
  File _sets(String id) => File(p.join(dir.path, '$id.sets'));

  String? text(String id) {
    final f = _text(id);
    return f.existsSync() ? f.readAsStringSync() : null;
  }

  Uint8List? data(String id) {
    final f = _data(id);
    return f.existsSync() ? f.readAsBytesSync() : null;
  }

  /// A custom rule's downloaded rule-sets, in the order of its addresses (one file: each is its length, 4 bytes, then its bytes).
  List<Uint8List>? sets(String id) {
    final f = _sets(id);
    if (!f.existsSync()) return null;
    final b = f.readAsBytesSync();
    final out = <Uint8List>[];
    for (var i = 0; i + 4 <= b.length;) {
      final n = ByteData.sublistView(b, i, i + 4).getUint32(0);
      i += 4;
      if (i + n > b.length) return null; // never written so (the write is whole or not at all): not this app's file
      out.add(Uint8List.sublistView(b, i, i + n));
      i += n;
    }
    return out;
  }

  Future<void> writeSets(String id, List<List<int>> sets) {
    final b = BytesBuilder(copy: false);
    for (final s in sets) {
      b
        ..add((ByteData(4)..setUint32(0, s.length)).buffer.asUint8List())
        ..add(s);
    }
    return _write(_sets(id), (f) => f.writeAsBytes(b.takeBytes()));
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

  /// Copies [from]'s files to [to] (a duplicated rule).
  Future<void> copy(String from, String to) async {
    for (final (a, b) in [(_text(from), _text(to)), (_data(from), _data(to)), (_sets(from), _sets(to))]) {
      if (a.existsSync()) await a.copy(b.path);
    }
  }

  Future<void> remove(String id) async {
    for (final f in [_text(id), _data(id), _sets(id)]) {
      if (f.existsSync()) await f.delete();
    }
  }
}
