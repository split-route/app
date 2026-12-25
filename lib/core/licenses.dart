import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Where the source is, and what a work based on it must link to (see NOTICE).
const kSourceUrl = 'https://github.com/split-route';

/// The name the app's own notice and license are under.
const kOwnPackage = 'Split Route';

/// Adds to Flutter's licenses, which are of the Dart packages only: the app's own notice and license, the fonts, and what the core is built with
/// (scripts/gen_licenses.sh).
void registerLicenses() => LicenseRegistry.addLicense(() async* {
  for (final (name, file) in const [(kOwnPackage, 'NOTICE'), (kOwnPackage, 'LICENSE'), ('Inter', 'assets/fonts/OFL-Inter.txt'), ('Vazirmatn', 'assets/fonts/OFL-Vazirmatn.txt')]) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(file, cache: false));
  }
  for (final part in (await rootBundle.loadString('assets/licenses/core.txt', cache: false)).split('\n${'-' * 80}\n')) {
    final end = part.indexOf('\n');
    yield LicenseEntryWithLineBreaks([part.substring(0, end)], part.substring(end).trim());
  }
});
