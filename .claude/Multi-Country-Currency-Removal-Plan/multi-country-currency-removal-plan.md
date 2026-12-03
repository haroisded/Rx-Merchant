# Limit the app to Philippines + United States

## Context
The owner wants the app to support only 2 countries: Philippines (PHP) and United States (USD), with locale formats locked to the PH/US norms.
Today "multi-country" means a 250-country data file, a wizard and Store Profile with separate country and currency pickers, and System Settings that offer 8 number formats, 6 date formats, 2 time formats and a week-start choice. There is no multi-currency transaction logic: one store currency is chosen at setup, with no exchange rates.
Outcome: less surface (fewer settings and code paths, and fewer locale bugs like those in bug reports 1–3), and P-19 ("Dolar estadounidense") disappears.

## Decisions (grilling, 14 questions)
| # | Decision |
|---|---|
| Q1 | Delete the 248 other countries from `assets/country_info.json`, keeping PH and US |
| Q2 | Currency fixed by country: PH→PHP, US→USD. No currency picker |
| Q3 | Formats locked entirely: no Number, Date, Time or Week-start setting |
| Q4 | No migration. Old DBs and backups load as they are; stored keys are ignored; clear emulator data |
| Q5 | Wizard preselects the device country if it is PH or US, otherwise **United States** |
| Q6 | Locked values: `#,###.##` · `mm/dd/yyyy` · 12-hour `h:mm a` (new) · week starts Sunday |
| Q7 | No tax seed (unchanged) |
| Q8 | Testers repo untouched |
| Q9 | Store Profile Country locks with Default Currency after the first posting (SET-R2) |
| Q10 | Money Decimals locked to 2 (setting deleted). Quantity Decimals and Rounding Method stay |
| Q11 | Currency page keeps only Smallest Currency Fraction Value (cash rounding). Symbol, fraction, units and side are fixed from the data |
| Q12 | Hide Currency Symbol switch stays |
| Q13 | System Settings' Country field is deleted |
| Q14 | Wizard format preview is deleted |

## Plan

### 1. Data
- `assets/country_info.json`: keep 2 lines only (PH line 174, US line 235, unchanged). `pubspec.yaml:88-91` comment: "2 countries".
- `lib/features/setup/data/country_info.dart`: delete the `currencyPrecision` getter (:47-51), since both currencies are 2 decimals. Fix the "57 KB" loader comment. Keep the loader and `toCurrency()`.

### 2. Lock point: settings getters (one change, all ~40 callers follow)
`lib/core/db/singles.dart` `SystemSettings`:
- `numberFormat`, `dateFormat`, `timeFormat`, `firstDayOfWeek` and `currencyPrecision` return constants (`'#,###.##'`, `'mm/dd/yyyy'`, `'h:mm a'`, `'Sunday'`, `2`), each with a `// locked: PH/US only (D-xxx)` note.
- Delete `country`.
- Stored keys are ignored (Q4). Callers of `system.currencyPrecision` stay as they are.

### 3. Engine trim: delete paths that can no longer be reached
- `lib/core/numbers/format.dart`:
  - `formatNumber` keeps only `#,###.##` grouping. Indian grouping (:13, :27) and the other separators go.
  - `parseNumber`: `.` decimal and `,` groups. The group-size check and 1e12 limit stay.
  - `decimalMarkOf` is deleted.
  - `formatCurrency` always puts the symbol on the left, so the `symbolOnRight` parameter goes; `hideSymbol` stays.
  - `formatDate`/`parseDate` handle only `mm/dd/yyyy`; `formatTime` handles only `h:mm a` (en_US pinned, D-7).
  - The format parameter is dropped where it now carries only one value. Callers are `Formats` and tests.
- `lib/core/numbers/formats.dart`: delete `decimalMark` and drop `symbolOnRight`.
- `lib/core/numbers/in_words.dart`: delete the `indian` lakh/crore path. `pos_db.dart:584` drops the flag.
- `notANumber` message (`app_en.arb:108`): drop the `{mark}` placeholder. Callers: `pos_widgets.dart:90`, `simple_masters.dart:91`, `tax_template_pages.dart:89`, `settings_pages.dart:205`, Data Import.
- `pos_widgets.dart:162`: the number pad's decimal key is a plain `.`.
- `lib/core/widgets/date_field.dart`:
  - `showTimePicker` (:43) is forced to 12-hour with `MediaQuery(alwaysUse24HourFormat: false)`. This also closes the open "picker follows device 12/24" item.
  - `firstDayOfWeekIndex` (:138-149) follows the constant; simplify it if that's trivial.
- `periods.dart`/`dashboard_providers.dart`: unchanged. They read the constant `'Sunday'` through `firstDayOfWeekProvider`.

