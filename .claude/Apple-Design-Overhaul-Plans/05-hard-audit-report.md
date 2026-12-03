# Apple Design Overhaul — 05 Hard Audit Report

## Design review: Rx Merchant (Hard Audit)

- **Date:** 2026-12-03.
- **Mode:** the apple-design skill's Code-audit mode with all five lenses, at the strictest severity. "Hard Audit" is not a mode named in SKILL.md.
- **References opened:** `accessibility.md`, `layout.md`, `typography.md`, `color.md`, `designing-for-ios.md`, `designing-for-ipados.md`, `cross-platform.md`, `tab-bars.md`, `sidebars.md`, `split-views.md`, `toolbars.md`, `sheets.md`, `alerts.md`, `modality.md`, `entering-data.md`, `lists-and-tables.md`, `buttons.md`, `feedback.md`, `writing.md`.
- **Artifact:** source code at commit bd6710d plus the working tree; no screenshots.
- **Contrast method:** computed from the Material 3 tonal-spot spec tones (HCT tone = L*) for `ColorScheme.fromSeed(Colors.teal)`, not sampled from the running app. S1 replaces this with a unit test on the real colours.
- **Scope note:** for an Android-only app the skill applies the principles and foundations only (SKILL.md › Step 1). Apple's platform conventions were audited too because the owner asked for full compliance.
- **Line numbers:** as of the audit date.

Each finding ends with its **Decision** (question number in `00`, section 3) and the **Session** that fixes it.

### Summary
Rating: **Critical issues.**

The thesis is "ring up a sale fast, offline, for a one-person shop", and the Register's two-pane cart is the right core.

The app has no point of view: a stock Material 3 teal-seed skin (`lib/app.dart:12`) that nothing would remember.

The engineering floor is strong: size classes, colours from ColorScheme roles, text scale 2.0 tested. The Apple gaps are the accessibility settings, the type scale, alerts and modality, toolbar conventions and copy.

### Critical

1. **No answer for Increased Contrast.**
   - **What:** `MaterialApp` sets only `theme` and `darkTheme` (`lib/app.dart:51-52`). There is no `highContrastTheme`, no `highContrastDarkTheme` and no `contrastLevel`. Flutter's `highContrast` flag is iOS-only, so Android's contrast setting never reaches the app.
   - **Why:** `color.md › Best practices`: "If you define a custom color, make sure to supply light and dark variants, and an increased contrast option for each variant". `accessibility.md › Vision`: "ensure it at least provides a higher contrast color scheme when the system setting Increase Contrast is turned on".
   - **Fix:** explicit high-contrast token sets (`00` section 4) wired to `highContrastTheme` and `highContrastDarkTheme`, plus an in-app "Increase Contrast" switch.
   - **Decision / Session:** Q4 / S1 (S1-1, S1-2).

2. **TalkBack loses the direction of change on Dashboard cards.**
   - **What:** up or down is shown only by `Icon(arrow_upward / arrow_downward)` and colour, with no semantic label (`dashboard_screen.dart:467-476`). TalkBack reads "12.5%".
   - **Why:** `accessibility.md › Vision`: "Convey information with more than color alone… Offer visual indicators, like distinct shapes or icons, in addition to color".
   - **Fix:** the sign in the text ("+12.5%", "−3.0%") and `Semantics(label: …)`.
   - **Decision / Session:** — / S1 (S1-3).

3. **Out of stock is shown only by the error colour.**
   - **What:** the item card and tile draw the quantity in `scheme.error` when it is ≤ 0, with no word or icon (`item_selector.dart:270-276, 306-310`). The number has no unit or label.
   - **Why:** `color.md › Inclusive color`: "Avoid relying solely on color to differentiate between objects, indicate interactivity, or communicate essential information."
   - **Fix:** "Out of Stock" / "{n} in Stock" text, with colour kept as a second cue.
   - **Decision / Session:** — / S1 (S1-4).

### Improvements

