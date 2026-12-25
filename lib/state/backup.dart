import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../store/backup.dart';
import '../store/repository.dart' show StoreError;
import 'connection.dart';
import 'prefs.dart';
import 'services.dart';

/// Starts the app over on what is on the disk now, a staged restore first. main()'s.
final startOverProvider = Provider<Future<void> Function()>((ref) => throw UnimplementedError('override in main'));

/// Where the app's data is.
final supportDirProvider = Provider<Directory>((ref) => throw UnimplementedError('override in main'));

class BackupActions {
  const BackupActions(this._ref);
  final Ref _ref;

  Future<Uint8List> make(String password) async => sealBackup(
    await readForBackup(
      db: _ref.read(databaseProvider),
      secrets: _ref.read(secretsProvider),
      prefs: _ref.read(sharedPrefsProvider),
      lists: _ref.read(listFilesProvider).dir,
    ),
    password,
  );

  /// Opens [file] first: one that can't be read changes nothing. Then it turns the VPN off and starts over.
  Future<void> restore(Uint8List file, String password) async {
    await openBackup(file, password);
    if (!_ref.read(secretsProvider).persistent) throw const StoreError('The system keychain could not be opened.');
    await _ref.read(connectionProvider.notifier).off();
    await stageRestore(_ref.read(supportDirProvider), _ref.read(secretsProvider), file, password);
    await _ref.read(startOverProvider)();
  }
}

final backupProvider = Provider<BackupActions>(BackupActions.new);
