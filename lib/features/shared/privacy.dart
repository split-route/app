import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart' show isMacOS;
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../native/native_api.dart' show NativeApi;
import '../../state/services.dart' show nativeProvider;

/// Before anything that gives access to the servers leaves the app: whether the device's owner is there. A device with no fingerprint or
/// face set up asks nothing.
Future<bool> confirmOwner(BuildContext context, WidgetRef ref) async {
  final l = AppL10n.of(context);
  try {
    return await ref.read(nativeProvider).confirmOwner(title: isMacOS ? l.ownerReason : l.ownerTitle, detail: l.ownerDetail);
  } on PlatformException catch (e) {
    if (context.mounted) showErrorToast(context, l.ownerFailed, e.message);
    return false;
  }
}

/// Copies what gives access to a server, kept out of clipboard histories.
Future<void> copySecret(BuildContext context, WidgetRef ref, String text) async {
  await ref.read(nativeProvider).copySecret(text);
  if (context.mounted) showToast(context, AppL10n.of(context).copied);
}

/// While it is there, the window is kept out of screenshots and recordings (Android): around a dialog that shows or takes a secret.
class SecureScreen extends ConsumerStatefulWidget {
  const SecureScreen({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends ConsumerState<SecureScreen> {
  /// How many are open: a dialog can open over another.
  static var _open = 0;
  late final NativeApi _native = ref.read(nativeProvider);

  @override
  void initState() {
    super.initState();
    if (_open++ == 0) unawaited(_native.secureScreen(true));
  }

  @override
  void dispose() {
    if (--_open == 0) unawaited(_native.secureScreen(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
