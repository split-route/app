# Design

What the app looks like and why. The code is `lib/core/theme/` (tokens) and `lib/core/widgets/` (components); `test/core/design_tokens_test.dart` holds the features to it (no raw color, size, weight, opacity or duration), and `test/features/every_page_test.dart` opens every page at every size and text scale, and checks what a finger can tap and what the keyboard shows.

## Principles

1. **One meaning per color.** Color says something or it is not there.
2. **One primary thing per screen.** Home: am I protected? Statistics: how much, and by what? Servers: which one? Routing: where does traffic go?
3. **Same job, same component**, on every page and at every size.
4. **Density follows input, layout follows width.** A tablet is wide and still touched.
5. **Never show decoration that can be mistaken for data.** A chart is the person's own traffic or it is not drawn.

## Color (`context.c`)

| Token | Dark | Light | Use |
|---|---|---|---|
| `ground`, `surface` | `#0E1621`, `#17212B` | `#E9EBF0`, `#FFFFFF` | The window; cards, dialogs, menus |
| `ink` | `#F5F7FA` | `#14181F` | Text |
| `inkSecondary` | `#93A4B6` | `#576170` | Secondary text and quiet icons |
| `accent` | `#3390EC` | `#1F78C2` | Icons, bars, focus, selection. **Not** text |
| `accentText` | `#5AAAF7` | `#1A66A8` | Links and accent-colored text |
| `accentFill` | `#2476CF` | `#1F78C2` | Solid buttons, under `onAccent` |
| `success` | `#55D68B` | `#176B35` | Protected, passed |
| `warning` | `#F5BA3E` | `#A84A08` | Needs attention. Nothing else |
| `danger` | `#FF7B72` | `#B92828` | Errors, Block, and what ends or deletes something (Disconnect, Uninstall). Nothing else |
| `dataDown`, `dataUp` | `#4CC9E0`, `#B794FF` | `#0B6A84`, `#6D3FD1` | Download, upload |
| `routeProxy`, `routeDirect`, `routeBlock` | `success`, `#52A5F5`, `danger` | `success`, `#1A66A8`, `danger` | Where traffic goes |
| `auto` | `#E9B949` | `#8A5E05` | Auto select |
| `tagPink`, `tagIndigo` | `#F58AC6`, `#939DFF` | `#A82A74`, `#4A4FC4` | An icon to tell one thing from another, no state |
| `control`, `inset`, `hover`, `header` | translucent | translucent | A control's fill, a well in a card, under the pointer, a header row |

