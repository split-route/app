# Split Route app

The cross-platform Flutter app for [Split Route](https://github.com/split-route). Desktop first (macOS, Windows, Linux). The macOS
Swift app in `split-route/macos` is the reference for look and behavior.

The app owns the data (a Drift database, the preferences, the secrets) and builds a snapshot of what the network layer should run;
the privileged service (`splitrouted`, from [`split-route/core`](https://github.com/split-route/core)) runs it. They talk gRPC over a
local socket whose peer the kernel authenticates. The service keeps nothing: it needs the snapshot after every change and again
when it restarts.

## Run

```sh
flutter pub get
flutter gen-l10n          # after editing lib/l10n/*.arb
dart run build_runner build --delete-conflicting-outputs   # after editing lib/store/database.dart
./scripts/gen_wire.sh     # after the proto in core changes (needs a core checkout, CORE_DIR, default ../core)
flutter run -d macos      # or windows, linux
flutter test              # unit, state, contract and page tests
flutter analyze
```

The service the app talks to is `splitroute-next`, kept apart from the Swift app's `splitroute` (socket, state directory, firewall
anchor) until the release that replaces it. Install it from Settings > Advanced, or run `splitrouted watch` as root. To develop
without root and without sing-box, run core's `devservice` (`go run ./cmd/devservice -socket /var/run/splitroute-next.sock`): the
real API, validation and parsers with a simulated engine.

`test/integration/contract_test.dart` runs the app's snapshot builder, sync and parsers against core's real `devservice` (needs Go
and a core checkout; skipped otherwise). `./scripts/package_macos.sh` builds the app with the service program inside it (untested
in CI).

`SHOTS=<dir> flutter test test/pages_test.dart --update-goldens` writes a PNG of every page and state to `<dir>`.

## Layout

| Path | What |
|------|------|
| `lib/core/theme/` | Palette (`AppColors`, the macOS app's tones), type scale (Inter, variable `wght` axis), `ThemeData` |
| `lib/core/widgets/` | Shared pieces: `Panel`, `AppSwitch`, `AppButton`, `RoundButton`, `SelectMenu`, `SegmentTabs`, `PageScaffold`, dialogs |
| `lib/features/<page>/` | `home`, `servers`, `routing`, `statistics`, `settings` (general, advanced, about), `shell` (sidebar and page switch) |
| `lib/state/` | Riverpod: `services.dart` (database, service, sync), `app_state.dart` (connection, servers, rules, traffic, latency, statistics), `smart_select.dart`, `automation.dart`, `prefs.dart` (preferences, and `D`: what the person wants the service to run) |
| `lib/domain/` | Pure logic with tests: `snapshot_builder.dart`, `sync.dart` (the push rules), `subscription_sync.dart`, `releases.dart`, `smart_select.dart`, `smart_lists.dart`, `server_form.dart` (the server editor's fields, a port of the Swift `ServerForm`), `resolver_address.dart`, `names.dart` (names are counted in UTF-8 bytes, as the service does), `automation.dart`, `stats.dart`, `updates.dart` |
| `lib/store/` | Drift schema and `Repository` (the one place data rules live), `ListFiles`, `Secrets`, `legacy_import.dart` (brings the Swift app's data over; never changes it) |
| `lib/link/` | `DaemonLink` (gRPC over the local socket), `ServiceInstaller` |
| `lib/native/` | `NativeApi`: the menu bar item, launch at login, notifications, sleep and wake, a change of network, the quit question. macOS is `macos/Runner/AppDelegate.swift` over one method channel (no plugins); elsewhere a no-op |
| `lib/wire/` | Generated Dart from core's proto. Never hand-edited |
| `lib/net/` | `Fetcher`: https only, size-capped, errors that never repeat a subscription address |
| `lib/l10n/` | `app_en.arb` (template) and `app_fa.arb`; generated `app_localizations*.dart` is committed |
| `lib/models/` | Plain UI models. The state layer fills them |

## Rules

- Every user-facing string is in the ARB files. No literals in widgets (`l10n` keys, `AppL10n.of(context)`).
- Colors come from `context.c` (`AppColors`), never raw values. Radii and spacing from `Radii` and `Space`.
- Persian (RTL) must keep working: use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`.
- Repeating motion only while it is visible and respects reduced motion.
- Secrets (credentials, subscription addresses) never go in `shared_preferences`.
- Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart` (deprecated in this Flutter).

## Fonts

Inter (SIL OFL, `assets/fonts/OFL-Inter.txt`), the same file the macOS app ships. It has no Arabic glyphs, so Persian
falls back to the system font; bundle Vazirmatn (OFL) if you want it identical on every machine.

## Installing over the Swift app

`./scripts/install_macos.sh` builds the app and the service program, signs both with the Swift app's identity ("Splitroute Signing"),
quits the old app, removes the old service (its kill switch rules first), replaces `/Applications/Splitroute.app` and installs the
new service (`splitroute-next`). On first start the app offers to bring the Swift app's servers, subscriptions, rules, sign-ins and
settings over (also under Settings > About). `DRY=1` builds and signs only.

## Not done

- App updates install in place: needs a release that publishes `Splitroute_<version>_macos.zip` (there is none yet).
- Windows and Linux: no native side, no peer authentication on Windows, the Linux socket policy allows only root.
- Drag and drop of a file onto the import tabs (no plugin that builds with this Flutter).
