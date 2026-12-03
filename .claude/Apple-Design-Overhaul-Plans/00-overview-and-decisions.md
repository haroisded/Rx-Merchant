# Apple Design Overhaul — 00 Overview and Decisions

Status: planned, not built. Built over 4 sessions: `01` to `04` in this folder.
Written: 2026-12-03. Source: the Hard Audit (`05-hard-audit-report.md`) and a grilling session with the owner (30 decisions, section 3).

## 1. Context

- Rx Merchant is an offline POS for a single store owner (Flutter, SQLite/drift, Riverpod, go_router). It runs on Android phones and tablets only. Milestones M0–M9 are done; there are 323 tests, about 650 English messages and about 26k lines in `lib/`.
- It was built "Material 3 only": system documentation constraint C-5 and `Foundation-Plans/00-overview-and-foundation.md` §7.
- The owner wants the whole app to comply with the apple-design skill (`.agents/skills/apple-design/SKILL.md`). The app was reviewed in "Hard Audit" mode: the skill's Code-audit mode plus all five lenses at the strictest severity. ("Hard Audit" is not a mode named in SKILL.md.)
- The skill normally gives an Android-only app only the principles and foundations, not Apple's platform conventions (SKILL.md › Step 1). The owner asked for full compliance, so conventions are included **by request**.
- Rating at audit: **Critical issues** (3 Critical, 5 High, 15 Medium/Low). Full report: `05-hard-audit-report.md`.
- Goal: fix accessibility first, then conventions, then copy, then polish. Business rules, the schema and the CLAUDE.txt workflow stay as they are.

<context only of user prompt>
# the prompt below is what started everything 

- i would like to revamp and make the design of my entire mobile app comply to the standards of 
  "B:\Development-Projects\rx_merchant\.claude\skills\apple-design" 

Problems...
* this app is almost finished, but yet I have chosen to make it comply to [Apple Design],
* this also uses Flutter - Google Material Design ( but more of using its components
  rather than complying to its standard ) 
* this application is focused for Android Mobile and Andriod Tablet Applications ONLY

and so using the [APPLE DESIGN SKILL ONLY]

Do not review it like a design draft. Review it like an app that is about to ship 
and you are the last line of defense before App Store review.

Use the apple-design-skill. Follow its SKILL.md review process exactly - Run the review in **Hard Audit mode**. 

Once done [use Matt Pococks grillme skill] - to generate the plan 

( note ): 
once the plan is created, its not execute at this session so purely 
just focus on creating the plan this session 
</context only of user prompt>

## 2. Start of every session: read first

1. `CLAUDE.txt` (repo root): navigation, tool calling, reviews, emulator flow, finalization.
2. `.claude/erpnext-planner/system-documentation.md` (the current system).
3. The latest report in `.claude/commits/`, plus any new files in `.claude/reports/`.
4. This file, then that session's file (`01`–`04`), then `05-hard-audit-report.md` for the findings it closes.
5. The apple-design skill pages the session's file names, for wording and citations.

## 3. Decision log (grilling, 2026-12-03)

| # | Question | Decision |
|---|---|---|
| Q1 | How far to go | Apple structure and behaviour on **restyled Material widgets**. No swap to Cupertino widgets |
| Q2 | Typeface | **Roboto** (Android system font). SF Pro is licensed for Apple platforms only |
| Q3 | Type scale | **Keep the Material scale.** Apple's "default 17 pt" is an accepted gap, recorded in the system documentation |
| Q4 | Increased contrast | **High-contrast light and dark themes plus an in-app "Increase Contrast" switch** in Setup › System Settings. Flutter's high-contrast flag is iOS-only |
| Q5 | Capitalization | **Title Case** for buttons, titles, menu items, tab labels and field labels. **Sentence case** for messages, hints, errors and empty states |
| Q6 | ERPNext jargon | **Plain words everywhere** |
| Q7 | Liquid Glass / blur | **None**; solid surfaces |
| Q8 | Documents to update | **system-documentation.md and plan 00 §7 (both copies)**; plans 01–05 stay as history |
| Q9 | Validation | **Inline**: field errors, scroll to the first, a banner in the form. A dialog stays only for business-rule refusals with no field |
| Q10 | Tablet navigation | **Rail with labels at every tablet width** |
| Q11 | Large titles | On **Invoices, Stock, Dashboard, Setup and master lists**. The Register keeps a compact bar; forms and details stay standard |
| Q12 | Add button | **"+" in the toolbar**; empty states keep their Add button |
| Q13 | Confirmations | **Phone: action sheet** (red action and Cancel). **Tablet: dialog** with a red TextButton; Cancel is the default |
| Q14 | Delete button | **Red "Delete {Thing}" row at the end of the form** |
| Q15 | Grouped inset lists | **Setup workspace, settings pages, record forms**; data lists stay plain |
| Q16 | Icons | **Material Rounded, filled**, everywhere; a chevron for Back; a horizontal ellipsis for More |
| Q17 | Glossary | **Approved as proposed** (section 6) |
| Q18 | Stored data | **Display only.** Database values and number prefixes (ACC-SINV-, MAT-STE-) do not change; stored values are shown through label maps. This also closes P-11 |
| Q19 | Where plain words apply | **Screens, receipts/PDF/thermal and CSV** |
| Q20 | Old CSV headers | Import **accepts only the new headers** |
| Q21 | Store type | **General retail**; the app stays neutral about the product |
| Q22 | Accent | **A new accent** (blue, Q24), not the old teal |
| Q23 | Signature element | **None: a quiet utility** |
| Q24 | Accent value | **Blue**: #1A5FD0 light, #5E9CFF dark |
| Q25 | Text floor | **14sp minimum** for meaningful text (stock quantity, change %, totals, lock notes); captions and badges may stay 11–12sp. **Layouts adapt at text scale ≥ 1.5** (stack, wrap, fewer grid columns) |
| Q26 | Smaller fixes | **All**: undo and haptics; reduced motion and tabular figures; sheet detent and chart table toggle; dashboard trim and copy fixes |
| Q27 | Slicing | **4 sessions by lens** (`01`–`04`) |
| Q28 | Surfaces | **Neutral greys**, not blue-tinted Material tones (section 4) |
| Q29 | Control restyle | **Bars, lists and switches.** Tab bar and rail: no pill, accent-tinted selection. Lists: chevrons on rows that navigate, inset separators. Switches: no thumb icons. Buttons and fields keep Material shapes |
| Q30 | Verification | **Test matrix plus a brief for the AI tester run**, every session (section 8) |