4. **High — Type below Apple's defaults.**
   - **What:** Material 3 body text is 14–16sp. List trailing text is `bodyMedium` 14 (`app.dart:35-38`). Stock quantity is `bodySmall` 12; the change % is `labelMedium` 12.
   - **Why:** `accessibility.md › Vision` table: iOS default 17 pt, minimum 11 pt.
   - **Fix proposed:** Apple's "Large (default)" scale mapped onto the TextTheme.
   - **Decision / Session:** Q3 / Q25. The Material scale is kept; meaningful text gets a 14sp floor and layouts adapt at text scale ≥ 1.5 (S1-5, S1-6). Apple's 17 pt default is an accepted gap, recorded in the system documentation.

5. **High — Tablet at medium width hides navigation labels.**
   - **What:** `NavigationRailLabelType.none` at 600–839dp (`adaptive_shell.dart:81-83`).
   - **Why:** `tab-bars.md › Best practices`: "Include tab labels to help with navigation."
   - **Fix:** labels at every width.
   - **Decision / Session:** Q10 / S1 (S1-7).

6. **High — Destructive actions get the primary role.**
   - **What:** `confirm()` always draws the action as a `FilledButton` (`form_kit.dart:223-226`). There are 16 callers, including Delete (9), Discard Changes (`form_kit.dart:279`), Cancel invoice (`invoice_detail.dart:248`), Restore backup (`data_pages.dart:405`) and Cancel last closing (`opening_form.dart:62`).
   - **Why:**
     - `buttons.md › Role`: "Don't assign the primary role to a button that performs a destructive action, even if that action is the most likely choice."
     - `alerts.md › Buttons`: "If there's a destructive action, include a Cancel button to give people a clear, safe way to avoid the action."
     - `alerts.md › Mobile`: "Use an action sheet — not an alert — to offer choices related to an intentional action."
   - **Fix:** `confirm(destructive: true)`. On phones, an action sheet; on tablets, a dialog with a red TextButton and Cancel as the default.
   - **Decision / Session:** Q13 / S2 (S2-4).

7. **High — Validation by alert.**
   - **What:** every refused save opens a "Cannot save" `AlertDialog` with OK (`form_kit.dart:19-46`), even when the field errors already show inline (`form_kit.dart:261`, `:492`).
   - **Why:**
     - `feedback.md › Best practices`: "Consider integrating status feedback into your interface."
     - `alerts.md › Best practices`: "Use alerts sparingly."
     - `entering-data.md › Best practices`: "Dynamically validate field values."
   - **Fix:** field errors, a scroll to the first one and an inline banner. A dialog stays only for business-rule refusals.
   - **Decision / Session:** Q9 / S2 (S2-5).

8. **High — No point of view (craft).**
   - **What:** a teal seed, default Material 3 surfaces, and 8 identical number cards (`dashboard_screen.dart:123-176`) in the templated "label over a big number" pattern.
   - **Why:** SKILL.md › Lens 3, craft: "A palette, type pairing, or layout that arrives with no reason rooted in the product is a default, not a choice."
   - **Decision / Session:** Q21–Q24, Q28. A blue accent on neutral greys (S1-1). No signature element: the app is a deliberately quiet utility (Q23). The dashboard is trimmed to 4 primary figures plus "More" (S4-7).

9. **Medium — Add lives in a floating action button.**
   - **What:** the `MasterList` FAB (`form_kit.dart:618`), and the same in `item_pages.dart` and `tree_masters.dart`.
   - **Why:** SKILL.md › Lens 2: "Actions on the current view live in toolbars." `toolbars.md › Actions`: "Provide actions that support the main tasks people perform."
   - **Fix:** a "+" in the toolbar.
   - **Decision / Session:** Q12 / S2 (S2-3).

10. **Medium — Delete sits in the toolbar beside Save.**
    - **What:** `form_kit.dart:367-380`.
    - **Why:** `toolbars.md › Best practices`: "Choose items deliberately to avoid overcrowding."
    - **Fix:** a red "Delete {Thing}" row at the end of the form.
    - **Decision / Session:** Q14 / S2 (S2-6).