- A tone behind something is `tintSubtle` (0.10, a large area), `tint` (0.14, a pill or a tile) or `tintStrong` (0.22, pressed); a line around it is `outlineTone` (0.35). No other opacity of a tone.
- Exceptions, all in the theme or named in the guard: WARP's orange (`AppColors.warp`), the networks' own marks, and a QR code, which scanners need dark on white.
- An icon that only decorates is neutral or `accent`, with two exceptions, where color is how things are found. **More**: each tool has a color of its own (`accent`, `dataDown`, `dataUp`, `tagPink`, `tagIndigo`, WARP's orange), never green, amber or red, which are states; its state is in its pill. **Home's two tiles**: TUN is `accent` and Proxy `tagPink`; the kill switch is `success` while it is on, gray when it is off.
- Status always has a word or an icon too, never the color alone.
- Text is at least 4.5:1 on what it is on, an icon or a line that carries meaning 3:1.
- Elevation: the ground, a surface with a hairline, then a menu or dialog with a hairline and one shadow. A card has no shadow.

## Type (`context.t`)

Inter, with Vazirmatn behind it. The two densities are chosen by the context.

| Role | Pointer | Touch | Use |
|---|---|---|---|
| `metric` | 34/40, 600 | 32/38, 600 | The one live number of a card |
| `display` | 28/34, 600 | the same | Totals, the first-run and WARP titles |
| `title` | 22/28, 600 | the same | A page's title |
| `heading` | 16/22, 600 | 17/24, 600 | Card and dialog titles |
| `body`, `bodyStrong` | 14/20, 400 and 500 | 15/22 | Rows, buttons, the sidebar |
| `label`, `labelStrong` | 12/16, 400 and 600 | 13/18 | Second lines, section titles, pills |
| `caption` | 11/14, 500 | 12/16 | Axis labels and chips only |
| `mono` | 12/16, 500 | 13/18 | Addresses, keys, logs |

- A number that changes or lines up in a column is `.tabular`.
- A value and its unit share a baseline: the value in its role, the unit in `body` or `label` in `inkSecondary`.
- Letters are set tighter only in `metric` and `display`, and never in Persian: it breaks letters that join.
- Nothing is cut at a text scale of 1.3; at 2.0 no control is lost. Give text a least height, not a fixed one.

## Space, radius, size, motion

- `Space`: 2, 4, 6, 8, 12, 16, 24, 32, 48. 2 and 6 only inside a component. 12 between cards, 24 between sections, 16 inside a card.
- `Radii`: `control` 6, `row` 8, `panel` 12 (fields, wells, alerts), `card` 18, `hero` 22 (the connection card, the sidebar), `full`. A corner in another is that one less the padding between them.
- `IconSize`: 12, 14, 16, 20, 24. `TileSize`: 28 in rows and headers, 36 on a tool's card.
- `context.controls`: small, medium and large are 28, 36 and 40 for a pointer, 36, 44 and 48 for a finger. Fields and buttons are large, dropdowns in a row and tabs medium. What stands in one row shares a height.
- What can be tapped is at least 44 by 44 for a finger, even when it is drawn smaller.
- `Motion`: `fast` 160 (hover, press, a switch), `medium` 240 (size, content, page), `slow` 400 (a chart appears). A motion that repeats has a named constant beside it, runs only while it is seen, and stops when the system asks for less motion.

## Layout

- **Density** is touch on a phone, a tablet and in a window under 640; else pointer.
- **Layout**: compact under 640 (bottom bar), medium to 880 (icon rail), expanded from there (sidebar).
- `SprGrid`, on Home, Statistics and More only: 4 columns while the *content* is under 560 wide, else 12; the gutter is 12, and 16 from 840. There is no 8-column step: three equal cards do not fit it.
- Lists, forms and settings are one column, at most 860 wide; the pages of cards 1120. The page's gutter is 16 on a phone, 24 otherwise.
- Titles, section labels and cards share their start edge; the controls at the end of a panel share theirs.

## Components

| For | Use |
|---|---|
| A card on a page | `SprCard`; tappable with `onTap`; a setting of what it is about is its `footer` |
| Grouped rows | `SprPanel` with `SprRow`s, or `SprSection` in settings |
| A card's title | `SprCardHeader`: icon tile, title, hint, and one thing at the end |
| A number that matters | `SprMetric`, with its unit; a blank bar while there is none, never a zero |
| A small number under it | `SprFigure`: its label over its value |
| A row in a list | `SprRow`; at least 48 tall, 56 for a finger |
| A state or a short value | `SprPill`: `.status` has a dot, `.menu` an arrow |
| Something is wrong here | `SprAlert`, with what can be done about it |
| Nothing here, not yet here | `SprEmptyState`, `SprSkeleton` |
| An action | `SprButton`; at most one solid one per screen or dialog |
| How far something is | `SprProgressBar` |
| Several values, each on or off | `SprChoiceChip`; with `mark` when they are words, such as what to be notified of |
| Things that were checked | `CheckRow`: a mark, a name, and a word for how it is |
| One of a list | `SprRadioMark` at the start of its row, and the row's tint |

Every one that can be used has rest, hover, pressed, focused and disabled, and busy or selected where it applies.

## Do and don't

- Do take a size, a color or a duration from a token. If none fits, the design is missing something: add it here first.
- Do use `EdgeInsetsDirectional` and `AlignmentDirectional`: Persian mirrors the page. Addresses, amounts and times stay left to right.
- Do reserve the room for what comes and goes, so that a new number or state moves nothing.
- Do draw rolling text with `SprRollText`, never `TextRoller` itself: it keeps the old widths of its letters when the text size changes.
- Do show where the keyboard is: `focusRing`, or `ring:` on an `SprPressable` whose whole box is the target.
- Do stack a button under its text when `context.isCompact` and `context.isLargeText`, rather than squeeze either.
- Don't make hover the only way to find an action.
- Don't add a gradient, a blur, a glow or a shadow to a card.
- Don't use green for download or amber for upload: they mean protected and attention.
