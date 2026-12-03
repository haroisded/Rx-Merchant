# Apple Design Overhaul — 02 Session S2: Platform Conventions

Goal: Apple's structure and behaviour on the restyled Material widgets: icons, large titles, toolbar actions, confirmations, inline validation, grouped lists.
Prerequisites: S1 (tokens and themes, `largeText`).
Decisions applied: Q1, Q9, Q11, Q12, Q13, Q14, Q15, Q16, Q29 (lists) (see `00`, section 3).
Closes audit findings: 6, 7, 9, 10, 11, 13, 14, 20. See `05-hard-audit-report.md`.
Skill pages to cite: `toolbars.md`, `tab-bars.md`, `buttons.md`, `alerts.md`, `sheets.md`, `modality.md`, `feedback.md`, `entering-data.md`, `lists-and-tables.md`, `layout.md`.

## Files touched

| File | Change |
|---|---|
| about 34 files with `Icons.` | rounded, filled icon set |
| `lib/app.dart` | `ActionIconTheme` (chevron Back) |
| `lib/core/widgets/adaptive_shell.dart` | filled tab icons in both states |
| new `lib/core/widgets/large_title_scaffold.dart` | shared large-title scaffold |
| `invoices_screen.dart`, `stock_screen.dart`, `dashboard_screen.dart`, `setup_screen.dart` | use it |
| `lib/features/setup/ui/form_kit.dart` | `MasterList`, `FormPage`, `confirm()`, `DiscardGuard`, `RowEditorBody`, new `GroupedSection` |
| `item_pages.dart`, `tree_masters.dart` | FAB to toolbar "+" |
| the 16 `confirm()` callers | `destructive: true` where the action destroys |
| `lib/features/setup/ui/settings_pages.dart` | grouped sections |
| `lib/features/pos/ui/cart_panel.dart`, `pos_screen.dart` | discount button, overflow menu |
| `lib/l10n/app_en.arb` | new messages (Title Case, plain words) |
| `test/` | finders for FAB, AlertDialog, icons, app bars |

## Steps

**S2-1 Icons (Q16, finding 20).**
- Every `Icons.x` and `Icons.x_outlined` becomes `Icons.x_rounded`, filled (128 uses in 34 files). This is a mechanical rename; check that each rounded glyph exists.
- Tab bar and rail (`adaptive_shell.dart`): filled glyphs in both states. The selection shows through colour and label weight (themes from S1).
- `ActionIconTheme` in `AppTheme`: a chevron Back (`Icons.arrow_back_ios_new_rounded`).
- More menus use `Icons.more_horiz_rounded` (`pos_screen.dart` `_menu`, `invoice_detail.dart`).

**S2-2 Large titles (Q11, finding 14).**
- One shared `LargeTitleScaffold`: `CustomScrollView` with `SliverAppBar.large`, title, actions and a sliver body. The title collapses on scroll.
- Use it on Invoices (`invoices_screen.dart`), Stock (`stock_screen.dart`), Dashboard (`dashboard_screen.dart`), Setup (`setup_screen.dart`) and `MasterList` (`form_kit.dart`).
- In the list pane beside an open record (expanded width), keep the `besideDetail` rule (D-95: no implied Back). Use a standard bar there if a large title crowds the 360dp pane.
- The Register keeps its compact `AppBar`. Forms and details stay standard.

**S2-3 Add in the toolbar (Q12, finding 9).**
- `MasterList` (`form_kit.dart`): remove the `FloatingActionButton`; add a trailing `IconButton(Icons.add_rounded)` with tooltip "Add {Thing}". The empty state keeps its Add button.
- Same change in `item_pages.dart` and `tree_masters.dart`.

**S2-4 Confirmations (Q13, finding 6).**
- `confirm()` (`form_kit.dart`) gets `bool destructive = false`.
  - Compact, destructive: an action sheet (`showModalBottomSheet`, root navigator, safe area) with the title, the body, a red action row and a Cancel row.
  - Wider, destructive: `AlertDialog` with the action as a red `TextButton` (error colour) and Cancel autofocused as the default.
  - Not destructive: as today, with the action as `FilledButton`.