11. **Medium — The discount dialog's action is "OK".**
    - **What:** `cart_panel.dart:203`.
    - **Why:** `alerts.md › Buttons`: "Avoid using OK as the default button title unless the alert is purely informational."
    - **Fix:** "Apply Discount".
    - **Decision / Session:** — / S2 (S2-8).

12. **Medium — Swipe-to-remove a cart line has no undo.**
    - **What:** `cart_panel.dart:57-70`.
    - **Why:** SKILL.md › Lens 4: "Undo covers the rest." `accessibility.md › Mobility`: "Offer alternatives to gestures." An alternative exists: Remove in the line detail and on the tablet pad.
    - **Fix:** a SnackBar with Undo.
    - **Decision / Session:** Q26 / S4 (S4-1).

13. **Medium — The overflow menu is Android-shaped and its items name mechanisms.**
    - **What:** `Icons.more_vert` (`pos_screen.dart:216`); the items "Toggle Recent Orders" and "Close the POS".
    - **Why:** `writing.md › Best practices`: "Be action oriented."
    - **Fix:** a horizontal ellipsis; "Recent Orders", "Close Register…".
    - **Decision / Session:** Q16 / S2 (S2-1, S2-8).

14. **Medium — No large titles on top-level screens.**
    - **What:** every `AppBar` is the standard size.
    - **Why:** `toolbars.md › Phone (iOS)`: "Use a large title to help people stay oriented as they navigate and scroll."
    - **Decision / Session:** Q11 / S2 (S2-2), with grouped inset lists (Q15, S2-7).

15. **Medium — Error copy shows internals.**
    - **What:** `unexpectedError` is "Something went wrong: {detail}" with the raw exception text (`form_kit.dart:197`, `pos_screen.dart:179`, `form_kit.dart:625`).
    - **Why:** `writing.md › Best practices`: "Write clear error messages."
    - **Fix:** a plain cause and a next step; the raw detail behind "Details".
    - **Decision / Session:** Q26 / S3 (S3-1).

16. **Medium — Mixed capitalization.**
    - **What:** 264 short labels are Title Case and 45 are sentence case. Examples: "Hide images" next to "Hide unavailable Items", "Must be Whole Number", "Take photo", "Back up now", "Create new".
    - **Why:** `writing.md › Best practices`: "Adopt capitalization rules that align with your app's style, then apply them consistently." SKILL.md › Lens 5: Apple uses title-style for buttons, menu items and titles.
    - **Decision / Session:** Q5 / S3 (S3-1).

17. **Medium — ERPNext jargon in the interface.**
    - **What:** Batch ×19, Warehouse ×16, UOM ×6, Valuation Rate ×5, Material Receipt/Issue, Naming Series, Sales Taxes and Charges Template, and more: 162 messages in all.
    - **Why:** SKILL.md › Lens 5: "Names come from what people control and recognize, not from how the system is built."
    - **Decision / Session:** Q6, Q17–Q20: plain words everywhere, on screens, receipts and CSV, display only / S3.

18. **Medium — Reduced motion has no explicit answer.**
    - **What:** no `MediaQuery.disableAnimations` check; only the default route transitions (`router.dart:121` uses `NoTransitionPage` for expanded Setup only).
    - **Why:** `accessibility.md › Cognitive`: "Replacing transitions in x-, y-, and z-axes with fades to avoid motion."
    - **Decision / Session:** Q26 / S4 (S4-3).

19. **Medium — The chart's text alternative is hidden.**
    - **What:** it appears only when someone taps the chart title, and then in an AlertDialog (`dashboard_charts.dart:62-92`).
    - **Why:** `modality.md › Best practices`: "Present content modally only when there's a clear benefit."
    - **Fix:** a visible "Show as Table" toggle in the card.
    - **Decision / Session:** Q26 / S4 (S4-6).

