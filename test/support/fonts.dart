import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's own fonts and icons: without them a test draws boxes, and its text is shorter than Vazirmatn, which hides what does not fit.
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> load(String family, Future<ByteData> bytes) => (FontLoader(family)..addFont(bytes)).load();
  await load('Inter', rootBundle.load('assets/fonts/Inter.ttf'));
  await load('Vazirmatn', rootBundle.load('assets/fonts/Vazirmatn-NL.ttf'));
  await load('packages/lucide_icons_flutter/Lucide', rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'));
  // A Mac's own, for addresses and times; elsewhere they stay boxes.
  final menlo = File('/System/Library/Fonts/Menlo.ttc');
  if (menlo.existsSync()) await load('Menlo', menlo.readAsBytes().then(ByteData.sublistView));
}
