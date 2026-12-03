# Apple Design Overhaul — 03 Session S3: Plain Words and Capitalization

Goal: every word a person sees names what they recognize, in one capitalization style: on screens, receipts and CSV files.
Prerequisites: S1, S2 (their new messages are already in the final style).
Decisions applied: Q5, Q6, Q17, Q18, Q19, Q20 (see `00`, section 3). Glossary: `00` section 6.
Closes audit findings: 15, 16, 17. See `05-hard-audit-report.md`.
Skill pages to cite: `writing.md`, `alerts.md` (button titles), SKILL.md › Lens 5.

## Rules

1. **Display only (Q18).** Database values, option values, statuses and number prefixes (ACC-SINV-, MAT-STE-, ...) do not change. No migration. Old backups stay valid.
2. **Keys stay** (decided on the owner's behalf). In `app_en.arb` only the values change.
3. **Title Case (Q5)** for buttons, titles, menu items, tab labels, field labels, section headings and column headers. **Sentence case** for messages, hints, help lines, errors, refusals and empty states.
4. **Glossary (Q17)** from `00` section 6, applied the same way everywhere, including inside sentences (for example "Not enough stock in Location {location}").
5. **Plain words reach receipts and CSV (Q19).** CSV import accepts **only the new headers (Q20)**.

## Files touched

| File | Change |
|---|---|
| `lib/l10n/app_en.arb` (+ generated `app_localizations*.dart`) | about 162 messages with ERPNext terms; the 45 capitalization outliers; action labels; error copy |
| `lib/core/widgets/status_chip.dart` and new label maps beside it | stored values shown through maps |
| screens that show stored option values raw (P-11) | use the maps |
| `lib/features/invoices/logic/receipt_text.dart`, `print_layout.dart`, `escpos.dart`, `lib/features/invoices/ui/invoice_pdf.dart` | receipt and PDF wording |
| `lib/features/setup/logic/data_import.dart`, `lib/features/setup/data/data_import_db.dart` | CSV headers, templates, old-header refusal |
| report and data export code (`report_table.dart` export headers, `data_pages.dart`) | CSV export headers |
| `test/` | strings, CSV fixtures |

## Steps

**S3-1 Messages (`app_en.arb`).**
- Apply the glossary to every message containing an ERPNext term (about 162; list them with a script first, and record the before/after list in the session report).
- Fix the 45 capitalization outliers. Examples: "Hide images" → "Hide Images"; "Hide unavailable Items" → "Hide Unavailable Items"; "Must be Whole Number" → "Must be a whole number." (a message); "Take photo" → "Take Photo"; "Back up now" → "Back Up Now"; "Create new" → "Create New"; "Cannot save" → "Cannot Save".
- Action labels name what happens (`writing.md` › "Be action oriented."). Post/Void replace Submit/Cancel on documents (glossary).
- Error copy (finding 15): `unexpectedError` becomes a plain cause and a next step, for example "Couldn't save this record. Try again; if it keeps failing, back up and restart the app." The raw exception moves behind a "Details" expander in `showProblems`. No apologies (`writing.md` › "Write clear error messages.").
- Empty states stay sentence case and invite the next action. "Nothing here yet." becomes "No {things} yet." with the existing Add button.
- Run `flutter gen-l10n`.

**S3-2 Stored values (Q18, P-11).**
- Extend the `statusLabel()` pattern (`status_chip.dart`) to every stored value a person sees. Each map is a `switch` from the stored English value to a message, with unknown values shown as stored:
  - stock movement purposes
  - Payment Method types
  - costing methods
  - tax charge types
  - rounding method
  - document statuses (Posted, Voided)
- Use the maps wherever these values are shown in lists, chips, dropdown items and reports. Dropdowns still store the original value.
- Close P-11 in the system documentation.

**S3-3 Receipts, PDF and thermal (Q19).**
- `receipt_text.dart`, `print_layout.dart`, `invoice_pdf.dart`, `escpos.dart`:
  - Subtotal, Total, Change Due, Refund, Payment Method
  - "Receipt Header" and "Receipt Title" only where the setting names appear, not on the paper
- Check 58mm and 80mm widths for wrapping.

**S3-4 CSV (Q19, Q20).**
- Import templates, import column matching, data export and report exports use the new header names (Title Case, glossary).
- Import of a file whose header row matches the old ERPNext names: refuse with "This file uses the old column names. Download the new template." Do not import partially.
- Update the CSV test fixtures.

**S3-5 Tests.**
- Update every string finder and CSV fixture. The schema and the business-rule tests must not change; if one fails, a stored value was renamed by mistake.

## Out of scope in S3

The database, stored values, number prefixes; the plans in `Foundation-Plans/` (kept as history, Q8); layouts and components (S1, S2).

## Verification

- Everything in `00` section 8.
- Script check: no message in `app_en.arb` still contains a glossary ERPNext term, except the ones the glossary keeps and the ERPNext names quoted on purpose in help text.
- Script check: every short label (2–5 words, no ending punctuation) is Title Case.
- A sale, a refund, a voided invoice, a stock movement and a stock count on the phone emulator: screens, the PDF preview and the receipt text all use the new words; the stored data is unchanged (Invoices list filters still work).
- CSV: download the template, fill one row, import it. Import an old-header file and get the refusal.
- Tester brief: read every screen for leftover ERPNext words and mixed capitalization; try an old CSV.

## Wrap-up

`00` section 7. System documentation for this session:
- the UI ↔ ERPNext glossary table
- C-6 (localisation) note: stored values now shown through label maps
- P-11 closed
- the CSV header change and the old-header refusal
- the user guide text updated to the new words
