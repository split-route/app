import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_version.dart';
import '../domain/release_notes.dart';
import '../domain/updates.dart';
import 'prefs.dart';
import 'services.dart';
import 'updates.dart';

/// What the found update changes, the versions skipped until now included. The update is shown without waiting for it, and also when it
/// can't be had.
final updateNotesProvider = FutureProvider<List<ReleaseNotes>>((ref) async {
  final found = ref.watch(updateProvider.select((u) => u.info?.version));
  return found == null ? const [] : fetchReleaseNotes(ref.read(fetcherProvider), current: kAppVersion, found: found);
}, retry: (n, _) => n < 3 ? const Duration(minutes: 5) : null);

/// The version that runs; null for a development build, which was not updated from anything.
final runningVersionProvider = Provider<String?>((_) => kDevelopBuild ? null : kAppVersion);

/// The notes in the app itself (`changes/`): there with no network, after an update.
final bundledNotesProvider = FutureProvider<List<ReleaseNotes>>((_) async {
  final files = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().where((f) => f.startsWith('changes/') && f.endsWith('.md'));
  return [for (final f in files) ?ReleaseNotes.parse(f.substring('changes/'.length, f.length - '.md'.length), await rootBundle.loadString(f))];
});

/// What changed since the version this person used last, for the shell to show once; empty when they have seen it. [D.seenVersion] is
/// written when they close it, so that an app started and ended out of sight does not use it up.
final whatsNewProvider = FutureProvider<List<ReleaseNotes>>((ref) async {
  final now = ref.watch(runningVersionProvider);
  if (now == null) return const [];
  final seen = ref.read(prefsProvider).get(D.seenVersion);
  if (seen.isNotEmpty && !isNewer(now, seen)) return const [];
  final all = await ref.watch(bundledNotesProvider.future);
  // Nothing noted: updated from a version that did not note it yet (a new install notes it at its end). Only this version's then.
  final notes = seen.isEmpty ? [for (final n in all) if (!isNewer(now, n.version) && !isNewer(n.version, now)) n] : notesBetween(all, after: seen, upTo: now);
  if (notes.isEmpty) await ref.read(prefsProvider.notifier).set(D.seenVersion, now);
  return notes;
});