### 4. Setup UI (`lib/features/setup/ui/`)
- `settings_pages.dart`:
  - System Settings: delete the Country (:357-371), Date/Time/Number Format, First Day of Week and Money Decimals fields, plus the option lists (:239-250, :399). Quantity Decimals, Rounding Method, backups, contrast, language and the time-zone display stay; keep the preview if it still shows something useful.
  - Store Profile (:286-345):
    - Country becomes a 2-choice dropdown, locked by `lockReason` after the first posting, the same as currency.
    - Default Currency is read-only "PHP · Philippine Peso" and follows the country.
    - `beforeSave` writes the matching currency through `db.addCurrency` (exists, `setup_queries.dart:88`) and `default_currency`.
    - Old-DB country shows blank (SinglesForm's existing rule).
  - Global Defaults (:514-519): the currency name comes from the 2-entry list, which closes P-19. Hide Currency Symbol (:542) stays.
- `wizard_screen.dart`:
  - The Region step becomes a Country `DropdownMenu` (D-20: short list) plus the currency as text.
  - Delete the currency picker and its search ranking (:230-254) and the format preview (:255-266).
  - Preselect (:97-106): the device country if it is PH or US, else US.
- `simple_masters.dart` Currency page (:19-125): delete the symbol, fraction, fraction units and symbol-on-right fields (:59-79, :97-102). Keep the read-only code, Smallest Currency Fraction Value and the live preview.
- `seed.dart:110-123`: stop writing `date_format`, `number_format`, `time_format`, `first_day_of_week`, `currency_precision` and System Settings `country`. Keep Store Profile `country` and `default_currency`.
- `lib/l10n/app_en.arb`: delete messages that are no longer used (dateFormat, timeFormat, numberFormat, firstDayOfWeek, currencyPrecision, symbolOnRight, currency search hints, preview labels…), then `flutter gen-l10n`.

### 5. DB
- No schema change and no migration (Q4); the version stays 2.
- `currency.symbol_on_right` stays and is unused. Add a `ponytail:` note: drop it at the next schema bump.

### 6. Tests
- Rewrite:
  - `country_info_test.dart`: exactly PH and US, with their fields.
  - `format_test.dart`: keep `#,###.##`, add `mm/dd/yyyy` and `h:mm a`; delete the other formats and `decimalMarkOf`.
  - `date_field_test.dart`: mm/dd/yyyy, Sunday first.
  - `in_words_test.dart`: delete lakh/crore; PHP and USD stay.
  - `app_test.dart:59` SET-B1: no currency picker or preview.
  - `singles_test.dart:168`.
  - `setup_db_test.dart` philippines fixture (the 3 UI tests reuse it).
- Add:
  - Store Profile PH→US before any posting swaps to USD.
  - Country locked after a posting (extend SET-A13).
  - Wizard falls back to US for a non-PH/US device locale.
  - Time shows as `3:45 PM`.
- Each new test must fail on the old code first.

### 7. Docs and wrap-up (CLAUDE.txt)
- Plans, both copies (`.claude/erpnext-planner/Foundation-Plans/` and `B:\Development-Projects\erpnext-planner\Plans\`):
  - 00: scope "PH and US only".
  - 01: wizard, SET-R2/R3/R5, System Settings, Currency, Store Profile.
  - 03, 04 and 05 wherever they mention number formats, week start, lakh/crore or symbol side.
- `system-documentation.md`, new issue:
  - SET-R2/R3/R5 and INV-R19.
  - D-7, D-15, D-16, D-66, D-86, D-89 superseded; a new D for the lock.
  - P-19 closed; glossary, file tree, settings keys, user guide.
- Reviews: Flutter Review and Ponytail Review, then Ponytail fixes. Refresh graphify. Write the session report to `.claude/commits/<timestamp>.txt`. The user commits.

## Verification
- `dart format --set-exit-if-changed lib test`, `flutter analyze`, `dart fix --dry-run`, `flutter test`, `flutter build apk --release`.
- `rg -n "#,##,###|# ###|#'###|#\.###|dd\.mm|decimalMarkOf|symbolOnRight|first_day_of_week|currency_precision" lib test` should hit only the generated drift code and the `ponytail:` note.
- Emulator, following the CLAUDE.txt flow (uninstall first, `flutter run --no-enable-impeller`), on Medium_Phone_API_36.1 and Medium_Tablet:
  - Wizard: Country dropdown shows only Philippines and United States; the device (en-US) preselects US; switching to PH shows "PHP · Philippine Peso".
  - System Settings: no format, week or Money Decimals fields.
  - Currency page: only Smallest Currency Fraction Value. Set 0.25 and check that a sale's Rounded Total rounds.
  - Sale on a PH store: amounts `₱ 1,234.50`; receipt time `3:45 PM`; In Words "PHP … Centavo only."; date picker mm/dd/yyyy with Sunday first; time picker 12-hour.
  - Store Profile after the sale: Country and Currency greyed with the lock note. Global Defaults shows "USD · US Dollar" on a US store.
  - Logcat shows 0 Flutter errors.
