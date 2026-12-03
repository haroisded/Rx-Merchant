# Apple Design Overhaul — 01 Session S1: Accessibility and Tokens

Goal: close the three Critical findings, build the colour tokens every later session uses, and set the text floor.
Prerequisites: none (first session). Read `00-overview-and-decisions.md` first.
Decisions applied: Q2, Q3, Q4, Q7, Q10, Q21, Q22, Q24, Q25, Q28, Q29 (bars and switches, through the themes) (see `00`, section 3).
Closes audit findings: 1, 2, 3, 5, 4 (in part: the 14sp floor), 8 (the colour part). See `05-hard-audit-report.md`.
Skill pages to cite: `accessibility.md`, `color.md`, `typography.md`, `layout.md`, `tab-bars.md`.

## Files touched

| File | Change |
|---|---|
| `lib/app.dart` | `AppTheme` rebuilt from tokens; four themes; high-contrast wiring |
| `lib/core/db/singles.dart` | new System Settings key: Increase Contrast |
| `lib/features/setup/ui/settings_pages.dart` | the switch on the System Settings page (existing `SinglesForm`) |
| `lib/core/widgets/adaptive_shell.dart` | rail labels at every width |
| `lib/core/widgets/window_size.dart` (or beside it) | `largeText(context)` |
| `lib/features/dashboard/ui/dashboard_screen.dart` | change direction as text and semantics; card layout at large text |
| `lib/features/pos/ui/item_selector.dart` | out-of-stock text; grid at large text |
| `lib/features/pos/ui/pos_widgets.dart` | `TotalRow` stacks at large text |
| `lib/features/setup/ui/form_kit.dart` | `LockNote` text size |
| other files found by step S1-5 | text below 14sp raised |
| `lib/l10n/app_en.arb` | new messages (below) |
| `test/` | new contrast test; updated finders |

New messages (already in the final style: Title Case labels, plain words): `increaseContrast` "Increase Contrast", `increaseContrastHelp` (one sentence), `outOfStock` "Out of Stock", `inStock` "{qty} in Stock", `changeUp` "Up {percent} from the previous period", `changeDown` "Down {percent} from the previous period".

## Steps

**S1-1 Tokens and themes (`lib/app.dart`).**
- Replace `ColorScheme.fromSeed(seedColor: Colors.teal)` with four explicit `ColorScheme`s built from the token table in `00` section 4: light, dark, high-contrast light, high-contrast dark. Map roles once:
  - `surface`: plain background and cells.
  - a surface container role, or one small `ThemeExtension`: grouped background.
  - `onSurface`: label. `onSurfaceVariant`: label 2. `outlineVariant`: separator.
  - `primary`/`onPrimary`: accent. `error`: error.
  - success and warning: in the same `ThemeExtension` if one is needed.
- Choose and record the error, success and warning variants for dark and both high-contrast schemes so every pair is ≥ 4.5:1 against the surfaces it sits on.
- Set the widget themes explicitly, so no Material default brings back a tint: `scaffoldBackgroundColor`, `navigationBarTheme`, `navigationRailTheme`, `bottomSheetTheme`, `dialogTheme`, `cardTheme`, `switchTheme`, `listTileTheme`, `dividerTheme`. Keep the existing `inputDecorationTheme` and the `listTileTheme` trailing text size (D-98).
- Tab bar and rail (Q29): no indicator pill, accent for the selected icon and label, label 2 for unselected, a hairline edge, solid fill.
- Switches (Q29): no thumb icons, accent track.
- `MaterialApp`: `highContrastTheme` and `highContrastDarkTheme`. When the in-app switch is on, `theme` and `darkTheme` also use the high-contrast variants (Android never sets Flutter's high-contrast flag).
- Remove the comment that says the seed is the only literal colour; the tokens are now the only literals.

**S1-2 Increase Contrast switch.**
- New key in System Settings (`lib/core/db/singles.dart`, the same pattern as the existing keys and defaults). Default off.
- A switch row on the System Settings page (`settings_pages.dart`, the existing `SinglesForm`).
- `App` already watches `systemSettingsProvider` for the locale; read the new key there too.

**S1-3 Dashboard change direction (finding 2).**
- `_NumberCard` (`dashboard_screen.dart`, the change row): show the sign in the text ("+12.5%", "−3.0%"). Wrap the row in `Semantics(label: changeUp/changeDown)` and exclude the arrow icon from semantics.
- Text from `labelMedium` (12sp) to `bodyMedium` (14sp). The colour stays as a second cue.

**S1-4 Out of stock (finding 3).**
- `_ItemCard` and `_ItemTile` (`item_selector.dart`): a stock item with qty ≤ 0 shows "Out of Stock", otherwise "{qty} in Stock". The error colour stays as a second cue. Text at `bodyMedium`.

**S1-5 The 14sp floor (finding 4 in part, Q25).**
- `rg "bodySmall|labelSmall|labelMedium|fontSize" lib` and judge each hit. Meaningful content (quantities, money, changes, notes a person must read, such as `LockNote` in `form_kit.dart`) goes to at least `bodyMedium`. Captions, badges and chips may stay small. List each change in the session report.

**S1-6 Layout at large text (Q25).**
- Add `largeText(context)` next to `WindowSize`.
- Item grid (`item_selector.dart`, the `crossAxisCount` switch): with `largeText`, use fewer columns, or the list tile on compact.
- `TotalRow` (`pos_widgets.dart`): with `largeText`, put the label above the value instead of beside it.
- Dashboard number cards: one column on compact with `largeText`.
- Report tables already measure their text (`report_table.dart`); only check them.

**S1-7 Rail labels (finding 5, Q10).**
- `adaptive_shell.dart`: `NavigationRailLabelType.all` at every tablet width. Check that a short landscape window still scrolls the rail.

## Out of scope in S1

Icon set, large titles, toolbars, confirmations, validation (S2); wording of existing messages (S3); haptics, motion, tabular figures (S4).

## Verification

- Everything in `00` section 8.
- New unit test (`test/app_theme_test.dart` or beside the existing theme tests). It builds the four themes and asserts these pairs are ≥ 4.5:1:
  - label on plain background, label on grouped background
  - label 2 on cell
  - accent on cell
  - text on accent
  - error, success and warning on cell
  This replaces the spec-tone estimates in the audit with real numbers.
- Emulator, phone and tablet:
  - Turn System Settings › Increase Contrast on and off in light and dark; every screen changes with no restart.
  - With TalkBack on, a Dashboard card reads its direction, and an out-of-stock item reads "Out of Stock".
  - At text 2.0, the Register grid, the totals and the Dashboard cards have no clipping.
  - Medium tablet width shows the rail labels.
- Tester brief: Increase Contrast, text 2.0 on the Register and the Dashboard, TalkBack on the item cards.

## Wrap-up

`00` section 7. System documentation for this session:
- C-5 rewritten for the new theme.
- The token table, the new settings key and the high-contrast decision.
- The Q3 accepted gap (Apple's 17 pt default not adopted).
