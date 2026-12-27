import 'dart:convert';
import 'dart:io';

import '../store/repository.dart' show StoreError;

const _maxBytes = 8 << 20;
final _extension = RegExp(r'\.[^.]*$');

String fileNameOf(String path) => path.split(RegExp(r'[\\/]')).last;

/// The name a server gets from its file.
String serverNameOf(String path) => fileNameOf(path).replaceFirst(_extension, '');

/// An OpenVPN profile, by its name or, for a `.conf` (WireGuard's extension, and OpenVPN's on Linux), by what is in it.
bool isOpenVpnFile(String path, String text) =>
    path.toLowerCase().endsWith('.ovpn') ||
    (RegExp(r'^\s*remote\s+\S', multiLine: true).hasMatch(text) && !RegExp(r'^\s*\[Interface\]', multiLine: true, caseSensitive: false).hasMatch(text));

Future<String> readServerFile(String path) async {
  final f = File(path);
  if (await f.length() > _maxBytes) throw const StoreError('The file is larger than 8 MB.');
  return utf8.decode(await f.readAsBytes(), allowMalformed: true);
}