20. **Low — Tab icons are outlined when unselected.**
    - **What:** `adaptive_shell.dart:34-48`.
    - **Why:** `tab-bars.md › Best practices`: "Prefer filled symbols or icons for consistency with the platform."
    - **Decision / Session:** Q16 / S2 (S2-1).

21. **Low — No medium detent on phone sheets.**
    - **What:** `child_table.dart:22-30`.
    - **Why:** `sheets.md › Mobile`: "In an iPhone app, consider supporting the medium detent to allow progressive disclosure of the sheet's content."
    - **Decision / Session:** Q26 / S4 (S4-5).

22. **Low — No haptics.**
    - **What:** nothing on add-to-cart, payment complete or a refusal. This is judgment: `playing-haptics.md` was not opened during the audit.
    - **Decision / Session:** Q26 / S4 (S4-2).

23. **Low — Money is not in tabular figures.**
    - **What:** totals and report columns (judgment).
    - **Decision / Session:** Q26 / S4 (S4-4).

### Craft notes

- **Point of view:** none at audit time (finding 8). The owner chose a deliberately quiet utility (Q23). That is a valid answer for a single-owner POS, and the design should say so rather than pretend to a signature.
- **Template check:** the Material teal default and the "big number over small label" cards were defaults, not choices. They are replaced by the blue/neutral tokens and the trimmed dashboard.
- **Typography:** the system face (Roboto) is right for navigation and controls (Q2).
- **Signature:** the suggested Register moment (a "Charge {total}" button and a paper-like receipt) was **not adopted (Q23)**.
- **Remove one accessory:** Dashboard's 8 equal number cards become 4 plus "More" (S4-7).

### What works (keep)

- Layout follows the window width, not the device (`window_size.dart`). `layout.md › Size classes`: "Determine layout based on size classes, not device type or orientation."
- The same functions at every size: a compact two-step Register; on tablets, the selector, cart and number pad side by side.
- Every colour comes from ColorScheme roles. Dark mode follows the device with no app toggle.
- Computed contrast from spec tones, all ≥ 4.5:1:

  | Pair | Contrast |
  |---|---|
  | onSurface on surface, light | 16.3:1 |
  | onSurface on surface, dark | 14.4:1 |
  | onSurfaceVariant on surface | 8.9:1 |
  | primary on surface | 6.2:1 |
  | onPrimary on primary | 6.5:1 |
  | error on a card | 5.9:1 |
- 37 of 38 icon buttons have tooltips. Status chips carry text as well as colour (`status_chip.dart`).
- Text scale 2.0 has been verified repeatedly by the testers; `report_table.dart` measures the real text.
- Sheets open on the root navigator with a grabber (`child_table.dart:27-30`) and stay clear of the keyboard. Back on a changed form asks first (`form_kit.dart:270-285`).
- Save is a prominent FilledButton in the toolbar. `toolbars.md › Actions`: "Use the `.prominent` style for key actions such as Done or Submit."
- Empty states invite the next action: "Scan or tap an item to start a sale.", the MasterList Add button, and "Open Cash Register" on the Dashboard.
- Permissions are asked in context: the camera on scan, Bluetooth on choosing a printer.

### Platform notes

- **Android-only:** Apple's platform conventions are applied by request. Android's system back gesture (predictive back) satisfies "swipe to navigate back" (`designing-for-ios.md › Best practices`).
- **Fonts and symbols:** SF Pro and SF Symbols are licensed for Apple platforms only and cannot ship in an Android app. Roboto is used (Q2). `cupertino_icons` (MIT) would be allowed, but the rounded Material set was chosen (Q16).
- **Liquid Glass and blur:** not applicable on Android. BackdropFilter is costly on low-end devices and on the no-GPU emulator (`--no-enable-impeller`). None is used (Q7).
- **Text size:** Android's largest system text scale is 200%. Apple asks for "at least 200 percent" (`accessibility.md › Vision`). It is already tested.
- **iPhone Duo:** not applicable.
