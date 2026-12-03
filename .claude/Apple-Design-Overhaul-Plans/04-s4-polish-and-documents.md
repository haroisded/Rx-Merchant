# Apple Design Overhaul — 04 Session S4: Polish and Documents

Goal: finish the smaller fixes from the audit and bring the documents up to date with the whole overhaul.
Prerequisites: S1, S2, S3.
Decisions applied: Q8, Q23, Q26 (see `00`, section 3).
Closes audit findings: 8 (the dashboard part), 12, 18, 19, 21, 22, 23. See `05-hard-audit-report.md`.
Skill pages to cite: `accessibility.md` (Cognitive: motion), `sheets.md`, `modality.md`, `feedback.md`, `charting-data.md` / `charts.md` (open before citing), `playing-haptics.md` (open before citing).

## Files touched

| File | Change |
|---|---|
| `lib/features/pos/ui/cart_panel.dart`, `lib/features/pos/ui/pos_providers.dart` (cart notifier) | undo after swipe-remove |
| `lib/features/pos/ui/item_selector.dart`, `pos_screen.dart`, `lib/features/setup/ui/form_kit.dart` | haptics |
| `lib/app.dart` | reduced-motion page transitions |
| `lib/features/pos/ui/pos_widgets.dart`, `cart_panel.dart`, `pos_screen.dart` (`_CartBar`), `lib/core/widgets/report_table.dart` | tabular figures |
| `lib/core/widgets/child_table.dart` or the `ItemDetail` caller in `pos_screen.dart` | half-height detent |
| `lib/features/dashboard/ui/dashboard_charts.dart` | "Show as Table" toggle |
| `lib/features/dashboard/ui/dashboard_screen.dart` | 3–4 primary cards, the rest under "More" |
| `lib/l10n/app_en.arb` | new messages (final style) |
| `.claude/erpnext-planner/system-documentation.md` | the overhaul, all sessions |
| `.claude/erpnext-planner/Foundation-Plans/00-overview-and-foundation.md` §7 and `B:\Development-Projects\erpnext-planner\Plans\00-overview-and-foundation.md` §7 | the new UI standard |

New messages: `removedLine` "Removed {item}", `undo` "Undo" (or `MaterialLocalizations`), `showAsTable` "Show as Table", `showAsChart` "Show as Chart", `moreFigures` "More".

## Steps

**S4-1 Undo after swipe-remove (finding 12).**
- `cart_panel.dart` `Dismissible.onDismissed`: after `cart.remove(line)`, show a SnackBar "Removed {item}" with Undo. Undo puts the same line back at the same index (a small `restore(line, index)` on the cart notifier).
- The SnackBar has no short timeout of its own; the default applies (`accessibility.md` › "Minimize use of time-boxed interface elements"). The button alternative stays (line detail Remove, the tablet pad Remove).

**S4-2 Haptics (finding 22).**
- Before citing, open `playing-haptics.md`.
- `HapticFeedback.selectionClick()` when an item is added to the cart (`item_selector.dart` `_add`, on success).
- `HapticFeedback.heavyImpact()` when a sale completes (`pos_screen.dart` `_paid`).
- `HapticFeedback.vibrate()` when `attempt()` shows a refusal (`form_kit.dart`).
- Nothing else.

**S4-3 Reduced motion (finding 18).**
- `AppTheme`: a `PageTransitionsTheme` whose builder returns a plain fade when `MediaQuery.disableAnimations(context)` is true, else the current Android default.
- Leave the `NoTransitionPage` in `router.dart` as it is.

**S4-4 Tabular figures (finding 23).**
- Add `fontFeatures: [FontFeature.tabularFigures()]` to the text styles for money and quantity in:
  - `TotalRow` (`pos_widgets.dart`)
  - the cart's trailing amounts (`cart_panel.dart`)
  - `_CartBar` (`pos_screen.dart`)
  - the number cells of `report_table.dart`
- One shared style helper if more than two places need it.

**S4-5 Half-height sheet (finding 21).**
- The phone item-detail sheet opened from the Register (`pos_screen.dart` `_openLine` → `showRowEditor`): open at half height with a drag up to full (`DraggableScrollableSheet` 0.5 / 1.0). The grabber stays.
- Other row editors stay as they are.

**S4-6 Chart text alternative (finding 19).**
- `ChartCard` (`dashboard_charts.dart`): a visible "Show as Table" / "Show as Chart" toggle in the card header replaces the tap-on-title dialog. The table shows in the card, with the same rows and `onRowTap`.
- At text 2.0 the toggle goes under the title, as the action does today (bug report 7 #6).

**S4-7 Dashboard trim (finding 8, the dashboard part).**
- Today there are 8 equal number cards: Net Sales, Invoices, Average Sale, Items Sold, Gross Profit, Taxes, Returns (Refunds after S3), Stock Value, plus the Low Stock report link.
- Keep 4 on top: Net Sales, Invoices, Average Sale, Gross Profit. Taxes, Refunds, Items Sold and Stock Value go under a "More" disclosure in the same group.
- Check this choice against `Foundation-Plans/04-sales-dashboard.md` (DSH-R3) before building. All figures and the Low Stock link stay reachable; no feature is removed.

**S4-8 Documents (Q8).**
- `system-documentation.md` (new issue):
  - C-5 rewritten: "Apple HIG via the apple-design skill, built on restyled Material widgets".
  - Design decisions for every row of `00` section 3.
  - 8.1 User interface: navigation, large titles, toolbars, confirmations, validation, grouped sections, icons.
  - The token table, the Increase Contrast key, the glossary.
  - The Q3 accepted gap.
  - Problems: P-11 closed, and anything new found in S1–S4.
  - Verification, and a summary.
- Plan 00 §7 (UI standard), in both copies: `Foundation-Plans/00-overview-and-foundation.md` in the repo and `B:\Development-Projects\erpnext-planner\Plans\00-overview-and-foundation.md` outside it.
  - Replace the Material-only standard with a short pointer to this folder and the token table.
  - The two copies must be identical afterwards.
- Plans 01–05 stay as written (history).

## Out of scope in S4

New features; Cupertino widgets; blur; a signature element (Q23: the app stays a quiet utility).

## Verification

- Everything in `00` section 8, now with "Remove animations" on.
- Register on the phone:
  - swipe a line away, Undo, and the line is back in place with the same totals
  - add an item and complete a sale: the haptics are felt (if the emulator can't show this, say so in the report)
  - the item detail opens at half height
- Dashboard: "Show as Table" works with TalkBack, and the table rows open what the bars open; "More" shows the other figures.
- Totals and report columns line up digit for digit.
- Final pass over all five destinations, phone and tablet, text 1.0 and 2.0, light, dark and Increase Contrast. Compare against every finding in `05-hard-audit-report.md` and mark each Fixed or Accepted.
- Tester brief: a full regression of the Register, Invoices, Stock, Dashboard and Setup with the new design.

## Wrap-up

`00` section 7. The session report also closes the overhaul: a table of all 23 audit findings with their final state.
