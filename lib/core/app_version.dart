import 'dart:io' show Platform;

/// A build made without a release version: `flutter run` and local builds. Developer details (raw errors) show only here.
const kDevelopBuild = !bool.hasEnvironment('APP_VERSION');

/// The release passes the version it is built as (`--dart-define=APP_VERSION=`); a development build says 0.12.0.
const kAppVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.12.0');

/// The sing-box version a provider is told to expect: many panels pick the configuration format from the client's User-Agent, and the
/// engine reads sing-box's own formats.
const kSingBoxVersion = '1.14.8';

/// What the app's own downloads say they are unless a subscription sets its own User-Agent. It starts the way sing-box's own client
/// apps do (`SFA/<version> (<build>; sing-box <version>)`): panels (Hiddify's among them) match the client by the start and serve the
/// sing-box JSON for it, built for the sing-box version named. Then the app's own name and version.
final defaultUserAgent = 'SFA/$kSingBoxVersion (${Platform.operatingSystem}; sing-box $kSingBoxVersion) Splitroute/$kAppVersion';