Decided on the owner's behalf (change if wrong):
1. The light "label 2" grey is **#636366 solid**, not #3C3C43 at 60%. The 60% value is Apple's own and measures 3.44:1 on white and 3.08:1 on #F2F2F7, below 4.5:1. #636366 measures 5.99:1 and 5.37:1.
2. A CSV with the old column names is refused with: "This file uses the old column names. Download the new template."
3. Localization **keys** stay the same; only their **values** change. This keeps the diff and the test edits small.
4. The grey values are close to Apple's reference values. They are defined once as tokens, because Android has no API for Apple's system colours (`color.md › System colors`: "Avoid hard-coding system color values").

## 4. Token system (built in session 1)

Colours are solid values with contrast computed by WCAG.

| Role | Light | Dark | HC light | HC dark | Contrast |
|---|---|---|---|---|---|
| grouped background | #F2F2F7 | #000000 | #E5E5EA | #000000 | — |
| cell / plain background | #FFFFFF | #1C1C1E | #FFFFFF | #1C1C1E | — |
| cell 2 (nested, sheets) | #F7F7F9 | #2C2C2E | #F2F2F7 | #2C2C2E | — |
| label | #000000 | #FFFFFF | #000000 | #FFFFFF | ≥ 16:1 |
| label 2 | #636366 | #98989F | #3A3A3C | #D1D1D6 | 5.99:1 on white, 5.94:1 on #1C1C1E |
| separator | #C6C6C8 | #38383A | #8E8E93 | #636366 | non-text |
| accent | #1A5FD0 | #5E9CFF | #0B3F91 | #A9C9FF | 5.85:1 / 6.22:1; HC 9.84:1 / 10.12:1 |
| error | #C62828 | #FF6B6B | set and checked in session 1 | set and checked in session 1 | 5.62:1 / 6.13:1 |
| success | #1B7A4B | set in session 1 | set in session 1 | set in session 1 | 5.34:1 on white |
| warning | #9A5B00 | set in session 1 | set in session 1 | set in session 1 | 5.43:1 on white |

Rules:
- Every `ColorScheme` role is set explicitly; no seed, so no generated tint leaks in. Widget themes are set explicitly too: `navigationBarTheme`, `navigationRailTheme`, `bottomSheetTheme`, `dialogTheme`, `cardTheme`, `switchTheme`, `listTileTheme`, `dividerTheme`, `scaffoldBackgroundColor`.
- One colour means one thing. Blue is for actions, selection and links only. Green, orange and red are for status only.
- Type: Roboto with the Material `TextTheme`. Meaningful text is at least `bodyMedium` (14sp). Money and quantities use `FontFeature.tabularFigures()` (session 4).
- Layout: the window size classes stay (`lib/core/widgets/window_size.dart`). New `largeText(context)`: text scale ≥ 1.5, measured with `MediaQuery.textScalerOf(context).scale(14) >= 21`.
- Motion: no orchestrated moment. Transitions fade when Android's "Remove animations" is on (`MediaQuery.disableAnimations`).
- No blur, no translucency.

