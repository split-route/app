# Split Route app

The cross-platform Flutter app for [Split Route](https://github.com/split-route). Desktop first (macOS, Windows, Linux).
[`DESIGN.md`](DESIGN.md) is the reference for how it looks; the macOS Swift app in `split-route/macos` is where its behavior comes from.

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
| `lib/core/theme/` | Tokens (`tokens.dart`), palette (`AppColors`), type scale (`AppType`: Inter, variable `wght` axis, in two densities), `ThemeData` |
| `lib/core/widgets/` | The design system's widgets, each prefixed `Spr` (Split Route): `SprPanel`, `SprSwitch`, `SprButton`, `SprRoundButton`, `SprCard`, `SprRow`, `SprPill`, `SprTextField`, `SprSelect`, `SprSegmentTabs`, `SprPageScaffold`, `SprDialog`, ... |
| `lib/features/<page>/` | `home`, `servers`, `routing`, `statistics`, `settings` (general, advanced, about), `shell` (sidebar and page switch), `upgrade` (the page shown while data is upgraded) |
| `lib/state/` | Riverpod: `services.dart` (database, service, sync), `app_state.dart` (connection, servers, rules, traffic, latency, statistics), `smart_select.dart`, `automation.dart`, `prefs.dart` (preferences, and `D`: what the person wants the service to run) |
| `lib/domain/` | Pure logic with tests: `snapshot_builder.dart`, `sync.dart` (the push rules), `subscription_sync.dart`, `releases.dart`, `smart_select.dart`, `smart_lists.dart`, `server_form.dart` (the server editor's fields, a port of the Swift `ServerForm`), `resolver_address.dart`, `names.dart` (names are counted in UTF-8 bytes, as the service does), `automation.dart`, `stats.dart`, `updates.dart` |
| `lib/store/` | Drift schema and `Repository` (the one place data rules live), `AppUpgrader` (the schema migration and one-time data upgrades at start), `ListFiles`, `Secrets`, `legacy_import.dart` (brings the Swift app's data over; never changes it) |
| `lib/link/` | `DaemonLink` (gRPC over the local socket), `ServiceInstaller` |
| `lib/native/` | `NativeApi`: the menu bar item, launch at login, notifications, sleep and wake, a change of network, the quit question. macOS is `macos/Runner/AppDelegate.swift` over one method channel (no plugins); elsewhere a no-op |
| `lib/wire/` | Generated Dart from core's proto. Never hand-edited |
| `lib/net/` | `Fetcher`: https only, size-capped, errors that never repeat a subscription address |
| `lib/l10n/` | `app_en.arb` (template) and `app_fa.arb`; generated `app_localizations*.dart` is committed |
| `lib/models/` | Plain UI models. The state layer fills them |

## Rules

- Every user-facing string is in the ARB files. No literals in widgets (`l10n` keys, `AppL10n.of(context)`).
- The look follows [`DESIGN.md`](DESIGN.md): colors from `context.c` (`AppColors`), text styles from `context.t` (`AppType`), radii, spacing, icon
  sizes and durations from `Radii`, `Space`, `IconSize` and `Motion`, never raw values. `test/core/design_tokens_test.dart` counts what is
  left of those, per file, and the counts only go down.
- Persian (RTL) must keep working: use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`.
- Repeating motion only while it is visible and respects reduced motion.
- Secrets (credentials, subscription addresses) never go in `shared_preferences`.
- Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart` (deprecated in this Flutter).
- A widget of the design system (`lib/core/widgets/`) is named `Spr<Name>`: it never clashes with Flutter's own (`SprCard`, not
  `Chip2`), and it reads as ours at the call site. Feature widgets are named for what they show (`ServerRow`), without the prefix.
- Generated code (`*.g.dart`, `lib/l10n/app_localizations*.dart`, `lib/wire/`) is never edited and not linted; run its generator.

## Adding rules

- Every place that adds sites, addresses or apps to a rule uses the same dialog (`lib/features/routing/add_to_rule.dart`): the Rules page types them (`showAddSites`), Live connections and Statistics bring theirs (`showAddToRule`). A rule that is a plain list opens in the simple editor, any other in the full one, which is also behind Advanced.
- What is typed goes through `parseSites` (`lib/domain/rule_match.dart`): a site is taken with everything under it and a subdomain alone, until the person changes it on its row.
- `Repository.addRule` alone decides where a new rule goes: block, then direct, then tunnel. One that names sites, addresses or apps goes ahead of the built-in rules, so that a site of the country rule can be sent through the VPN; any other goes after them.

## Threat protection

- Block IPv6 and threat protection are built-in rules in the database and settings on the screen (`BuiltinRule.isSetting`): one switch for every profile, in Advanced and on the threat protection page, and no row on the Routing page. A drag there puts threat protection back ahead of the other built-in rules (`placeThreats`).
- The built-in rule `threats` blocks known malware, phishing and miner sites and is on by default. It is ahead of the other built-in rules, so none of them lets a threat through; only the person's own rules above it do ("Allow this site").
- Its list is sent with `threat` set, and the service's status then has what it refused (`threats`, API rev 50). `ThreatWatchNotifier` (`lib/state/threats.dart`) keeps it 30 days in `threat_rows` and tells the person: a browser's blocked site is only named in passing, any other program's is a notification, and a dialog in the app, unless the person turned that off.
- The rows say which sites were asked for: they are not in a backup, not in a log, and `list_threats` is `private`.
- On a Mac with the app closed, the service writes a file when it blocks a threat (`threatMark` in the core); a launch agent (`setThreatWake`) then starts the app out of sight to say so.
- Say "blocks known threats", never "protects from malware": it sees connections, not files.

## Servers that are not safe, and what leaves the app

- `serverRisks` (`lib/domain/server_risk.dart`) says what is wrong with a server from its stored options. `unsafeServersProvider` asks once before the first use, and again when the risks change; everything that connects or changes the server goes through `ask`. What connects by itself (auto-connect, the end of a pause) does not ask: no VPN protects less than a weak one.
- A new check of the setup goes in `SecurityCheck` (`lib/state/security.dart`): `advice` when nothing is wrong with it off.
- What gives access to a server leaves through `lib/features/shared/privacy.dart`: `confirmOwner` before it is shared or exported, `copySecret` for the clipboard, and `SecureScreen` around a dialog that shows or takes it (Android only: macOS can't keep a window out of a recording for sure).
- Statistics are deleted after 3 months by `TrafficLogNotifier.prune`, by the clock, whether or not anything is recorded.

## What the person is told of

- A leak and a server that stopped answering go through `noticesProvider` (`lib/state/notices.dart`): a dialog with the app on screen, else a notification, whose tap comes back as the link `splitroute://open?page=<name>` (`noticePages`). Each has its switch on its own page, on by default.
- `LeakWatchNotifier` runs the leak test after connecting, when the server changes and every hour. Tell only of a leak that a second test confirms: one false alarm costs more than an hour's wait. Its clean results are not kept.

## Agents and the command line

`lib/control/` is what other programs can have the app do (macOS). `controlActions` lists the actions once; the MCP server and the command line (`cli/`, Go, no dependencies, in the app at `Contents/Helpers/splitroute`) both offer exactly these.

- The app listens on a Unix socket in a folder only the user can open, and only while MCP server on More > Agents and command line is on (off by default). Any program the user runs can then connect, so nothing it asks for is trusted.
- An action checks its arguments in `prepare`, before anything changes. One that takes protection away, moves traffic or deletes gives an `Ask`: the person answers it in the program that calls when it can show a question (MCP's elicitation; the command line at a terminal), else in the app. An answer from the program is only as good as the program.
- An action with `cuts` that the person was not asked about is undone after 60 seconds unless `keep_changes` is called (`undo.dart`); one they approved stays. The command line keeps its changes at once.
- Never return a secret (password, key, subscription address). What tells which sites were visited is `private`: it needs its own switch.
- An answer says what is, not what was asked for: `use_server` waits for the server to come up, a server that was never tried is `not_tested` and not failed, and a question nobody answered is `timed_out` and not `declined`. `recent_changes` (`changes.dart`) tells who changed what.
- A new setting goes in `controlSettings` too, with the check its page has.
- `cd cli && go test ./...` tests the command line; `SPLITROUTE_SOCKET` points it at another socket.

## Upgrading the person's data

At every start `AppUpgrader` (`lib/store/app_upgrader.dart`) opens the database, which runs drift's schema migration, then each
`AppUpgrade` not done yet. When that takes more than a moment, the app shows the upgrade page (`lib/features/upgrade/`) until it
is done: it can not be closed or left, and a failure offers Try again and Copy details. A normal start never shows it.

- **A schema change**: change the table in `lib/store/database.dart`, raise `schemaVersion`, add an `if (from < N)` step to
  `_upgrade`, run `build_runner`, and add a test to `test/store/migration_test.dart` that builds the old schema with raw SQL and
  opens it. The whole upgrade is one transaction (the version included) with foreign keys off and checked before the commit: a
  failure or a kill leaves the old database as it was. Rename a column with `ALTER TABLE ... RENAME COLUMN` (indexes follow);
  steps for older versions are written against today's names, so a rename runs before them.
- **Anything else** (moving values between stores, rewriting preferences or files): append an `AppUpgrade` to `appUpgrades` with
  an id that is never reused. It must be safe to run again. Mark it `required: false` only when the app works without it; it is then
  retried at every start.

## Fonts

Inter (SIL OFL, `assets/fonts/OFL-Inter.txt`), the same file the macOS app ships. It has no Arabic glyphs, so Persian
falls back to the system font; bundle Vazirmatn (OFL) if you want it identical on every machine.

## Installing over the Swift app

`./scripts/install_macos.sh` builds the app and the service program, signs both with the Swift app's identity ("Splitroute Signing"),
quits the old app, removes the old service (its kill switch rules first), replaces `/Applications/Splitroute.app` and installs the
new service (`splitroute-next`). On first start the app offers to bring the Swift app's servers, subscriptions, rules, sign-ins and
settings over (also under Settings > About). `DRY=1` builds and signs only.

## Not done

- Windows and Linux: no native side, no peer authentication on Windows, the Linux socket policy allows only root.
- Drag and drop of a file onto the import tabs (no plugin that builds with this Flutter).

## License

GPL-3.0-or-later (`LICENSE`) with additional terms (`NOTICE`): a work based on this one must credit it with "Based on Split Route
(https://github.com/split-route)" in its About screen, must not pass for the original, and may not use its name as its own.

`scripts/gen_licenses.sh` collects the licenses of the core's libraries for the app's Licenses page: run it when the core's `go.mod`
changes.
