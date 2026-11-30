# Split Route app

The cross-platform Flutter UI for [Split Route](https://github.com/split-route). Desktop first (macOS, Windows, Linux).
This repo is **UI only** for now: every screen runs on fake data (`lib/state/mock_data.dart`) until the Go logic layer
(`client` over FFI) is wired in. The macOS Swift app in `split-route/macos` is the reference for look and behavior.

## Run

```sh
flutter pub get
flutter gen-l10n          # after editing lib/l10n/*.arb
flutter run -d macos      # or windows, linux
flutter test              # every page, both themes, both languages, two window sizes
flutter analyze
```

`SHOTS=<dir> flutter test test/pages_test.dart --update-goldens` writes a PNG of every page and state to `<dir>`.

## Layout

| Path | What |
|------|------|
| `lib/core/theme/` | Palette (`AppColors`, the macOS app's tones), type scale (Inter, variable `wght` axis), `ThemeData` |
| `lib/core/widgets/` | Shared pieces: `Panel`, `AppSwitch`, `AppButton`, `RoundButton`, `SelectMenu`, `SegmentTabs`, `PageScaffold`, dialogs |
| `lib/features/<page>/` | `home`, `servers`, `routing`, `statistics`, `settings` (general, advanced, about), `shell` (sidebar and page switch) |
| `lib/state/` | Riverpod: `app_state.dart` (connection, servers, rules, traffic), `prefs.dart` (typed UI preferences), `mock_data.dart` |
| `lib/l10n/` | `app_en.arb` (template) and `app_fa.arb`; generated `app_localizations*.dart` is committed |
| `lib/models/` | Plain UI models. The logic layer fills these later |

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
