import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:drift/native.dart';
import 'package:splitroute/store/database.dart';

void main() {
  test('an upgrade from an older version whose newer columns already exist opens, and keeps its rows', () async {
    final dir = Directory.systemTemp.createTempSync('mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.db');
    var db = AppDatabase(NativeDatabase(file));
    await db.select(db.profiles).get(); // created at the current schema, with its columns
    await db.close();
    // What a development build left behind: every column present, the version still behind.
    final r = raw.sqlite3.open(file.path);
    r.execute('PRAGMA user_version = 5');
    r.dispose();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final profiles = await db.select(db.profiles).get();
    expect(profiles.single.id, 'p1');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 7);
  });
}
