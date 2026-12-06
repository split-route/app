import 'dart:io';

/// Which system the app runs on, read once. Use these instead of `Platform.isX`, so the checks read the same everywhere and one
/// place says what a group means. What depends on the screen (size, orientation) is on `BuildContext` (`responsive.dart`).
final bool isAndroid = Platform.isAndroid;
final bool isIOS = Platform.isIOS;
final bool isMacOS = Platform.isMacOS;
final bool isWindows = Platform.isWindows;
final bool isLinux = Platform.isLinux;

/// A computer's window (macOS, Windows, Linux): a title bar to drag, a menu bar item, a service the person installs.
final bool isDesktop = isMacOS || isWindows || isLinux;

/// A phone or tablet. On Android the tunnel is the app's own `VpnService`: no service to install, no kill switch the app controls
/// (the system's "Block connections without VPN" does it), no launch at login or quit question.
final bool isMobile = isAndroid || isIOS;

/// Apple's systems: the macOS service and menu bar, the iOS packet tunnel.
final bool isApple = isMacOS || isIOS;