The Register (the key screen):
```
Compact (<600)                     Regular (≥840)
┌ Cash Register         ⋯ ┐        ┌Rail┬ Search  [scan] ─────────┬ Cart ─────────┐
│ [Search…        ][scan] │        │ ▣  │ Category ▾               │ line  qty  amt│
│ Category ▾              │        │Reg │ ┌──┐┌──┐┌──┐┌──┐          │ …             │
│ ┌────┐ ┌────┐           │        │ ▢  │ │  ││  ││  ││  │          │ Subtotal      │
│ │item│ │item│           │        │Inv │ └──┘└──┘└──┘└──┘          │ Total         │
│ └────┘ └────┘           │        │ …  │                           │[Discount][Checkout]
│ 🛒 3 items · Total 12.50 ›│      │    │                           │ Qty|Disc|Rate │
├─────────────────────────┤        │    │                           │ number pad    │
│ Register Invoices Stock…│        └────┴───────────────────────────┴───────────────┘
```

## 5. Sessions

| Session | File | Lens | Closes audit findings |
|---|---|---|---|
| S1 | `01-s1-accessibility-and-tokens.md` | Accessibility and tokens | 1, 2, 3, 4 (in part), 5, 8 (colour) |
| S2 | `02-s2-platform-conventions.md` | Platform conventions | 6, 7, 9, 10, 11, 13, 14, 20 |
| S3 | `03-s3-plain-words-and-capitalization.md` | Content and writing | 15, 16, 17 |
| S4 | `04-s4-polish-and-documents.md` | Polish and documents | 8 (dashboard), 12, 18, 19, 21, 22, 23 |

The order is the skill's: accessibility, then conventions, then craft, then polish (SKILL.md › Design improvement mode, step 5). Each session needs the ones before it.

## 6. Glossary (on screen ← ERPNext; database values unchanged)

| On screen | ERPNext name |
|---|---|
| Unit | UOM / Unit of Measure |
| Units per Pack | Conversion Factor |
| Unit Cost | Valuation Rate |
| Costing Method | Valuation Method |
| Stock Movement | Stock Entry |
| Stock In / Stock Out / Move Stock | Material Receipt / Material Issue / Material Transfer |
| Stock Count | Stock Reconciliation |
| Stock History | Stock Ledger |
| Location | Warehouse |
| Category | Item Group |
| Option / Variant | Attribute / Variant |
| Serial Number | Serial No |
| Track Batches / Track Serial Numbers | Has Batch No / Has Serial No |
| Payment Method | Mode of Payment |
| Tax Profile | Sales Taxes and Charges Template |
| Item Tax Rate | Item Tax Template |
| Register Settings | POS Settings |
| Open Register / Close Register | POS Opening Entry / POS Closing Entry |
| Starting Cash / Counted Cash | Opening Amount / Closing Amount |
| Refund | Return / Credit Note |
| Post / Posted | Submit / Submitted |
| Void / Voided | Cancel / Cancelled |
| Subtotal / Total | Net Total / Grand Total |
| Change Due | Change Amount |
| Document Numbering | Naming Series |
| Receipt Header / Receipt Title | Letter Head / Print Heading |
| Store Defaults | Global Defaults |
| Sales Settings | Selling Settings |
| Quantity Decimals / Money Decimals | Float Precision / Currency Precision |
| Lock Stock Before | Stock Frozen Upto |
| Allow Selling Below Zero | Allow Negative Stock |

These stay as they are: Batch, Price List, Item Code, Discount, Draft.

## 7. Wrap-up at the end of every session (CLAUDE.txt)

1. Flutter review and Ponytail review of the session's changes.
2. Fix the problems they report, using Ponytail.
3. Write the session report: `.claude/commits/<YYYY-MM-DD_HH-MM-SS>.txt`. The owner commits.
4. Update `.claude/erpnext-planner/system-documentation.md` (ISO/IEC/IEEE 15289): change history, design decisions, interface section, verification.
5. Refresh Graphify.

## 8. Verification for every session

- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `dart fix --dry-run`, `flutter test` (323 tests or more; update finders and strings in the same session), `flutter build apk --release`.
- Emulator, following the CLAUDE.txt flow: `emulator -avd <name> -no-snapshot-load`, then `adb uninstall com.rx_merchant.rx_merchant`, then `flutter run --no-enable-impeller`. Run it on `Medium_Phone_API_36.1` and on `Medium_Tablet`.
- Test matrix on every screen the session changed:
  - text scale 1.0 and 2.0
  - light and dark
  - Increase Contrast on (from session 1)
  - TalkBack on the changed controls
  - "Remove animations" on (from session 4)
- A short brief for the AI tester run (mobile-agent-testers), placed in the session report: what changed and which flows to stress.

## 9. Out of scope for the whole overhaul

- Database schema, stored values, number prefixes, business rules.
- Cupertino widgets, SF fonts, SF Symbols, Liquid Glass or blur.
- An app-level light/dark switch: the device setting decides (SKILL.md › Lens 2: "light and dark appearance with no app-specific appearance switch").
- Plans 01–05 in `Foundation-Plans/`: kept as history.