- Pass `destructive: true` from:
  - Delete (9 callers today: `printing_pages.dart` ×2, `recent_orders.dart`, `simple_masters.dart`, `tax_template_pages.dart` ×2, `stock_entry_page.dart`, `stock_masters_pages.dart`, `stock_reconciliation_page.dart`; plus the form Delete row from S2-6)
  - `stock_entry_page.dart` and `stock_reconciliation_page.dart` also call `confirm(context, title: title, body: body, action: action)` with the action in a variable (Submit or Cancel). Pass `destructive: true` only for Cancel/Void.
  - Discard Changes (`DiscardGuard.guard`)
  - Void Invoice (`invoice_detail.dart`)
  - Restore (`data_pages.dart`)
  - Cancel Last Closing (`opening_form.dart`)
- Post/Submit callers (`return_form.dart`, `closing_page.dart`, stock entry and reconciliation submit) stay non-destructive.
- The Register's "Unsaved changes" dialog (`pos_screen.dart` `_replaceCart`): Discard Changes in red, Save Changes filled, Cancel.

**S2-5 Inline validation (Q9, finding 7).**
- `DiscardGuard.validateAndSave` and `RowEditorBody` (`form_kit.dart`) no longer call `showProblems([formHasErrors])`. They keep `AutovalidateMode.always` after a refused Save, open the `FormTab` holding the first error (as today), scroll it into view (`Scrollable.ensureVisible`), and show a banner at the top of the form: "Fix {n} fields to save." It clears when the count reaches 0.
- `attempt()` and `showProblems()` stay for business-rule refusals (`RefusedException`, `RefusedAll`, unexpected errors). Only the field-error dialog goes.
- Update the tests that expect the "Cannot save" dialog after a field error (bug reports 8 #1 and 10 #4 defined that behaviour; the session report must say it changed on purpose).

**S2-6 Delete at the end of the form (Q14, finding 10).**
- `FormPage` (`form_kit.dart`): `onDelete` leaves the app bar. The last child of the `ListView` becomes a full-width red "Delete {Thing}" row, inside its own grouped section, which calls `confirm(destructive: true)`.
- The app bar keeps only the extra actions and Save.

**S2-7 Grouped inset lists (Q15, Q29, finding 14 area).**
- One `GroupedSection` widget in `form_kit.dart`: an optional header, then rounded cells on the grouped background with inset separators.
- Use it on:
  - the Setup workspace groups (`setup_screen.dart`)
  - `SinglesForm` and every settings page (`settings_pages.dart`)
  - the sections of `FormPage`; `SectionHeading` becomes the group header
- Data lists (items, invoices, reports, cart) stay plain.
- Rows that open another screen get a trailing `Icons.chevron_right_rounded`.

**S2-8 Copy that belongs to these components (findings 11, 13).**
- Discount dialog (`cart_panel.dart`): "OK" becomes "Apply Discount".
- Register overflow menu (`pos_screen.dart` `_menu`): "Toggle Recent Orders" becomes "Recent Orders"; "Close the POS" becomes "Close Register…". Keep "Save as Draft".

## Out of scope in S2

Renaming ERPNext terms and capitalization in existing messages (S3); undo, haptics, motion, sheet detent, chart toggle, dashboard trim (S4).

## Verification

- Everything in `00` section 8.
- Phone: an action sheet for Delete, Discard and Void; Cancel dismisses with no change; swipe down dismisses.
- Tablet: a dialog with a red action; Back or a tap outside cancels.
- A form with two bad fields: no dialog; the banner says 2; fixing one makes it 1; Save works after both are fixed. A business-rule refusal (for example negative stock) still shows its dialog.
- Large titles collapse on scroll on phone and tablet. The list pane beside a record has no duplicate Back.
- At text 2.0: large titles wrap or shrink without clipping; the grouped rows grow.
- TalkBack reads the "+" button as "Add {Thing}".
- Tester brief: delete, discard and void flows; failed saves; Setup navigation.

## Wrap-up

`00` section 7. System documentation for this session: the new design decisions (toolbar Add, confirmations, inline validation, Delete row, grouped sections, large titles, icon set); section 8.1 UI updated.
