# Rx Merchant: System Documentation

## 0. Document control

| Item | Value |
|---|---|
| Title | Rx Merchant: System Documentation |
| System | Rx Merchant, an offline Android point-of-sale app |
| System version | 1.0.0+1 (`pubspec.yaml`) |
| Date of issue | 2026-12-04 |
| Status | Issued. Describes the system at the end of the Invoices and Receipts plan (R6), build steps INV-B1 to INV-B9 (milestone M6), on top of M0 and the whole Setup (M1, M4, M9), Stock (M2, M3, M8), Cash Register (M5) and Sales Dashboard (M7) plans, with the fixes of issues 8 to 19 from the AI tester bug reports (`.claude/erpnext-planner/bug-report.txt`, `.claude/reports/bugs/2-bug-report.txt` to `12-bug-report.txt`), and the whole Apple Design Overhaul, sessions S1 to S4 (issues 20 to 23, R12), then its three open items P-21, P-22 and P-23 closed (issue 24), and the app limited to the Philippines and the United States with locked formats (issue 25, D-138). Every milestone of R1 is built. |
| Issuing organization | The Rx Merchant project (one owner, who is also the developer) |
| Prepared by | Claude (AI assistant), for the project owner |
| Approval | Pending the project owner's review |
| Location | `.claude/erpnext-planner/system-documentation.md` |

### Change history

| Issue | Date | Change |
|---|---|---|
| 1 | 2026-11-15 | First issue. Covers milestone M0: project setup, database schema version 1, settings access, rounding and formatting, naming series, theme, adaptive shell, wizard gate, shared widgets. |
| 2 | 2026-11-16 | Covers the Setup plan (R2), SET-B1 to B9: first-run wizard and seed, the Setup destination, settings pages, Currency, Price List, Naming Series, Mode of Payment, taxes, POS Profile, Data Import and Export, Backup and Restore, and "Restore from backup" on the wizard's first step. Sections 1, 3 to 6 and 8 to 13 updated; section 6.9 rewritten; section 7 changed only in 7.1, 7.2 and 7.6. |
| 3 | 2026-11-16 | POS Profile removed: the app serves one owner with one register. Tables `pos_profile`, `pos_profile_payment` and `pos_profile_item_group` and the `pos_profile_id` columns of `pos_opening_entry`, `pos_closing_entry` and `sales_invoice` deleted from schema version 1 in place (no migration, by the owner's decision). The register's options moved to a new **POS Settings** page (`singles`); its warehouse, price list, taxes and letter head are the store defaults. The Default Price List of Selling Settings must stay enabled and follows a rename. Plans 00, 01, 02, 03 and 05 updated to match. Sections 0, 2.2, 3, 4, 5.3, 5.6, 5.7, 6.3, 6.9, 6.10, 7, 8.1, 9, 10, 11, 12 and 13 updated. |
| 4 | 2026-11-17 | The Stock plan (R3), STK-B1 to B13: the Stock destination; Warehouse and Item Group trees, UOM, Brand, Item Attribute; Item with barcodes, units, re-order, tax, image, variants; Item Price and the price and item tax lookups; Stock Settings; the stock ledger engine (FIFO, Moving Average, serial cost, negative-stock, backdating, freeze); Stock Entry; Stock Reconciliation; batches and serial numbers with the inline Serial / Batch editor; seven stock reports and the low-stock badge. Schema unchanged. Every section updated except 2.3, 5.5, 6.1 to 6.7 and 7.7; new section 6.11. |
| 5 | 2026-11-18 | The Cash Register plan (R4), POS-B1 to B9: the POS Opening Entry, the POS screen (item selector, cart, item detail, number pad, payment, order summary, recent orders) in three window size classes, the totals engine (item and additional discounts, taxes on net total, previous rows, quantity and fixed amounts, taxes included in the rate, item tax overrides, rounding to the smallest coin, In Words), Submit with the stock ledger, held orders, the POS Closing Entry with its backup, and serial numbers and batches at the counter. The sale-side stock rules left by issue 4 (D-34, P-16) are wired, except the cost of a sale return, which comes with returns (R6). Printing and returns stay with R6. Schema unchanged. Every section updated except 2.3, 5.5, 6.1 to 6.5, 7.1, 7.3 to 7.7 and 8.4; new section 6.12. |
| 6 | 2026-11-18 | The Sales Dashboard plan (R5), DSH-B1 to B5: the Dashboard destination with its period bar (Today to This Year, Custom), eight number cards with the change against the previous period, the monthly sales goal, four charts (Sales Trend, Sales by Item Group, Top Items, Payment Modes) with table alternatives, and three reports (Sales Analytics, Item-wise Sales, Gross Profit) with drill-down links and CSV export headed by the filters. Three indexes added to schema version 1 in place (owner's decision): an invoice's lines, taxes and payments by `sales_invoice_id`, which the dashboard needs at 20,000 invoices. The links into R6's invoice list stay out until R6 (owner's decision). Every section updated except 2.3, 5.5, 6.1 to 6.7, 7.1, 7.2, 7.4, 7.6 and 8.3 to 8.5; new section 6.13. |
| 7 | 2026-11-18 | The Invoices and Receipts plan (R6), INV-B1 to B9: the Invoices destination (list with status, date and name filters and receipt scan; read-only invoice), Return / Credit Note with stock back at the cost it went out at, Cancel for sales and returns, two print formats as PDF (Standard and POS Receipt) with preview, Print and Share, raw printing to a Bluetooth thermal printer with an in-house ESC/POS builder, Setup › Printing (Print Settings, Letter Head, Print Heading, Terms and Conditions), In Words in lakh and crore. The links left by R4 and R5 are wired (D-52 closed). Schema unchanged. One new package, `print_bluetooth_thermal`. Every section updated except 2.3, 5.5, 6.1, 6.2, 6.4, 6.5, 6.7, 6.9, 6.11, 6.13, 7.1, 7.2, 7.4 to 7.7; new section 6.14. |
| 8 | 2026-11-28 | Fixes from the AI tester bug report (run 46109145751), each confirmed against the plans first. Checkout keeps Complete Order on screen and caps its width on tablets; every form checks its fields before Save (a "Not a number." field no longer saves the last valid value) and asks before Back discards changes (P-10 closed for typed fields and rows); typed and imported numbers stay below 10^12; Max Discount 0 to 100; Opening Stock needs a Valuation Rate above zero and cannot be negative; a negative Opening Amount is refused; "Add your first item" opens the New Item form; country data: 21 currency symbols, 3 fractions, 88 number formats. Rejected as not bugs: no price field (it exists, STK-R5), the out-of-stock tap (a dialog does show), the cart lost on a process kill (by design, R4 §7). Schema unchanged. Sections 0, 2.1, 5.3, 5.5, 5.7, 6.9, 6.11, 9.5, 10, 12 and 13 updated. |
| 9 | 2026-11-29 | Fixes from the second AI tester bug report (run 46126845542, `.claude/reports/bugs/2-bug-report.txt`), each confirmed against the plans and code first. Checkout's number pad opens in a bottom sheet from a payment mode's card; the order summary keeps Print Receipt and New Order on screen; the number pad's decimal key shows the Number Format's mark; Number Formats `# ###,##` and `#'###.##` added (ERPNext options); every country's number and date format re-derived from ICU and every currency named; `parseNumber` refuses a mark that is neither separator; Max Discount's range error shows under the field; the Item list shows the stock quantity in the subtitle (no overflow at large text); the opening form labels each amount by its mode; the cart bar shows Total Quantity. Rejected as not bugs: the currency symbol side (ERPNext's per-Currency switch), the New Item form moving when the keyboard closes (the tester's taps), the Stock tab keeping its place (by design, section 8.1), no right-to-left layout (English only); the "Dashboard" label wrapping at text size 1.3 left as Flutter draws it (owner's decision). Schema unchanged. Sections 0, 2.1, 5.3, 5.7, 6.6, 9.5, 10 and 13 updated. |
| 10 | 2026-11-29 | Fixes from the third AI tester bug report (run 46267025976, `.claude/reports/bugs/3-bug-report.txt`, and every smaller issue of `mobile-agent-summarize.txt` §9.2), each confirmed against the code and the testers' screenshots first. The cart panel shows Total Quantity on every window size; the POS Opening Entry is a centred card in the page's scroll on phones too (no `AlertDialog`); the dashboard charts' value axes end on round steps (the top is labelled and at or above the largest value, negatives included) and their axis labels grow with the text size; on a tablet without a sales target the link sits above a full-width Sales Trend; Opening Stock's "cannot be negative" shows under the field; closing a "Cannot save" dialog no longer reopens the keyboard; the not-a-number message names the decimal mark and every field error wraps to three lines; cart and summary line amounts use the totals' text size; the selected payment mode shows a radio icon; the wizard's currency search ranks codes that start with the query first and hides the progress bar's bare percentage from screen readers. Rejected as not bugs: the blank receipt preview after a double tap, Time Zone UTC (the device's zone), invoice numbers and long titles wrapping or truncating at large text, Opening Stock "5," (the tester's key sequence), no "Saved" on Currency (it shows), the Tax list's two Add buttons (ERPNext's empty state), the wizard's missing intro, the Abbreviation and Item Name defaults, ERPNext labels, a lone dot for one day and the chart title wrapping at 2.0. Schema unchanged. Sections 0, 2.1, 4, 5.3, 5.7, 6, 8, 9.5, 10 and 13 updated. |
| 11 | 2026-11-30 | Fixes from the fourth AI tester bug report (run 46335005402, `.claude/reports/bugs/4-bug-report.txt`, and the smaller issues of `mobile-agent-summarize.txt` §12.2), each confirmed against the code and the testers' screenshots first. Chart value axes never step below 1 (a top quantity of 1 read "0 1 1" in a Number Format without decimals); cash that would all come back as change is refused once card or bank amounts cover the amount to pay (owner's decision; POS-R15 in plan 03 updated, both copies); Total Quantity is part of the shared totals rows, so the order summary and the return form show it; on a tablet the list beside an open record has no Back of its own (`ListDetailPane.besideDetail`); each level of a workspace route reads only its own path parameters, so the page under a Setup or Stock page is the workspace, not a hidden copy of the top page, and Setup keeps its scroll position after Back. The negative-bar axis path gets a widget test. Rejected as not bugs: the selling price chip cut at the right (a sideways-scrolling chip row, known), the System Settings preview's 3 and 2 decimals (Float and Currency Precision), the item form staying open after Save with Default Unit of Measure read-only (the reason is shown under it; ERPNext keeps the form open), the Paid Amount row's gap to Complete Order (cosmetic), the axis top equal to a round maximum (by design), no negative bar seen (a same-day full return nets to zero). Schema unchanged. Sections 0, 2.1, 4.2, 5.6, 5.7, 6.8, 9.5, 10, 11 and 13 updated. |
| 12 | 2026-11-30 | Fixes from the fifth AI tester bug report (run 46343080101, `.claude/reports/bugs/5-bug-report.txt`, with `mobile-agent-summarize.txt` §15.2), each confirmed against the code and the testers' screenshots first. The theme draws every list row's trailing text at `bodyMedium` (owner chose theme-wide), so the invoice detail's line amount matches its totals, and the detail shows Total Quantity (D-98); a blank number field reads as 0 as ERPNext's `flt()` does, and a mandatory one is refused with "This field is mandatory." (D-99); the checkout refusal has an error icon (D-100). Polish chosen by the owner: Store Profile shows the currency's name; Data Import's notes say "In the file". Rejected as not bugs: the truncated app bar title, Data Import's button wrapping at 2.0, the tablet checkout's width cap (D-101). Plans 00 (§7.1 Number field) and 05 (INV-R2) updated, both copies. Schema unchanged. Sections 0, 2.1, 5.7, 6.1, 6.6, 6.9, 6.12, 9.5, 10 and 13 updated. |
| 13 | 2026-12-01 | Fixes from the sixth AI tester bug report (run 46375764463, `.claude/reports/bugs/6-bug-report.txt`, with `mobile-agent-summarize.txt` §18.2), each confirmed against the code and the testers' screenshots first. `ReportTable` sizes each column to its widest text and its rows to two lines at the device text size, so Item-wise Sales shows whole invoice numbers; the checkout refusal sits beside Complete Order; the phone row editor opens over the tab bar with Done always on screen; the tablet invoice's item table spans the pane (D-102). Polish chosen by the owner: Global Defaults shows the currency's name, a no-break space holds the currency symbol to its amount, Data Import's date pattern no longer breaks, the Naming Series help is reworded. Owner's decisions: Back on a row editor still discards it; a return still ends on its summary with New Order (INV-R9). Rejected as not bugs: the singular fraction name in words, no clear key on the pad, the Payment Modes label at 2.0, the Prefix field (D-103). Plan 00 (§7.1 Child table, Report) updated, both copies. Schema unchanged. Sections 0, 2.1, 5.7, 6.6, 6.8, 6.14, 9.5, 10 and 13 updated. |
| 14 | 2026-12-01 | Fixes from the seventh AI tester bug report (run 46588634885, `.claude/reports/bugs/7-bug-report.txt`, with `mobile-agent-summarize.txt` §21.2), each confirmed against the code, the testers' screenshots and UI dumps first. On a phone the report Filters sheet is full width (`ReportFilters.field`) and scrolls; report columns narrower than the table share the room left over; the date picker reads typed dates in the Date Format and starts the week on the First Day of the Week; Save opens the Item form tab that holds the field in error (`FormTab`, as ERPNext's `scroll_to_field`); the Value / Quantity toggle shows its check, and a chart card's header stacks when it does not fit (D-104). Owner's decisions: a Stock Entry row refuses a quantity of zero or less, and a Stock Reconciliation row a negative one, under the field before Done; the Stock Entry purpose is a dropdown, like ERPNext's Stock Entry Type. Polish chosen by the owner: the POS Opening help says 0 is fine for an empty drawer; Data Import's notes at body size. Rejected as not bugs: the sheet "running past the bottom" and having no Apply button, the Register keeping its summary, Back's prompt (P-10), "2,000" in pt-BR, ERPNext labels (D-105). Plans 00 (§6.4, §7.1 Report) and 02 (Stock Entry and Stock Reconciliation forms) updated, both copies. Schema unchanged. Sections 0, 2.1, 5.7, 6.8, 9.5, 10 and 13 updated. |
| 15 | 2026-12-01 | Fixes from the eighth AI tester bug report (run 46634634502, `.claude/reports/bugs/8-bug-report.txt`, with `mobile-agent-summarize.txt` §24.2), each confirmed against the code first. A row editor's Done, refused by a field in error, scrolls to the field and shows the "Cannot save" dialog as Save does, instead of doing nothing visible (owner's choice over greying it out; issue 14's "Done stays disabled" was wrong: Done was enabled and refused on tap); both Value / Quantity segments carry an icon, which the check replaces, so the toggle keeps its width and the chart no longer jumps; Backups' Number of Backups dropdown spans the page (D-106). Polish chosen by the owner: a gap between Data Import's two notes; a chart's last value-axis label stays inside the chart at 2.0; a Stock Entry row hides the stock quantity of a refused Qty. Rejected as not bugs: Stock Entry names wrapping at 2.0, First Day of the Week's menu scrolling, the wizard's first item at 0, the picker header in English (D-107). Plans 00 (§7.1 Child table) and 02 (Stock Entry form) updated, both copies. Schema unchanged. Sections 0, 2.1, 5.7, 9.5, 10 and 13 updated. |
| 16 | 2026-12-02 | Fixes from the ninth AI tester bug report (run 46687564616, `.claude/reports/bugs/9-bug-report.txt`, with `mobile-agent-summarize.txt` §27.2), each confirmed against the code first. Stock Ledger's Voucher # and Serial No Ledger's Serial No filters apply as typed, like every other filter, so deleting the text shows every entry again (they applied only on Enter); Serial No matches part of the number and shows its text when the sheet reopens. The four row editors that greyed Done on a typed value (Item Barcode, the extra unit's Conversion Factor, Stock Entry's additional cost Description, Item Attribute Value and Abbreviation) now gate Done on pickers only, as plan 00 §7.1 says, and refuse on tap with the "Cannot save" dialog (owner's choice). A typed date that cannot be read says "Not a valid date. Use {Date Format}." instead of "Invalid format."; the Dashboard's and the Invoices list's date range pickers now follow System Settings too. Backups shows Number of Backups as a row that opens System Settings, its one control, as ERPNext's "Set Number of Backups" (owner's choice) (D-108). Rejected as not bugs: §27.2 #5 (D-109). Plans 01 (Backups) and 02 (STK-R43) updated, both copies. Schema unchanged. Sections 0, 2.1, 5 (file tree), 5.7, 6, 9.5, 10 and 13 updated. |
| 17 | 2026-12-02 | Fixes from the tenth AI tester bug report (run 46806339011, `.claude/reports/bugs/10-bug-report.txt`, with `mobile-agent-summarize.txt` §30.2), each confirmed against the code and the testers' screenshots first. The date pickers' error is "Invalid date." on one line (the picker's `errorMaxLines` is 1): issue 16's longer message wrapped to three lines in the date range dialog, which has a fixed height, and overflowed it at text size 1.15 with the keyboard up. Every stock report, Quick Stock Balance and the three sales reports reload when the data changes (`dbTickProvider`; the sales reports use the Dashboard's `salesTickProvider`), so a report kept open by its tab shows a sale made afterwards. `FormPage.status` shows a document's status chip at the top of the form, not in the app bar, so a submitted Stock Entry keeps its title at text size 2.0 (Stock Entry, Stock Reconciliation, Batch, Serial No; owner's choice). Once a Save or a row editor's Done is refused, the form checks its fields as they are typed, so an error clears when the field is fixed, on every form (owner's choice). A read-only settings field is greyed, and Global Defaults' Default Currency shows Store Profile's lock note (D-110). Plans 00 (§7.1 Status indicator, Message), 02 (STK-R43) and 04 (DSH-R12) updated, both copies. Schema unchanged. Sections 0, 2.1, 5.7, 6.4, 9.5, 10, 12 and 13 updated. |
| 18 | 2026-12-02 | Fixes from the eleventh AI tester bug report (run 46879460843, `.claude/reports/bugs/11-bug-report.txt`, with `mobile-agent-summarize.txt` §33.2), each confirmed first. The Dashboard's three sales reports left open now reload after a sale or a return: their tick listener handed `setState` an arrow's Future, so Flutter's debug assert threw before the rebuild and the page kept its old rows (a widget test through the real app shell reproduced it; the Stock Ledger used a block body and was never affected). `submittedProvider` is a drift watch (`watchAnySubmitted`), so Store Profile, System Settings and Global Defaults left open lock as soon as a document is submitted. Read-only settings fields say why (owner's choice): Global Defaults' Default Currency "Set on Store Profile." until the lock note applies, System Settings' Time Zone "From the device's settings.". The cart line's Discount (%) and Discount Amount share a `FieldGrid` (owner's choice), so on a phone they stack and the label is whole at text size 2.0 (D-111). Plans 01 (SET-R2, settings tables and pages), 02 (STK-R43), 03 (item detail) and 04 (DSH-R12) updated, both copies. Schema unchanged. Sections 0, 2.1, 5.7, 6, 9.5, 10, 12 and 13 updated. |
| 19 | 2026-12-03 | Fixes from the twelfth AI tester bug report (run 46930986391, `.claude/reports/bugs/12-bug-report.txt`), item 1 only, confirmed first. A typed line Rate, Discount (%), Discount Amount or Price List Rate (cart line sheet) and the number pad's Discount (%) and Rate never applied: `CartNotifier.maxDiscountOf` read `registerItemsProvider` through `ref.read`, and that provider watches `cartProvider`, so Riverpod 3's debug dependency check threw `CircularDependencyError` inside the field's `onChanged` (debug builds only; a widget test reproduced it). It now reads through `ref.container.read` (D-112). The follow-up the report asked for was real too: a discount above 100%, or a Discount Amount above the Price List Rate, made the rate negative; it is now refused with "Rate cannot be negative." (owner's choice; POS-R8). Plan 03 (POS-R8) updated, both copies. Schema unchanged. Sections 0, 5.7, 6, 9.5, 10, 12 and 13 updated. |
| 20 | 2026-12-03 | Apple Design Overhaul, session S1: accessibility and tokens (R12, `01-s1-accessibility-and-tokens.md`; the owner chose S1 only this session). The teal seed is replaced by explicit colour tokens: four themes (light, dark and an increased-contrast variant of each), every `ColorScheme` role set, no surface tint, solid bars with no selection pill, flat cards with a hairline edge; a `StatusColors` theme extension holds success and warning, so blue marks only actions, selection and links (status chips, the Dashboard's up change, the backup warning and the Stock list's stock dot moved to green or orange). A new System Settings switch, **Increase Contrast** (`increase_contrast`), applies the high-contrast themes without a restart, because Android never sets Flutter's high-contrast flag. Hard Audit findings 1 to 3 closed: the Dashboard change reads "+12.5%" / "−3.0%" and TalkBack says "Up 12.5% from the previous period"; Register items say "Out of Stock" or "{qty} in Stock". Meaningful text is at least 14sp (lock notes, help texts, stock and change lines). At text scale 1.5 and up (`largeText`) the totals stack, the Dashboard uses fewer card columns and the Register shows its list; the Register grid takes as many 170dp cells as its pane holds (255dp at large text), and the list when fewer than two fit. The rail shows labels at every tablet width. Apple's 17 pt body size is not adopted (C-12, an accepted gap). P-21 left open (owner's decision). Schema unchanged. Sections 0, 2.1, 4.1, 4.2, 5.3, 5.7, 6.1, 6.8, 7.6, 8.1, 9.5, 10, 11, 12 and 13 updated. |
| 21 | 2026-12-03 | Apple Design Overhaul, session S2: platform conventions (R12, `02-s2-platform-conventions.md`; Hard Audit findings 6, 7, 9, 10, 11, 13, 14 and 20). Every icon is Material Rounded and filled, Back is a chevron (`ActionIconTheme`), More menus are a horizontal ellipsis, and the tab bar and rail show one filled glyph in both states (D-117). Invoices, Stock, Dashboard, Setup and every master list (also the Item list and the Warehouse and Item Group trees) have a large title that collapses on scroll (`LargeTitleScaffold`; a standard bar at text scale 1.5 and up; no implied Back beside an open record, D-95) and a "+" in the toolbar (tooltip "Add {Thing}") instead of a floating button (D-118). `confirm(destructive: true)`: an action sheet on phones, a dialog with a red TextButton and Cancel focused on wider windows, for Delete, Discard Changes, Void (Cancel), Restore, Cancel Last Closing and stock document Cancel; the Register's unsaved-changes dialog draws Discard Changes in red (D-119). A field error no longer opens the "Cannot save" dialog: the form shows a banner "Fix {n} fields to save." that counts down as fields are fixed and brings the first into view; business-rule refusals keep their dialog (D-120; this changes the behaviour bug reports 8 #1 and 10 #4 defined, on purpose). Delete leaves the app bar for a red "Delete {Thing}" row at the end of each form; the Setup and Stock workspaces, settings pages and record forms are grouped inset sections (D-121). Copy: "Apply Discount", "Recent Orders", "Close Register…". Schema unchanged. Sections 0, 2.1, 5.3, 5.7, 6.8, 6.9, 8.1, 9.5, 10, 11 and 13 updated. |
| 22 | 2026-12-03 | Apple Design Overhaul, session S3: plain words and capitalization (R12, `03-s3-plain-words-and-capitalization.md`; Hard Audit findings 15, 16 and 17). Every message uses the glossary's plain words (section 2.4): Location, Category, Unit, Unit Cost, Stock Movement (Stock In, Stock Out, Move Stock), Stock Count, Stock History, Payment Method, Tax Profile, Item Tax Rate, Register Settings, Open/Close Register, Starting/Counted Cash, Refund, Post, Void, Subtotal, Total, Change Due, Document Numbering, Receipt Header/Title and the rest; 219 values rewritten, keys unchanged (Q17, Q18). Short labels are Title Case and messages sentence case (Q5). Stored values do not change: statuses, stock purposes, payment method types, costing methods, pick basis, tax charge types, rounding method, Apply Discount On, print format and document types are shown through label maps (`stored_labels.dart`, `statusLabel`, `chargeTypeText`, `purposeText`), so P-11's stored-value half is closed (D-122). Receipts and PDFs use the new words through the same messages. CSV templates, matching and exports use the new column names; a file with an old ERPNext column name is refused whole in `pickCsv` (Data Import, Stock Count and Serial Numbers / Batches uploads) (Q19, Q20, D-123). An unexpected error now reads "This couldn't be completed. Try again; if it keeps failing, back up your data and restart the app.", its raw text folded under "Details" in the dialog; master lists' empty state reads "No {Thing} has been added yet." over "Add {Thing}" (D-124). 678 messages. Schema unchanged. Sections 0, 2.1, 2.2, 2.4 (new), 4.1, 5.3, 5.7, 6.8, 6.9, 6.10, 9.5, 10, 11, 12 and 13 updated. |
| 23 | 2026-12-03 | Apple Design Overhaul, session S4: polish and documents (R12, `04-s4-polish-and-documents.md`; Hard Audit findings 8 (the dashboard), 12, 18, 19, 21, 22 and 23); the overhaul is complete. A cart line swiped away shows "Removed {item}" with Undo, which puts it back in place (D-125). Haptics: a selection tick when an item enters the cart, a heavy impact when a sale completes, a vibration on a refusal, nothing else (D-126). With Android's "Remove animations" on, pages and side sheets fade instead of moving (D-127). Money and quantities in the totals, the cart, the cart bar and report number columns use tabular figures (`core/widgets/figures.dart`, D-128). On a phone the Register's item detail opens at half height and drags up to full (D-129). A chart card shows "Show as Table" / "Show as Chart" in its header and the table in the card, instead of a dialog behind the title (D-130). The Dashboard shows four figures (Net Sales, Invoices, Average Sale, Gross Profit); Items Sold, Taxes, Refunds and Stock Value are under "More", whose closed row still says "Low Stock: n" (D-131). C-5 rewritten; the overhaul's 30 decisions recorded (D-132); plan 00 §7.1 (both copies) now points to R12 and holds the token table. 683 messages. P-22 stays open (owner's decision). Schema unchanged. Sections 0, 2.1, 4.1, 5.3, 5.7, 6.8, 6.12, 6.13, 8.1, 9.5, 10, 11, 12 and 13 updated. |
| 24 | 2026-12-03 | After the overhaul: P-21, P-22 and P-23 closed, with the owner's decisions. Locked (disabled) fields read in label 2 in every theme: their label, helper, value and the text of locked switch rows, with a separator border (D-133). Gross Profit's "Check" column is now "Cost Warning", with a line above the table, and in the export, saying what it means when a row has one (D-134). The wizard seeds "All Locations" / "Main Store", "All Categories" and "Standard Prices"; **schema version 2** renames those records in existing stores and backups, with the settings that name them (D-135). Report exports write stored-value columns (Stock History's document type, In or Out, batch and serial status) in the app's words (D-136). Charts draw from a five-colour series palette with no accent blue and no status hue, checked with the dataviz palette validator; a Sales Analytics line keeps its colour while others are picked or dropped (D-137). 684 messages. Sections 0, 2.1, 4.1, 5.7, 6.2, 6.8, 7.6, 7.7, 9.5, 10, 11, 12 and 13 updated. |
| 25 | 2026-12-04 | The owner's plan `.claude/Multi-Country-Currency-Removal-Plan/multi-country-currency-removal-plan.md` (grilled, 14 decisions): only the Philippines (PHP) and the United States (USD). `assets/country_info.json` keeps two entries. The wizard's Region step is a two-entry Country dropdown, the device's country preselected when it is one of them, else the United States; the currency follows and cannot be picked. Formats are locked: `#,###.##` with the symbol on the left, `mm/dd/yyyy`, `h:mm a`, weeks from Sunday, Money Decimals 2; System Settings loses Country, Date, Time and Number Format, First Day of the Week and Money Decimals; the Currency page keeps only Smallest Currency Fraction Value. Store Profile's Default Currency is read-only and follows a changed Country (an older store keeps its stored currency until the Country is changed), and the Country locks with it (SET-R2). The time picker is 12-hour on every device; the date picker starts on Sunday. Engine trimmed: no format arguments, no `decimalMarkOf`, `symbolOnRight` or lakh/crore. No migration: old keys are ignored (D-138). P-19 closed. 676 messages. Schema unchanged (version 2). Sections 0, 2.1, 2.2, 4.2, 4.3, 5.3, 5.4, 5.7, 6.3, 6.6, 6.8, 6.9, 6.13, 7.6, 7.7, 9.5, 10, 11, 12 and 13 updated. |

### How this document follows ISO/IEC/IEEE 15289

ISO/IEC/IEEE 15289 defines what each life-cycle information item (document) must contain. It does not fix a layout, and it allows several items to be combined in one document. This document combines the items in the table below. Every section carries the generic content the standard asks of a description, report or specification: date of issue and status, scope, issuing organization, references, context, body, summary, glossary and change history.

| 15289 information item | Generic type | Section |
|---|---|---|
| Concept of operations | Description | 3 |
| System requirements specification | Specification | 4 |
| System architecture description | Description | 5 |
| Software design description | Description | 6 |
| Database design description | Description | 7 |
| Interface description | Description | 8 |
| Installation procedure; configuration status report | Procedure; Report | 9 |
| Test report (verification) | Report | 10 |
| User documentation | Description | 11 |
| Problem report | Report | 12 |

**Limit of this claim.** The text of the standard was not available when this document was written. The structure follows the standard's generic content elements (clause 7) and information-item names (clause 10) as the author knows them. Check it against a licensed copy before claiming formal conformance.

---

## 1. Scope

This document describes the Rx Merchant system as it exists in the repository on the date of issue. It records what the system is for, what it must do, how it is built, how its data is stored, how it is built and installed, how it was verified, and what is known to be wrong or missing.

It describes the current state only. Planned behaviour is listed in section 4.4 and section 12.3 so that a reader can tell built from not built. The feature plans in section 2.1 remain the source for planned behaviour.

### 1.1 System identification

| Item | Value |
|---|---|
| Product name | Rx Merchant |
| Dart package | `rx_merchant` |
| Android application ID | `com.rx_merchant.rx_merchant` |
| Launcher label | Rx Merchant |
| Version | 1.0.0, build 1 |
| Platform | Android only. Minimum SDK 24 (Android 7.0), target and compile SDK 36. |
| Form factors | Phones and tablets, portrait and landscape |
| Milestone state | Every milestone complete: M0, Setup (M1, M4, M9), Stock (M2, M3, M8), Cash Register (M5), Invoices and Receipts (M6), Sales Dashboard (M7). |

### 1.2 What the system is

An Android app for one store run by one owner. It works with no internet connection. When complete it will keep the item catalogue and stock, sell at a cash register, print receipts and invoices, and show a sales dashboard. Its screens, field names and rules follow ERPNext, reduced to what one store owner needs.

At this issue the store can be set up completely, its stock kept, goods sold at the register, and the sales read on a dashboard. A first-run wizard creates the store and its default records; the Setup destination holds every settings page and master of the Setup plan; the Stock destination holds the item catalogue, prices, warehouses, stock movements (receipts, issues, transfers, counts), batches, serial numbers and the stock reports; the Register destination opens a cash-register session, sells with taxes and discounts, takes cash, card or split payments, holds orders, and closes the session with a cash count and a backup; items can be imported from CSV; the data can be backed up and restored; the Dashboard destination shows the period's sales, profit, taxes, returns and stock value, the monthly sales goal, four charts and three sales reports; the Invoices destination lists every sale and return, prints them as a full-page invoice or a till receipt (PDF, or raw to a Bluetooth thermal printer), takes goods back with a Return / Credit Note and cancels a mistaken sale.

---

## 2. References, glossary and notation

### 2.1 References

| Ref | Document | Location |
|---|---|---|
| R1 | Overview and foundation plan (the M0 specification) | `.claude/erpnext-planner/Plans/00-overview-and-foundation.md` |
| R2 | Setup plan (rules SET-R1 to R18, build steps SET-B1 to B9, acceptance SET-A1 to A20) | `.claude/erpnext-planner/Plans/01-setup.md` |
| R3 | Stock plan | `.claude/erpnext-planner/Plans/02-stock.md` |
| R4 | Cash Register plan | `.claude/erpnext-planner/Plans/03-cash-register.md` |
| R5 | Sales Dashboard plan | `.claude/erpnext-planner/Plans/04-sales-dashboard.md` |
| R6 | Invoices and Receipts plan | `.claude/erpnext-planner/Plans/05-invoices-and-receipts.md` |
| R7 | ERPNext documentation, merged | `.claude/erpnext-planner/erpnext-docs-merged.md` |
| R8 | ISO/IEC/IEEE 15289:2019, Content of life-cycle information items (documentation) | Published standard |
| R9 | Material Design 3 guidelines (window size classes, navigation, sheets) | m3.material.io |
| R10 | Session reports: issue 1 `2026-11-15_09-47-00.txt`, issue 2 `2026-11-16_17-26-13.txt`, issue 3 `2026-11-16_22-00-06.txt`, issue 4 `2026-11-17_14-38-00.txt`, issue 5 `2026-11-18_00-48-56.txt`, issue 6 `2026-11-18_01-59-10.txt`, issue 7 `2026-11-18_17-32-05.txt`, issue 8 `2026-11-28_15-56-23.txt`, issue 9 `2026-11-29_02-10-05.txt`, issue 10 `2026-11-29_22-22-34.txt`, issue 11 `2026-11-30_10-38-59.txt`, issue 12 `2026-11-30_15-11-29.txt`, issue 13 `2026-12-01_13-58-07.txt`, issue 14 `2026-12-01_19-01-07.txt`, issue 15 `2026-12-01_23-55-48.txt`, issue 16 `2026-12-02_04-02-16.txt`, issue 17 `2026-12-02_16-35-07.txt`, issue 18 `2026-12-02_22-47-14.txt`, issue 19 `2026-12-03_02-20-53.txt`, issue 20 `2026-12-03_13-59-49.txt`, issue 21 `2026-12-03_15-47-56.txt`, issue 22 `2026-12-03_16-54-56.txt`, issue 23 `2026-12-03_21-51-50.txt`, issue 24 `2026-12-03_22-50-55.txt`, issue 25 `2026-12-04_04-19-40.txt` | `.claude/commits/` |
| R11 | Frappe `frappe/geo/country_info.json` (MIT licence), source of `assets/country_info.json` | github.com/frappe/frappe |
| R12 | Apple Design Overhaul: decisions Q1 to Q30 and the token system (`00`), sessions S1 to S4 (`01` to `04`), the Hard Audit report (`05`), progress (`progress.txt`); the apple-design skill they cite | `.claude/Apple-Design-Overhaul-Plans/`, `.claude/skills/apple-design/` |

### 2.2 Glossary

The terms below are ERPNext's, as the code and the database use them. Since issue 22 the screens, receipts and CSV files show the plain words of section 2.4 instead.

| Term | Meaning |
|---|---|
| Doctype | ERPNext's word for a record type, such as Item or Sales Invoice. |
| Single | A doctype with exactly one record: a settings page. Stored as key-value rows in the `singles` table. |
| Master | A record that other records point to, such as Item, Warehouse or Tax. |
| Document | A dated transaction that is saved, then submitted: Stock Entry, Sales Invoice and similar. |
| Child table | Rows that belong to one parent record, such as the items of an invoice. |
| Docstatus | The life-cycle state of a document: 0 Draft, 1 Submitted, 2 Cancelled. |
| Naming series | A pattern such as `ACC-SINV-.YYYY.-` that produces document names with a running number. |
| `flt` | The rounding function every calculated value passes through before it is stored. Named after the same function in ERPNext's framework. |
| Link field | A form field that picks one master record. |
| Store Profile | The single record describing the store. It replaces ERPNext's Company. |
| POS Settings | The options of the one cash register (ERPNext keeps them on a POS Profile, which this app does not have): Default Mode of Payment, the POS configuration switches, Apply Discount On, Print Format, Print Heading, Terms and Conditions. |
| Wizard gate | The rule that only the first-run wizard is reachable until setup is complete. |
| Seed records | The records the wizard creates in one transaction (SET-R3): currency, warehouses, item groups, units, price list, payment modes, naming series, letter head and settings. |
| Refusal | A save, delete or restore the app declines with a stated reason, such as "used elsewhere, disable it instead" (section 6.9). |
| Sales Taxes and Charges Template | The ordered tax rows a sale copies (SET-R9, R10). |
| Item Tax Template | Per-item overrides of a tax's rate, or Not Applicable (SET-R12). |
| Window size class | Material 3's width bands: compact (under 600dp), medium (600 to 839dp), expanded (840dp and up). |
| dp | Density-independent pixel, Android's unit of layout size. |
| SLE | Stock Ledger Entry: one row per stock movement. |
| Bin | The current quantity and value of one item in one warehouse. |
| Chain | All ledger entries of one item in one warehouse, in posting order. The engine replays a chain to recompute its balances (section 6.11). |
| FIFO | First In, First Out valuation: stock is a queue of layers `[qty, rate]`; an issue consumes the oldest layers first (STK-R30). |
| Moving Average | Valuation by one average rate per item and warehouse, recomputed on every receipt (STK-R31). |
| Stock Entry | A stock movement document: Material Receipt, Material Issue or Material Transfer (STK-R38). |
| Stock Reconciliation | A document that sets the balance to a counted quantity and rate, also used for opening stock (STK-R42). |
| Serial / Batch Entries | The serial numbers and batches chosen for one document line (ERPNext's Serial and Batch Bundle), rows of `serial_and_batch_entry`. |
| Template, Variant | An item with Has Variants is a template that is never transacted; its variants are the sellable items, one per combination of attribute values (STK-R14 to R17). |
| Low stock | An item whose quantity in a warehouse is at or below its Re-order Level (STK-R12). |
| Session | A period of selling between a submitted POS Opening Entry and its POS Closing Entry. At most one is Open. |
| POS Opening Entry | Opens a session with the cash (and other) amounts in the drawer (POS-R2). |
| POS Closing Entry | Closes a session: its sales and returns, the amount expected per payment mode, the amount counted, and the difference (POS-R20). |
| Held order | A sale saved as a draft (Save as Draft): no name and no stock effect until it is completed (POS-R18). |
| Amount to pay | The Rounded Total when rounding is on, otherwise the Grand Total (POS-R14). |
| Additional discount | A discount on the whole sale, on Net Total or on Grand Total (POS-R13), beside each line's own discount. |
| In Words | The amount to pay spelled out, for example "PHP Seven Hundred And Fifty-Four and Ninety Centavo only." |
| Period | The span the dashboard shows: Today, Yesterday, This Week, This Month, This Year (each up to today) or a Custom range (DSH-R3). |
| Previous period | What a card compares with: the same days one day, week, month or year back; a custom range, as many days just before it (D-50). |
| Net Sales | Σ Net Total of submitted invoices, returns as negatives (DSH-R4). |
| Gross Profit | Net Sales − Cost of Goods Sold, the cost being Σ stock quantity × the line's `incoming_rate` (DSH-R4). |
| Achievement % | Total Monthly Sales ÷ Monthly Sales Target × 100 (DSH-R5). |
| Bucket | One step of a chart or of Sales Analytics' columns: a day, week, month, quarter or year (DSH-R6, R7). |
| Drill-down | A card, bar or table row that opens the report explaining it, for the same period (DSH-R10). |
| Return / Credit Note | A Sales Invoice with Is Return, Return Against the sale, negative quantities and a refund (INV-R5 to R8). |
| Price-only credit | A return with Update Stock off: nothing comes back into stock; only the price is credited (INV-R6). |
| Print Format | Standard (a full page) or POS Receipt (a till roll), both laid out from the same print blocks (INV-R12). |
| Letter Head | The logo, header lines and footer printed on an invoice; one is the Default (INV-R14). |
| Print Heading | A title a sale prints under instead of "Sales Invoice" (INV-R15). |
| Raw printing | Sending ESC/POS commands straight to a thermal printer instead of a PDF (INV-R22). |

### 2.4 On-screen words (R12 glossary, issue 22)

What a person sees, and the ERPNext name it stands for in the code, the database, the plans and section 2.2. Stored values and document number prefixes (ACC-SINV-, MAT-STE-, POS-CLO-, …) are unchanged.

| On screen | ERPNext name |
|---|---|
| Unit; Units per Pack | UOM / Unit of Measure; Conversion Factor |
| Unit Cost; Costing Method | Valuation Rate; Valuation Method |
| Stock Movement: Stock In, Stock Out, Move Stock | Stock Entry: Material Receipt, Material Issue, Material Transfer |
| Stock Count; Stock History | Stock Reconciliation; Stock Ledger |
| Location; Category | Warehouse; Item Group |
| Option, Option Value; Variant | Item Attribute, Attribute Value; Variant |
| Serial Number; Track Batches, Track Serial Numbers | Serial No; Has Batch No, Has Serial No |
| Payment Method; Tax Profile; Item Tax Rate | Mode of Payment; Sales Taxes and Charges Template; Item Tax Template |
| Register Settings; Open Register, Close Register | POS Settings; POS Opening Entry, POS Closing Entry |
| Starting Cash; Counted Cash | Opening Amount; Closing Amount |
| Refund; Refunded | Return / Credit Note; Credit Note Issued |
| Post, Posted; Void, Voided | Submit, Submitted; Cancel, Cancelled |
| Subtotal; Total; Change Due | Net Total; Grand Total; Change Amount |
| Document Numbering; Receipt Header; Receipt Title | Naming Series; Letter Head; Print Heading |
| Store Defaults; Sales Settings | Global Defaults; Selling Settings |
| Quantity Decimals; Money Decimals | Float Precision; Currency Precision (Money Decimals is fixed at 2 and no longer shown, D-138) |
| Lock Stock Before; Allow Selling Below Zero | Stock Frozen Upto; Allow Negative Stock |
| Fixed Amount; On Subtotal (tax row types) | Actual; On Net Total |
| FIFO (Oldest First); Oldest First, Newest First, Earliest Expiry | FIFO valuation; FIFO, LIFO, Expiry pick basis |
| Round Half to Even; Round Half Up | Banker's Rounding; Commercial Rounding |
| Receipt (print format) | POS Receipt |

Kept as they are: Batch, Price List, Item Code, Discount, Draft, Invoice, Sales Invoice (the printed heading), Valid From / Valid Upto, Standard Selling Rate.

### 2.3 Notation

- Diagrams use Mermaid.
- File paths are relative to the repository root.
- Table and column names are written as they appear in SQL.
- Requirement identifiers such as SET-R4 and SET-A1 come from the plans in section 2.1.
- In table catalogues, **PK** marks a primary key, **U** a unique column, and `a → b` a foreign key from column `a` to table `b`.

---

## 3. Concept of operations

### 3.1 Users

One person: the store owner. The owner sets the system up, maintains items and stock, sells, and reads the reports. There are no accounts, roles, permissions or login.

### 3.2 Operating environment

- One Android phone or tablet. The data lives on that device only.
- No network. The release build does not hold the Android `INTERNET` permission, so it cannot open a connection even if a library tries.
- Android's file picker and save dialog, for CSV import and export and for backups.
- The device camera, for barcode scanning and item photos. A Bluetooth or USB barcode scanner works as a keyboard.
- A printer: any printer Android's print services reach (Wi-Fi, USB) through a PDF, or a Bluetooth thermal printer paired in Android's settings.

### 3.3 Intended operation (when complete)

1. **First run.** A wizard collects the store name, country, currency and formats, then creates the default records.
2. **Setup.** The owner defines payment methods, taxes, price lists and the POS Settings of the register.
3. **Stock.** The owner creates items and receives stock through Stock Entries and Stock Reconciliations.
4. **Selling.** The owner opens a cash-register session, sells to walk-in buyers who pay in full, and closes the session.
5. **Invoices.** Each sale is a Sales Invoice that can be printed, returned or cancelled.
6. **Dashboard.** Sales cards, charts and reports.

### 3.4 Operation at this issue

All six steps of the flow exist:

1. The app starts and reads System Settings.
2. On a fresh install it shows the first-run wizard. Nothing else is reachable. On its first step **Restore from backup** brings in another device's data instead, and the app opens on the restored store.
3. The owner picks the language, country and currency (the format preview shows how dates and numbers will look) and names the store.
4. On the last step the owner taps **Open Cash Register** or **Add your first item**. The app writes every seed record and marks setup complete in one transaction, then lands on the chosen destination.
5. In **Setup** the owner adjusts the store and formats, defines payment modes, taxes, tax templates, price lists and POS Settings, edits naming series, imports or exports items, prices and barcodes, and backs up or restores the data.
6. In **Stock** the owner keeps the catalogue (items, groups, units, brands, attributes and variants, prices, barcodes), the warehouses and Stock Settings; brings stock in, moves it and writes it off with Stock Entries; counts it with Stock Reconciliations; tracks batches and serial numbers; and reads the stock reports. A badge on Stock counts the items at or below their re-order level.
7. In **Register** the owner opens a session with the opening cash, sells (scan, search or tap items; change quantity, unit, rate and discounts; take one or several payments; see the change), holds orders and completes them later, and closes the session: the app shows the expected amount per payment mode against the counted amount, and takes a backup.
8. In **Dashboard** the owner picks a period and reads the cards (each against the previous period), the monthly sales goal and four charts; a card, bar or table row opens the report behind it (Sales Analytics, Item-wise Sales, Gross Profit, or a stock report), and every report exports to CSV.
9. In **Invoices** the owner finds any sale or return (status chips, a date range, the name, or a scanned receipt), opens it read-only, prints it as a full-page invoice or a till receipt, shares the PDF, makes a Return / Credit Note against a sale (stock back, refund paid out), or cancels a mistaken sale or return while its session is open. The register prints the receipt after a sale when POS Settings says so.

### 3.5 What the system deliberately leaves out

Taken from R1, section 2. Each exclusion applies to every screen and table.

| Excluded | Consequence |
|---|---|
| Multiple companies | Exactly one Store Profile. No Company field anywhere. |
| Cost centers | Every Cost Center field is removed. |
| Fixed assets | No asset fields on Item. |
| Customers | No customer master. Every sale is to an anonymous walk-in buyer, paid in full. No credit sales, receivables or loyalty points. |
| Sales persons | No sales team, commission or targets. |
| Chart of accounts | No ledgers and no account fields. Sales tax is still calculated. |
| Staff | No users, roles or login. |
| Purchasing | No suppliers or purchase documents. Stock arrives through a Stock Entry of type Material Receipt. |
| Fiscal year | Naming series and reports use the calendar year. |
| POS Profile | One owner, one device, one register. The register sells from Stock Settings' Default Warehouse at Selling Settings' Default Price List, with the default tax template and default letter head; its other options are on POS Settings. Every enabled Mode of Payment is offered. |

---

## 4. System requirements

### 4.1 Constraints

| ID | Constraint | Met by | Status |
|---|---|---|---|
| C-1 | Android only | Project created with `--platforms=android`; no other platform folder exists | Met |
| C-2 | Works fully offline; the release build holds no `INTERNET` permission | `android/app/src/release/AndroidManifest.xml` removes the permission even when a plugin declares it (the printer plugin does) | Met, verified (section 10.4) |
| C-3 | SQLite is the only data store | `lib/core/db/app_database.dart` | Met |
| C-4 | Phones and tablets from the first build, in three window size classes | `WindowSize`, `AdaptiveShell`, `ListDetailPane`, `showRowEditor` | Met, verified (sections 10.2, 10.5) |
| C-5 | Apple HIG via the apple-design skill, built on restyled Material widgets (R12; no Cupertino widgets, SF fonts, SF Symbols or blur); until issue 19 "Material 3 only" from one seed. Widgets take the Apple Design Overhaul tokens (R12 §4; plan 00 §7.1 since issue 23). Colours come from `ColorScheme` roles and `StatusColors` (which also carries the chart series since issue 24, D-137); the token sets in `AppTheme` are the only colour values. Blue is for actions, selection and links; green, orange and red for status. Light and dark follow the device; each has an increased-contrast variant. | `AppTheme` in `lib/app.dart`, `lib/core/widgets/status_colors.dart` | Met, verified (`test/app_theme_test.dart`: every text pair at least 4.5:1, every chart series at least 3:1 on a card, and locked fields in label 2, in all four themes) |
| C-6 | Every user-visible label goes through localisation | `lib/l10n/app_en.arb`, generated `AppLocalizations` | Met. Since issue 22 stored option values (statuses, purposes, payment method types, costing methods, pick basis, charge types, Rounding Method, Apply Discount On, print formats, document types) are shown through label maps (D-122). |
| C-7 | Three hops at most: screen, provider, query or pure function. No repository interfaces, use-case classes or mapper layers. | Code structure (section 5) | Met |
| C-8 | Numeric columns are `REAL`. Every calculated value is rounded by `flt` before it is stored. | Schema; `lib/core/numbers/flt.dart` | Met. Stock values round to Currency Precision, quantities to Float Precision, valuation rates to 9 decimals (`logic/valuation.dart`). Sale amounts and taxes round to Currency Precision in the totals engine (`pos/logic/totals.dart`), always with the Rounding Method in force. |
| C-9 | Foreign keys are enforced | `PRAGMA foreign_keys = ON` at every open | Met, verified |
| C-10 | Schema version 1 contains every table of every feature plan | 45 tables, 17 indexes (three added at issue 6, D-51) | Met, verified |
| C-11 | ERPNext's names are kept in the code, the database and the stored values; the screens, receipts and CSV files show the plain words of section 2.4 (R12 Q6, Q17 to Q20; until issue 21 ERPNext's labels were shown as is, R1 §3.1) | Status values in the schema; localisation keys; `stored_labels.dart` | Met |
| C-12 | Type is Roboto with the Material type scale; meaningful text is at least `bodyMedium` (14sp); layouts adapt at text scale 1.5 and up. Apple's 17 pt default body size is not adopted (owner's decision Q3, R12) | `TextTheme` defaults; `largeText` in `window_size.dart` | Met; the 17 pt default is an accepted gap |

### 4.2 Functional requirements implemented

| ID | Requirement | Implementation | Verified by |
|---|---|---|---|
| SET-R1 | Until setup is complete the app shows only the first-run wizard. Finishing it writes all seed data in one transaction. Afterwards the wizard is unreachable. | `redirect` in `lib/router.dart`; `completeSetup` in `lib/features/setup/data/seed.dart` | `test/app_test.dart`, group "wizard gate (SET-R1)"; `setup_db_test.dart` |
| SET-R2 | Store Profile's Country and the Default Currency that follows it lock once any document is submitted; the form shows why, also on a page already open (D-138) | `watchAnySubmitted` (drift watch) in `setup_queries.dart`; `submittedProvider` and `lockReason` in `settings_pages.dart` | `setup_db_test.dart` (SET-A13); `app_test.dart` (the lock follows a submit; Store Profile: the Country sets the currency until a posting) |
| SET-R3 | The wizard seeds the country's currency (PHP or USD, D-138), warehouse tree, item groups, 13 UoMs, Standard Prices (D-135), three payment modes, seven naming series, a letter head and Stock Settings; POS Settings needs no seed | `completeSetup` | `setup_db_test.dart` (SET-A12) |
| SET-R4 | Rounding follows the Rounding Method setting: Banker's Rounding (default) sends a midpoint to the nearest even digit; Commercial Rounding sends it away from zero. Binary float error must not change the result. | `flt` and `RoundingMethod` in `lib/core/numbers/flt.dart` | `test/core/numbers/flt_test.dart` |
| SET-R5 | Numbers, currency, dates and times are shown, and typed, in the fixed formats `#,###.##`, symbol left, `mm/dd/yyyy`, `h:mm a`, weeks from Sunday (D-138). Stored values never change. | `lib/core/numbers/format.dart` (`parseNumber` for typing), `Formats` and `formatsProvider`; `date_field.dart` | `format_test.dart`; `date_field_test.dart`; `singles_test.dart` (stored keys ignored) |
| SET-R6 | A naming series pattern resolves date parts from the posting date and keeps one counter per resolved prefix. A failed transaction does not consume a number. | `parseSeries` and `nextName` in `lib/core/naming/naming_series.dart` | `test/core/naming/naming_series_test.dart` |
| SET-R7 | The first pattern of a document is its default; Update Series sets a counter and refuses a number below one already used | `saveNamingSeries`, `highestUsedNumber`, `updateSeries`; `naming_series_page.dart` | `setup_db_test.dart` |
| SET-R8 | A disabled Mode of Payment cannot be chosen as the Default Mode of Payment; one in use can be disabled but not deleted | POS Settings lists enabled modes only; foreign keys through `deleteMaster` | `setup_db_test.dart` |
| SET-R9 | Tax rows: order, Reference Row # rules, Actual and On Item Quantity, included-in-rate rules, one default template | `validateTaxRows`, `tryTaxes`, `removeTaxRow` in `logic/tax_template.dart`; `saveSalesTaxesTemplate` | `tax_template_test.dart` (SET-A8 to A11); `setup_db_test.dart` (SET-A15) |
| SET-R12 | An Item Tax Template row overrides the matching tax's rate; Not Applicable removes the tax | `effectiveRate`; `saveItemTaxTemplate` | `tax_template_test.dart` (worked example 61.88) |
| SET-R13 | The Default Price List of Selling Settings (the register's) exists and stays enabled, which keeps at least one enabled; renaming it renames it in Selling Settings; only enabled lists can be the default | `savePriceList`, `_checkPriceLists` (also run by `deleteMaster`); `SellingSettingsPage` | `setup_db_test.dart` (SET-A14, SET-A16) |
| SET-R14 | POS Settings: Default Mode of Payment (Cash), the eight configuration switches, Action on New Invoice, Apply Discount On, Print Format, Print Heading, Terms and Conditions | `PosSettings` in `singles.dart`; `PosSettingsPage` in `settings_pages.dart` | `singles_test.dart` (defaults, blank "None"); saving goes through `SinglesForm`, tested in `app_test.dart` |
| SET-R15 | Monthly Sales Target on Store Profile; it blocks nothing | `StoreProfilePage` in `settings_pages.dart` (money field) | Field seen on the emulator; saving goes through `SinglesForm`, tested in `app_test.dart`. Read by the dashboard's goal card (DSH-R5). |
| SET-R16 | Data Import of Item, Item Price, Item Barcode: template, every row checked first, problems by row and column, one transaction, a result log; Data Export of the same columns | `logic/data_import.dart`, `data/data_import_db.dart`, `ui/data_pages.dart` | `data_import_test.dart`; `import_backup_test.dart` (SET-A17, 200 items) |
| SET-R17 | Backup by `VACUUM INTO`, named `{abbr}-backup-{YYYYMMDD-HHMMSS}.sqlite`, newest Number of Backups kept, Export outside the app | `takeBackup`, `listBackups` in `data/backup.dart`; `BackupsPage` | `import_backup_test.dart` (SET-A18); emulator. Also taken after every POS Closing Entry (`submitClosing`): `pos_db_test.dart` (POS-A22), emulator. |
| SET-R18 | Restore checks the file, refuses with an open session, backs up first (skipped when setup was never finished), replaces the database and reopens it; available on the Backups page and on the wizard's first step | `checkRestorable`, `restoreDatabase`; `pickBackupCopy`, `restoreAndReopen`; `BackupsPage`, `WizardScreen` | `import_backup_test.dart` (SET-A19, fresh-install restore); emulator round trips (section 10.5) |
| R1 §6.5 | Settings pages are stored as key-value rows, with typed access and defaults | `lib/core/db/singles.dart` | `test/core/db/singles_test.dart` |
| R1 §7.2, §7.3 | Navigation is a bottom bar on compact windows, a rail with labels on medium and expanded windows (issue 20); five destinations in fixed order | `lib/core/widgets/adaptive_shell.dart` | `test/app_test.dart`, group "adaptive shell" |
| R1 §7.1 | Shared form building blocks: list and detail panes, link field, child table with row editor, status chip, report table with CSV export | `lib/core/widgets/` | `test/core/widgets/` |
| R2 §5 | Setup workspace of grouped cards; one pane on phones, list beside page on expanded windows | `ui/setup_screen.dart`, `_setupRoute` in `lib/router.dart` | `test/app_test.dart`, group "Setup destination" |
| STK-R1 | Warehouse tree; a group holds no stock; a warehouse with ledger entries cannot become a group; the Default Warehouse stays enabled and non-group, cannot be deleted, and a rename follows into Stock Settings | `saveWarehouse`, `deleteWarehouse` in `stock/data/stock_masters.dart`; `ui/tree_masters.dart` | `stock_db_test.dart` |
| STK-R2 | Item Group tree; unique names; a group in use cannot be deleted (foreign keys) | `saveItemGroup`; `deleteMaster` | Emulator |
| STK-R3 | A fraction in a whole-number unit is refused: "Quantity cannot be a fraction at row 1" | `checkEntryLines` in `logic/stock_documents.dart`; `lineProblemMessage` | `stock_db_test.dart` (STK-A7) |
| STK-R4, R5 | Item Code or Naming Series; Item Name pre-filled; on create, Standard Selling Rate becomes an Item Price and Opening Stock a submitted Material Receipt (Is Opening); defaults from Stock Settings | `saveItem`, `_openItem`; `ui/item_pages.dart` | `stock_db_test.dart`; `stock_ui_test.dart`; emulator |
| STK-R6 | Disabled, past End of Life, template or non-stock items cannot be moved | `checkEntryLines` | `stock_db_test.dart` (template) |
| STK-R7 | Maintain Stock, Has Batch No, Has Serial No, Valuation Method and Default UOM freeze after the first ledger entry | `_checkItemChange`; form locks | `stock_db_test.dart`; emulator |
| STK-R8 | Barcode: EAN 13 digits with check digit, UPC 12; owned by one item; may name a unit; found by scan or typing | `validBarcode`, `_checkBarcodes`, `itemByBarcode`; `ui/scan.dart` | `stock_logic_test.dart` (STK-A14); emulator |
| STK-R9 | Units with conversion factors; a unit used on a document keeps its factor | `stockQty`; `_checkItemChange` | `stock_db_test.dart` (STK-A6, unit lock) |
| STK-R10 | Price lookup: exact unit and batch, then the stock-unit price (times the factor when Price Not UOM Dependent), then the default list when the fallback is on; no overlapping validity | `pickPrice`, `validityOverlaps` (`logic/stock_rules.dart`); `priceFor`, `saveItemPrice` | `stock_logic_test.dart` (STK-A13); `stock_db_test.dart` |
| STK-R12 | Low stock by re-order level; badge on Stock and on the Low Stock link | `lowStockReport`, `watchLowStockCount`; router, `AdaptiveShell.stockBadge` | `stock_db_test.dart`; `stock_ui_test.dart`; emulator |
| STK-R13 | Item tax: the item's row with the latest Valid From, else up the item group tree | `itemTaxTemplateFor`; `itemTaxTemplateOf` | `stock_logic_test.dart` (STK-A15); `stock_db_test.dart` |
| STK-R14 to R17 | Templates are never transacted and have no price; numeric and text attributes; Single and Multiple Variants with codes such as TSHIRT-RED-S, existing combinations skipped; template saves update variants | `logic/variants.dart`; `createVariants`, `_updateVariants`; item form Variants tab | `stock_logic_test.dart` (STK-A9, A10); `stock_db_test.dart` (STK-A10) |
| STK-R18 to R22 | Batches when enabled; status derived from expiry; expiry mandatory and defaulted for Has Expiry Date; batch from a series on receipt; batches required on every movement; an expired batch leaves only by Material Issue | `saveBatch`, `createBatch`, `_fillEntries`, `_checkEntries`; `batchStatus` | `stock_db_test.dart` (STK-A12, A18, A25, expiry) |
| STK-R23 to R25, R32 | Serial numbers: one unit each, never listed twice; Inactive / Available / Delivered moved only by stock documents; series and ranges; each unit leaves at its own cost | `_moveSerials`, `_setEntryRates`, `serialRange`; engine | `stock_logic_test.dart` (STK-A5, A11); `stock_db_test.dart` (STK-A24, series, duplicate) |
| STK-R27 | Inline Serial / Batch editor: add, edit, delete, Auto Fetch by FIFO, LIFO or Expiry, Scan, Range, CSV, 10 per page, draft only; empty outgoing lines filled at submit when the setting is on | `ui/serial_batch_editor.dart`; `availableEntries`, `autoPick` | `stock_logic_test.dart`; `stock_db_test.dart` (STK-A25 auto pick) |
| STK-R28 to R37 | The ledger engine: one entry per line, side and batch; FIFO, Moving Average, serial cost; negative stock refused from the changed point on (never for batch or serial items); backdating and cancelling recompute the chain; transfer rate passed on; Stock Frozen Upto | `data/stock_ledger.dart`, `logic/valuation.dart` | `stock_logic_test.dart` (STK-A1 to A5); `stock_db_test.dart` (STK-A16 to A21, A26, A27) |
| STK-R38 to R41 | Stock Entry: purposes and warehouses, read-only rate on outgoing lines, additional costs spread by basic amount, opening stock, cancel and amend (`name-1`) | `data/stock_entry_db.dart`; `ui/stock_entry_page.dart` | `stock_db_test.dart` (STK-A8, A23, amend); emulator |
| STK-R42 | Stock Reconciliation: Opening Stock and counts; current values as of the posting time; unchanged rows dropped; Fetch Items, Scan Mode, CSV with exact headers; batch and serial items refused | `data/stock_reconciliation_db.dart`; `ui/stock_reconciliation_page.dart` | `stock_db_test.dart` (STK-A22); emulator |
| STK-R43 | Stock Ledger, Stock Balance, Quick Stock Balance, Batch-wise Balance History, Serial No Ledger, Item Price Stock, Low Stock; cancelled entries left out; CSV export | `data/stock_reports.dart`; `ui/report_pages.dart` | `stock_db_test.dart`; `stock_ui_test.dart`; emulator |
| R3 §5 | Stock workspace of grouped cards; with a record open on an expanded window its list takes the left pane | `ui/stock_screen.dart`; `_workspaceRoute` in `lib/router.dart` | `stock_ui_test.dart`; emulator |
| STK-R11, R22, R24, R26, R27 on a sale | A sold item with no Item Price in the sale's list gets one, once; an expired batch is never sold; only Available serial numbers in the sale's warehouse are sold and become Delivered with their warranty expiry; empty batch / serial lines are picked at Submit when the setting is on | `submitSale`, `_checkSaleEntries`, `_deliverSerials`, `_insertMissingPrices` in `pos/data/pos_db.dart`; `fillOutwardEntries` | `pos_db_test.dart` (POS-A25, STK-R22, STK-R11) |
| POS-R1, R2 | Nothing is sold without an Open POS Opening Entry; it records an Opening Amount per enabled mode; only one session is Open | `openSessionWith`, `watchOpenSession` (`pos/data/pos_db.dart`); `OpeningForm`; unique index `one_open_session_idx` | `pos_db_test.dart` (POS-A21); `pos_ui_test.dart`; emulator |
| POS-R2a | A new sale copies the Default Warehouse, the Default Price List, the default enabled tax template's rows, Apply Discount On, the default Letter Head, Print Heading and Terms | `newSale` | `pos_db_test.dart` (POS-A23); emulator |
| POS-R3, R4 | The selector lists enabled, non-template sales items not past End of Life, with price and stock in the sale's warehouse; search by name, code, barcode or serial; group filter with subgroups; Hide images, Hide unavailable Items, Automatically Add Filtered Item To Cart; an exact barcode adds in its unit; equal lines merge; a short stock item is refused | `watchRegisterItems`; `ItemSelector`; `addToSale` (`pos/logic/sale.dart`); `CartNotifier.add` | `sale_test.dart`; `pos_ui_test.dart` (barcode); emulator |
| POS-R5 to R8 | Unit with its factor and price; Price List Rate editable only with Selling Settings' permission; rate and discounts only with POS Settings' permissions; a typed rate below the list rate is a discount; a discount above Max Discount refused as it is typed and at Submit | `newLine`, `setUnit`, `reprice`; `linePrice`; `CartNotifier.setPrice`; `ItemDetail`; number pad | `totals_test.dart` (POS-A9); `pos_db_test.dart` (POS-A10, A15); emulator |
| POS-R9 to R14 | The totals engine: item values; taxes included in the rate worked back; tax rows of all five types with item overrides and Not Applicable; additional discount on Net Total or Grand Total; Grand Total; Rounded Total by the smallest coin; In Words | `computeTotals`, `roundToFraction` (`pos/logic/totals.dart`); `moneyInWords` (`core/numbers/in_words.dart`) | `totals_test.dart` (POS-A1 to A8, A11 to A13, A16, Grand Total discount remainder); `in_words_test.dart` |
| POS-R15 | Every enabled mode; the default mode pre-filled with the amount to pay; split payments; change; a card or bank amount above what is due refused, and so is cash once card or bank amounts cover it (all of it would be change); no partial payment | `settle`; `PaymentPanel`, `defaultMode` | `totals_test.dart` (POS-A14); `pos_db_test.dart` (POS-A20); emulator |
| POS-R16, R17 | Submit checks reported together; Submit names the sale, posts the ledger, records each line's cost, delivers serial numbers, inserts a missing price and sets Paid, in one transaction; a refused Submit leaves the cart usable | `saleProblems`, `submitSale` (`_keepOnFailure`); `RefusedAll` | `pos_db_test.dart` (POS-A17, A19, A20, A25, retry after a refusal) |
| POS-R18, R19 | Save as Draft (no name, no stock); Action on New Invoice; a held order is repriced when reopened and joins the session it is completed in; Recent Orders with Draft, Paid and Return filters and search; drafts edit or delete | `saveSale`, `loadSale`, `deleteSale`, `watchRecentOrders`; `RecentOrders`; `_replaceCart` | `pos_db_test.dart` (POS-A18, A24); emulator (a held order survives a restart) |
| POS-R20 | POS Closing Entry: period, sales and returns, totals, expected amount per mode (opening + received − change), counted amount, difference, remarks; it closes the session and takes a backup; the latest closing can be cancelled while nothing newer exists | `closingDraft`, `submitClosing`, `cancellableClosing`, `cancelLastClosing` (`pos/data/pos_closing_db.dart`); `ClosingPage` | `pos_db_test.dart` (POS-A22, A24); emulator |
| POS-R21 | A scanned serial number adds its unit; the line's Serial / Batch Entries in the item detail, with Auto Fetch; auto pick at Submit, or refusal | `availableSerial`; `addToSale`; `SerialBatchEditor` in `ItemDetail`; `fillOutwardEntries` | `sale_test.dart`; `pos_db_test.dart` (POS-A25, STK-R22) |
| R4 §5 | The POS screen in three layouts: phone in two steps with a bottom sheet for the item detail and the opening as a centred card (D-90); Medium with selector and cart, item detail and payment as side sheets over the selector; Expanded with item detail and payment in the selector pane and a number pad under the cart | `PosScreen`, `OpeningForm`, `CartPanel`, `PaymentPanel`, `OrderSummary` | `pos_ui_test.dart` (phone, Medium, tablet); emulator |
| DSH-R1, R2 | Only submitted invoices count, returns as negatives; every figure uses the invoice's posting date | `submittedIn`, `spanArgs` (`dashboard/data/dashboard_db.dart`) | `dashboard_db_test.dart` (DSH-A1 to A10, A19) |
| DSH-R3 | Today, Yesterday, This Week, This Month, This Year, Custom; the week starts on Sunday (D-138); each card against the previous period | `spanOf`, `weekStart`, `previousOf` (`dashboard/logic/periods.dart`); `_PeriodBar`, `_NumberCard` | `periods_test.dart` (DSH-A18) |
| DSH-R4 | Net Sales, Taxes, Total Sales, Invoices, Returns, Average Sale, Items Sold, Cost of Goods Sold, Gross Profit and %, Stock Value, Low Stock | `figures`, `stockValue`; `lowStockCountProvider` | `dashboard_db_test.dart` (DSH-A1 to A8) |
| DSH-R5 | Sales goal for the current calendar month; hidden at target 0 and replaced by a link to Store Profile | `monthlySales`, `achievement`; `_GoalCard` | `dashboard_db_test.dart` (DSH-A11, A12); `dashboard_ui_test.dart` (DSH-A13) |
| DSH-R6 | Sales Trend (days up to 31 days, weeks up to 26 weeks, months beyond; Value or Quantity), Sales by Item Group (top 8 and Other), Top Items (top 10), Payment Modes (change off the cash mode) | `trendRange`, `bucketsOf`; `trend`, `salesByGroup`, `topItems`, `paymentModes`; `LinesChart`, `BarsChart`, `ChartCard` | `periods_test.dart`; `dashboard_db_test.dart` (DSH-A9, top 8, change) |
| DSH-R7 | Sales Analytics: Item or Item Group (tree sums), Value or Quantity, date range, Range; a chart of the chosen rows; Total first on phones | `salesAnalytics`; `SalesReportPage` | `dashboard_db_test.dart` (DSH-A14, A15); `dashboard_ui_test.dart` |
| DSH-R8 | Item-wise Sales: one row per line, tax from the item-wise detail with the invoice's remainder on its last line; filters date range, Item, Item Group; totals | `itemWiseSales` | `dashboard_db_test.dart` (DSH-A16, a two-line split) |
| DSH-R9 | Gross Profit by Invoice, Item, Item Group or Brand; by Item also Average Selling Rate and Valuation Rate; a stock item sold at no cost is flagged | `grossProfit` | `dashboard_db_test.dart` (DSH-A17, the flag); `dashboard_ui_test.dart` (totals %) |
| DSH-R10 | Cards, bars and chart table rows open their report for the same period; Stock Value and Low Stock open the stock reports; Invoices, Average Sale and Returns open the invoice list; Item-wise Sales' Invoice cell opens the invoice | `reportLink`, `invoicesIn`; `ChartCard.onRowTap`; `/dashboard/:page` | Emulator (10.5) |
| DSH-R11 | Amounts in Currency Precision (2), `#,###.##` and Hide Currency Symbol; percentages with one decimal; CSV headed by the filters, values rounded as shown | `Formats`, `percent`; `ReportTable.exportPreamble`, `toCsv` | `report_table_test.dart`; emulator (exported CSVs read back) |
| DSH-R12 | A completed sale shows on the dashboard without a refresh; an open sales report reloads, also behind another tab | `salesTickProvider` (drift `tableUpdates`); `SalesReportPage`'s listener | `dashboard_ui_test.dart` |
| R5 §5 | Dashboard: period bar, cards 2 per row on phones and 4 otherwise, goal, charts one per row (Compact), 2 per row (Medium), goal beside the trend and 3 per row (Expanded), report links; states for no sale yet and no sales in the period | `DashboardScreen` | `dashboard_ui_test.dart` (phone, tablet, no sale yet); emulator |
| INV-R1 | Every invoice newest first; status chips, a date range, search by name, scan a receipt to open it; a POS session filter for the closing entry's link | `watchInvoices`, `InvoiceFilters` (`invoices/data/invoice_db.dart`); `InvoiceList`, `openScanned` | `invoices_db_test.dart` (INV-R1); `invoices_ui_test.dart`; emulator |
| INV-R2 | Read-only invoice: header, items, taxes and totals, payments, terms, Return Against and Returns; Print, Create › Return / Credit Note, Stock Ledger, Cancel; a draft opens in the register | `invoiceView`; `InvoiceDetail`; `/pos?heldOrder=` | `invoices_ui_test.dart`; emulator |
| INV-R3, R4 | Draft, Paid, Credit Note Issued, Return, Cancelled; a sale is Credit Note Issued while a submitted return exists; names from the Sales Invoice and Sales Invoice Return series, never reused | `_setStatus`, `submitReturn`, `cancelInvoice` (`invoices/data/returns_db.dart`) | `invoices_db_test.dart` (INV-A15, A16, A22) |
| INV-R5 to R8 | A return of what is still returnable at the original's rate, unit, discount, item tax and tax rows; quantities only down; Update Stock (receiving warehouse) or a price-only credit with a lowered rate; serials and batches sold on the line; refund in full in any enabled mode; one transaction: return series, +stock at the original cost, serials Available, statuses | `returnDraft`, `returnProblems`, `submitReturn`; `scaleReturn`, `takeBatches` (`invoices/logic/returns.dart`); `ReturnForm` | `invoices_db_test.dart` (INV-A10 to A15, A17 to A19, D-62) |
| INV-R9 | After a return, New Order starts the replacement sale in the same session | `OrderSummary` (a return's summary) | Emulator |
| INV-R10, R11 | Cancel a sale while its session is open and no submitted return exists; cancel a return while its session is open, refused when its stock was sold since; serials back; statuses recalculated | `cancelInvoice` | `invoices_db_test.dart` (INV-A16, A20 to A22, INV-R11) |
| INV-R12, R13 | Standard and POS Receipt from one layout; the print screen starts on POS Settings' Print Format; drafts and cancelled invoices print only when Print Settings allows | `layoutInvoice`, `mayPrint` (`invoices/logic/print_layout.dart`); `PrintPage` | `print_layout_test.dart` (INV-A9, R13) |
| INV-R14 to R16 | Letter head (the invoice's own, else the default; logo, header, footer; switch on the print screen); Print Heading or Sales Invoice / Credit Note; terms copied into the sale and printed after the totals | `invoiceView`; `layoutInvoice`; `newSale` (POS-R2a); `saveLetterHead`, `savePrintHeading`, `saveTerms` | `invoices_db_test.dart` (INV-A24, R14); `print_layout_test.dart` |
| INV-R17 to R20 | Compact 4-column or full 9-column item table, the receipt always compact; totals in order with included taxes marked and zero taxes left out unless asked; Rounded Total unless disabled; In Words (thousands and millions; no lakh and crore since D-138); amounts in `#,###.##` with the currency symbol on the left | `layoutInvoice`; `moneyInWords` | `print_layout_test.dart` (INV-A3 to A5); `in_words_test.dart` (INV-A1, A2) |
| INV-R21 | Preview, Print through Android's print dialog, Share the PDF | `invoiceDocument` (`invoices/ui/invoice_pdf.dart`); `PrintPage` (`printing`) | `invoice_pdf_test.dart`; emulator |
| INV-R22 | Raw printing: paired printer, ESC/POS commands wrapped to Characters per line, symbol as currency code, cut and drawer kick, Test print, the PDF when the printer cannot be reached | `escPosJob`, `printable`, `rulerLines` (`invoices/logic/escpos.dart`); `receiptLines`; `receiptJob`, `printRaw` (`print_page.dart`); `pairedPrinters`, `sendRaw` (`raw_printer.dart`); `PrintSettingsPage` | `print_layout_test.dart` (INV-A6 to A8); emulator (no printer: states only) |
| INV-R23 | The receipt ends with the invoice name as Code 128; scanning it in the list or Recent Orders opens the invoice | `invoiceDocument` (`pw.BarcodeWidget`), `escPosJob` (`GS k`); `openScanned` | `invoices_db_test.dart` (`invoiceIdByName`); emulator (preview) |
| INV-R24 | Print Receipt on Order Complete: the saved receipt printer, else the preview; any invoice can be reprinted | `printAfterSale`; Print Receipt on `OrderSummary` and in `RecentOrders` | Emulator |

### 4.3 Acceptance criteria met

| ID | Criterion | Result |
|---|---|---|
| SET-A1 | Banker's: `flt(2.345, 2)` is 2.34 and `flt(2.355, 2)` is 2.36 | Pass |
| SET-A2 | Commercial: `flt(2.345, 2)` is 2.35 | Pass |
| SET-A3 | Commercial: `flt(1.005, 2)` is 1.01 | Pass |
| SET-A4 | 12345.67 shows as `12,345.67` in `#,###.##` and `12.345,67` in `#.###,##` | Pass |
| SET-A5 | `ACC-SINV-.YYYY.-` used three times in 2026 gives `ACC-SINV-2026-00001`, `-00002`, `-00003` | Pass |
| SET-A6 | The same series in 2027 starts again at `ACC-SINV-2027-00001` | Pass |
| SET-A7 | `INV12.####` gives `INV120001` | Pass |
| M0 "done when" | The app starts on a phone and a tablet emulator, shows the wizard gate, and `flutter test` passes | Pass (section 10) |
| SET-A8 | A previous-row type in row 1 is rejected | Pass |
| SET-A9 | Reference Row # pointing at a later row is rejected | Pass |
| SET-A10 | An Actual row marked as included in basic rate is rejected | Pass |
| SET-A11 | "Try it" on 1,000: 25; 80; 1.60; 21.60; 10 | Pass |
| SET-A12 | After the wizard every SET-R3 record exists and `setup_complete` is 1 | Pass |
| SET-A13 | A submitted document locks the Country and the Default Currency (D-138) | Pass |
| SET-A14 | Disabling or deleting the Default Price List is refused, also while another list is enabled | Pass |
| SET-A15 | A second default template clears the first | Pass |
| SET-A16 | Renaming the Default Price List leaves Selling Settings holding the new name | Pass |
| SET-A17 | A CSV with one unknown Item Group imports nothing and names the row and column | Pass |
| SET-A18 | Five backups with Number of Backups = 3 leave the newest three | Pass |
| SET-A19 | Restoring a file that is not a backup is refused; data untouched | Pass |
| SET-A20 | Wizard and every Setup page on a phone and a tablet in both orientations | Pass on emulators (section 10.5) |
| SET-B1 to B9 runnable results | Wizard lands on the shell; formats change the preview; Try it reproduces the worked examples; POS Settings saves and the Default Price List cannot be disabled; 200 items import; back up, wipe, restore brings the data back | Pass (sections 10.2, 10.5) |
| STK-A1 to A5 | FIFO and Moving Average worked examples (costs 1,600 / 1,650 / 1,600 / 1,700; serial 55,000) | Pass |
| STK-A6 to A15 | Units, fraction refusal, additional cost spread 30 / 20, numeric attribute values, 6 variants, serial range, batch series `5x1SCR00001`, Box price 100 / 10, EAN check digit, item tax by date | Pass |
| STK-A16 to A19 | Negative stock refused (nothing written) or allowed per item; batch items never negative; an issue dated before the receipt refused | Pass |
| STK-A20, A21 | A backdated receipt recosts a later issue to 1,450; cancelling a receipt the issue needs is refused and names the issue (tested on the A20 receipts without the backdated one; with it, enough stock remains) | Pass |
| STK-A22 to A27 | Reconciliation −2 / −160 / 840; transfer keeps total value; a receipt whose serial was sold cannot be cancelled; expired batch: transfer refused, issue allowed; bin rebuilt from the ledger is identical; Stock Frozen Upto | Pass |
| STK-B1 to B13 runnable results | Masters nest and disable; an item is found by its barcode; the item strip shows prices; defaults flow into new items; receive, issue, transfer, count; reports match the ledger and export; 6 T-shirt variants; batch by earliest expiry, blocked when expired; units go out at their own cost; 50 serials from one range | Pass (tests and emulator, sections 10.2, 10.5) |
| POS-A1 to A8 | Tax 55.92 and Grand Total 754.92; 108 with 8% included is 100 + 8; item templates give 61.88 on 947; Not Applicable stored as "NA"; previous row amount 80 + 1.60, previous row total 80 + 21.60; Actual 25; On Item Quantity 10 | Pass |
| POS-A9 to A16 | 200 less 10% is 180, 360 for two; 25% against a 20% Max Discount refused; the four discount cells (972 / 972 / 1,026 / 1,030); 754.92 rounds to 754.92 / 754.90 / 755, and 754.93 to 754.95; change 245.10 and 45.10, card 800 refused; 3 Cartons are 30; two lines at 54 with 8% included give exactly 108.00 | Pass |
| POS-A17 to A25 | A sale of 2 posts −2 at cost 100, Paid, `ACC-SINV-2026-00001`; deleted drafts leave no gap; overselling refused with nothing written; short payment refused; a second session refused; the closing example (cash 1,401.80, card 500, difference −1.80); a later template edit leaves the sale alone; a held order joins the later session; a Delivered serial cannot be sold | Pass |
| POS-B1 to B9 runnable results | A session is asked for, then the register opens; every worked example passes; items scanned into a cart with live totals; unit, rate and discounts change the totals; change right for cash and split, card overpayment refused; a sale reduces stock and appears in the Stock Ledger; a held order survives an app restart and is completed; the closing example reproduces; a serialised unit is sold by its serial number | Pass (tests and emulator, sections 10.2, 10.5) |
| DSH-A1 to A8 | Days 1 to 2: Net Sales 600; Taxes 48; Total Sales 648; Invoices 2, Returns 1 worth 108; Average Sale 378; Items Sold 2; Cost of Goods Sold 410; Gross Profit 190, 31.7% | Pass |
| DSH-A9, A10 | Payment Modes Cash 108, Card 540; day 1 only Net Sales 700 | Pass |
| DSH-A11 to A13 | Target 1,296: Total Monthly Sales 648, Achievement 50.0%; 13,949 of 100,000 is 13.949%; target 0 hides the goal card | Pass |
| DSH-A14, A15 | Sales Analytics by Item, Daily: A 200, −100, total 100; B 500, 0, 500; columns 700, −100, 600. By Item Group: Products and All Item Groups equal those columns | Pass |
| DSH-A16, A17 | Item-wise Sales: Net 600, Tax 48, Total 648. Gross Profit by Item: A 100 / 60 / 40, B 500 / 350 / 150, total 190 | Pass |
| DSH-A18 | This Week starts on the week's first day; `weekStart` still takes the day, and the app passes Sunday (D-138) | Pass |
| DSH-A19 | Cancelling Invoice 2 takes its amounts away from the figures, the group chart, the trend and the payment modes; nothing else changes | Pass |
| DSH-B1 to B5 runnable results | The fixture returns the expected figures; cards follow the period and a new sale; goal and charts match the cards; report totals equal the cards; cards, bars and table rows open their report; exports read back with their filter lines | Pass (tests and emulator, sections 10.2, 10.5) |
| R5 §3 ceiling | 20,000 invoices: the dashboard's queries in under 500 ms and the three reports in under 2 s, in memory | Pass: about 80 ms and 160 ms on the development machine |
| INV-A1, A2 | In Words for 108.00 and 754.90 in USD: `USD One Hundred And Eight only.`, `USD Seven Hundred And Fifty-Four and Ninety Cent only.` (Frappe's wording, D-66) | Pass |
| INV-A3 to A9 | 4 / 9 columns; a zero tax row absent / present; no rounding lines with Disable Rounded Total; a 60-character name wrapped at 32 with amounts right-aligned; raw commands start with initialise and end with cut, no drawer; the currency code for a symbol the printer cannot print; DRAFT in a draft's heading | Pass |
| INV-A10 to A19 | Return of 10 offers −10, then −7 after 3; 8 refused; 108 with 8% included: −100 / −8 / −108; stock back at cost 100 after the cost changed, profit nets to zero; Return status and series name, the sale Credit Note Issued; cancelling it restores Paid and the stock; a price-only credit moves no stock but counts; a disabled mode refused; a returned serial Available at its cost | Pass |
| INV-A20 to A24 | Cancel refused with a return; refused after the session closed (a return still possible); cancel in the open session: Cancelled, ledger cancelled, stock restored, name not reused; a cancelled invoice not printed without Allow Print for Cancelled; a later terms edit leaves the sale alone | Pass |
| INV-B1 to B9 runnable results | Every sale found and read; new sales carry the chosen terms; Print Settings save and reload; layout tests; PDFs print and share; the receipt barcode opens its invoice (scan in tests only); ESC/POS commands (no printer here); a partial return puts stock back and refunds; a cancelled sale leaves stock, dashboard and expected cash | Pass (tests and emulator, sections 10.2, 10.5), except INV-B7's real printer (P-18) |

### 4.4 Requirements not yet implemented

| Milestone | Contents | State |
|---|---|---|
| M0 Foundation | Project, database, settings access, rounding, naming series, theme, adaptive shell | **Done** |
| M1 Setup A | First-run wizard, Store Profile, System Settings, Global Defaults, Currency, Price List, Naming Series | **Done** |
| M2 Stock A | Warehouse, Item Group, UoM, Brand, Item, Item Price, Stock Settings | **Done** |
| M3 Stock B | Stock ledger engine, Stock Entry, Stock Reconciliation, core stock reports | **Done** |
| M4 Setup B | Mode of Payment, taxes, POS Settings, Selling Settings | **Done** |
| M5 Cash Register | Sessions, POS screen, totals engine, payment, submit | **Done** |
| M6 Invoices | List, detail, print formats, PDF, thermal printing, returns, cancel | **Done** (INV-B1 to B9); raw printing not tried on a real printer (P-18) |
| M7 Dashboard | Cards, charts, sales goal, reports | **Done** (DSH-B1 to B5), with the links into the invoice list since issue 7 |
| M8 Stock C | Variants, batches, serial numbers across stock documents and the Cash Register | **Done** (STK-B10 to B13, POS-B9) |
| M9 Setup C | Data import and export, backup and restore | **Done**, including the backup on POS Closing |

---

## 5. System architecture

### 5.1 Context

```mermaid
flowchart LR
    Owner([Store owner]) -->|touch| App[Rx Merchant app]
    App -->|read, write| DB[(SQLite file<br/>on the device)]
    App -->|CSV file| Share[Android share sheet]
    App <-->|CSV, backup files| Files[Android file picker<br/>and save dialog]
    Asset[[country_info.json<br/>bundled asset]] --> App
    Camera[Camera: barcode scan, item photo] --> App
    Scanner[Bluetooth / USB scanner<br/>as a keyboard] --> App
    App -->|PDF| Print[Android print services:<br/>Wi-Fi and USB printers]
    App -->|PDF| Share
    App -->|ESC/POS over Bluetooth| Printer[Paired thermal printer]
```

The system has no server, no network peer and no other user.

### 5.2 Structure

The app is one Flutter program. Code is grouped by feature, with shared code under `core`. A screen reads a provider; a provider calls a database query or a pure function. There is no layer in between.

```mermaid
flowchart TD
    main[main.dart] --> App[app.dart<br/>App, AppTheme]
    App --> Router[router.dart<br/>routerProvider, setup gate]
    Router --> Shell[core/widgets/adaptive_shell.dart]
    Router --> Wizard[features/setup/ui/wizard_screen.dart]
    Router --> SetupUi[features/setup/ui/setup_screen.dart<br/>and the Setup pages]
    Router --> StockUi[features/stock/ui/stock_screen.dart<br/>and the Stock pages]
    Router --> PosUi[features/pos/ui/pos_screen.dart<br/>selector, cart, detail, payment, closing]
    PosUi --> PosLogic[features/pos/logic/<br/>sale, totals]
    PosUi --> PosData[features/pos/data/<br/>pos_db, pos_closing_db]
    PosData --> PosLogic
    PosData --> StockData
    PosData --> Database
    StockUi --> StockLogic[features/stock/logic/<br/>valuation, stock_rules, stock_documents, variants, serials]
    StockUi --> StockData[features/stock/data/<br/>stock_ledger, stock_entry_db, stock_reconciliation_db,<br/>stock_masters, stock_lists, stock_reports]
    StockData --> StockLogic
    StockData --> Database
    StockUi --> Widgets
    Router --> DashUi[features/dashboard/ui/<br/>dashboard_screen, charts, sales_report_pages]
    DashUi --> DashLogic[features/dashboard/logic/<br/>periods]
    DashUi --> DashData[features/dashboard/data/<br/>dashboard_db, sales_reports]
    DashData --> DashLogic
    DashData --> Database
    DashUi --> Widgets
    Router --> InvUi[features/invoices/ui/<br/>list, detail, return form, print, printing pages]
    InvUi --> InvLogic[features/invoices/logic/<br/>invoice, returns, print_layout, receipt_text, escpos]
    InvUi --> InvData[features/invoices/data/<br/>invoice_db, returns_db, print_masters]
    InvData --> InvLogic
    InvData --> PosData
    InvData --> Database
    PosUi --> InvUi
    Router --> Providers[core/db/providers.dart]
    Wizard --> Providers
    SetupUi --> Providers
    SetupUi --> Logic[features/setup/logic/<br/>tax_template, data_import]
    SetupUi --> SetupData[features/setup/data/<br/>seed, setup_queries, data_import_db, backup]
    Wizard --> SetupData
    SetupData --> Database
    Providers --> Singles[core/db/singles.dart]
    Singles --> Database[core/db/app_database.dart]
    Naming[core/naming/naming_series.dart] --> Database
    Database --> Drift[[4 .drift files + batch_table.dart]]
    Providers --> Numbers[core/numbers/flt, format, formats]
    SetupUi --> Widgets[core/widgets/: shared form widgets]
```

A screen reads a provider or calls a query method on `AppDatabase` (a Dart extension in the feature's `data/` folder); validation and calculation live in `logic/`, which imports neither Flutter nor the database.

### 5.3 Folder map

```
lib/
  main.dart                     entry point
  app.dart                      App widget, AppTheme
  router.dart                   routes of the five destinations, setup gate
  core/
    db/
      app_database.dart         AppDatabase (drift)
      app_database.g.dart       generated by drift_dev
      singles.dart              settings access and typed settings classes
      providers.dart            database, settings, store currency, formats
    numbers/
      flt.dart                  rounding
      format.dart               #,###.##, mm/dd/yyyy and h:mm a formatting; typed-number parsing
      formats.dart              Formats: the display formats in force
      in_words.dart             amount in words (In Words)
    naming/
      naming_series.dart        naming series resolver and counter
    widgets/
      window_size.dart          WindowSize, largeText
      status_colors.dart        StatusColors theme extension (success, warning)
      spacing.dart              AppSpacing
      adaptive_shell.dart       navigation frame
      list_detail_pane.dart     one-pane / two-pane layout
      large_title_scaffold.dart large title that collapses on scroll
      link_field.dart           picker for one master record
      child_table.dart          child rows and the row editor sheet (trailing or leading side)
      status_chip.dart          document status indicator
      stored_labels.dart        stored option values in the app's words (D-122)
      figures.dart              tabular() figures for money and quantities (D-128)
      report_table.dart         report table, CSV export headed by the filters, ReportFilters
      date_field.dart           date and date-time picker field
  features/
    setup/data/setup.drift      11 tables
    setup/data/country_info.dart  bundled country data
    setup/data/seed.dart        completeSetup: the wizard's seed transaction
    setup/data/setup_queries.dart reads and writes of the Setup pages, locks, naming admin
    setup/data/refusal.dart     refusal codes; constraint failures become refusals
    setup/data/data_import_db.dart import lookups, writer, export rows
    setup/data/backup.dart      backup, list, restore checks, restore
    setup/logic/tax_template.dart tax row checks, Try it, item rate, row removal
    setup/logic/data_import.dart import columns, header matching, row checks
    setup/ui/wizard_screen.dart first-run wizard
    setup/ui/setup_screen.dart  Setup workspace and page routing
    setup/ui/form_kit.dart      form page, grouped sections, confirm, field grid, master list
    setup/ui/settings_pages.dart Store Profile, System Settings, Global Defaults, Selling Settings, POS Settings
    setup/ui/simple_masters.dart Currency, Mode of Payment, Tax, Price List
    setup/ui/tax_template_pages.dart Sales Taxes and Charges Template, Item Tax Template
    setup/ui/naming_series_page.dart Naming Series
    setup/ui/data_pages.dart    Data Import, Data Export, Backups
    stock/data/stock.drift      22 tables, 9 indexes
    stock/data/batch_table.dart the batch table, in Dart
    stock/data/stock_ledger.dart the ledger engine: post, cancel, repost, bin
    stock/data/stock_entry_db.dart Stock Entry; batches; Serial / Batch Entries
    stock/data/stock_reconciliation_db.dart Stock Reconciliation
    stock/data/stock_masters.dart warehouse, item, variants, item price, lookups
    stock/data/stock_lists.dart the lists the stock screens show
    stock/data/stock_reports.dart the seven reports, low-stock count
    stock/logic/barcode.dart    EAN / UPC barcode check
    stock/logic/valuation.dart  FIFO, Moving Average, serial cost
    stock/logic/stock_rules.dart units, cost spread, price and tax pick, batch status, auto pick
    stock/logic/stock_documents.dart document lines and their checks
    stock/logic/variants.dart   attribute values, combinations, variant codes
    stock/logic/serials.dart    serial number ranges
    stock/ui/stock_screen.dart  Stock workspace and page routing
    stock/ui/stock_providers.dart shared stock streams and lookups
    stock/ui/item_pages.dart    Item list and form
    stock/ui/tree_masters.dart  Warehouse, Item Group
    stock/ui/stock_masters_pages.dart UOM, Brand, Item Attribute, Item Price, Stock Settings, Batch, Serial No
    stock/ui/stock_entry_page.dart Stock Entry
    stock/ui/stock_reconciliation_page.dart Stock Reconciliation
    stock/ui/serial_batch_editor.dart inline Serial / Batch editor
    stock/ui/report_pages.dart  the seven reports
    stock/ui/scan.dart          camera barcode scan
    pos/data/pos.drift          8 tables, 8 indexes
    pos/data/pos_db.dart        sessions, register items, the sale (new, lines, units, prices), held orders, checks, Submit
    pos/data/pos_closing_db.dart POS Closing Entry: draft, submit with backup, cancel the latest
    pos/logic/sale.dart         Sale and SaleLine (the cart), adding a line, item tax rates as JSON
    pos/logic/totals.dart       the totals engine, line prices, rounding to the smallest coin, payments
    pos/ui/pos_screen.dart      the register: opening gate, three layouts, menu, Action on New Invoice
    pos/ui/pos_providers.dart   POS and Selling Settings, session, items, cart (CartNotifier) and totals
    pos/ui/opening_form.dart    POS Opening Entry
    pos/ui/item_selector.dart   search, scan, group filter, item grid or list
    pos/ui/cart_panel.dart      cart lines, totals, Add Discount, Checkout, number pad
    pos/ui/item_detail.dart     quantity, unit, rate, discounts, Serial / Batch Entries
    pos/ui/payment_panel.dart   payment modes, number pad, change, Complete Order
    pos/ui/order_summary.dart   the submitted sale
    pos/ui/recent_orders.dart   Recent Orders
    pos/ui/closing_page.dart    POS Closing Entry
    pos/ui/pos_widgets.dart     LiveNumberField, TotalRow, NumberPad
    dashboard/logic/periods.dart periods, previous period, buckets of a range
    dashboard/data/dashboard_db.dart the dashboard's figures, goal, chart data
    dashboard/data/sales_reports.dart Sales Analytics, Item-wise Sales, Gross Profit
    dashboard/ui/dashboard_providers.dart period, the sales tick, the dashboard's data
    dashboard/ui/dashboard_screen.dart the Dashboard: period bar, cards, goal, charts, report links
    dashboard/ui/dashboard_charts.dart ChartCard (Show as Table), LinesChart, BarsChart (fl_chart), bucket labels
    dashboard/ui/sales_report_pages.dart the three sales reports
    invoices/data/invoices.drift 3 tables
    invoices/data/invoice_db.dart InvoiceFilters, the invoice list, the invoice view, name lookup
    invoices/data/returns_db.dart return draft, checks, submit; cancel of sales and returns
    invoices/data/print_masters.dart Letter Head, Print Heading, Terms and Conditions saves
    invoices/logic/invoice.dart  Invoice, InvoiceLine, InvoiceTax: an invoice as the screens and the print read it
    invoices/logic/returns.dart  scaleReturn, takeBatches
    invoices/logic/print_layout.dart PrintDoc: the one layout step of both formats; mayPrint
    invoices/logic/receipt_text.dart the receipt as fixed-width lines
    invoices/logic/escpos.dart   ESC/POS commands, printable text, Test print's ruler
    invoices/ui/invoice_providers.dart paths and links, the list and invoice streams
    invoices/ui/invoices_screen.dart the Invoices destination: list (filters, scan) beside the record
    invoices/ui/invoice_detail.dart the read-only invoice and its actions
    invoices/ui/return_form.dart Return / Credit Note
    invoices/ui/print_page.dart  the print screen; print options, raw job, print after a sale
    invoices/ui/invoice_pdf.dart Standard and POS Receipt as PDF; bundled fonts
    invoices/ui/raw_printer.dart the Bluetooth printer (the only caller of print_bluetooth_thermal); Android settings
    invoices/ui/printing_pages.dart Setup › Print Settings, Letter Head, Print Heading, Terms and Conditions
  l10n/
    app_en.arb                  676 messages, English
    app_localizations*.dart     generated by gen-l10n
assets/
  country_info.json             the Philippines and the United States (R11, D-138)
  fonts/                        Roboto Regular and Bold (Apache 2.0), embedded in printed PDFs
test/                           364 tests (section 10.2)
android/                        Android host project
```

Size at this issue: about 25,600 lines of hand-written Dart under `lib/` (3,542 of them in the Invoices feature, 1,984 in the Dashboard, about 4,000 in the Cash Register, about 9,200 in Stock, about 4,800 in Setup), 600 lines of schema (unchanged), about 5,600 lines of tests (820 of them for Invoices).

### 5.4 Technology

| Concern | Choice | Resolved version |
|---|---|---|
| Framework | Flutter, stable channel | 3.50.0 |
| Language | Dart | 3.14.0 |
| UI toolkit | Material 3 from `package:material_ui` | 1.11.0 |
| Database | SQLite through `drift`, opened by `drift_flutter`; `sqlite3` also used directly to open a backup read-only | drift 2.35.4, drift_flutter 0.3.1, sqlite3 3.9.1 |
| State | `flutter_riverpod` | 3.5.0 |
| Routing | `go_router` | 18.1.4 |
| Localisation | `flutter_localizations`, `intl`, gen-l10n | intl 0.20.3 |
| CSV | `csv` | 8.0.0 |
| File sharing | `share_plus`, `path_provider` | 13.3.1, 2.1.6 |
| File picker and save dialog | `file_picker` | 13.3.3 |
| Country data | `assets/country_info.json`, trimmed from R11 | 2 countries (D-138) |
| Code generation | `drift_dev`, `build_runner` | 2.35.3, 2.17.1 |
| Lints | `flutter_lints` | 6.0.0 |
| Android build | Gradle, Android Gradle Plugin, Kotlin, Java | 9.5.0, 9.3.1, 2.4.20, 17 |

Used since issue 4: `mobile_scanner` 7.5.0 (camera barcode scan; its default bundled ML Kit model needs no download) and `image_picker` 1.2.4 (item photo, at most 512 px). Used since issue 6: `fl_chart` 1.3.1 (the dashboard's charts; horizontal bars by `rotationQuarterTurns`). Used since issue 7: `pdf` 3.13.1 (the two print formats; its `BarcodeWidget` draws Code 128), `printing` 5.15.1 (preview, Android's print dialog, Share) and `print_bluetooth_thermal` 1.2.5 (paired printers, connect, write bytes; it brings `win_ble`, unused on Android). Roboto (Apache 2.0) is copied from the Flutter SDK into `assets/fonts/` for PDFs. `cupertino_icons` 2.0.0 is present only for its icon font.

### 5.5 Start-up and the setup gate

```mermaid
sequenceDiagram
    participant M as main()
    participant A as App
    participant R as routerProvider
    participant S as systemSettingsProvider
    participant D as AppDatabase
    M->>A: runApp(ProviderScope(App))
    A->>R: watch
    R->>S: listen, fire immediately
    S->>D: watchSingle('System Settings')
    Note over R: setupComplete = null → /loading
    D-->>S: stored fields
    S-->>R: SystemSettings
    alt setup_complete is not '1'
        Note over R: setupComplete = false → /wizard
    else setup_complete is '1'
        Note over R: setupComplete = true → /pos
    end
```

The router holds one value, `setupComplete`, with three states. Every navigation passes through `redirect`:

| `setupComplete` | Where every location leads |
|---|---|
| `null` (settings not read yet) | `/loading` |
| `false` | `/wizard` |
| `true` | The requested location; `/loading` leads to `/pos`; `/wizard` leads to the location in its `?next=` parameter, or `/pos` |

The value is a `ValueNotifier` passed to the router as `refreshListenable`, so the redirect runs again the moment the setting changes. On the wizard's last step, **Open Cash Register** and **Add your first item** first move to `/wizard?next=/pos` or `/wizard?next=/stock/item/new` (the New Item form), then run `completeSetup`. When it commits, the settings stream emits and the router leaves the wizard for the `next` location. A failed seed writes nothing and the wizard stays. **Restore from backup** on the first step takes the other way out: the restored data has `setup_complete` set, so when the reopened database's settings stream emits, the router leaves the wizard for `/pos`.

If the settings cannot be read, `/loading` shows "The database could not be opened." and the error text.

### 5.6 Routes

| Path | Screen | Notes |
|---|---|---|
| `/loading` | Blank, or the start-up error | Shown only while settings are read |
| `/wizard` | First-run wizard | Outside the navigation frame; `?next=` names where to land |
| `/pos` | Cash Register: the POS Opening Entry until a session is open, then the register; `?heldOrder=<id>` loads that held order (a draft chosen in the invoice list) | Branch 1, the home location |
| `/pos/closing` | POS Closing Entry of the open session | Back returns to the register; after Submit the opening form shows |
| `/invoices` | Invoice list; filters as query parameters (`status` comma-separated, `from`, `to`, `q`, `session`) | Branch 2 |
| `/invoices/invoice/:id` | An invoice | Expanded: beside the list, which keeps its filters |
| `/invoices/return/:id` | A Return / Credit Note against sale `id` | As above |
| `/stock` | Stock workspace | Branch 3 |
| `/dashboard` | Dashboard | Branch 4; full width, no list pane |
| `/dashboard/:page` | A sales report: `sales-analytics`, `item-wise-sales` or `gross-profit`; filters as query parameters (`from`, `to`, `item`, `group`, `qty=1`) | Opens over the dashboard; Back returns to it. An unknown slug shows the dashboard |
| `/setup` | Setup workspace | Branch 5 |
| `/setup/:page` | A Setup page, or a master's list (`page` is a slug such as `pos-settings`) | Expanded: the workspace stays on the left and the move does not animate |
| `/setup/:page/:id` | A master's form; `id` is the record id or `new` | Back returns to the list |
| `/stock/:page` | A stock page, master list or report (`page` is a slug such as `item`, `stock-entry`, `stock-ledger`); report filters come as query parameters (`warehouse`, `item`, `voucher`, `from`, `to`) | As Setup; expanded with a record open, the record's list takes the left pane |
| `/stock/:page/:id` | A stock master or document; `id` is the record id or `new` (`?parent=` on a tree's Add Child, `?item=` on Add Price) | Back returns to the list |

The five destinations are branches of one `StatefulShellRoute.indexedStack`, so each keeps its own navigation state when the owner switches between them.

A location such as `/setup/stock-settings` stacks one page per level (`/setup`, then `/setup/stock-settings`). go_router gives every page of the stack the whole location's path parameters, so `_workspaceRoute` builds each level from its own parameters only: the workspace level gets neither `page` nor `id`, the `:page` level no `id` (D-96).

The print screen is not a route: `openPrint` pushes it on the root navigator over any destination (D-70).

### 5.7 Design decisions

| # | Decision | Reason | Cost |
|---|---|---|---|
| D-1 | Tables are written as SQL in `.drift` files, copied from the plans | The plans define the schema as SQL; copying avoids transcription errors across 45 tables | Flag columns are `int` 0/1 in Dart, not `bool` |
| D-2 | All 45 tables are created in schema version 1 | Later milestones add behaviour without a schema change | Empty tables exist from the first run |
| D-3 | The `batch` table is declared in Dart, not in `stock.drift` | A drift-file table named `batch` generates a getter that collides with drift's own `batch()` method | One table lives in a different file; `drift_dev` prints one warning (P-2) |
| D-4 | `series.current` is quoted in SQL; its row class is named `SeriesRow` | `CURRENT` is an SQL keyword; drift's default class name was `Sery` | None |
| D-5 | `stock.drift` imports `setup.drift`; `setup.drift` imports nothing | Until issue 3 they imported each other because `pos_profile` pointed at stock and invoice tables; with it gone the cycle ended | None |
| D-6 | `SystemSettings.roundingMethod` returns the stored text; `RoundingMethod.fromSetting` converts it | Keeps settings access free of a dependency on the numbers code | One conversion at each use |
| D-7 | Date and time formatting is pinned to the `en_US` locale (still so; the formats themselves are fixed by D-138) | Stored date text must stay ASCII digits whatever the app language | Displayed dates never use native digits |
| D-8 | A `/loading` route is shown while settings are read | Without it a set-up store would flash the wizard at every launch | One extra route |
| D-9 | The bottom-bar label is "Register"; the screen title is "Cash Register" | "Cash Register" wraps to two lines on a 360dp-wide phone | Two messages for one destination |
| D-10 | `kotlin.incremental=false` in `android/gradle.properties` | The release build fails when the project and the pub cache are on different drives | Slower Kotlin recompiles |
| D-11 | Generated localisation files are excluded from analysis | The generated code refers to delegates deprecated in Flutter 3.47 | Real problems in generated code would go unreported |
| D-12 | The release manifest removes `INTERNET` with `tools:node="remove"` | A plugin that declares the permission cannot bring it back | Debug and profile builds keep it for hot reload |
| D-13 | Seed colour was `Colors.teal`; replaced by the token sets of D-113 at issue 20 | A placeholder; one constant in `lib/app.dart` | None |
| D-14 | The whole Setup plan was built at once (M1, M4, M9) | The prompt for this issue named the Setup plan, not a milestone | Pages exist before the stock and register plans that use them |
| D-15 | Country data comes from Frappe's `country_info.json` (R11), trimmed; corrected at issue 8 (D-80) and issue 9 (D-83). Superseded by D-138: two countries | ERPNext's own data; 250 countries | Only new setups see the corrections |
| D-16 | Currency Precision is set from the currency at setup: 0 when the currency has no fraction, 3 for 1,000 fraction units, otherwise 2. Superseded by D-138: fixed at 2 | The yen and the dinars would otherwise round wrongly | None found |
| D-17 | One generic settings form (`SinglesForm`) for the four settings pages, one generic form for the name-and-switches masters | Fewer near-identical screens | A new field type is added in one place for all |
| D-18 | Deletes rely on SQLite's foreign keys; a FOREIGN KEY failure becomes "used elsewhere, disable it instead", a UNIQUE failure "a record with this name already exists" | No per-table "is it used" queries to keep in step with the schema | The message cannot say which record uses it |
| D-19 | Data and logic return refusal and problem codes; the UI turns them into messages | `logic/` stays free of Flutter; every message is in the ARB file | One code-to-message switch per kind |
| D-20 | Setup forms use `DropdownMenu` for short link lists; `LinkField` is used for long lists (country, currency) | A dropdown shows every choice at once | No "Create new" from inside a form (P-11) |
| D-21 | `FieldGrid` switches to two columns on the pane width (600dp), not the window width | A form in the expanded right pane is narrower than the window | Differs from the letter of R1 §7.2 |
| D-22 | A form loads all its choices before it is built | A `DropdownMenu` shows its initial selection only if its entries exist on the first build | A short loading indicator |
| D-23 | `sqlite3` is a direct dependency | To open a backup read-only before a restore | None: drift already pulled it in |
| D-24 | The database file is drift_flutter's default, `rx_merchant.sqlite` in the app documents directory; `backup.dart` reads the same path | No change to `AppDatabase` | The two must stay in step |
| D-25 | Data Import also applies three stock rules: an Item Price from Standard Selling Rate (STK-R5), the EAN check digit (STK-R8), no overlapping price validity (STK-R10) | An import must not write data the stock plan forbids | Beyond SET-R16's list of checks |
| D-26 | A typed number must have groups of the format's size; a format without decimals takes the other mark as decimal point | So "7.5" in `#.###` is refused instead of read as 75 | Typing "1,5" in `#,###.##` is refused rather than guessed |
| D-27 | No POS Profile. The register's warehouse, price list, taxes and letter head are the store defaults (Stock Settings, Selling Settings, the default tax template, the default Letter Head); its own options are a `singles` page, POS Settings, with ERPNext's POS Profile field names as keys | One owner with one register has no profile to choose; a list of one record, a default-profile rule and a session lock were overhead | A second register would need the profile back (R2 §8) |
| D-28 | All enabled Modes of Payment are offered for sales and refunds; one Default Mode of Payment. "Allow in Returns" and the Item Groups filter are dropped | Owner's decision; both exist to tell registers apart | A refund can go to any enabled mode |
| D-29 | Schema version 1 was edited in place, without a migration | Owner's decision; nothing had been sold yet | Databases and backups made before issue 3 do not match the schema (P-13) |
| D-30 | The Default Price List is kept by name in Selling Settings; `savePriceList` carries a rename across, and `_checkPriceLists` refuses a save or delete that leaves it missing or disabled | It replaces the foreign key the POS Profile had to its price list | The check reads Selling Settings on every price list save and delete |
| D-31 | `ReportTable` builds rows lazily in two synced lists (a pinned first column and the rest) instead of a `DataTable` | R3 asks for a pinned first column and smooth scrolling of 5,000 rows; a `DataTable` builds every cell at once and cannot pin | Fixed column widths (160 / 128dp); a deviation from R1 §7.1's "DataTable" Issue 24: the export writes the `exportAsShown` columns as shown (D-136); every other column stays raw. |
| D-32 | "Edit Posting Date and Time" is not stored: a draft saved with it off has posting time = modified time; `postingSetByHand` reads the switch back, and Submit moves an unedited posting to the moment of submit | No schema change (D-29 is not repeated) | The rule couples two columns; documented in `stock_documents.dart` |
| D-33 | The engine replays each changed item-warehouse chain from its first entry and refuses negative stock only from the changed posting onward; a transfer's target chain is replayed when its incoming rate changes | Simple and always correct; R3 states the ceiling | Linear in an item's history (P-15) |
| D-34 | Rules that only apply to a sale (STK-R11, R26, the sale side of R22 and R27, the rate of a sale return) were left for the Cash Register plan; the engine is voucher-type generic and `priceFor`, `itemTaxTemplateOf`, `availableEntries` were ready | Owner's decision; the sale is plan 03's | Wired at issue 5, except the rate of a sale return, which comes with returns (R6) |
| D-35 | A template's numeric range is narrowed by ticking values in Create > Multiple Variants | No columns for a template range in schema version 1 | The narrowing is not stored on the template |
| D-36 | Opening stock from the item form is a Material Receipt (Is Opening) for every stock item (STK-R5); STK-R40's reconciliation route also works | R5 says so | Two ways to enter opening stock |
| D-37 | Material Issue may take expired batches (the write-off of STK-R22); Material Transfer may not | R22 and R21 read together | — |
| D-38 | The low-stock count reaches the shell from the router (`AdaptiveShell.stockBadge`) | `core` must not import a feature | The router watches two stock providers |
| D-39 | Complete Order and the POS Opening Entry's Open submit without a confirmation dialog | ERPNext's POS submits on Complete Order; the button is itself the confirmation, and a cashier makes it many times a day. The POS Closing Entry and every cancel still confirm | A deviation from R1 §6.1's "Submit asks for confirmation" |
| D-40 | The cart is one `Sale` object held by a Riverpod `AsyncNotifier` (`cartProvider`), changed in place and redrawn with `ref.notifyListeners()`; only Save as Draft writes it | It survives rotation and the switch between layouts; R4 asks that a sale killed mid-way is offered again only if it was saved | A new pattern beside the stream providers; the cart's objects are mutable |
| D-41 | The totals engine follows ERPNext's `taxes_and_totals` order. Two rounding remainders go to the last tax row: the one that makes a sale with taxes included in the rate total what was entered (POS-R12), and the one left by a discount on Grand Total (POS-R13) | Net Total + taxes then always equals the Grand Total | The last row can differ by a cent from its own rate × base |
| D-42 | `sales_invoice_tax.item_wise_tax_detail` is keyed by `sales_invoice_item.id`, with `[rate, amount]` and "NA" for Not Applicable | R4's column comment; the item code can repeat on two lines | The ids change each time a draft is saved, because its lines are rewritten |
| D-43 | Change is charged to the sale's first payment of a Cash-type mode when the closing entry computes expected amounts; a card or bank amount above what is still due is refused | Change is cash (R4 POS-R15, R20) | A sale with two cash modes takes the change from the first |
| D-44 | A sale line's `incoming_rate` is re-read from its ledger entries whenever its chain is replayed, not only at Submit | Gross Profit (R5) must follow a backdated receipt, as the ledger does | One query per replay that touches a sale; beyond the letter of POS-R17 |
| D-45 | A closed session is reopened by "Cancel POS-CLO-…" on the opening form; there is no list of closing entries | R4 allows cancelling the latest closing only, so one button covers it | Older closing entries are seen only in the database and backups until R6 lists documents |
| D-46 | `insertEntry` and `fillOutwardEntries` of the Stock Entry code became public and take the voucher type, so a Sales Invoice uses them | One copy of the serial / batch resolution and auto pick | Stock Entry behaviour unchanged |
| D-47 | On a Medium window the item detail and payment open as side sheets on the leading edge (`showRowEditor(leading: true)`) | R4: "side sheets over the selector", so the cart on the trailing side stays visible | One more option on a shared widget |
| D-48 | Tapping a payment mode that holds nothing fills it with the amount still due; the number pad then types over it | Split payments in two taps, as in ERPNext's POS | Beyond the letter of POS-R15 |
| D-49 | Sale lines are checked with the Stock Entry line checks (Material Issue) minus "not a stock item", plus not a sales item, Max Discount, valuation rate, stock and payment; all are reported together. Serial and batch checks run inside Submit and report one problem at a time | One set of line rules for every outgoing document | A serial or batch problem shows alone, after the others are fixed |
| D-50 | A card's previous period covers the same days one unit back: This Month on the 18th against the 1st to 18th of last month (cut to a shorter month), This Week against the same weekdays last week, This Year against the same days last year; Today, Yesterday and a custom range against as many days just before. No change line when the previous figure is 0 | R5 asks for "the previous period of the same length"; a month to date against a whole month would always look down | Not ERPNext's number-card rule, which compares whole periods |
| D-51 | Three indexes added to schema version 1 in place: `sii_invoice_idx`, `sit_invoice_idx`, `sip_invoice_idx` on the invoice's lines, taxes and payments by `sales_invoice_id` | Owner's decision. Without them each invoice scanned whole child tables: 16 to 29 s for the dashboard at 20,000 invoices; with them about 80 ms | Databases created before issue 6 lack them until reinstalled (P-17); R5 §3 named only two indexes |
| D-52 | The links into R6's invoice list were left out at issue 6 | Owner's decision then | **Closed** at issue 7: wired (owner's decision) |
| D-53 | The Taxes card opens Item-wise Sales, which has the Tax column | R5 names no target for Taxes | — |
| D-54 | The dashboard is refreshed by one drift `tableUpdates` stream on the invoice tables and `bin` (`salesTickProvider`), which a `FutureProvider` watches; the queries stay `Future`s | One trigger for twelve queries; the queries stay plain and testable | Any write to those tables re-runs every query, about 80 ms at 20,000 invoices |
| D-55 | Item-wise Sales takes a line's tax from `item_wise_tax_detail` (`json_each`) and puts the invoice's rounding remainder on its last line | ERPNext's Item-wise Sales Register reads the same detail; with the remainder the Tax column adds up to the Taxes card (DSH-B4) | The last line can carry a cent more than its own rate gives |
| D-56 | Sales by Item Group shows the sales of the items directly in each group; its drill-down filter, like ERPNext's Item Group filter, includes subgroups | Bars that included subgroups would count a sale in every ancestor | A group that has both its own items and subgroups with sales shows less on its bar than in the report |
| D-57 | Gross Profit flags a row when a stock item in it was sold (not returned) at no cost; the flag is an extra column, "Check" | `ReportTable` has no row styling; a price-only credit note rightly has no cost (R5 DSH-R4) | One more column Issue 24: the column is "Cost Warning" and explained above the table (D-134). |
| D-58 | Sales Analytics draws the first five rows until the owner taps others; a tapped row toggles, marked with ●. Its chart colours are primary, tertiary, secondary and the primary and tertiary containers | R5 asks for "a line chart of the selected rows" without a default; colours from R5 §5 | Lines in the container colours are pale |
| D-59 | A chart's table alternative lists its data; the group and item tables open Item-wise Sales on a row tap, and the bars' touch area is widened to 48dp | R1 §7.2's 48dp touch target; a 14dp bar is too small to aim at | — |
| D-60 | The phone filter sheet of the stock reports became a shared widget, `ReportFilters`, now used by the stock and the sales reports | The sales reports needed the same sheet | Beyond R5's letter; the stock reports behave as before |
| D-61 | A return is never held: it lives on the return form until Submit, which saves and submits it in one transaction | One fewer state; a return is made with the goods on the counter | No Draft return to come back to |
| D-62 | A partial return refunds the original's additional discount and Actual (fixed) tax charges in proportion to the line amounts returned (a percentage discount is proportional by itself); a full return refunds exactly what was paid | R6 says a return is taxed as the sale was; ERPNext negates the whole charge on any return | A rounding cent can sit on the last partial return |
| D-63 | The refund must equal the amount in full; no change on a refund; payments stored negative | R6 INV-R7; the closing entry nets them | A refund cannot be split with change |
| D-64 | A return comes back in at the original line's `incoming_rate` at the moment of the return | STK-R33; the dashboard's profit is reversed exactly | A later backdated recost of the sale does not follow (marked `ponytail:`) |
| D-65 | A batch line's return takes its quantity from the original's batches in the order they were sold | R6 "the batch is the one sold" without saying which | The owner cannot pick the batch |
| D-66 | In Words keeps Frappe's wording built at issue 5: "Fifty-Four", the Currency's Fraction name as stored ("Cent"); lakh and crore added for `#,##,###.##` (removed by D-138) | ERPNext's own output; R6's examples ("Fifty Four … Cents") differ from it | INV-A2 is checked against Frappe's text |
| D-67 | PDFs embed Roboto from the Flutter SDK; a currency symbol it lacks prints as the currency code | The PDF standard fonts lack ₱ and similar; Google Fonts would need the internet | 340 KB of fonts in the APK |
| D-68 | Raw text is printable ASCII: the currency symbol becomes its code, × becomes x, anything else ?; the barcode is the printer's own Code 128 command | Printers' code pages differ; ASCII prints everywhere | Accented names print with ? |
| D-69 | `roundToFraction` works on the size of the amount, so a return's negative total rounds as the sale's did | A remainder of exactly half rounded the two ways differently | Shared with the register; tested by the POS tests |
| D-70 | The print screen is a full-screen route on the root navigator (`openPrint`), not a URL | The register, Recent Orders and the invoice open it alike, from any destination | It has no deep link |
| D-71 | A draft tapped in the invoice list opens in the register (`/pos?heldOrder=<id>`), through the same Action on New Invoice as Recent Orders' Edit | R6 INV-R2: "A draft opens in the Cash Register instead" | Leaves the Invoices destination |
| D-72 | The list's filters ride in the route's query; a new query starts the list afresh; a session filter (a removable chip) serves the closing entry's link, which also names the submitted statuses | Links from the dashboard and the closing entry land on the right list; opening a record keeps them | — |
| D-73 | Renaming a Print Heading or Terms and Conditions writes the new name into POS Settings, which keeps them by name | As D-30 does for the Default Price List | One extra read on those saves |
| D-74 | Android's Bluetooth or app settings are opened through a small MethodChannel in `MainActivity.kt` | R6's states ask for a link to the system setting; no package for two intents | Native code in the host project |
| D-75 | One Bluetooth connection per print job, closed after | No stale connection to manage | A little slower per receipt (marked `ponytail:`) |
| D-76 | Print Settings asks for Android's Nearby devices permission when it opens, since it lists the paired printers; the saved printer stays a choice while Bluetooth is off | The plugin asks on its first call; saving another setting must not forget the printer | The prompt appears on the first visit |
| D-77 | Every form checks its fields when Save is tapped, in one place: `DiscardGuard.validateAndSave` (used by `FormPage` and the Item form); `RowEditorBody`'s Done checks its sheet's fields and, refused, answers as Save does (D-106). `FormPage.onSave` answers whether it saved | A field showing "Not a number." was ignored and the last valid value saved (bug report #3) | Every `onSave` returns a bool |
| D-78 | Back on a form with unsaved changes asks ("Unsaved changes", Discard Changes). A change is a typed field (`Form.onChanged`) or a row edited in a `ChildTable` (`FormChanged`); a successful save clears it; a submitted document (no Save) never asks | P-10 | A change made only with a switch or dropdown is not counted (marked `ponytail:`) |
| D-79 | A typed or imported number must be below 10^12 (`maxNumber`); Max Discount is 0 to 100 (`maxDiscountOk`); opening stock from the item form needs a Valuation Rate above zero (the silent Allow Zero Valuation Rate is gone, STK-R38) and cannot be negative; an Opening Amount cannot be negative | ERPNext stores amounts as decimal(21,9) and a double loses digits above about 10^15 (bug report #3); Max Discount is a percentage | — |
| D-80 | Country data corrected: one symbol per currency (Egypt E£, Cape Verde Esc; 19 empty symbols filled), Wikipedia footnote marks removed from three fractions, and every country whose CLDR language writes 1.234,5 set to `#.###,##` (84 by CLDR likely language, plus Paraguay, Chad, Comoros and Haiti, whose language of commerce is Spanish or French; Mauritius, Namibia, Seychelles and Rwanda kept, as English is official there) | Bug report #7; Frappe's file carries these errors | Only new setups; an existing store edits Setup › Currency or System Settings |
| D-81 | Checkout keeps Complete Order below the scrolling part, caps the payment panel at 560dp and hides the cart's number pad while paying | Bug report #1: the button sat under the tab bar on phones; the keys stretched on tablets | — |
| D-82 | The Item form keeps all five tabs built (`_KeptAlive`, now `FormTab` in `form_kit.dart`, D-104), and its tab row starts at the leading edge on phones | Save must check the fields of every tab; more tabs fit | All tabs stay in memory |
| D-83 | Number Format and Date Format of every country re-derived from ICU (Node 24, CLDR 48) for the country's likely language: separators mapped onto the eight Number Format options (`# ###,##` and `#'###.##` added, both ERPNext options), date order and separator onto the six Date Format options. Where ICU has no data for that language in that country, or only the root default `y-MM-dd`, the first of en, fr, es, pt, ar that has it is used; Ghana and Eritrea take English, Lithuanian `y-MM-dd` is kept, `nb` is accepted for Norway. Formats without decimals (`#,###`, `#.###`) and D-80's four English-official countries' numbers are left as they were. The 12 currency codes Frappe left unnamed get their ISO 4217 names. Supersedes D-80's number formats | Bug report 2 #3: Russia showed 1.234.567,89, Japan dd-mm-yyyy; the wizard's currency list showed "EUR ·" | Only new setups. The one-off script is not kept in the repository |
| D-84 | Checkout's number pad opens in a modal bottom sheet when a payment mode's card is tapped (amount, pad, OK), on every window size; the panel itself is the mode cards, totals and Complete Order | Bug report 2 #1: on a 360dp phone the pad sat below the fold behind the pinned Complete Order. Cash is pre-filled, so most sales need no pad (owner's choice) | One more tap for a split payment |
| D-85 | The order summary keeps Print Receipt and New Order below its scrolling part, as Checkout does (D-81) | Bug report 2 #2: at text size 1.3 they sat under the tab bar | — |
| D-86 | `NumberPad` reads `formatsProvider` and labels its decimal key with the Number Format's mark (`decimalMarkOf`); it still sends `.`. Superseded by D-138: the key is a plain `.` and `NumberPad` is a `StatelessWidget` | Bug report 2 #3: `.` on the pad where the app shows `,` | The pad depends on Riverpod |
| D-87 | `parseNumber` refuses a `.` or `,` that is neither the format's group nor decimal separator (`1.234` in `# ###,##`) | Found by the issue 9 spec review: it was read as 1.234 without a word | — |
| D-88 | Small display fixes: `NumberField.check` shows a range error under the field (Max Discount), so `validateAndSave` stops Save; the Item list puts the stock quantity in the subtitle; the opening form labels each amount by its mode name; the compact cart bar shows Total Quantity (ERPNext POS) instead of a line count | Bug report 2 #4 and #6 | `cartLines` message removed |
| D-89 | Not changed: the currency symbol side stays ERPNext's per-Currency switch (Setup › Currency; superseded by D-138: always left, switch removed); the bottom bar label "Dashboard" may wrap at text size 1.3 (Flutter caps nav labels there) | Owner's decisions on bug report 2 #3 and #6 | Spain shows € 9,99 until the owner flips the switch |
| D-90 | The POS Opening Entry is a centred card in the page's scroll on every window size; the Compact `AlertDialog` (issue 5 review, R4 §5) is gone and plan 03 "Opening dialog" says so | Bug report 3 #2: at text size 1.3 on a 360dp phone the dialog left a small inner scroll box, hiding Credit Card and Wire Transfer (owner's choice) | The phone's opening no longer looks like a dialog |
| D-91 | Chart value axes end on round steps: `axisStep(lo, hi)` picks 1, 2 or 5 × 10ⁿ for about four intervals; `LinesChart` and `BarsChart` set `minY`/`maxY` to multiples of it (negatives included) and pass it as the grid and label interval; reserved label sizes follow the text scale. On an Expanded window without a sales target the goal link takes its own row above Sales Trend | Bug report 3 #3: a 19,98 sale drew above an unlabelled top, bars ran past the last tick, the date was clipped at 2.0, half a row stood empty on the tablet | Up to one step of headroom above the data |
| D-92 | `showProblems` unfocuses before its dialog; Opening Stock's negative check moved to `NumberField.check` | Bug report 3 #4 and #5: the error showed only in the dialog, and closing it reopened the keyboard over the tab bar | Focus returns to the page, not the field |
| D-93 | Small display fixes: the cart panel shows Total Quantity (also on a phone's open cart); cart and summary line amounts use `bodyMedium`, as the totals; the selected payment mode shows a radio icon and `ListTile.selected` (WCAG 1.4.1); `notANumber` names the decimal mark (Data Import names "."); every field error wraps to three lines (`InputDecorationTheme.errorMaxLines`, found on the emulator); the wizard's currency search ranks code prefixes first; its progress bar is excluded from semantics (the "Step n of 4" text says it) | Bug report 3 #1 and §9.2 | — |
| D-94 | Not changed (confirmed not bugs): the receipt preview's spinner after a double tap (the second tap pressed Print Receipt; `PdfPreview` rasterises); Time Zone is the device's; text reflow and AppBar ellipsis at large text; the Tax list's empty-state Add plus FAB (ERPNext); the wizard's Abbreviation and Item Name defaults (ERPNext, STK-R4); ERPNext labels (C-11) | Bug report 3 #6 and §9.2 | — |
| D-95 | `axisStep` never returns less than 1; `settle` refuses change once non-cash amounts alone cover the amount to pay; Total Quantity moved into `totalsRows`; `ListDetailPane.besideDetail` drops the implied Back of the three list AppBars (`_ItemList`, `MasterList`, `TreeList`) while a record is open beside them | Bug report 4 #1, #2 (owner chose "refuse"), #4, #5 | A chart whose values are all below 4 has steps of 1. Cash and card cannot both be entered once the card covers the sale |
| D-96 | Each `_workspaceRoute` level reads only its own path parameters | Bug report 4 §12.2: Setup lost its scroll position after Back. The `/setup` page under `/setup/stock-settings` was built as `SetupScreen(page: 'stock-settings')`, so on a phone it showed the page, not the workspace, and the workspace's list was unmounted | — |
| D-97 | Not changed (confirmed not bugs): the selling price chip row scrolls sideways; the System Settings preview follows Float and Currency Precision; the item form stays open after Save, its unit read-only with the reason shown; the Paid Amount row's gap; the axis top at a round maximum; no negative bar from a same-day full return | Bug report 4 #3 and §12.2 | — |
| D-98 | The theme sets `ListTileThemeData.leadingAndTrailingTextStyle` to `bodyMedium`: the typography's English geometry (14) merged with `textTheme.bodyMedium` (its colour), the merge `Theme.of` itself does. `ThemeData.textTheme` alone has no sizes, and the geometry alone has no colour; Material 3's ListTile has no default text colour, so a style without one drew the amount almost invisible (found on the emulator). Every list row's trailing text (line amounts, quantities) reads at the totals' size; the per-screen `bodyMedium` of D-93 (cart, order summary) is removed. The invoice detail shows Total Quantity above the INV-R18 totals block (the print is unchanged) | Bug report 5 #1: the invoice detail's line amount was Material 3's `labelSmall` (11) and it had no Total Quantity. Owner chose the theme-wide fix | About 15 lists (stock reports, stock entry, dashboard top lists, batch editor, row numbers) show larger trailing text |
| D-99 | `Formats.parse` reads a blank field as 0, as ERPNext's `flt()` does (`parseNumber` itself still returns null for ""); `NumberField(mandatory: true)` refuses a blank with "This field is mandatory." and adds the `*` (Conversion Factor, Stock Entry Qty, Item Price Rate) | Bug report 5 #2: an emptied Max Discount (%) blocked Save with "Not a number"; every optional number field did the same | A blank Live field (POS dialogs, opening, closing, refunds) applies 0 at once |
| D-100 | The checkout refusal message has an error icon beside it (WCAG 1.4.1); Store Profile's Default Currency shows "code · name" as the wizard does (`SingleField.optionLabel`); Data Import's notes say the dot and YYYY-MM-DD apply "in the file" | Bug report 5 #3 and §15.2 polish (owner's choices) | — |
| D-101 | Not changed (confirmed not bugs): the app bar truncating "Sales Taxes and Charges Template" (Material 3 small app bar); Data Import's segmented button wrapping at 2.0 (nothing cut off); the tablet checkout column (the payment panel's 560dp cap, D-81, is on purpose) | Bug report 5 §15.2 | — |
| D-102 | `ReportTable` measures each column's widest text (header, cells, totals; the longest by characters) at the device text size, between 72dp and a cap (the pinned first column 40% of the table, the others what is left); a row holds two lines of the scaled text, at least 48dp. The checkout refusal moved from the scrolling list to beside Complete Order, in at most a third of the screen. `showRowEditor` opens its phone bottom sheet on the root navigator (the side sheet already was), inside a bottom `SafeArea`; `RowEditorBody` keeps Delete and Done below its scrolling fields. The tablet invoice's `DataTable` is at least the pane's width, its Item column flexing, with no side margin. Polish: Global Defaults' Default Currency reads "code · name"; `formatCurrency` joins symbol and number with U+00A0, which `printable` turns back into a space for ESC/POS; `importNotes` uses U+2011 hyphens; `namingSeriesHelp` reworded | Bug report 6 #1, #2, #3, #6 and §18.2 polish (owner's choices). A row height of `textScaler.scale(48)` was tried first: Android's nonlinear text scaling grows 48 to only about 54 at 2.0, and the emulator showed rows still cut | `ReportTable` measures on every build (marked `ponytail:`). The pinned refusal can take a third of a small screen at 2.0 |
| D-103 | Not changed: Back or a tap outside a row editor closes it without keeping the row (Material's dismiss; owner's choice; no "Unsaved changes" prompt); a submitted return ends on its order summary with New Order for the exchange (INV-R9, ERPNext's POS; owner's choice). Confirmed not bugs: the fraction name in the singular ("Cent", as ERPNext's `money_in_words`), the number pad without a clear key (ERPNext's pad), the Payment Modes chart label cut at 2.0 (the chart's table shows the full name), the Prefix field (it is labelled; Current Value fills once a prefix is chosen) | Bug report 6 #3, #4, #7 | — |
| D-104 | `ReportFilters.field` sizes a filter 200dp in the filter bar and the sheet's full width on Compact (both `_FilterBar`s use it); the phone filter sheet is a `SingleChildScrollView`. `ReportTable` shares the width left over between its scrolling columns. `DateField`'s picker runs under `Localizations.override` with `DefaultMaterialLocalizations` whose `firstDayOfWeekIndex`, `formatCompactDate`, `parseCompactDate` (`parseDate`, strict) and `dateHelpText` follow System Settings. `DiscardGuard.validateAndSave` uses `validateGranularly` and, when the first field in error sits in a `FormTab`, animates its `DefaultTabController` to that tab; `FormTab` (keep-alive plus index) replaces the Item form's `_KeptAlive`. The Value / Quantity `SegmentedButton` shows its selected icon; `ChartCard`'s header is an `OverflowBar`. Stock Entry's Qty row field checks `<= 0`, Stock Reconciliation's `< 0` (`lineQtyNotPositive`); the purpose is a `DropdownMenu` in the `FieldGrid`. `openingHelp` adds "Leave 0 if the drawer starts empty."; Data Import's notes lose `bodySmall` | Bug report 7 #1 to #6 and the owner's decisions. The filter sheet was a `Wrap` of 200dp fields, which shrank the bottom sheet to about half the phone, with no scroll; the date picker used the app's English (US) locale; a `Wrap` header in `ChartCard` broke the tablet's `IntrinsicHeight`, hence `OverflowBar` | A Stock Reconciliation row says "Quantity must be above zero." for a negative count, though 0 is allowed (the Submit message, unchanged) |
| D-105 | Not changed (confirmed not bugs): the filter sheet "running past the bottom" (the UI dump shows Group By ending above the gesture bar) and having no Apply button (filters apply as they change, as ERPNext's); the Register showing the finished sale after another tab (each tab keeps its place; New Order is on screen); Back asking on New Item (P-10); "2,000" in pt-BR (quantities show three decimals); mixed-case toggle labels, the tax preview, unnamed dropdown arrows (ERPNext labels, known) | Bug report 7 #6 | — |
| D-106 | `RowEditorBody`'s Done runs `validateGranularly`; when a field is in error it calls `Scrollable.ensureVisible` on the first one and `showProblems` with `formHasErrors`, the dialog Save shows (`showProblems` also closes the keyboard). Done stays enabled once the caller's pickers are set. Both Value / Quantity `ButtonSegment`s have an icon (`payments_outlined`, `numbers`); the selected one shows the check in its place, so the equal-width segments keep one width. Backups' Number of Backups `DropdownMenu` has `expandedInsets: EdgeInsets.zero`, as every other one. Polish: an 8dp gap between Data Import's two notes; `_axisLabel` passes `SideTitleFitInsideData.fromTitleMeta(meta, distanceFromEdge: 0)`, so the end labels stay inside the chart; Stock Entry's row shows "Qty as per Stock UOM" only while Qty is above 0 | Bug report 8 #1 to #4 and the owner's choices. A refused Done added nothing to the screen: the error was already under the field (`AutovalidateMode.onUserInteraction`). The check icon on the selected segment only made "✓ Quantity" wider than "✓ Value", so `ChartCard`'s `OverflowBar` moved the toggle under the title for Quantity only. Greying Done out was the other option: Flutter's `Form` cannot test untouched fields without showing their errors | A typed non-number keeps the last good Qty's stock quantity on the line (marked `ponytail:`) |
| D-107 | Not changed (confirmed not bugs): Stock Entry names wrapping at text size 2.0 (text reflow, D-94); First Day of the Week's menu putting Sunday below its fold (the menu scrolls); the wizard's first item selling at 0 with no stock (no price or stock was entered; ERPNext does the same); the date picker header in English (D-104, the app is English only). Not reproducible: a first Done tap only closing the keyboard (an Android touch outside a field does not unfocus it) | Bug report 8 #4, §24.2 | — |
| D-108 | `_FilterBar`'s Voucher # and Serial No `TextFormField`s call `onChanged` per keystroke (were `onFieldSubmitted`); `StockFilters.serialNo` (text, `LIKE '%…%'`) replaces the UI's exact lookup to `serialId`, which stays for one serial's own ledger. `_BarcodeEditor`, `_UnitEditor`, `_CostEditor` and `_ValueEditor` pass `onDone` whenever their pickers are set; their typed fields are `TextFormField`s with validators (`mandatoryField`, `badBarcodeHelp`, `conversionFactorNotPositive` via `NumberField.check`). `systemDates(formats)` in `date_field.dart` is the `builder` of `DateField`'s picker and both `showDateRangePicker` calls; its `MaterialLocalizations` also override `invalidDateFormatLabel` with `invalidDate`. Backups' `DropdownMenu` became a `ListTile` that goes to `/setup/system-settings` | Bug report 9 #1 to #4 and the owner's choices. The filters applied only on Enter, and Back closing the keyboard does not submit; plan 00 §7.1 already said Done waits for pickers only; Flutter's date input cannot tell a wrong format from an impossible date, so one message names both; the range pickers had been left on the app's English (US) locale at issue 14 | Typing a long voucher number runs one query per keystroke (fine for one store) |
| D-109 | Not changed (confirmed not bugs): the "Cannot save" dialog covering the message under the field (the Save dialog, D-106); the Stock Ledger filter sheet's last field at its bottom edge (the sheet scrolls); Gross Profit's Item column showing the item code (DSH-R9, ERPNext's `item_code`, as Sales Analytics); the First Day of the Week menu covering the field above (Material `DropdownMenu`); Global Defaults and POS Settings toggles without help text (ERPNext labels, C-11); the tablet New Item keyboard after Back (the known form shift, issue 9 #5; not reproduced) | Bug report 9 #5, §27.2 #5 | The Top Items toggle near the card's edge at 1.15 was not checked on the emulator at this issue |
| D-110 | `systemDates` wraps the date pickers in a `Theme` whose `inputDecorationTheme.errorMaxLines` is 1, and `invalidDate` is "Invalid date." (no format; the field's hint shows it). `dbTickProvider` (`providers.dart`) is a `StreamProvider` of drift's `tableUpdates()` on any table; `ReportPage` and Quick Stock Balance `ref.listen` to it and run their query again; `SalesReportPage` listens to `salesTickProvider` and keeps the chosen rows. `FormPage.status` draws a `StatusChip` above the sections; the four callers moved it out of `actions`. `DiscardGuard` and `RowEditorBody` (now stateful) switch their `Form` to `AutovalidateMode.always` when a Save or Done is refused. `FieldKind.info` is a disabled `TextFormField`; `GlobalDefaultsPage` passes `lockReason` once a document is submitted | Bug report 10 #1 to #5 and the owner's choices. The range dialog is Flutter's, with a fixed height and two half-width fields, so any second error line overflows it; the reports loaded a one-shot `Future`, reloaded only by a filter change; the app bar gives its actions their width first; a field validated only on Save kept its error until the next Save; `InputDecorator` does not grey its child | `dbTickProvider` reloads an open stock report on every write (marked `ponytail:`). At large text sizes the range dialog's error ends in "…" |
| D-111 | `SalesReportPage`'s `salesTickProvider` listener calls `setState` with a block body. `watchAnySubmitted` is a `customSelect(...).watchSingle()` with `readsFrom` the five document tables, and `submittedProvider` a `StreamProvider.autoDispose` of it; Global Defaults shows no note until its first value. A `FieldKind.info` field passes `lockReason` to say where its value comes from (`setOnStoreProfile`, `fromDeviceSettings`), drawn by the existing `LockNote`. `ItemDetail` lays out Discount (%) and Discount Amount with `FieldGrid` | Bug report 11 #1 to #4 and the owner's choices. An arrow body returned the Future of `_data = _load()`, and `setState` asserts against a Future before it marks the page for rebuild; the one-shot `FutureProvider` was read once per page; the greyed fields of D-110 gave no reason; two `Expanded` fields in one row left each half a phone sheet | A stream emits `AsyncData` directly, so `_when` keeps the open form mounted (no lost edits). Every app write to the five tables is announced to drift; a raw `customStatement` would not be (the SET-A13 test now uses `customInsert` with `updates`). On a pane under 600dp, including the tablet's medium side sheet, the two discount fields always stack |
| D-112 | `CartNotifier.maxDiscountOf` reads `registerItemsProvider` with `ref.container.read`, not `ref.read`. `setPrice` refuses a result with a negative rate or a discount above 100%, besides the item's Max Discount (%); `ItemDetail`'s field checks give the same refusal ("Rate cannot be negative." / `lineRateNegative`), and the number pad picks its snackbar by field (Discount (%) above 100 is the only way the pad, which has no minus key, can go negative) | Bug report 12 #1 and the owner's choice. `registerItemsProvider` watches `cartProvider`, so `ref.read` from the cart ran Riverpod 3's debug `_debugAssertCanDependOn`, which found the cart's own dependent and threw `CircularDependencyError`; every line price change failed silently in debug builds. ERPNext caps an item discount only with Max Discount (%); a rate below zero has no meaning at a till | A read adds no dependency either way; in a release build `ref.read` is `container.read` plus nothing. The cycle (the cart reads a list that watches the cart) remains, without the debug check; carrying `maxDiscount` on `SaleLine` would remove it. A held draft saved with a negative rate before this issue is not re-checked on load or submit |
| D-113 | `AppTheme.light`, `dark`, `hcLight` and `hcDark` are `static final` themes built by one `_from(_Tokens)`. Every `ColorScheme` role is set from the tokens (R12 §4): surface = cell, `surfaceDim` and `surfaceContainerHighest` = grouped background, `surfaceContainer`/`High` = cell 2, `onSurfaceVariant` = label 2, `outline` = label 2 (field borders keep 3:1), `outlineVariant` = separator, `primary` = accent, `primaryContainer` and `secondaryContainer` = the accent tint (selection), `secondary` and `tertiary` = two chart hues with no status meaning, `inversePrimary` = the other appearance's accent (snack bar action), `surfaceTint` transparent. Chosen at issue 20: error, success and warning for dark and both high-contrast sets, the chart hues and the four tints (values in `lib/app.dart`); text on a fill is black in dark (white on #5E9CFF is 2.9:1). Widget themes are explicit: scaffold, navigation bar and rail (solid, no indicator, accent when selected, label 2 otherwise), cards (elevation 0, a separator border, each variant's own fill), bottom sheet and dialog (cell 2, no tint), switch (accent track, no thumb icon), list tile (D-98), divider. `StatusColors` (`ThemeExtension`) carries success, warning and their tints. A hairline `Divider` sits above the compact `NavigationBar` | R12 Q4, Q7, Q22, Q24, Q28, Q29; Hard Audit findings 1 and 8. No seed means no generated tint; one role map keeps both appearances and both contrast levels in step | Chart series still use the accent and pale tints (P-22) |
| D-114 | System Settings › Accessibility › **Increase Contrast** (`increase_contrast`, default off; `SingleField.help` shows its sentence under the switch). `App` reads it with the language and gives `MaterialApp` the high-contrast pair as `theme` and `darkTheme`; `highContrastTheme` and `highContrastDarkTheme` are set too | R12 Q4. Flutter's high-contrast flag is iOS-only, so Android's setting never reaches the app | Changes apply on Save; there is no system-wide link |
| D-115 | Hard Audit findings 2 and 3: `_NumberCard` writes the sign ("+", "−") before the percentage, wraps the row in `Semantics(label: changeUp/changeDown, excludeSemantics: true)` and colours up with success, down with error; `_StockText` (`item_selector.dart`) shows "Out of Stock" (error colour) or "{qty} in Stock". The 14sp floor (Q25): `LockNote`, the Naming Series help and example, the item tax help texts and the two lines above move from `bodySmall`/`labelMedium` to the body size; chart axis labels, the closing entry's captions, the receipt footer preview and the PDF stay small (captions or print) | `accessibility.md` and `color.md` › Inclusive color: never colour alone; Q25 | A card's change is read inside the card button's label |
| D-116 | `largeText(context)` is `textScalerOf(context).scale(14) >= 21` (text scale 1.5 and up, measured because Android scales text nonlinearly). With it: `TotalRow` puts the label above the value; Dashboard cards are 1 per row on Compact and 2 on Medium; the Register shows the list on Compact. The Register grid takes as many 170dp cells as its pane holds (255dp at large text), at most 3 on Medium, and falls back to the list when fewer than two fit; the list's stock line sits under the code. `NavigationRailLabelType.all` at every tablet width | R12 Q10, Q25. R4 §5 asked 2 to 3 columns on Medium and 4 or more on Expanded; with 14sp stock text a 95dp cell beside the cart overflowed (seen in a widget test), so the pane decides | A 600 to 700dp window and an 840dp window show fewer cards than R4 §5 says |
| D-117 | Icons are Material Rounded and filled (`Icons.x_rounded`) everywhere; Back is `Icons.arrow_back_ios_new_rounded` through `ActionIconThemeData.backButtonIconBuilder` (the Checkout panel uses `BackButton` so it follows the theme); More menus use `Icons.more_horiz_rounded`. `AdaptiveShell` gives each destination one glyph and no `selectedIcon`; colour and the label mark the selection (D-113) | R12 Q16; Hard Audit findings 13 and 20 (`tab-bars.md`: "Prefer filled symbols") | Material Rounded is not SF Symbols (licensed for Apple platforms only) |
| D-118 | `LargeTitleScaffold` (`lib/core/widgets/large_title_scaffold.dart`): a `CustomScrollView` whose first sliver is `SliverAppBar.large` (a pinned standard `SliverAppBar` when `largeText`), then the screen's slivers; `automaticallyImplyLeading` is `!ListDetailPane.besideDetail` (D-95). Used by Invoices, Stock, Dashboard, Setup, `MasterList`, the Item list and `TreeList`; the Register, forms and details keep a standard `AppBar`. The screens hand over slivers, not a box body: inside a `NestedScrollView` a pinned bar hides the top of a box body once collapsed. A search bar and filter chips sit in a `SliverToBoxAdapter`, so they scroll away with the rows, as a search field under an iOS large title does. Add is an `IconButton(Icons.add_rounded)` in the toolbar with the tooltip "Add {Thing}" (`addThing`); empty states keep their Add button | R12 Q11, Q12; Hard Audit findings 9 and 14 (`toolbars.md`). At text 1.3 (Android's step below 1.5) a two-line title such as "Sales Taxes and Charges Template" fits the expanded bar (seen on the phone); at 1.5 and up the expanded title, which has a fixed height, would be cut | At large text the title is one line with an ellipsis, as before |
| D-119 | `confirm(…, destructive: true)` (`form_kit.dart`): Compact, a modal bottom sheet on the root navigator (drag handle, safe area) with the title and body centred, a red action row and a Cancel row; wider windows, an `AlertDialog` whose action is a `TextButton` in the error colour beside a focused Cancel. Dismissing (swipe, tap outside, Back) is Cancel. Callers passing it: `deleteAndLeave` and every other Delete, `DiscardGuard` (Discard Changes), Void on the invoice, Restore, Cancel Last Closing, Stock Entry and Stock Reconciliation Cancel (`_act(…, destructive: true)`). Post and Submit keep the `FilledButton`. `PosScreen._replaceCart` keeps its three-button dialog with Discard Changes in red | R12 Q13; Hard Audit finding 6 (`buttons.md` › Role, `alerts.md` › Mobile) | R1 §6.1's "Submit and Cancel ask for confirmation in an `AlertDialog`" now holds only on wider windows (plans stay history, Q8) |
| D-120 | Field errors are shown in the form (Q9): `DiscardGuard.validateAndSave` and `RowEditorBody`'s Done keep `AutovalidateMode.always` after a refusal, count the fields in error into a banner above the form ("Fix {n} fields to save.", `fixFieldsToSave`, on the error tint, a TalkBack live region), recount on every change until 0, open the `FormTab` of the first and scroll it into view in its own list. `attempt` and `showProblems` ("Cannot save") remain for `RefusedException`, `RefusedAll` and unexpected errors. `formHasErrors` is deleted | R12 Q9; Hard Audit finding 7 (`feedback.md`, `alerts.md`, `entering-data.md`). Supersedes the field-error half of bug reports 8 #1 and 10 #4 (D-106, D-110) on purpose | The keyboard stays open after a refused Save |
| D-121 | `FormPage` drops Delete from its app bar; with `onDelete` it needs `thing` (the record type) and ends with `DeleteRow`: a red, centred "Delete {Thing}" row (`deleteThing`) in its own section, whose `onDelete` confirms. The Item form ends its Details tab with "Delete Item". `GroupedSection` is an optional header (`titleSmall`, label 2, a semantics header) over rounded cells on the grouped background (`surfaceDim`) with inset separators; `groupedChildren` turns a form's children into sections, each `SectionHeading` starting one, so every `FormPage`, `SinglesForm` and Item tab is grouped with no caller change. The Setup and Stock workspaces are grouped sections of rows with a chevron; data lists (items, invoices, reports, cart) stay plain | R12 Q14, Q15, Q29; Hard Audit findings 10 and 14 (`toolbars.md`, `lists-and-tables.md`) | A section's fields share one cell, so fields have no separators between them, and a switch row is inset twice |
| D-122 | Plain words are display only (R12 Q17, Q18). `app_en.arb` keys stay; 219 values were rewritten to the glossary (section 2.4) and to Title Case for labels, sentence case for messages (Q5). Stored values never change: each one a person sees goes through a `switch` from the stored English value to a message, an unknown value showing as stored: `statusLabel` (`status_chip.dart`), `paymentTypeLabel`, `costingMethodLabel`, `pickBasisLabel`, `roundingLabel`, `discountOnLabel`, `printFormatLabel`, `docTypeLabel` (`stored_labels.dart`), `chargeTypeText` (`tax_template_pages.dart`), `purposeText` (Stock Movement) and `_purposeText` (Stock Count). Dropdowns keep the stored value and show the label (`SingleField.optionLabel`; `NamedMasterForm.choice` now carries a value → label map). `test/l10n/wording_test.dart` fails if a message holds a replaced ERPNext name or a short label is not Title Case | R12 Q5, Q6, Q17, Q18; Hard Audit findings 16 and 17. R1 §3.1 ("same words") and §3.5 are superseded for display; the plans stay as history (Q8). No migration, so old backups stay valid | Keys such as `warehouse` now hold "Location"; a reader must check the value. Record names seeded by the wizard ("All Item Groups", "Stores", "Standard Selling") are data and show as stored Issue 24 amends one point, by the owner's decision on P-23: the four seeded record names are renamed once, by the schema version 2 step (D-135); option values and number prefixes still never change. |
| D-123 | CSV in the app's words (Q19, Q20). `Col` (`data_import.dart`) names the template columns Category, Default Unit, Unit Cost, Item Tax Rate and Unit; the Stock Count upload uses Item Code, Location, Quantity, Unit Cost; the Serial Numbers / Batches upload Serial Number, Batch, Qty. `pickCsv(context)` refuses a file whose header has an old ERPNext name (`usesOldHeaders`: Item Group, Default Unit of Measure, Valuation Rate, Item Tax Template, UOM, Warehouse, Serial No, Batch No; case, spacing and `*` ignored) with "This file uses the old column names. Download the new template." and returns nothing, so no upload is half read | R12 Q19, Q20; one gate for all three uploads (standards review) | A file exported before issue 22 must be re-made from the new template |
| D-124 | Error copy (Hard Audit finding 15): `unexpectedError` has no placeholder; `attempt` passes the raw error to `showProblems(…, detail:)`, which folds it under an `ExpansionTile` "Details" (`SelectableText`). Screens that show a load error in place show the plain message only. `MasterList`'s empty state is `emptyThing` "No {Thing} has been added yet." over "Add {Thing}"; the Item list uses the same message | `writing.md` › "Write clear error messages." | A load error on a screen no longer shows its raw text |
| D-125 | Undo after swipe-remove (Hard Audit finding 12; SKILL.md Lens 4 "Undo covers the rest"). `CartPanel`'s `Dismissible.onDismissed` removes the line and shows a SnackBar "Removed {item}" with Undo at the default duration (`accessibility.md` › "Minimize use of time-boxed interface elements"); Undo calls `CartNotifier.restore(sale, line, index)`, which puts the same line back at its index unless the cart has moved on to another sale (a sale completed or a held order loaded meanwhile). Remove in the line detail and on the tablet pad stays the gesture's alternative. |
| D-126 | Haptics (finding 22; `playing-haptics.md` › "Use system-provided haptic patterns according to their documented meanings", and use them sparingly). Three only: `HapticFeedback.selectionClick()` when `ItemSelector._add` succeeds, `heavyImpact()` in `PosScreen._paid` (sale complete), `vibrate()` in `attempt()`'s two refusal branches. The emulator cannot show them; they are platform-channel calls, no-ops in tests. |
| D-127 | Reduced motion (finding 18; `accessibility.md` › Cognitive: "Replacing transitions in x-, y-, and z-axes with fades"). `AppTheme` sets a `PageTransitionsTheme` whose Android builder (`_MotionAwareTransitions`) returns a plain `FadeTransition` when `MediaQuery.disableAnimationsOf` is true and otherwise delegates to Flutter's Android default, `PredictiveBackPageTransitionsBuilder` (its durations and delegated transition too). Under the same setting the tablet side sheet of `showRowEditor` fades instead of sliding, and its phone bottom sheet appears without sliding up (`sheetAnimationStyle: AnimationStyle.noAnimation`). `NoTransitionPage` in `router.dart` is unchanged. |
| D-128 | Tabular figures (finding 23): one helper, `tabular([style])` in `core/widgets/figures.dart`, used by `TotalRow`, the cart's line amounts, `_CartBar`, the chart tables and `ReportTable`'s number columns (which also measure their width in it). Roboto's default digits are already near-tabular; the feature makes it explicit. |
| D-129 | Medium detent on the phone (finding 21; `sheets.md` › Mobile). `showRowEditor(detent: true)` puts a `_DetentSheet` in the bottom sheet: a `DraggableScrollableSheet` (0.5 to 1.0, snapping; `shouldCloseOnMinExtent: false`, so half height is a detent, not a dismissal) whose controller reaches the editor through `PrimaryScrollController`, under its own grabber, which drags between the two heights and switches on a tap ("Expand" / "Collapse" for TalkBack; `sheets.md`: "drag the grabber … tap it to cycle through the detents"), in place of the modal sheet's handle, which only drags down; only the Register's item detail (`PosScreen._openLine`) asks for it. Other row editors keep the full-height sheet. |
| D-130 | Chart text alternative in place (finding 19; `modality.md` › "Present content modally only when there's a clear benefit"). `ChartCard` is stateful: the title on its own line, then an `OverflowBar` with a "Show as Table" / "Show as Chart" button and the card's action (Value / Quantity), which stack at text size 2.0 (bug report 7 #6). The table is a column of `ListTile`s in the card with the same rows and `onRowTap`; the old dialog is gone. A card with no data shows no toggle. |
| D-131 | Dashboard trim (finding 8, Q23). Four figures on top: Net Sales, Invoices, Average Sale, Gross Profit. Items Sold, Taxes, Refunds and Stock Value (with its Low Stock button) sit under an `ExpansionTile` "More" in the same grid columns; when stock is low its closed row reads "Low Stock: n", so the alert does not hide. Checked against plan 04: DSH-R3 (each card against the previous period), DSH-R4 (every figure) and DSH-B5 (every card opens its explanation) still hold; nothing removed. |
| D-132 | The Apple Design Overhaul's 30 decisions (R12 `00` §3), as built: Q1 Apple structure on restyled Material widgets; Q2 Roboto; Q3 Material type scale, 17 pt default an accepted gap (C-12); Q4 high-contrast themes and the Increase Contrast switch (D-114); Q5 Title Case labels, sentence-case messages; Q6, Q17 to Q20 plain words on screens, receipts and CSV, stored values unchanged and shown through label maps, old CSV headers refused (D-122, D-123); Q7 no blur; Q8 this document and plan 00 §7 (both copies) updated, plans 01 to 05 kept as history; Q9 inline validation with a banner (D-120); Q10 rail labels at every width; Q11 large titles on Invoices, Stock, Dashboard, Setup and master lists; Q12 "+" in the toolbar (D-118); Q13 action sheet on phones, red dialog action on tablets (D-119); Q14 red "Delete {Thing}" row; Q15 grouped inset sections (D-121); Q16 Material Rounded filled icons, chevron Back, horizontal ellipsis (D-117); Q21 general retail; Q22, Q24 blue accent #1A5FD0 / #5E9CFF; Q23 no signature element, a quiet utility; Q25 14sp floor, layouts adapt at text scale 1.5 (D-116); Q26 undo, haptics, reduced motion, tabular figures, detent, chart table, dashboard trim (D-125 to D-131); Q27 four sessions by lens; Q28 neutral greys; Q29 bars, lists and switches restyled; Q30 test matrix and a tester brief every session. |
| D-133 | P-21: a locked (disabled) field reads in label 2 (#636366 light, #98989F dark; 5.99:1 and 5.94:1 on a cell), not Material's 38% of the text colour (about 2.7:1). In `AppTheme`: `inputDecorationTheme` gives the label, floating label, helper and hint a `WidgetStateTextStyle` that is label 2 when disabled and empty otherwise; `disabledBorder` is the separator; `dropdownMenuTheme.disabledColor` is label 2 (a `DropdownMenu` passes it to its field's text); `ThemeData.disabledColor` is label 2 (a locked switch row's `ListTile` text). A `TextField`'s disabled text has no theme, so the two that show values when locked set `style`: `LiveNumberField` and `SinglesForm`'s `FieldKind.info` | Bug report 12 #2 (grace): greyed fields very faint; owner's decision: label 2 in all themes | A locked field still reads as locked (grey, not black; the thin separator border; the lock note under it) but meets 4.5:1. `DateField` needed nothing: its value is a plain `Text` child |
| D-134 | P-21: Gross Profit's flag column reads "Cost Warning" (the `check` key stays, D-122). When a row has the warning, a line above the table and in the export's preamble says "Rows with a cost warning have no buying rate or unit cost, so their gross profit is too high." | Bug report 12 #3 (lucia): a header with no explanation; owner's decision | The column stays (D-57); the line only shows when it applies |
| D-135 | P-23: the wizard seeds "All Locations" with "Main Store", "All Categories" and the price list "Standard Prices" (`seed.dart`; the `StockSettings` and `SellingSettings` fallbacks follow). **Schema version 2** changes no table: `onUpgrade` (`from < 2`) renames "All Warehouses", "Stores", "All Item Groups" and "Standard Selling" where a record still has that name and no record has the new one, and moves `default_warehouse` and `selling_price_list` with them, as `saveWarehouse` and `savePriceList` do on a rename | Owner's decision: new names, and rename existing stores (amends D-122 for these four names) | A store the owner renamed, or one with a record already called by the new name, is left alone. A restored version 1 backup is renamed when the database reopens (SET-R18 already accepts older versions). Only `singles` holds these names as text; every table refers by id |
| D-136 | P-23: `ReportTable.exportAsShown` lists the columns whose export is the shown text (`cell`), not the raw value; `reportCsv(table)` builds the export. The stock reports pass their document type, In or Out and status columns | Owner's decision: the app's words in exported cells; numbers and dates stay raw so the CSV still adds up | Amends D-31's raw export. Row taps still read the raw value (`_openVoucher`). The sales reports hold no stored option values |
| D-137 | P-22: charts draw from `StatusColors.chart`, five hues in fixed order: teal, violet, olive, magenta, cyan (light #00897B, #6A4CE2, #857C00, #C93C7E, #0083A8; dark #26A69A, #9887EF, #A39A1C, #E2649C, #38A8CF). No accent blue, no status green, orange or red. The dataviz skill's validator passes both lists (lightness band, chroma floor, adjacent colour-blind and normal-vision separation, 3:1 on the card). The high-contrast themes share the card colours, so they share the lists. The Dashboard's four charts take slots 0 to 3 (Sales Trend, Sales by Category, Top Items, Payment Methods). In Sales Analytics a picked row keeps its slot; a new pick takes the lowest free one. `secondary` and `tertiary` are neutral (label 2), as nothing reads them | Blue meant actions and the 4th and 5th analytics lines were pale tints (issue 20) | A gold first chosen sat near the warning orange (spec review) and became olive. Four charts get four colours, where the plan put Payment Methods on slot 0 like Sales Trend; magenta and the error red are about 30° apart, accepted |
| D-138 | The app supports the Philippines (PHP) and the United States (USD) only. `assets/country_info.json` keeps their two entries; the currency follows the country (no currency picker; wizard Region is a two-entry `DropdownMenu`, the device's country preselected when it is PH or US, else US; Store Profile's Default Currency is read-only and follows a changed Country before Save; an unchanged Country keeps the stored currency, so a store from before D-138 that chose its currency apart from its Country keeps it). Formats are locked: `#,###.##` with the symbol on the left, `mm/dd/yyyy`, `h:mm a`, weeks from Sunday, Currency Precision 2. `SystemSettings.firstDayOfWeek` and `currencyPrecision` return constants; the number, date and time format getters and System Settings' `country` are gone; `format.dart` takes no format argument; `decimalMarkOf`, `symbolOnRight` and the lakh/crore path are deleted. The Currency page keeps only Smallest Currency Fraction Value. Store Profile's Country locks with the currency (SET-R2). No migration: keys an older store saved are ignored and `currency.symbol_on_right` stays unused until the next schema bump. Supersedes D-15, D-16, D-86, D-89; amends D-66, D-83 | The owner's decision (grilled, 14 questions, `.claude/Multi-Country-Currency-Removal-Plan/`): fewer settings and locale paths, and P-19 gone | A store elsewhere cannot use the app; old stores in another country show a blank Country and keep their stored currency |

---

## 6. Software design

### 6.1 Entry point and app: `lib/main.dart`, `lib/app.dart`

- `main()` runs `App` inside a `ProviderScope`.
- `App` is a `ConsumerWidget` that builds `MaterialApp.router` with the router from `routerProvider`, the themes (the high-contrast pair when System Settings' Increase Contrast is on, D-114), and the localisation delegates. The task-switcher title is the `appTitle` message. The locale follows System Settings' Language once it is read.
- `AppTheme.light`, `dark`, `hcLight` and `hcDark` build `ThemeData` from explicit colour tokens, every `ColorScheme` role set, plus a `StatusColors` extension and explicit widget themes (D-113). Form fields are outlined through `inputDecorationTheme`; a list row's leading and trailing text is at `bodyMedium` size through `listTileTheme` (D-98). The device setting chooses light or dark.

### 6.2 Database: `lib/core/db/app_database.dart`

```dart
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]);   // default: driftDatabase(name: 'rx_merchant')
  int get schemaVersion => 2;
  MigrationStrategy get migration;          // onUpgrade: from < 2 renames the seeded records (D-135);
                                            // beforeOpen: PRAGMA foreign_keys = ON
}
```

- Includes the four `.drift` files and the `Batches` Dart table.
- Tests pass `NativeDatabase.memory()` as the executor.
- `drift_dev` generates `app_database.g.dart`: one table class, one row class and one companion class per table.

### 6.3 Settings access: `lib/core/db/singles.dart`

```dart
extension SinglesAccess on AppDatabase {
  Future<Map<String, String>> readSingle(String doctype);
  Stream<Map<String, String>> watchSingle(String doctype);
  Future<void> writeSingle(String doctype, Map<String, Object?> values);
}
```

- `readSingle` returns the stored fields of one settings page. Keys that were never set, or were cleared, are absent.
- `watchSingle` emits the same map again whenever the `singles` table changes.
- `writeSingle` upserts each entry in one batch. A `bool` is stored as `'1'` or `'0'`. `null` clears the key, so its default applies again. Any other value is stored as its text.

Seven classes give typed access with defaults: `StoreProfile`, `SystemSettings`, `GlobalDefaults`, `SellingSettings`, `PosSettings`, `StockSettings`, `PrintSettings`. Each wraps the map, names its doctype in a `doctype` constant, and has one getter per key. A missing key returns the default, so adding a setting needs no schema change. The keys and defaults are listed in section 7.6.

Two defaults are derived rather than fixed:

- `StoreProfile.abbr` defaults to the initials of the store name, also when the stored value is blank.
- `PrintSettings.rawCharsPerLine` defaults to 48 for 80mm paper and 32 for 58mm paper; `rawPaperMm` gives the width as 58 or 80.

`PosSettings.selectPrintHeading` and `tcName` read a blank value (the form's "None") as null.

`SystemSettings.firstDayOfWeek` is always `Sunday` and `currencyPrecision` always 2 (D-138); stored `first_day_of_week` and `currency_precision` keys are ignored.

### 6.4 Providers: `lib/core/db/providers.dart`

| Provider | Type | Behaviour |
|---|---|---|
| `appDatabaseProvider` | `Provider<AppDatabase>` | Creates the one database and closes it on dispose. Tests override it. |
| `systemSettingsProvider` | `StreamProvider<SystemSettings>` | System Settings, emitted again on every change. |
| `singleProvider(doctype)` | `StreamProvider.family<Map<String, String>, String>` | The stored fields of one settings page. |
| `storeCurrencyProvider` | `StreamProvider<CurrencyData?>` | The Currency record of the store's Default Currency. |
| `formatsProvider` | `Provider<Formats>` | The display formats in force (section 6.6); defaults while settings load. |
| `dbTickProvider` | `StreamProvider<Set<TableUpdate>>` | Emits after every write to the database; the stock reports reload on it (D-110). |

A restore invalidates `appDatabaseProvider`, which closes the old connection and opens the restored file; every provider that reads the database follows.

### 6.5 Rounding: `lib/core/numbers/flt.dart`

```dart
enum RoundingMethod { bankers, commercial }       // fromSetting(String) converts the stored text
double flt(num value, int precision, [RoundingMethod method = RoundingMethod.bankers]);
```

A decimal such as 2.345 is stored in binary as 2.34499999999999997. Plain rounding would send it down under both methods. `flt` compares against the midpoint with a tolerance of one unit of binary float error, which is the approach of ERPNext's own `flt`.

1. `scaled = |value| × 10^precision`
2. `tolerance = scaled × 2⁻⁵²`
3. **Commercial:** round `scaled + tolerance` to the nearest whole number.
4. **Banker's:** if `scaled` is within `tolerance` of a midpoint, take the even neighbour; otherwise round to the nearest whole number.
5. Restore the sign and divide by `10^precision`.

Rounding works on the absolute value, so a negative amount mirrors the positive one: `flt(-2.345, 2)` is -2.34 under Banker's and -2.35 under Commercial. An unknown method text falls back to Banker's.

### 6.6 Formatting: `lib/core/numbers/format.dart`

```dart
String formatNumber(num value, int precision);
String formatCurrency(num value, {required int precision, String? symbol, bool hideSymbol = false});
double? parseNumber(String text);
String formatDate(DateTime d);          // mm/dd/yyyy
DateTime? parseDate(String text);
String formatTime(DateTime d);          // h:mm a
String toStorage(DateTime d);
```

The formats are fixed to the Philippines and United States norms (D-138). `formatNumber` groups thousands with commas and shows `precision` decimals after a point: 1234567.891 at precision 2 is `1,234,567.89`. A negative value keeps its sign, except that a value which displays as zero shows no sign.

`formatCurrency` puts the symbol on the left with one no-break space (U+00A0, so a line never breaks between them; D-102): `₱ 12,345.67`. The sign stays on the number: `$ -5.00`. With `hideSymbol`, or no symbol, it returns the number alone.

`parseNumber(text)` reads a typed number: commas are dropped and the point is the decimal mark. Groups after the first must have three digits, so a comma typed as a decimal mark is refused rather than misread: `1,5` is null, `1,234.5` is 1234.5; a second point (`1.234.5`) is refused. Non-finite text and values of 10^12 or more are null.

`Formats` (`lib/core/numbers/formats.dart`) bundles System Settings, Global Defaults and the store Currency, and offers `number`, `money`, `date`, `time`, `parse` and `rounding`. `parse` reads a blank field as 0, as ERPNext's `flt()` does (D-99). Every Setup screen formats through `formatsProvider`.

`moneyInWords(amount, code, fraction, precision)` (`lib/core/numbers/in_words.dart`) writes an amount as Frappe's `money_in_words` does: the currency code, the whole part in title-cased English words with "And" after hundreds and commas between thousands groups, then "and" with the fraction in words and the currency's Fraction name, then "only.": `PHP Seven Hundred And Fifty-Four and Ninety Centavo only.`; a zero whole part gives the fraction alone.

`formatDate` and `parseDate` use `MM/dd/yyyy`, `formatTime` uses `h:mm a` (`3:45 PM`), all with the `en_US` locale (D-7). `toStorage` produces the text stored in date-time columns, `yyyy-MM-dd HH:mm:ss` in local time, which `DateTime.parse` reads back.

### 6.7 Naming series: `lib/core/naming/naming_series.dart`

```dart
({String key, int digits, String suffix}) parseSeries(String pattern, DateTime postingDate);
extension NamingSeries on AppDatabase {
  Future<String> nextName(String pattern, DateTime postingDate);
}
```

`parseSeries` is a pure function:

1. Split the pattern on `.`.
2. Replace the parts `YYYY`, `YY`, `MM` and `DD` with parts of the posting date. Every other part is literal.
3. Join the parts.
4. The first run of `#` is the counter and its length is the digit count. With no `#`, a five-digit counter goes at the end.
5. `key` is the text before the counter; `suffix` is the text after it.

| Pattern | Posting date | Key | Digits | First name |
|---|---|---|---|---|
| `ACC-SINV-.YYYY.-` | 2026 | `ACC-SINV-2026-` | 5 | `ACC-SINV-2026-00001` |
| `INV12.####` | any | `INV12` | 4 | `INV120001` |
| `INV12####` | any | `INV12` | 4 | `INV120001` |
| `PRE-.MM.-.DD.-` | 2026-03-07 | `PRE-03-07-` | 5 | `PRE-03-07-00001` |
| `A-.###.-X` | any | `A-` | 3 | `A-001-X` |

`nextName` reads the counter stored in `series` under the key (0 when absent), adds one, upserts it, and returns key, padded number and suffix. It runs in its own transaction. Called inside a document's submit transaction it nests in that one, so a failed submit rolls the counter back. A counter that outgrows its digit count grows longer and is never cut: after 99999 comes 100000.

### 6.8 Shared widgets: `lib/core/widgets/`

| Widget | Signature | Behaviour |
|---|---|---|
| `WindowSize` | `WindowSize.of(context)`; `largeText(context)` | Returns `compact`, `medium` or `expanded` from the window width. Never reads the device type or the orientation. `largeText` is true at text scale 1.5 and up (D-116). |
| `StatusColors` | `StatusColors.of(context)` | The theme's success and warning colours and their tints (D-113). |
| `AppSpacing` | `xs` 4, `sm` 8, `md` 16, `lg` 24 | The spacing scale, built from a unit of 4. |
| `AdaptiveShell` | `AdaptiveShell({navigationShell})` | The navigation frame (section 8.1). Tapping the destination already shown returns it to its first screen. |
| `LargeTitleScaffold` | `LargeTitleScaffold({title, slivers, actions, backgroundColor})`; `sliverCentered(child)` | A large title that collapses into the bar as the slivers scroll; a standard pinned bar at large text; no implied Back beside an open record. `sliverCentered` centres an empty, loading or error state in the space left (D-118). |
| `ListDetailPane` | `ListDetailPane({list, detail})`; `ListDetailPane.besideDetail(context)` | Expanded: a 360dp list, a divider, and the detail. Smaller: one pane, the detail when there is one, otherwise the list. `besideDetail` is true inside the list pane while a record is open beside it; list AppBars then drop their implied Back, which would repeat the record's (D-95). |
| `LinkField<T>` | `LinkField({label, value, search, labelOf, onChanged, onCreateNew, mandatory, errorText})` | Opens a search view listing what `search` returns for the typed text, followed by "Create new" when `onCreateNew` is given. A mandatory field ends its label with `*` and has no clear button. An optional field with a value shows a clear button that reports `null`. |
| `showRowEditor<R>` | `showRowEditor(context, builder, {leading, detent})` | Compact: a modal bottom sheet on the root navigator, over the tab bar, that stays above the keyboard and the system navigation bar (D-102); with `detent` it opens at half height and drags to full (D-129). Wider: a 400dp side sheet that slides in from the trailing edge, or from the leading edge with `leading` (D-47); it fades instead under "Remove animations" (D-127). Completes with the value the editor pops. |
| `ChildTable<T>` | `ChildTable({rows, rowBuilder, editorBuilder, readOnly})` | Lists the rows. Tapping one opens it in `showRowEditor`; "Add Row" opens the editor with no row. `readOnly` hides "Add Row"; rows still open. |
| `StatusChip` | `StatusChip(status)`; `statusLabel(l, status)` | Shows the translated status on its status tint, in the label colour (section 8.1). An unknown status shows as is, in the neutral role. `statusLabel` is shared with the invoice list's filter chips. |
| `figures.dart` | `tabular([style])` | The style with tabular figures, for money and quantities (D-128). |, `costingMethodLabel`, `pickBasisLabel`, `roundingLabel`, `discountOnLabel`, `printFormatLabel`, `docTypeLabel` | A stored option value in the app's words; an unknown value as stored (D-122). |
| `ReportTable` | `ReportTable({columns, rows, filters, exportName, totals, cell, onRowTap, emptyText, exportPreamble, exportAsShown})`; `reportCsv(table)` | A filter bar, a table whose rows are built as they scroll into view, a first column that stays put while the others scroll sideways, an optional totals row, and a CSV export action. Values past the last column are carried for `onRowTap` and are neither shown nor exported. `cell` formats a value for display; the export keeps raw values, except the `exportAsShown` columns, which export as shown (D-136), headed by the `exportPreamble` lines (such as the filters, DSH-R11). A column whose values are all numbers is right-aligned (D-31). Each column is as wide as its widest text, and a row holds two lines at the device text size (D-102). |
| `ReportFilters` | `ReportFilters({fields})` | A report's filter fields in place, or on Compact a Filters chip that opens them in `showRowEditor`; `fields` gets a callback that redraws an open sheet (D-60); the sheet scrolls. `ReportFilters.field(context, child)` makes a filter 200dp wide in the bar, the full width in the sheet (D-104). |
| `DateField` | `DateField({label, value, formats, onChanged, withTime, mandatory, enabled})` | A date (or date and time) picked with Material pickers, stored as `YYYY-MM-DD` (or with time), shown as `mm/dd/yyyy`. An optional field can be cleared. The date picker reads typed dates as `mm/dd/yyyy` and starts on Sunday; the time picker is 12-hour whatever the device says (D-138). `systemDates` is that picker's `builder`, also used by the Dashboard's and the Invoices list's date range pickers; a typed date that cannot be read says "Not a valid date. Use {Date Format}." (D-108). |
| `toCsv` | `toCsv(columns, rows, [preamble])` | The preamble lines, a header line, then one line per row. Cells holding a comma or a quote are quoted. |

### 6.9 Setup feature: `lib/features/setup/`

**Data (`data/`).** Query methods are Dart extensions on `AppDatabase`; every write runs in one transaction.

| File | Contents |
|---|---|
| `country_info.dart` | `CountryInfo` (name, code, currency, currency name, symbol, fraction, fraction units, smallest fraction, `toCurrency()`); `loadCountryInfo()` reads the two-country asset with `loadString(cache: false)` (`countryInfoProvider` keeps the list; a bundle-cached load outlived the widget test that started it). |
| `seed.dart` | `completeSetup(language, country, storeName, abbr)`: every SET-R3 record (the currency is the country's) and the settings keys, then `setup_complete`, in one transaction. `defaultNamingSeries` holds the seven default patterns. |
| `setup_queries.dart` | `watchAnySubmitted` (SET-R2, a drift watch), `sessionOpen`; `upsert`, `deleteMaster`; saves for Currency, Mode of Payment, Tax, Price List and both tax templates, each with its rule; `itemTaxTemplateRows`, `salesTaxesTemplateRows`; `saveNamingSeries`, `highestUsedNumber`, `updateSeries`; `addCurrency`. Updates set `modified_at`. |
| `refusal.dart` | `Refusal` codes and `RefusedException`; `RefusedAll` (several refusals reported together, POS-R16); `refuseOnConstraint` turns SQLite UNIQUE / PRIMARY KEY failures (2067, 1555) into `duplicateName` and FOREIGN KEY failures (787) into `referenced`, also when drift wraps them in `DriftRemoteException`. |
| `data_import_db.dart` | `importLookups`, `runImport` (one transaction; returns a log), `exportRows` (template header and one row per record). |
| `backup.dart` | `databasePath`, `backupDirectory`, `listBackups`, `takeBackup` (`VACUUM INTO`, then prune), `checkRestorable`, `restoreDatabase` (the safety backup is skipped when setup was never finished: a fresh install holds nothing to keep; optional `target` and `backupDir` for tests). |

A post-condition guards the rule that spans records: after a Price List save or any master delete, the Default Price List named in Selling Settings exists and is enabled (`Refusal.defaultPriceList`). A Price List save that renames the default list first writes the new name into Selling Settings. A failure rolls the transaction back.

**Logic (`logic/`), pure Dart.**

| Function | Rule |
|---|---|
| `validateTaxRows(rows)` | SET-R9: tax mandatory; no previous-row type in row 1; Reference Row # present and earlier; Actual not included; an included previous-row row needs an included reference. Returns (row, problem) pairs. |
| `tryTaxes(rows, net, qty, precision, method)` | Each row's Amount and running Total, in order, each rounded with `flt`. |
| `effectiveRate(row, itemTemplate)` | SET-R12: the item's override rate, null for Not Applicable. |
| `removeTaxRow(rows, n)` | Removes row n and renumbers later Reference Row #; a reference to the removed row is cleared. |
| `ImportRecordType`, `Col` | The three import templates and their column labels, mandatory columns and keys. |
| `matchHeaders`, `rowsOf` | Header matching ignoring case, spacing and `*`; data rows as column → cell. |
| `validateImport` | SET-R16 checks plus D-25: missing, duplicate, not found, unknown link, bad number, value or date, bad barcode, overlapping price. |
| `validBarcode` (`stock/logic/barcode.dart`) | EAN: 13 digits and a valid check digit; UPC: 12 digits. |

**Interface (`ui/`).**

| File | Screens |
|---|---|
| `wizard_screen.dart` | Language (with **Restore from backup** below the list), Region (a two-entry Country `DropdownMenu`, the device's country preselected when it is the Philippines or the United States, else the United States; the currency shown under it), Store (abbreviation suggested), Done. Compact: one step per screen; wider: a 560dp card. |
| `setup_screen.dart` | `setupPage(slug, id)` and `SetupScreen` (a `ListDetailPane` of `SetupHome` and the page). `SetupHome` lists six groups; pages owned by other plans are shown disabled. |
| `form_kit.dart` | `DiscardGuard` (D-77, D-78; the fields-to-fix banner, D-120), `FormPage` (`thing`, the Delete row, D-121), `RowEditorBody`, `SectionHeading`, `GroupedSection`, `groupedChildren`, `DeleteRow` (D-121), `FieldGrid`, `LockNote`, `MasterList` (large title and toolbar Add, D-118; optional `trailingOf`, used for document status chips), `showProblems` (`detail` under "Details", D-124), `confirm` (`destructive`, D-119), `attempt` (runs a save and shows a refusal, every refusal of a `RefusedAll`, or any other error, numbers and dates in the store's formats), `refusalText`, `lineProblemText`, `lineProblemMessage`. |
| `settings_pages.dart` | `SinglesForm` and its field spec (an info field reads the edited values, so Store Profile's Default Currency follows the Country); Store Profile (Country; Default Currency read-only; Save writes a changed Country's currency, an unchanged Country keeps the stored one), System Settings (Language, Time Zone, Quantity Decimals, Rounding Method, backups, contrast), Global Defaults, Selling Settings, POS Settings (Payment Methods, Configurations, Print Settings; choices of enabled modes, print headings and enabled terms read first); `countryInfoProvider`, `submittedProvider` (a stream, D-111); read-only fields say where their value comes from. |
| `simple_masters.dart` | Currency (code, Smallest Currency Fraction Value, amount preview), `NamedMasterForm`; Mode of Payment, Tax, Price List lists and forms. |
| `tax_template_pages.dart` | Sales Taxes and Charges Template (rows, row editor, Try it), Item Tax Template; `NumberField` (blank reads as 0; `mandatory` refuses a blank and adds `*`). |
| `naming_series_page.dart` | Patterns per document, next-name example, Update Series. |
| `data_pages.dart` | Data Import, Data Export, Backups; `pickBackupCopy` (Android file picker, then a private copy) and `restoreAndReopen` (restore, then reopen the database whatever happened), shared by the Backups page and the wizard. |

### 6.10 Localisation: `lib/l10n/`

`app_en.arb` holds 683 English messages (issue 23; the count below is issue 4's breakdown): the shell and widget labels of issue 1, about 200 Setup labels, 250 Stock labels, 60 Cash Register labels, 45 Dashboard labels and 70 Invoices labels, field names (in the plain words of section 2.4 since issue 22; ERPNext's before), refusal and problem messages. `languageName` holds each language's own name for the language lists. `l10n.yaml` sets `nullable-getter: false`, so `AppLocalizations.of(context)` needs no null check. English is the only locale.

### 6.11 Stock feature: `lib/features/stock/`

**Logic (`logic/`), pure Dart.**

| File | Contents |
|---|---|
| `valuation.dart` | `StockBalance`: `receive`, `issue`, `reset` for FIFO (queue of `[qty, rate]` layers with ERPNext's negative-layer rules: an issue past the queue keeps a negative layer at the last rate, the next receipt settles it), Moving Average (rate held at 9 decimals; with no stock on hand the incoming rate becomes the rate) and serial cost (each unit at its own rate). Values rounded to Currency Precision. |
| `stock_rules.dart` | `stockQty`, `isWhole`, `spreadCosts` (proportional, last row takes the remainder), `validityOverlaps`, `pickPrice` (STK-R10 steps 1-2), `itemTaxTemplateFor` (STK-R13), `batchStatus`, `defaultExpiry`, `autoPick` (FIFO / LIFO / Expiry). |
| `stock_documents.dart` | `EntryLine`, `SbEntry`, `ReconciliationLine`, `StockPurpose`, `LineProblem` (with the sale's `notSalesItem`, `discountAboveMax`, `belowValuationRate`); `checkEntryLines` and `checkReconciliationLines` (mandatory warehouses, groups, fractions, item state, zero rate, serial count and duplicates, entry totals, batch or serial items in a count); `postingSetByHand` (D-32). |
| `variants.dart` | `numericValues`, `combinations`, `variantCode`. |
| `serials.dart` | `serialRange` (`SN-01::10`). |

**Data (`data/`).** Extensions on `AppDatabase`; every write runs in one transaction.

| File | Contents |
|---|---|
| `stock_ledger.dart` | `postLedger` (insert, then replay), `cancelLedger`, `repostChains`, `balanceAt`, `checkNotFrozen`, `syncStockEntryValues`, `rebuildBins`. After a replay, each sale line whose cost changed gets its `incoming_rate` back from its ledger rows (D-44). Replaying a chain (D-33): for each entry in posting order a receipt adds, an issue removes, a reconciliation entry sets the balance to its counted quantity and rate (kept in `qty_after_transaction` and `incoming_rate`); the running quantity, rate, value, value change and outgoing rate are written back only where they changed; a negative balance from the changed posting onward is refused with the item, warehouse, quantity available, quantity needed, date and voucher (never allowed for batch and serial items; no batch may go below zero); the outgoing rate of each transfer line becomes the incoming rate of its target entry (plus its share of additional costs), and the target chain is replayed; `bin` receives the final state (FIFO queue as JSON). |
| `stock_entry_db.dart` | `StockFacts` (item facts, usable warehouses, whole-number units, precisions, `amendedName`, `postingAt`, `refuseFirst`); `StockEntryDb`: `saveStockEntry` (lines, additional costs spread, typed batches and receipt serials created), `submitStockEntry` (name from the default series or the amended name; empty batch / serial lines filled from series or by Auto Fetch; serial and batch checks; one ledger entry per line, side and batch; serial status moved), `cancelStockEntry`, `amendStockEntry`, `deleteStockEntry`, `saveBatch` (expiry rule), `createBatch`, `availableEntries`, `entriesOf`; `insertEntry` and `fillOutwardEntries`, shared with the Sales Invoice (D-46). |
| `stock_reconciliation_db.dart` | `fillCurrent`, `fetchItems`, `saveStockReconciliation`, `submitStockReconciliation`, `cancelStockReconciliation`, `amendStockReconciliation`. |
| `stock_masters.dart` | `saveWarehouse`, `deleteWarehouse` (Default Warehouse rules), `saveItemGroup`, `saveUom`, `saveBrand`, `saveItemAttribute`, `saveSerialNo`, `saveItem` (naming, frozen fields, unit lock, barcodes, child tables, opening stock and price, template propagation), `createVariants`, `saveItemPrice`, `hasLedger`, `priceFor`, `itemTaxTemplateOf`. |
| `stock_lists.dart` | The list queries of the screens: item rows (with stock, price and barcodes), item prices, batches, serial numbers, batch stock, the item strip, the Default Valuation Method lock, `idByName`. |
| `stock_reports.dart` | `StockFilters`; the seven reports; `watchLowStockCount`. Group warehouses and item groups include their subtrees. |

**Interface (`ui/`).**

| File | Screens |
|---|---|
| `stock_screen.dart` | `stockPage(slug, id, query)`, `StockScreen` (workspace or the record's list on the left on an expanded window), `StockHome` (Items and Pricing, Stock Transactions, Serial No and Batch when enabled, Settings, Reports; low-stock badge). |
| `item_pages.dart` | Item list (search by code, name, barcode; scan; filter chips; thumbnail, stock dot, price) and Item form (strip of stock levels and prices; tabs Details, Inventory, Variants, Sales, Tax; barcode, unit, re-order, tax and attribute row editors; Create Single / Multiple Variants). |
| `tree_masters.dart` | `TreeList` (nested `ExpansionTile`s, Add Child, flat-list switch); Warehouse and Item Group forms. |
| `stock_masters_pages.dart` | UOM, Brand, Item Attribute, Item Price, Stock Settings, Batch (status, quantity per warehouse), Serial No (status, warehouse, ledger); `deleteAndLeave`. |
| `stock_entry_page.dart` | Stock Entry list and form (purpose, posting time, default warehouses, scan field, items, additional costs, totals, Save / Submit / Cancel / Amend, Stock Ledger link). |
| `stock_reconciliation_page.dart` | Stock Reconciliation list and form (purpose, warehouse, posting time, Scan Mode, Fetch Items, CSV, items with coloured differences). |
| `serial_batch_editor.dart` | `SerialBatchEditor` (STK-R27). |
| `report_pages.dart` | `StockReport`, `ReportPage` (filter fields, or a filter sheet on phones), Quick Stock Balance. |
| `scan.dart` | `scanBarcode`, `ScanButton`. |
| `stock_providers.dart` | Streams of warehouses, item groups, units, brands, attributes, item rows, item strip and image, low-stock count; `searchItems`, `itemByBarcode`, `unitsOf`. |

### 6.12 Cash Register feature: `lib/features/pos/`

**Logic (`logic/`), pure Dart.**

| File | Contents |
|---|---|
| `sale.dart` | `Sale` (warehouse, price list, tax rows copied from the template, Apply Discount On, additional discount, letter head, heading, terms, lines, payments per mode, `dirty`) and `SaleLine` (item, unit and factor, quantity, Price List Rate, discount, rate, item tax rates, Serial / Batch Entries); `addToSale` (POS-R4, R21: merge into a line with the same item, unit, rate and batch; a scanned serial joins a line whose units are all chosen, once); `itemTaxJson` / `itemTaxFromJson` ("NA" for Not Applicable); `Submitted`. |
| `totals.dart` | `computeTotals` and `totalsOf(sale, settings)`: item amounts; included taxes worked back (cumulated fractions and per-unit charges); tax rows (Actual shared by net amount with the remainder on the last line, On Net Total, On Previous Row Amount and Total, On Item Quantity), item overrides through `effectiveRate`, per-line breakdown; the additional discount spread over the lines (on Grand Total, fixed charges excluded), taxes recalculated; remainders on the last tax row (D-41); `roundToFraction` (up only when the remainder is more than half the smallest coin; whole units without one). `linePrice` (POS-R7, R8). `settle` (POS-R15: paid, change, short, card over the amount due). |

**Data (`data/`).** Extensions on `AppDatabase`; every write runs in one transaction.

| File | Contents |
|---|---|
| `pos_db.dart` | `writeSale` (a sale or a return, R6), `keepOnFailure`, `taxRowsOf` and `deliverSerials` are public for the Invoices feature (as D-46). `openSessionWith`, `openSession`, `watchOpenSession` (POS-R1, R2); `formats` (the settings as `Formats`) and `saleSettingsOf`; `newSale` (POS-R2a); `watchRegisterItems` (sales items with stock in the warehouse and the stock-unit price); `newLine`, `setUnit`, `reprice` (STK-R10, R13 through `priceFor`, `itemTaxTemplateOf`); `availableSerial`; `saveSale`, `loadSale`, `deleteSale`, `watchRecentOrders` (POS-R18, R19); `saleProblems` (POS-R16, all at once); `submitSale` (POS-R17: name, entries picked or checked, ledger, serial cost, Delivered with warranty, missing price inserted, Paid). A failed save or submit restores the cart's draft id (`_keepOnFailure`), because the transaction rolled the row back. |
| `pos_closing_db.dart` | `changeModeOf` (SQL for the mode a sale's change comes out of, D-43; also used by the dashboard); `closingDraft` (period, invoices, totals, one reconciliation row per mode with opening, received and change), `submitClosing` (closing entry and rows, session Closed, then `takeBackup` outside the transaction; a failed backup is returned, not thrown), `cancellableClosing`, `cancelLastClosing`. |

**Interface (`ui/`).**

| File | Contents |
|---|---|
| `pos_providers.dart` | `posPath`; `posSettingsProvider`, `sellingSettingsProvider`, `openSessionProvider`, `cancellableClosingProvider`, `recentOrdersProvider`, `registerItemsProvider` (re-queried only when the warehouse or price list changes), `cartTotalsProvider`; `cartProvider` with `CartNotifier` (add with the stock check, remove, `restore` for Undo (D-125), quantity, unit, `setPrice` refusing Max Discount, additional discount, payments, reset, load, Save as Draft with Validate Stock on Save, submit) (D-40). |
| `pos_screen.dart` | `posPage`, `PosScreen`: the opening form until a session is open; then Compact (selector with a cart bar, cart, payment, summary as one body each; Back steps back), Medium (selector and a 340dp cart; detail and payment as leading side sheets) or Expanded (selector, detail, payment or summary on the left, a 400dp cart with the number pad on the right); the menu (Toggle Recent Orders, Save as Draft, Close the POS); Action on New Invoice when a held order replaces unsaved changes. |
| `opening_form.dart` | Opening Amount per enabled mode; Open; "Cancel POS-CLO-…" when the last session can be reopened. A centred card in the page's scroll on every size (D-90). |
| `item_selector.dart` | `SearchBar` with the scan button, Item Group `DropdownMenu` (with subgroups), item `Card` grid (2 columns on Compact, 2 to 3 on Medium, 4 or more on Expanded) or `ListTile` list with Hide images; barcode, serial number and Automatically Add Filtered Item To Cart; "No items found" with Add Item. |
| `cart_panel.dart` | Lines (swipe to remove, with "Removed {item}" and Undo, D-125; tap to open; amounts in tabular figures), the totals block, Add Discount (percentage or amount), Checkout; on Expanded the number pad for Quantity, Discount (%) and Rate of the selected line, and Remove. |
| `item_detail.dart` | Quantity stepper, UOM, Rate, Discount (%) and Discount Amount (a `FieldGrid`, D-111), Price List Rate (each read-only unless allowed), Available Qty, Warehouse, the `SerialBatchEditor` with Auto Fetch for batch and serial items. |
| `payment_panel.dart` | One card per enabled mode, the number pad, Grand Total, Rounded Total, Paid Amount, To Be Paid or Change Amount, Complete Order; `defaultMode`. |
| `order_summary.dart`, `recent_orders.dart`, `closing_page.dart` | The submitted sale (or return) with Print Receipt and New Order; Recent Orders (scan a receipt; a submitted invoice opens, prints, and a sale offers Return); the POS Closing Entry form (cards on Compact, rows otherwise; Difference in the error colour when not zero; the invoice count opens the session's invoices). After Submit, Print Receipt on Order Complete prints (`printAfterSale`). |
| `pos_widgets.dart` | `LiveNumberField` (follows its value when not focused; shows "not a number" or a refused value under the field; blank applies 0), `TotalRow`, `NumberPad` (keys at least 48dp high), `padInput`. |

### 6.13 Sales Dashboard feature: `lib/features/dashboard/`

No tables of its own: every figure is a query over the invoice tables (R4), `item`, `item_group`, `brand`, `bin`, `item_reorder` (R3) and `singles` (R2).

**Logic (`logic/`), pure Dart.**

| File | Contents |
|---|---|
| `periods.dart` | `Period` (Today to This Year, Custom), `Range` (Daily to Yearly), `Span` (two UTC calendar days, so day arithmetic meets no daylight-saving hour); `spanOf` (DSH-R3, up to today), `weekStart` (the week's first day; Sunday in the app, D-138), `previousOf` (D-50), `trendRange` (DSH-R6), `bucketsOf` (a span cut into units, the ends cut to the span), `dayIndex`, `ymd`, `parseDay`, `dayOf`. |

**Data (`data/`).** Extensions on `AppDatabase`; read only.

| File | Contents |
|---|---|
| `dashboard_db.dart` | `submittedIn` and `spanArgs` (submitted invoices posted from the first day to before the day after the last, so `si_posting_idx` serves the range; DSH-R1, R2); `figures` (DSH-R4 in two queries); `monthlySales`, `achievement` (DSH-R5); `stockValue`; `hasAnySale`; `trend` (Net Total or quantity per day, put into buckets); `salesByGroup` (top 8 and Other), `topItems` (top 10), `paymentModes` (payments less the change taken off its cash mode, through `changeModeOf`). |
| `sales_reports.dart` | `SalesFilters`; `salesAnalytics` (item or group × day, pivoted into the range's columns and a Total; for Item Group a depth-first walk adds each child to its parent, rows indented by depth, the depth carried for the totals row); `itemWiseSales` (D-55); `grossProfit` by Invoice, Item, Item Group or Brand (D-57). Item filters use `subtreeIds` from the stock reports. |

**Interface (`ui/`).**

| File | Contents |
|---|---|
| `dashboard_providers.dart` | `dashboardPath`; `periodProvider` (`PeriodNotifier`); `firstDayOfWeekProvider`; `salesTickProvider` (D-54); `dashboardProvider`: span, figures now and before, stock value, month's sales, buckets, trend by value and quantity, groups, top items by value and quantity, payment modes. |
| `dashboard_screen.dart` | `reportLink`; `DashboardScreen`: no sale yet, a card with Open Cash Register; otherwise `_PeriodBar` (`FilterChip`s, Custom through `showDateRangePicker`, scrolls sideways), four `_NumberCard`s and four more under a "More" `ExpansionTile` (D-131; change in green when up, red when down; Low Stock as a `Badge` button), `_GoalCard` or the Set a monthly sales target link, the four `ChartCard`s, the report links; laid out by `_grid` per window class (R5 §5). |
| `dashboard_charts.dart` | `bucketLabel`, `percent`; `ChartCard` (stateful; "Show as Table" / "Show as Chart" shows the table alternative in the card, D-59, D-130; "No sales in this period"); `LinesChart` (one line per series, from zero or below, about four bottom labels); `BarsChart` (horizontal, largest first, tooltip, tap); value-axis labels in the Number Format, the crowded end labels hidden. |
| `sales_report_pages.dart` | `SalesReport` (three slugs), `salesReportPage`, `SalesReportPage`: filters from the query, `ReportFilters` with `_FilterBar`, `ReportTable` with totals (Sales Analytics adds its top rows only), values rounded as shown before export, the filters as the export's first lines; Sales Analytics' chart and legend above the table (D-58), Total first on Compact. |

### 6.14 Invoices and Receipts feature: `lib/features/invoices/`

No new table: `sales_invoice*` (R4) carry returns (`is_return`, `return_against_id`, `update_stock`, `sales_invoice_item_id`) and the statuses; `letter_head`, `print_heading`, `terms_and_conditions` are in `invoices.drift`; Print Settings are keys in `singles`.

**Logic (`logic/`), pure Dart.**

| File | Contents |
|---|---|
| `invoice.dart` | `Invoice`, `InvoiceLine`, `InvoiceTax`, `PrintLetterHead`, `InvoiceRef`, `InvoicePayment`: an invoice as the detail screen and the print read it. |
| `returns.dart` | `ReturnBasis`; `scaleReturn` (D-62: the discount amount and Actual rows scaled by the share of line amounts returned); `takeBatches` (D-65). |
| `print_layout.dart` | `PrintLabel` (the words, translated by the screen), `PrintOptions` (Print Settings and Global Defaults), `PrintDoc` (heading, logo, header and footer lines, meta, columns and rows with the numeric columns, receipt items, totals, payments, In Words, terms, barcode), `layoutInvoice` (INV-R14 to R20), `mayPrint` (INV-R13). |
| `receipt_text.dart` | `receiptLines` (the receipt as `ReceiptLine`s of at most Characters per line, centred and bold where marked), `wrap` (keeps a leading indent, cuts long words), `pairLines` (a value right-aligned on the label's last line or its own). |
| `escpos.dart` | `escInit`, `escCut`, `escDrawer`; `printable` (D-68); `escPosJob` (initialise, lines, `GS k` Code 128, feed, drawer, cut); `rulerLines` (Test print). |

**Data (`data/`).** Extensions on `AppDatabase`; every write runs in one transaction.

| File | Contents |
|---|---|
| `invoice_db.dart` | `InvoiceFilters` (statuses, `from`, `to`, name, session; `of(query)` and `params`; value equality for the provider family); `watchInvoices` (newest first; `to` is inclusive); `invoiceIdByName`; `invoiceView` (lines with Serial / Batch Entries, taxes, payments, the original and its submitted returns, the session and whether it is open, the letter head: its own, else the default). |
| `returns_db.dart` | `returnDraft` (INV-R5: what is still returnable per original line, the sold serials and batches not yet back, the original's rates, the scaled basis); `returnProblems` (INV-R8, all together: session, original still submitted, nothing to return, too much, rate, serial or batch entries, refund not equal, disabled mode); `submitReturn` (return series, ledger +stock at the original cost per batch, serial cost from `serial_no`, serials Available in the receiving warehouse, Return and Credit Note Issued); `cancelInvoice` (INV-R10, R11). |
| `print_masters.dart` | `saveLetterHead` (one Default), `savePrintHeading`, `saveTerms` (renames follow into POS Settings, D-73). |

**Interface (`ui/`).**

| File | Contents |
|---|---|
| `invoice_providers.dart` | `invoicesPath`, `invoicePath`, `returnPath`, `invoicesLink`; `invoiceListProvider` (per filters), `invoiceViewProvider` (re-read whenever an invoice changes). |
| `invoices_screen.dart` | `InvoicesScreen` (a `ListDetailPane` of the list and the invoice or return form), `InvoiceList` (`SearchBar` with scan, status `FilterChip`s, a date-range chip, the session chip, empty states), `openScanned` (INV-R23, also used by Recent Orders). |
| `invoice_detail.dart` | `InvoiceDetail`: header card, items as `ListTile`s (a `DataTable` as wide as the pane on Expanded, D-102), the print layout's totals, payments, terms, Return Against and Returns; app bar Print, Create › Return / Credit Note, overflow Stock Ledger and Cancel (confirmed as "Cancel <name>"). |
| `return_form.dart` | `ReturnForm`: a session banner when none is open; Update Stock with the receiving warehouse; each line with what is still returnable and a stepper (serial chips for serialised lines; a rate field, only lower, for a price-only credit); totals and the refund; refund per enabled mode with the default pre-filled; Submit confirmed with the amount; then the return's summary. |
| `print_page.dart` | `openPrint`; `printSettingsProvider`, `pdfFontsProvider`; `printOptions`, `layoutFor`, `printLabel`; `receiptJob`, `printRaw`, `reportRaw`, `rawReady`, `printAfterSale` (INV-R24); `PrintPage` (`PdfPreview` with its own actions off; Format `SegmentedButton`, Letter Head switch, Print, Share, Receipt printer; a side panel on Expanded; a refusal text for drafts and cancelled invoices when not allowed). |
| `invoice_pdf.dart` | `PrintFormat`, `PdfFonts`, `loadPdfFonts`, `pageFormatOf`; `invoiceDocument`: Standard as a `MultiPage` (letter head and footer on every page or the first and last; the item table with numbers on the right; totals, In Words, then payments; terms), POS Receipt on a 57 or 80 mm roll ending with the Code 128 barcode. |
| `raw_printer.dart` | `PrinterState`, `Printer`, `pairedPrinters`, `sendRaw` (D-75), `openSystemSettings` (D-74). |
| `printing_pages.dart` | `PrintSettingsPage` (a `SinglesForm`: page size and the PDF switches; Enable Raw Printing, the printer, paper width, characters per line, cut, drawer; the printer's state with links to Android's settings and Refresh; Test print), `LetterHeadPage` (logo from camera or gallery at most 512 px, header, footer, Default, Disabled, live preview), `PrintHeadingPage`, `TermsPage`. |

---

## 7. Database design

### 7.1 Engine and location

| Item | Value |
|---|---|
| Engine | SQLite, bundled with the app by the `sqlite3` package |
| Access | `drift` |
| File | `rx_merchant.sqlite` in the app's documents directory, private to the app |
| Schema version | 1 |
| At every open | `PRAGMA foreign_keys = ON` |
| Backup | `{abbr}-backup-{YYYYMMDD-HHMMSS}.sqlite` in `backups/` beside the database, on demand and after every POS Closing Entry; newest Number of Backups kept; Export copies one anywhere. Backups left only on the device are lost with it (section 6.9). |

### 7.2 Conventions

- Every numeric quantity, rate and amount is `REAL`.
- Flags are `INTEGER` 0 or 1.
- Date-times are `TEXT` in the form `YYYY-MM-DD HH:MM:SS`, local time.
- Documents carry `docstatus` with `CHECK (docstatus IN (0,1,2))`.
- Status columns hold ERPNext's English status names, constrained by `CHECK`.
- Masters and documents (24 tables) carry `created_at` and `modified_at`, both defaulting to the time of insert. Every update written by the Setup, Stock, Cash Register and Invoices features sets `modified_at`; for stock document drafts `modified_at` also tells whether the posting time was set by hand (D-32). Child tables, `singles`, `series` and the ledger tables have neither. See P-3.
- Child tables reference their parent by foreign key and order their rows with `idx` where order matters.

### 7.3 Where each table is defined

| File | Tables | Indexes |
|---|---|---|
| `lib/features/setup/data/setup.drift` | 11 | 0 |
| `lib/features/stock/data/stock.drift` | 22 | 9 |
| `lib/features/stock/data/batch_table.dart` | 1 (`batch`) | 0 |
| `lib/features/pos/data/pos.drift` | 8 | 8 |
| `lib/features/invoices/data/invoices.drift` | 3 | 0 |
| **Total** | **45** | **17** |

These files are the authoritative definition. The catalogue below summarises them and names the key columns; it does not repeat every column.

### 7.4 Table catalogue

**ts** marks a table with `created_at` and `modified_at`.

#### Setup (11)

| Table | Purpose | Keys and references |
|---|---|---|
| `singles` | Settings pages as key-value rows | PK (`doctype`, `field`) |
| `currency` ts | Currency master: symbol, fraction, smallest fraction value, symbol position | PK `code` |
| `naming_series_option` | The patterns offered for each doctype | U (`doctype`, `pattern`) |
| `series` | One counter per resolved naming prefix | PK `name`; column `current` |
| `mode_of_payment` ts | Payment methods and their type | U `name` |
| `tax` ts | Tax heads; replaces ERPNext's account head | U `name` |
| `sales_taxes_template` ts | A named set of tax rows applied to a sale | U `title` |
| `sales_taxes_template_row` | One tax row: charge type, rate or amount, reference row | `template_id` → `sales_taxes_template`, `tax_id` → `tax`; U (`template_id`, `idx`) |
| `item_tax_template` ts | Per-item tax rate overrides | U `title` |
| `item_tax_template_row` | One override: tax and rate | `template_id` → `item_tax_template`, `tax_id` → `tax`; U (`template_id`, `tax_id`) |
| `price_list` ts | Selling price lists | U `name` |

#### Stock (23)

| Table | Purpose | Keys and references |
|---|---|---|
| `warehouse` ts | Warehouse tree | U `name`; `parent_id` → `warehouse` |
| `item_group` ts | Item group tree, with a default item tax template | U `name`; `parent_id` → `item_group`; → `item_tax_template` |
| `uom` ts | Units of measure | U `name` |
| `brand` ts | Brands | U `name` |
| `item` ts | Item master: naming, group, units, pricing, valuation, variants, batch and serial settings | U `item_code`; → `item_group`, `uom` (stock and sales), `brand`, `warehouse`; `variant_of_id` → `item` |
| `item_barcode` | Barcodes of an item, each with an optional unit | U `barcode`; → `item`, `uom` |
| `item_uom` | Conversion factor of each extra unit | PK (`item_id`, `uom_id`) |
| `item_reorder` | Reorder level and quantity per warehouse | U (`item_id`, `warehouse_id`) |
| `item_tax` | Item tax template of an item, with a start date | → `item`, `item_tax_template` |
| `item_attribute` ts | Variant attributes such as Size | U `name` |
| `item_attribute_value` | Values of an attribute and their abbreviations | → `item_attribute`; U (`attribute_id`, `attribute_value`), U (`attribute_id`, `abbr`) |
| `item_variant_attribute` | The attribute values that define a variant | → `item`, `item_attribute`; U (`item_id`, `attribute_id`) |
| `batch` ts | Batches with manufacturing and expiry dates | U `batch_id`; `item_id` → `item` |
| `serial_no` ts | Serial numbers and where each is | U `serial_no`; → `item`, `warehouse`, `batch`; `status` is `Inactive`, `Available` or `Delivered` |
| `item_price` ts | Price of an item on a price list, per unit, with validity dates | → `item`, `price_list`, `uom`, `batch` |
| `stock_entry` ts | Stock movement document: receipt, issue or transfer | U `name`; `docstatus`; → `warehouse` (from and to); `amended_from_id` → `stock_entry` |
| `stock_entry_item` | Item rows of a stock entry | → `stock_entry`, `item`, `warehouse` (source and target), `uom` |
| `stock_entry_additional_cost` | Extra costs spread over a receipt | → `stock_entry` |
| `stock_reconciliation` ts | Counted stock document, also used for opening stock | U `name`; `docstatus`; → `warehouse`; `amended_from_id` → `stock_reconciliation` |
| `stock_reconciliation_item` | Counted quantity and rate per item and warehouse | → `stock_reconciliation`, `item`, `warehouse`; U (`stock_reconciliation_id`, `item_id`, `warehouse_id`) |
| `serial_and_batch_entry` | Serial numbers and batches moved by one document row | → `item`, `serial_no`, `batch`; at least one of serial or batch is required |
| `stock_ledger_entry` | One row per stock movement: quantity, running balance, rates, value | → `item`, `warehouse`, `batch` |
| `bin` | Current quantity, rate and value of an item in a warehouse | PK (`item_id`, `warehouse_id`) |

#### Cash Register (8)

| Table | Purpose | Keys and references |
|---|---|---|
| `pos_opening_entry` ts | A cash register session | U `name`; `docstatus`; `status` is `Draft`, `Open`, `Closed` or `Cancelled`; at most one `Open` |
| `pos_opening_entry_detail` | Opening amount per payment method | → `pos_opening_entry`, `mode_of_payment`; U (`pos_opening_entry_id`, `mode_of_payment_id`) |
| `pos_closing_entry` ts | The close of a session, with totals | U `name`; `docstatus`; → `pos_opening_entry` |
| `pos_closing_entry_detail` | Expected and counted amount per payment method | → `pos_closing_entry`, `mode_of_payment`; U (`pos_closing_entry_id`, `mode_of_payment_id`) |
| `sales_invoice` ts | A sale or a return, with totals, discount, rounding and print settings | U `name`; `docstatus`; `status` is `Draft`, `Paid`, `Return`, `Credit Note Issued` or `Cancelled`; → `pos_opening_entry`, `warehouse`, `price_list`, `sales_taxes_template`, `letter_head`, `print_heading`, `terms_and_conditions`; `return_against_id` → `sales_invoice` |
| `sales_invoice_item` | Item rows of an invoice | → `sales_invoice`, `item`, `uom`, `item_tax_template`, `warehouse`; `sales_invoice_item_id` → `sales_invoice_item` (the row a return row refers to) |
| `sales_invoice_tax` | Tax rows of an invoice | → `sales_invoice`, `tax` |
| `sales_invoice_payment` | Amount paid per payment method | → `sales_invoice`, `mode_of_payment` |

#### Invoices and Receipts (3)

| Table | Purpose | Keys |
|---|---|---|
| `letter_head` ts | Header and footer for printed documents | U `name` |
| `print_heading` ts | Alternative titles for printed documents | U `name` |
| `terms_and_conditions` ts | Reusable terms text | U `title` |

### 7.5 Indexes (17)

| Index | Table (columns) | Serves |
|---|---|---|
| `item_group_idx` | `item` (`item_group_id`) | Items of a group |
| `item_variant_of_idx` | `item` (`variant_of_id`) | Variants of a template |
| `serial_item_status_idx` | `serial_no` (`item_id`, `status`, `warehouse_id`) | Available serial numbers of an item |
| `item_price_lookup_idx` | `item_price` (`item_id`, `price_list_id`, `uom_id`) | Price lookup |
| `sbe_voucher_idx` | `serial_and_batch_entry` (`voucher_type`, `voucher_detail_id`) | Serials and batches of a document row |
| `sbe_serial_idx` | `serial_and_batch_entry` (`serial_no_id`) | History of a serial number |
| `sle_chain_idx` | `stock_ledger_entry` (`item_id`, `warehouse_id`, `posting_datetime`, `id`) | The ordered ledger of an item in a warehouse |
| `sle_voucher_idx` | `stock_ledger_entry` (`voucher_type`, `voucher_id`) | Ledger rows of a document |
| `sle_batch_idx` | `stock_ledger_entry` (`batch_id`, `warehouse_id`) | Stock of a batch |
| `one_open_session_idx` | `pos_opening_entry` (`status`) `WHERE status = 'Open'`, unique | At most one open session |
| `si_posting_idx` | `sales_invoice` (`docstatus`, `posting_datetime`) | Invoice list and sales reports |
| `si_session_idx` | `sales_invoice` (`pos_opening_entry_id`) | Invoices of a session |
| `si_return_idx` | `sales_invoice` (`return_against_id`) | Returns against an invoice |
| `sii_item_idx` | `sales_invoice_item` (`item_id`) | Sales of an item |
| `sii_invoice_idx` | `sales_invoice_item` (`sales_invoice_id`) | Lines of an invoice; the dashboard and sales reports (D-51) |
| `sit_invoice_idx` | `sales_invoice_tax` (`sales_invoice_id`) | Tax rows of an invoice; Item-wise Sales (D-51) |
| `sip_invoice_idx` | `sales_invoice_payment` (`sales_invoice_id`) | Payments of an invoice; Payment Modes and the closing entry (D-51) |

### 7.6 Settings keys

Stored in `singles` under the doctype shown. A key that is absent takes the default.

**Store Profile**

| Key | Default |
|---|---|
| `store_name` | empty |
| `abbr` | initials of the store name (also when blank) |
| `country` | none (Philippines or United States) |
| `default_currency` | none (the Country's currency, written on Save) |
| `monthly_sales_target` | 0 (goal off) |

**System Settings**

| Key | Default |
|---|---|
| `language` | `en` |
| `float_precision` | 3 |
| `rounding_method` | `Banker's Rounding` |
| `number_of_backups` | 3 |
| `increase_contrast` | 0 |
| `setup_complete` | 0 |

Locked, not stored (D-138): Number Format `#,###.##`, Date Format `mm/dd/yyyy`, Time Format `h:mm a`, First Day of the Week Sunday, Currency Precision 2. Keys an older store or backup holds (`country`, `date_format`, `time_format`, `number_format`, `first_day_of_week`, `currency_precision`) are ignored.

**Global Defaults**

| Key | Default |
|---|---|
| `hide_currency_symbol` | 0 |
| `disable_rounded_total` | 0 |
| `disable_in_words` | 0 |

**Selling Settings**

| Key | Default |
|---|---|
| `selling_price_list` | `Standard Prices` (the register's price list; must name an enabled list) |
| `fallback_to_default_price_list` | 0 |
| `editable_price_list_rate` | 0 |
| `validate_selling_price` | 0 |

**POS Settings**

| Key | Default |
|---|---|
| `default_mode_of_payment` | `Cash` |
| `hide_images` | 0 |
| `hide_unavailable_items` | 0 |
| `allow_rate_change` | 0 |
| `auto_add_item_to_cart` | 0 |
| `allow_discount_change` | 0 |
| `validate_stock_on_save` | 0 |
| `set_grand_total_to_default_mop` | 1 |
| `print_receipt_on_order_complete` | 0 |
| `action_on_new_invoice` | `Always Ask` |
| `apply_discount_on` | `Grand Total` |
| `print_format` | `POS Receipt` |
| `select_print_heading` | none (blank reads as none) |
| `tc_name` | none (blank reads as none) |

**Stock Settings**

| Key | Default |
|---|---|
| `item_naming_by` | `Item Code` |
| `item_group` | `Products` |
| `stock_uom` | `Nos` |
| `default_warehouse` | `Main Store` |
| `valuation_method` | `FIFO` |
| `show_barcode_field` | 1 |
| `auto_insert_price_list_rate_if_missing` | 1 |
| `allow_negative_stock` | 0 |
| `auto_indent` (show low-stock alerts) | 1 |
| `stock_frozen_upto` | none (`YYYY-MM-DD`; blank is none) |
| `enable_serial_and_batch_no_for_item` | 0 |
| `pick_serial_and_batch_based_on` | `FIFO` |
| `auto_create_serial_and_batch_bundle_for_outward` | 1 |

**Print Settings**

| Key | Default |
|---|---|
| `pdf_page_size` | `A4` |
| `repeat_header_footer` | 1 |
| `with_letterhead` | 1 |
| `compact_item_print` | 1 |
| `allow_print_for_draft` | 1 |
| `add_draft_heading` | 1 |
| `allow_print_for_cancelled` | 0 |
| `print_taxes_with_zero_amount` | 0 |
| `enable_raw_printing` | 0 |
| `raw_printer_name` | none |
| `raw_printer_address` | none |
| `raw_paper_width` | `80mm` |
| `raw_chars_per_line` | 48 for 80mm, 32 for 58mm |
| `raw_cut_paper` | 1 |
| `raw_open_cash_drawer` | 0 |

### 7.7 Migration policy

The schema is at version 2 (issue 24). Version 2 changes no table: its one step renames the wizard's seeded records (D-135), so no schema snapshot was needed; `test/features/setup/data/import_backup_test.dart` opens a version 1 backup and checks the step. Before issue 24 no migration code existed. Issue 3 changed version 1 in place, which this policy allows while no real data exists; databases from before it must be cleared (P-13). Issue 6 added three indexes to version 1 in place (D-51); databases from before it work but lack them (P-17). Issue 25 (D-138) needs no migration: old settings keys are ignored, and `currency.symbol_on_right` stays unused until the next version drops it. Before any change to a table after the app holds real data: export a schema snapshot with `dart run drift_dev make-migrations`, raise `schemaVersion`, write the step, and run the generated migration tests.

---

## 8. Interfaces

### 8.1 User interface

**Navigation frame.** The window width decides the frame.

| Window size class | Width | Navigation | Labels |
|---|---|---|---|
| Compact | under 600dp | `NavigationBar` at the bottom | Shown |
| Medium | 600 to 839dp | `NavigationRail` on the leading edge | Shown (since issue 20) |
| Expanded | 840dp and up | `NavigationRail` on the leading edge | Shown |

The rail scrolls when a short landscape window cannot hold it. Rotating a device moves between the classes with no reload.

**Destinations**, in fixed order:

| # | Label | Screen title | Route | Icon |
|---|---|---|---|---|
| 1 | Register | Cash Register | `/pos` | point of sale |
| 2 | Invoices | Invoices | `/invoices` | receipt |
| 3 | Stock | Stock | `/stock` | inventory |
| 4 | Dashboard | Dashboard | `/dashboard` | dashboard |
| 5 | Setup | Setup | `/setup` | settings |

Each destination shows one filled Material Rounded icon in both states; the accent colour and the label mark the selection (D-117).

**Status colours.** `StatusChip` puts the status name on a tint, so colour is never the only cue; green, orange and red mean status only.

| Status | Tint |
|---|---|
| Draft | warning container (orange) |
| Submitted, Paid | success container (green) |
| Return, Credit Note Issued | surface container highest (grey) |
| Cancelled | error container (red) |
| Any other | surface container highest (grey) |

**Theme.** Material widgets on the Apple Design Overhaul tokens (D-113): neutral greys, a blue accent (#1A5FD0 light, #5E9CFF dark) for actions, selection and links only, solid bars with no selection pill, flat cards with a hairline edge, no blur. The device setting chooses light or dark; System Settings' Increase Contrast switches both to their high-contrast variants (D-114). Form fields are outlined. Meaningful text is at least 14sp; at text scale 1.5 and up the totals stack, the Dashboard uses fewer card columns and the Register shows its list (D-116). Money and quantities in totals and report columns use tabular figures, so digits line up (D-128). With Android's "Remove animations" on, pages and side sheets fade in place instead of moving (D-127). A refusal dialog comes with a short vibration (D-126).

**First-run wizard.** Four steps with "Step n of 4" and a progress bar; Back and Next. Step 1 also offers **Restore from backup**. Phone: full screen. Tablet: a centred 560dp card.

**Setup destination.**

| Group | Pages |
|---|---|
| Store | Store Profile, System Settings, Global Defaults, Currency |
| Selling | POS Settings, Mode of Payment, Price List, Selling Settings |
| Taxes | Tax, Sales Taxes and Charges Template, Item Tax Template |
| Stock | Stock Settings (the same page as Stock › Settings) |
| Printing | Print Settings, Letter Head, Print Heading, Terms and Conditions |
| Data | Naming Series, Data Import, Data Export, Backups |

The workspace is a large title over grouped inset sections, one per group, each row with a chevron (D-121). Compact and medium: the workspace fills the screen and a link pushes the page. Expanded: the workspace is a 360dp left pane with the chosen link highlighted; the page fills the right pane.

**Stock destination.**

| Group | Pages |
|---|---|
| Items and Pricing | Item, Item Group, Item Price, Brand, Item Attribute |
| Stock Transactions | Stock Entry, Stock Reconciliation |
| Serial No and Batch | Serial No, Batch (shown when Stock Settings enables them) |
| Settings | Stock Settings, Warehouse, UOM |
| Reports | Stock Ledger, Stock Balance, Quick Stock Balance, Batch-wise Balance History, Serial No Ledger, Item Price Stock, Low Stock |

The Stock destination icon and the Low Stock link carry a count badge of low-stock items while Show low-stock alerts is on. Expanded: with a record open, its list (for example the Item list) takes the left pane. Documents show a status chip (Draft, Submitted, Cancelled) in their list and app bar; Submit and Cancel ask for confirmation. Reports: a filter bar (a Filters sheet on phones), a pinned first column, a totals row, Export CSV, and rows that open their voucher.

**Register destination (Cash Register).**

| Window | Arrangement |
|---|---|
| Compact | No session: the POS Opening Entry as a centred card (D-90). Then the item selector with a bottom bar (Total Quantity, Grand Total) that opens the cart; the item detail opens as a bottom sheet; payment and the order summary fill the screen; Back steps back. |
| Medium | Selector on the left, a 340dp cart on the right; item detail and payment open as side sheets from the leading edge, over the selector. |
| Expanded | Selector on the left, a 400dp cart on the right with a number pad (Quantity, Discount (%), Rate, Remove); item detail, payment and the order summary replace the selector, so the cart stays in view. |

The app bar keeps the standard size; its menu (a horizontal ellipsis) holds Recent Orders, Save as Draft and Close Register…. The Additional Discount dialog's action is Apply Discount. Item cards show the image (or the initial), name, price and "{qty} in Stock", or "Out of Stock" in the error colour at zero or below (D-115). Swiping a cart line away shows "Removed {item}" with Undo, which puts the line back where it was (D-125). On a phone the item detail opens at half height and drags up to full (D-129). The phone gives a light tick when an item enters the cart and a firmer one when a sale completes (D-126). The closing entry shows each payment mode as a card on Compact and as a row otherwise, its Difference in the error colour when it is not zero.

**Dashboard destination.**

| Window | Arrangement |
|---|---|
| Compact | Period bar scrolling sideways; number cards 2 per row (1 at text scale 1.5 and up); the goal, then one chart per row; the report links |
| Medium | Number cards 4 per row (2 at text scale 1.5 and up); the goal; charts 2 per row |
| Expanded | Number cards 4 per row; the goal beside Sales Trend; the other charts 3 per row |

Four cards are on top: Net Sales, Invoices, Average Sale and Gross Profit (with its %). Under a "More" row, in the same columns, are Items Sold, Taxes, Refunds (with the amount) and Stock Value (with a Low Stock button carrying a `Badge` count); while stock is low the closed row reads "Low Stock: n" (D-131). Each shows its change against the previous period, as a signed percentage ("+12.5%", "−3.0%") with an arrow, green when up and red when down; TalkBack reads "Up 12.5% from the previous period" (D-115). Tapping Net Sales, Items Sold, Gross Profit, Taxes or Stock Value opens its report. Each chart card has a "Show as Table" button that shows its data as a table in the card, and "Show as Chart" to go back (D-130). The bars and the table rows of Sales by Item Group and Top Items open Item-wise Sales. A store with no sale yet sees one card, "Complete your first sale to see your dashboard", with Open Cash Register. Reports: as the stock reports, with the chart and legend above the table in Sales Analytics.

**Invoices destination.**

| Window | Arrangement |
|---|---|
| Compact, Medium | The list fills the screen; an invoice or a return form replaces it; Back returns to the list with its filters. |
| Expanded | The list in a 360dp left pane, the invoice (items as a `DataTable`) or the return form on the right. |

The list has a search bar with a scan button, filter chips for the five statuses, a date-range chip and, from the closing entry, a POS session chip; each row shows the name (or Draft n), posting date and time, Grand Total and a status chip. With no invoice yet: "Sales you complete at the Cash Register appear here." The print screen covers the whole window: the preview, then a bottom bar (Compact, Medium) or a 320dp side panel (Expanded) with the format, the Letter Head switch, Print, Share and Receipt printer.

**Large titles and lists.** Invoices, Stock, Dashboard, Setup and every master list (the Item list and the Warehouse and Item Group trees too) open with a large title that collapses into the bar as the list scrolls; at text scale 1.5 and up the bar is the standard one (D-118). Lists put Add as a "+" in the toolbar (TalkBack: "Add {Thing}"); an empty list keeps its Add button. Back is a chevron everywhere (D-117).

**Forms.** A title and a Save button in the app bar; sections as grouped inset sections with their headings above them; fields in two columns from 600dp of pane width; an existing record ends with a red "Delete {Thing}" row (D-121). Mandatory labels end with `*`. A save refused by a field error shows the error under each field and a banner, "Fix {n} fields to save.", that counts down as fields are fixed; the first is brought into view (D-120). A save refused by a business rule shows a dialog listing each problem and keeps the form. A locked field shows a lock icon and its reason. Master lists have a search bar, the toolbar Add and an empty state that offers the same action. Child rows open in a bottom sheet on phones and a side sheet on tablets.

**Confirmations.** Delete, Discard Changes, Void (Cancel), Restore, Cancel Last Closing and Cancel of a stock document ask in an action sheet on phones (a red action row and Cancel) and in a dialog with a red action and a focused Cancel on tablets; swiping the sheet down, tapping outside or Back is Cancel. Post and Submit keep a filled button (D-119).

### 8.2 Software interfaces

The system calls no remote service. Its interfaces to other software are the packages of section 5.4 and the Android platform.

| Interface | Used for | Used now |
|---|---|---|
| `drift`, `sqlite3` | All data access | Yes |
| `flutter_riverpod` | Providing the database and settings to screens | Yes |
| `go_router` | Routes and the setup gate | Yes |
| `intl` | Date and time formatting | Yes |
| `csv`, `path_provider`, `share_plus` | Report export; CSV import and export | Yes |
| `file_picker` | Choosing an import or restore file; saving templates, exports and backups | Yes |
| `sqlite3` | Opening a backup read-only before a restore | Yes |
| `mobile_scanner` | Camera barcode scan | Yes |
| `image_picker` | Item photo from camera or gallery, at most 512 px | Yes |
| `fl_chart` | The dashboard's charts | Yes |
| `pdf`, `printing` | Print formats as PDF; preview, Android's print dialog, Share | Yes |
| `print_bluetooth_thermal` | Paired Bluetooth printers; raw bytes to the receipt printer | Yes |
| MethodChannel `rx_merchant/settings` | Opens Android's Bluetooth or app settings (`MainActivity.kt`) | Yes |

### 8.3 Device and operating-system interfaces

| Interface | Direction | Detail |
|---|---|---|
| App documents directory | Read, write | The database file; `backups/` with the backup files (also written after every POS Closing Entry) |
| App temporary directory | Write | `restore.sqlite`, a private copy of the file chosen for a restore |
| Android file picker | In | A CSV to import; a backup to restore |
| Android save dialog | Out | Import templates and exports (`text/csv`); exported backups |
| App asset bundle | In | `assets/country_info.json` |
| App cache directory | Write | `<exportName>.csv`, written before sharing |
| Android share sheet | Out | Receives the CSV file with MIME type `text/csv` |
| Camera | In | Barcode scan (`mobile_scanner`) in the Stock pages and the register's search, and item photo (`image_picker`); the permission is asked when first used |
| Photo picker | In | Item photo, letter head logo from the gallery |
| Android print service | Out | Printed PDFs, to any printer the device's print services reach |
| Android share sheet (PDF) | Out | An invoice or receipt PDF, `<name>.pdf` |
| Bluetooth | Out | ESC/POS bytes to the paired receipt printer, one connection per job; the Nearby devices permission is asked on Print Settings' first visit |

### 8.4 Android permissions

Permissions in the merged release manifest:

| Permission | Source | Needed |
|---|---|---|
| `android.permission.CAMERA` | `mobile_scanner` plugin | Barcode scanning and item photos |
| `android.permission.ACCESS_NETWORK_STATE` | Added by a plugin | Not by this app; left in place (P-4) |
| `android.permission.BLUETOOTH`, `BLUETOOTH_ADMIN` | `print_bluetooth_thermal` | The receipt printer on Android 11 and earlier |
| `android.permission.BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` | `print_bluetooth_thermal` | The receipt printer on Android 12 and later (asked at run time) |
| `com.rx_merchant.rx_merchant.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX | App-private; grants nothing |

`android.permission.INTERNET` is **absent** from the release build. Debug and profile builds keep it, because Flutter's hot reload needs it.

### 8.5 Network interfaces

None.

---

## 9. Build, installation and configuration

### 9.1 Prerequisites

| Tool | Version used |
|---|---|
| Flutter SDK, stable | 3.50.0 (Dart 3.14.0) |
| Android SDK | Platform 36, build tools, platform tools |
| Java | 17 |
| Gradle | 9.5.0, through the wrapper in `android/` |

### 9.2 Procedure

Run from the repository root.

| Step | Command | Expected result |
|---|---|---|
| 1. Fetch packages | `flutter pub get` | Packages resolved; localisation code generated |
| 2. Generate database code | `dart run build_runner build` | `lib/core/db/app_database.g.dart` written; one warning (P-2) |
| 3. Check | `flutter analyze` | `No issues found!` |
| 4. Test | `flutter test` | `All tests passed!` (282) |
| 5. Build | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` |
| 6. Install | `adb install -r build/app/outputs/flutter-apk/app-release.apk` | `Success` |

Step 2 is needed only after a `.drift` file or `batch_table.dart` changes; the generated file is kept in the repository tree. Localisation code is regenerated on every build because `pubspec.yaml` sets `generate: true`; `flutter gen-l10n` does it on demand.

The release build is signed with the debug key, as the Flutter template sets it. It can be installed directly but cannot be published.

### 9.3 Notes for the development machine

- `android/gradle.properties` sets `kotlin.incremental=false`. The project is on drive `B:` and the pub cache on `C:`; Kotlin's incremental cache fails across drives.
- Run the Gradle build with nothing else heavy running. Run alongside the test suite it exhausted memory and the build daemon crashed.
- On this machine the Android emulator's hardware GPU mode can drop text on the app's first launch (P-1). Start the emulator with `-gpu swiftshader_indirect` when checking screens.

### 9.4 Configuration items

| Item | Location |
|---|---|
| Application source | `lib/` |
| Schema | `lib/features/*/data/*.drift`, `lib/features/stock/data/batch_table.dart` |
| Messages | `lib/l10n/app_en.arb` |
| Bundled data | `assets/country_info.json` |
| Tests | `test/` |
| Dependencies | `pubspec.yaml`, `pubspec.lock` |
| Analysis rules | `analysis_options.yaml` |
| Localisation settings | `l10n.yaml` |
| Android host | `android/`, including `android/app/src/release/AndroidManifest.xml` |
| Plans | `.claude/erpnext-planner/Plans/` |
| This document | `.claude/erpnext-planner/system-documentation.md` |
| Code graph for navigation | `graphify-out/`, built with `graphify update .`; scope set by `.graphifyignore` |

### 9.5 Configuration status

| Commit | Date | Subject |
|---|---|---|
| `a425ed9` | 2026-11-15 00:54 +08:00 | First Commit (the `flutter create` template) |
| `fafec23` | 2026-11-15 01:12 +08:00 | Added Claude Directory (plans and agent skills) |
| `97bfd33` | 2026-11-15 09:49 +08:00 | Milestone M0 and its session report |
| `d5b4836` | 2026-11-16 18:00 +08:00 | The Setup plan (issue 2) and its session report |
| `65f427a` | 2026-11-16 22:29 +08:00 | POS Profile removal (issue 3) and its session report |
| `6ed71b8` | 2026-11-17 | The Stock plan (issue 4) and its session report |
| `861d78d` | 2026-11-18 00:59 +08:00 | The Cash Register plan (issue 5) and its session report |
| `f09bcd3` | 2026-11-18 17:42 +08:00 | The Sales Dashboard plan (issue 6) and the Invoices and Receipts plan (issue 7), in one commit, with their session reports; pushed |
| `6749be6` | after 2026-11-18 | Documentation and Graphify updates; the base of issue 8 |
| `435e170` | 2026-11-28 | Issue 8, the first bug report's fixes, and its session report; the base of issue 9 |
| `a70c57d` | 2026-11-29 | Issue 9, the second bug report's fixes, and its session report; the base of issue 10 |
| `41e934a` | 2026-11-29 | Issue 10, the third bug report's fixes, and its session report; the base of issue 11 |
| `b13d56b` | 2026-11-30 | Issue 11, the fourth bug report's fixes, and its session report; the base of issue 12 |
| `3655bf4` | 2026-11-30 | Issue 12, the fifth bug report's fixes, and its session report; the base of issue 13 |
| `37e29d5` | 2026-12-01 | Issue 13, the sixth bug report's fixes, and its session report; the base of issue 14 |
| `8a294c0` | 2026-12-01 | Issue 14, the seventh bug report's fixes, and its session report; the base of issue 15 |
| `39fdacc` | 2026-12-01 | Issue 15, the eighth bug report's fixes, and its session report; the base of issue 16 |
| `5620f24` | 2026-12-02 | Issue 16, the ninth bug report's fixes, and its session report; the base of issue 17 |
| `e85eba0` | 2026-12-02 | Issue 17, the tenth bug report's fixes, and its session report; the base of issue 18 |
| `2508d95` | 2026-12-02 | Issue 18, the eleventh bug report's fixes, and its session report; the base of issue 19 |
| `bd6710d` | 2026-12-03 | Issue 19, the twelfth bug report's fix, and its session report; the base of issue 20 |
| `e7433b3` | 2026-12-03 | Issue 20, Apple Design Overhaul session S1, and its session report; the base of issue 21 |
| `b94ba32` | 2026-12-03 | Issue 21, Apple Design Overhaul session S2, and its session report; the base of issue 22 |
| `4d9482a` | 2026-12-03 | Issue 22, Apple Design Overhaul session S3, and its session report; the base of issue 23 |
| `d17444e` | 2026-12-03 | Issue 23, Apple Design Overhaul session S4, and its session report; the base of issue 24 |
| `1ffdbeb` | 2026-12-03 | Issue 24, P-21 to P-23 closed, and its session report; the base of issue 25 |

Issues 1 to 24 of this document are committed; issue 25 is in the working tree. The project owner commits. The session report for this issue (R10) lists every added, changed and deleted file.

---

## 10. Verification report

### 10.1 Summary

| Check | Result |
|---|---|
| Static analysis, `flutter analyze` | No issues |
| Formatting, `dart format` | All 142 files formatted |
| Fixes, `dart fix --dry-run` | Nothing to fix |
| Automated tests, `flutter test` | 364 of 364 pass |
| Release build | Builds; 90.9 MB APK |
| Release manifest | No `INTERNET` permission; four Bluetooth permissions from the printer plugin |
| Phone emulator, 360dp wide | Issue 19 (Medium Phone, United States, "TestStore", item APPL 50 at 2.00 selling at 25.00; POS Settings › Allow User to Edit Rate and Discount on): the cart line sheet's Discount (%) 10 gives Rate 22.50 and Discount Amount 2.50; 150 shows "Rate cannot be negative." under the field and the line keeps its last accepted value (live typing had applied 15% on the way, as with Max Discount); Discount Amount 5 gives Rate 20.00 and 20%, 50 is refused with the same message; logcat: no `CircularDependencyError`, no exceptions. Issue 18 (Medium Phone, United States, "TestStore", item APPL 50 at 2.00 selling at 5.00): Dashboard › Sales Analytics left open, a sale in the Register, back: APPL 1.000 became 2.000 without reopening; Item-wise Sales left open the same way: ACC-SINV-2026-00003 appeared, then a return of it (ACC-SINV-RET-2026-00001, Invoices › Create › Return / Credit Note) appeared too; Gross Profit left open: a fourth sale made Quantity 3.000 (4 sold, 1 returned); System Settings' Time Zone greyed with "From the device's settings."; Global Defaults locked (the item's opening stock is a submitted Stock Entry); at font scale 2.0 the cart line sheet stacks Discount (%) above a whole "Discount Amount"; runtime errors and log: none. Issue 17 (Medium Phone, United States): Stock Ledger open in the Stock tab, a sale in the Register, back to Stock: the sale's row shows without reopening; Global Defaults after the sale: Default Currency greyed with "Locked: documents have been submitted in this currency."; Invoices › Date range, typed 02/31/2026 with the keyboard up: "Invalid date." on one line, no overflow at text size 1.15 and 2.0 (the first fix, "Not a valid date.", still wrapped and overflowed by 1 px at 1.15; hence D-110); at 2.0 the submitted MAT-STE-2026-00001 shows "MAT-STE-2…" in the app bar and its Submitted chip above the form; a new Stock Entry's additional cost: Done blank shows "Cannot save", then "This field is mandatory." clears as Freight is typed. Issue 16: **not checked**; the host stopped the emulator and `flutter run` for low memory during the wizard's New Item, before any fix was reached. Issue 15 (Medium Phone, United States): a Stock Entry row with an item and Qty -5 hides the stock quantity; Done shows "Cannot save" with the keyboard closed and keeps the sheet; Qty 20 at 4 is accepted and the entry submitted; a sale of 10; Dashboard: the Value / Quantity toggle stays beside "Sales Trend" for both choices at text size 1.0 and 1.15, and under it for both at 2.0; at 2.0 Top Items' "10" ran past the chart to the card's edge, and after the fix ends inside it; Backups' Number of Backups spans the page; Data Import's notes have a gap; log and runtime errors: none. Issue 14 (Medium Phone, Türkiye): the POS Opening card says "Leave 0 if the drawer starts empty."; New Item with Max Discount 500 on Sales, Save from Details: the dialog shows over the Sales tab with the error under the field; Item Price › Valid From: the calendar starts on Monday, typed input shows 01.12.2026 and accepts 30.11.2026; at text size 1.3 Stock Entry's Purpose reads "Material Receipt" on one line and its menu lists the three purposes; a row's Qty -5 shows "Quantity must be above zero." under the field and Done refuses it (this line said "Done stays disabled" until issue 15: Done was enabled and did nothing visible); a receipt of 20 submitted and a sale made; at 2.0 the Dashboard's Value / Quantity toggle shows its check and sits under the chart title; Gross Profit › Filters: the fields span the sheet; Sales Analytics' table reaches the right edge; Stock Ledger › Filters at 2.0 shows its six fields; Data Import's notes at body size; log: no Flutter exceptions. Issue 13 (Medium Phone, United Kingdom): Dashboard › Item-wise Sales shows ACC-SINV-2026-00001, -00002 and ACC-SINV-RET-2026-00001 whole, one line each; at text size 2.0 each invoice number reads whole over two lines, no row cut, the amount columns readable after scrolling sideways (a first build with a scaled 48dp row still cut them: Android's nonlinear scaling; fixed and hot-reloaded); Cash £ 3.00 plus Credit Card £ 3.00 at 2.0 shows the whole refusal above the disabled Complete Order; Stock Entry › Add Row: the sheet covers the tab bar, Done on screen at 1.0 and 2.0, a tap above the sheet and Back close it; Global Defaults reads "GBP · Pound Sterling"; Data Import's notes keep YYYY-MM-DD on one line; Naming Series shows the new help; the Invoices list at 1.3 keeps "£ 3.00" together; log: no Flutter exceptions. Issue 12 (Medium Phone, Russia): the New Item form saved with Max Discount (%) emptied (no error; reads 0,000 after the reload); an Item Price with Rate emptied shows "This field is mandatory." and Save is refused; the opening's Cash emptied shows no error and reads 0,00; Cash ₽ 50,00 plus Credit Card ₽ 50,00 shows the refusal with an error icon; Cash 0 completes the sale; the invoice detail shows Total Quantity 2,000 and the line amount at the totals' size and colour (the first build drew it almost invisible: a style without a colour, fixed and hot-reloaded); Store Profile shows "RUB · Russian Ruble"; Data Import's notes begin "In the file"; at text size 2.0 the invoice detail, Dashboard › Top Items' table and Quick Stock Balance fit; log: no Flutter exceptions. Issue 11 (Medium Phone, United States): Checkout with Cash $ 10.00 pre-filled plus Credit Card $ 10.00 shows the refusal and a disabled Complete Order; with Cash at 0 the sale completes and its summary shows Total Quantity 1.000; Dashboard › Top Items › Quantity reads 0 and 1; Setup scrolled, Stock Settings opened, Back: the list at the same place; log: no Flutter exceptions. Issue 10 (`wm size 720x1280`, density 320, text size 1.3, Russia): the currency search "BR" lists BRL first; Opening Stock -5 shows "Opening Stock cannot be negative." under the field, and after Save's dialog the keyboard stays closed (`mInputShown=false`); "1.234" shows "Not a number, or too large. Use "," for decimals." on two lines; the opening card shows Cash, Credit Card and Wire Transfer without an inner scroll; the open cart shows Total Quantity 2,000 and the line total at the totals' size; Checkout's Cash card has the filled radio icon; a sale paid; Sales Trend tops out at a labelled 20 for ₽ 19,98, the date is not clipped, the item group bars run 0 to 20; log: no Flutter exceptions. Issue 9: wizard previews United States 11/28/2026, Russia 28.11.2026 and 1 234 567,89, Spain 28/11/2026 and 1.234.567,89; the currency list shows "EUR · Euro"; Max Discount 500 shows its error under the field and Save is refused; at text size 2.0 the Item list row shows price and quantity without overflow; at 1.3 the opening form's labels fit, the cart bar reads "Total Quantity: 2,000", Checkout fits without scrolling, Credit Card's card opens the pad sheet with a `,` key and 5,5 sets € 5,50, and the order summary shows Print Receipt and New Order; log: no Flutter exceptions. Issue 8: wizard with Spain (preview 1.234.567,89), then Egypt; Add your first item opened New Item; Opening Stock "abc-5" refused on Save; opening without a Valuation Rate refused; Max Discount 500 refused; Back asked "Unsaved changes"; the saved item (E£ 5.00) left without asking; Opening Amount -50 refused; Complete Order on screen without scrolling; a sale paid. Issue 7: a sale; POS Receipt and Standard A4 previews; Android's print dialog; Share; the invoice list and the invoice; a partial return and its Credit Note receipt; cancel refused while a return exists; cancelling the return; dashboard cards opening the list with the right filters; Print Settings with no paired printer and the Bluetooth settings link; Letter Head preview; Recent Orders' Print and Return; the closing entry's link with the session chip. Issue 6: the empty state; a sale, then the cards, period chips, goal link and goal card, chart table views, drill-down into Sales Analytics (by Item and by Item Group) and Item-wise Sales, Gross Profit, CSV exports read back; after the review, axis labels, a table row opening Item-wise Sales, the date-only column. Issue 5: opening, a sale with VAT, item and Grand Total discounts and a split payment; a held order across an app restart; the Stock Ledger; the closing entry with its backup and its cancel; the compact opening dialog after the review. Issue 4: wizard; item with barcode, opening stock and price; Material Issue by typed barcode; Stock Ledger and Stock Balance; low-stock badge; Transfer defaults. Issue 3: POS Settings, Default Price List refusal. Issue 2: Setup pages, backup / wipe / restore |
| Tablet emulator | Issue 19 (Medium Tablet, landscape, United States, "TabStore", item PEAR 50 at 2.00 selling at 25.00, both edit switches on): the number pad's Discount (%) 10 gives $ 22.50 in the cart and the detail pane; 100 gives a rate of 0.00 (allowed); 1000 shows the snackbar "Rate cannot be negative." and the line stays at 100%; Rate 20 gives Discount (%) 20.00 and $ 20.00; logcat: no exceptions. Issue 18 (Medium Tablet, landscape, United States, "TabStore"): straight after the wizard Global Defaults shows "Set on Store Profile." under the greyed Default Currency; left open in Setup, a POS session opened in the Register (a submitted POS Opening Entry), back to Setup: the page shows the lock note without reopening; item PEAR, at font scale 2.0 the item detail pane (wider than 600dp) keeps Discount (%) and a whole "Discount Amount" side by side; log: no exceptions. Seen, not in bug report 11: at 2.0 the tablet number pad's segments wrap ("Quantit y", "Discou nt (%)") (P-20). Issue 17 (Medium Tablet, landscape, United States, text size 2.0): the submitted Stock Entry beside the list shows its whole name in the app bar and the chip above the form; the date range dialog with 02/31/2026 shows "Invalid date."; log: no Flutter exceptions. Issue 16: **not checked** (see the phone). Issue 15 (Medium Tablet, landscape, United States): the side-sheet Stock Entry row with Qty -5: Done shows "Cannot save" and the sheet stays; Backups' Number of Backups spans the pane; log: no Flutter exceptions. The tablet Dashboard toggle was checked by the widget tests only. Issue 14 (Medium Tablet, landscape, United States): the Item form's tabs; Stock Entry's Purpose dropdown in the two-column grid, read-only once submitted; the side-sheet row editor refuses Qty -5 under the field and Done keeps it open; a receipt of 10 submitted; Stock Ledger and Stock Balance with their filters inline at 200dp; log: no Flutter exceptions. Issue 13 (Medium Tablet, landscape, United States): the invoice beside the list: the item table spans the pane and its Amount column lines up with the totals; Stock Entry's row editor side sheet unchanged, Done below the fields; log: no Flutter exceptions. Issue 12 (Medium Tablet, landscape, United States): Cash $ 16.00 plus Credit Card $ 16.00 shows the refusal with its icon; the cart's line amount at body size; Cash 0 completes the sale; the invoice beside the list shows Total Quantity 2.000 above Net Total; log: no Flutter exceptions. Issue 11 (Medium Tablet, landscape): Stock › Item › Add Item shows one Back (the form's) and none on the Item list beside it; Back returns to Stock beside the Item list; log: no Flutter exceptions. Issue 10 (landscape, expanded, Spain): the cart panel shows Total Quantity 2,000; a sale paid; the Dashboard without a target shows the link above a full-width Sales Trend topping out at 20; log: no Flutter exceptions. Issue 9 (landscape, expanded): wizard with Japan previews 2026-11-28; the Item list row shows price and quantity; Checkout's pad sheet opens from Credit Card with every key visible; a sale paid and its summary's buttons on screen; log: no Flutter exceptions. Issue 8: Add your first item opened New Item beside the list; checkout with the payment panel capped, no cart number pad and Complete Order on screen; a sale paid. Issue 7: landscape (expanded) with the invoice beside the list and the print screen's side panel; portrait (medium) with the return form. Issue 6: landscape (expanded) with 4 cards per row, the goal link beside the trend and 3 charts per row, a bar opening Item-wise Sales with the inline filter bar; portrait (medium) with charts 2 per row. Issue 5: landscape (expanded) with the number pad and the detail and payment panes; portrait (medium) after rotating mid-sale, with side sheets. Issue 4: Item list beside the two-column form (landscape); Stock Reconciliation with Fetch Items and the side-sheet row editor; portrait one pane. Issue 2: wizard card, Setup panes |
| Phone and tablet emulators, issue 20 | Section 10.5, issue 20 checks |
| Phone and tablet emulators, issue 21 | Section 10.5, issue 21 checks |
| Phone and tablet emulators, issue 22 | Section 10.5, issue 22 checks |
| Phone and tablet emulators, issue 24 | Section 10.5, issue 24 checks |
| Phone and tablet emulators, issue 25 | Section 10.5, issue 25 checks |
| Real device | **Not tested** |

Issue 6's checks were run on 2026-11-18, after the last code change (the phone check of the review fixes last). Issue 5's were run on 2026-11-17 and 2026-11-18. Issue 1's checks (launcher label, 411dp phone, `aapt2` badging) were not repeated.

### 10.2 Automated tests

| File | Tests | Covers |
|---|---|---|
| `test/app_test.dart` | 14 | Wizard gate: fresh install shows only the wizard, with Restore from backup; Language, Region (device country preselected), Store (abbreviation suggested), Done lands on the Cash Register; a set-up store never sees the wizard. Shell: bottom bar with five destinations in order; boundaries at 599, 600, 839 and 840dp; switching destinations; rotation. Setup: workspace then pushed page on compact (Stock Settings reachable, later-milestone links disabled); workspace beside the page on expanded; a settings page saves to `singles`; POS Settings does not save back a stored mode that is no longer offered. |
| `test/core/db/schema_test.dart` | 4 | Exactly the 45 tables; the 17 indexes; foreign keys on; a child row with a missing parent is refused. |
| `test/core/db/singles_test.dart` | 15 | Defaults of all seven settings pages; derived defaults, including a blank abbreviation; POS Settings' blank "None" read as none; write then read; one row per key; clearing a key; the stream emits after a write; the same field under two doctypes stays separate. |
| `test/core/numbers/flt_test.dart` | 13 | SET-A1 to A3; negative midpoints; whole-number midpoints; zero; integers; nine decimals; the setting-to-method mapping. |
| `test/core/numbers/format_test.dart` | 17 | SET-A4; all six number formats; precision; padding; negative values; a negative value that rounds to zero; currency symbol placement; all date and time formats; storage text round trip; `parseNumber` round trip, plain typing, mistyped decimal marks, non-numbers. |
| `test/core/naming/naming_series_test.dart` | 11 | SET-A5 to A7; date parts; hashes without a dot; suffix; a counter past its digit count; a failed transaction does not consume a number. |
| `test/core/widgets/list_detail_pane_test.dart` | 5 | Two panes when expanded; one pane at 400 and 839dp; nothing selected. |
| `test/core/widgets/status_chip_test.dart` | 7 | Colour role and label (the plain word, D-122) of each status; an unknown status. |
| `test/core/widgets/stored_labels_test.dart` | 1 | Stored values in plain words; an unknown value as stored (D-122). |
| `test/app_theme_test.dart` (issue 23 rows) | 2 | A new page moves in with animations on and only fades with "Remove animations" on (D-127). |
| `test/app_theme_test.dart` (issue 24 rows) | 4 | In each theme: five chart series, each at least 3:1 on a card and none the accent; a locked `DropdownMenu`, `LiveNumberField` and switch row draw their text and labels in label 2 (D-133, D-137). |
| `test/core/widgets/report_table_test.dart` (issue 24 row) | 1 | `reportCsv`: an `exportAsShown` column exports as shown, a number stays raw, a carried value is left out (D-136). |
| `test/features/dashboard/ui/dashboard_ui_test.dart` (issue 24 rows) | 2 | A Sales Analytics line keeps its colour when another is dropped (D-137); Gross Profit's note shows only once a row has a cost warning (D-134). |
| `test/features/setup/data/import_backup_test.dart` (issue 24 row) | 1 | A version 1 backup opens with the new seeded names and moved settings; a name already taken and a price list the owner renamed stay (D-135). |
| `test/l10n/wording_test.dart` | 2 | No message holds a replaced ERPNext name; every short label is Title Case (D-122). |
| `test/core/widgets/child_table_test.dart` | 5 | Rows listed; bottom sheet when compact; side sheet when wider; Add Row; read-only. |
| `test/core/widgets/link_field_test.dart` | 7 | Label and value; matches and Create new; narrowing and picking; mandatory mark and error; clear button rules. |
| `test/core/widgets/report_table_test.dart` | 7 | CSV header and rows; quoting; empty cells; the filter lines above the header (DSH-R11); headers, cells and export action; the first column stays while the rest scroll sideways; hidden trailing values, totals row, cell formatting and row tap. |
| `test/features/setup/logic/tax_template_test.dart` | 13 | SET-A8 to A11; included-reference rule; missing tax; SET-R12 worked example (61.88); row removal renumbering; stored type values. |
| `test/features/setup/logic/data_import_test.dart` | 10 | Header matching (the new column names, D-123); an old ERPNext column name refuses the file (Q20); blank rows; SET-A17 problem position; insert and update checks; barcode ownership; EAN / UPC; price validity overlap; `validBarcode`. |
| `test/features/setup/data/setup_db_test.dart` | 9 | SET-A12; a failed wizard writes nothing; SET-A13; SET-A14 (Default Price List cannot be disabled or deleted, even beside another enabled list; can be once another is the default); SET-A15; SET-A16 (a rename follows into Selling Settings); delete of a used master refused; duplicate name; Update Series below a used number and the next name; naming series order. |
| `test/features/setup/data/import_backup_test.dart` | 7 | 200 items imported with price and barcode, exported, updated; SET-A17 at database level; Item Price and Item Barcode insert and update; SET-A18; SET-A19; restore onto a fresh install takes no safety backup, onto a set-up store one; Number of Backups below 1. |
| `test/features/stock/logic/stock_logic_test.dart` | 19 | STK-A1 to A11, A13 to A15; FIFO negative layer settled; reconciliation reset; price validity and batch prices; batch status and default expiry; auto pick by FIFO, LIFO and Expiry. |
| `test/features/stock/data/stock_db_test.dart` | 26 | FIFO costs and naming; STK-A16 to A27 (A12, A5 at database level); cancel and amend `-1`; additional costs; opening stock and price from a new item; frozen fields and unit lock (A6); fraction (A7); Default Warehouse rules; variants (A10, template refused); serial series and a range of 50; reports (ledger, balance, low stock); duplicate serial; an old negative entry does not block; price fallback and item tax up the tree; batch expiry rule. |
| `test/core/numbers/in_words_test.dart` | 3 | In Words as Frappe writes it: hundreds with "And", thousands and millions, a fraction alone, zero; INV-A1, A2 in USD; lakh and crore. |
| `test/features/pos/logic/totals_test.dart` | 13 | POS-A1 to A9, A11 to A14, A16; Not Applicable stored as "NA"; a typed rate below the list rate; Disable Rounded Total; the Grand Total discount remainder on the last tax row. |
| `test/features/pos/logic/sale_test.dart` | 2 | Lines merge by item, unit and rate (POS-R4); a scanned serial joins its line once (POS-R21). |
| `test/features/pos/data/pos_db_test.dart` | 13 | POS-A10, A15, A17 to A25 (POS-A22 with a return inserted directly, returns being R6's); STK-R22 expired batch and the retry after a refused Submit; STK-R11 price inserted once; a backdated receipt recosts the sale; STK-R26 warranty; STK-R27 auto pick; the backup after closing; cancelling the latest closing. |
| `test/features/pos/ui/pos_ui_test.dart` | 3 | Phone: the opening gate, a barcode added, Checkout, Complete Order, the summary and the stored sale; tablet: selector, cart and number pad side by side; Medium: the item detail opens over the selector, not the cart. Issue 23 adds: a line swiped away comes back with Undo at the same total (D-125); on a phone the item detail opens at half height, its grabber drags it to full and a tap brings it back (D-129). |
| `test/features/stock/ui/stock_ui_test.dart` | 4 | Stock home groups (Serial and Batch hidden until enabled); empty Item list offers Add Item and Import items; a new item saves with its name from the code; low-stock badge on the Stock destination; Stock Ledger with a totals row. |
| `test/features/dashboard/logic/periods_test.dart` | 5 | DSH-A18; the fixed periods up to today; the previous period (month cut to a shorter month, January back to December, a leap day, custom); trend bucket sizes; ranges cut into weeks, quarters and years; day index. |
| `test/features/dashboard/data/dashboard_db_test.dart` | 16 | The section 7 fixture: DSH-A1 to A17 and A19 (also the group chart and trend after the cancel); change taken off the cash mode; no sale yet and stock value; a stock item sold at no cost flagged, a price-only credit note not; a two-line invoice's tax split by line; the top 8 item groups and Other; 20,000 invoices: the dashboard's queries under 500 ms and the reports under 2 s. |
| `test/features/dashboard/ui/dashboard_ui_test.dart` | 5 | No sale yet; phone: cards 2 per row and the target link (DSH-A13); tablet: cards 4 per row and the goal card; a new sale shows without a refresh (DSH-R12); Sales Analytics with Total first on a phone and the chosen row marked; Gross Profit's extra columns and its totals %. Issue 23 adds: four figures on top and More showing the other four (D-131); Show as Table shows the rows in the card, a row opens what its bar opens, no dialog (D-130). |
| `test/features/invoices/data/invoices_db_test.dart` | 16 | INV-A10 to A22, A24; the rate kept and a refund in full; a return whose stock was sold since cannot be cancelled; a full return refunds a discount and a fixed charge exactly (D-62); the list's filters; one Default letter head, used by a sale made without one. |
| `test/features/invoices/logic/print_layout_test.dart` | 8 | INV-A3 to A9; R13; R14 and R18 (letter head lines, totals order, In Words, change); × printed as x. |
| `test/features/invoices/ui/invoice_pdf_test.dart` | 2 | Roboto covers ₱; 40 lines on A5 run over pages; the POS Receipt is one 58 mm roll page. |
| `test/features/invoices/ui/invoices_ui_test.dart` | 4 | Phone: empty state, list, invoice; tablet: the invoice beside the list with a `DataTable`; a partial return from the invoice through the form and its confirmation; Setup › Letter Head lists the default. |
| Issue 8 additions | 8 | parseNumber's 10^12 limit; Data Import Max Discount and number limit; a negative Opening Amount; opening stock at a zero rate or below zero; Complete Order on a 360x640 phone; the Item form (a bad number stops Save, also from another tab; zero-cost opening; Max Discount; Back asks and discards); a settings page that stayed after Save leaves without asking; country data (`country_info_test.dart`) |
| Issue 9 additions | 3 | The phone checkout at text size 1.3 extended (the pad sheet from a mode card, keys replacing the amount, the summary's buttons on screen); the Item list at text size 2.0 without overflow; country data: every format is an option, dates follow the country, every currency is named. Changed: format tests (`# ###,##`, `#'###.##`, `decimalMarkOf`, a stray mark refused); Max Discount's error under the field; the cart bar's Total Quantity |
| Issue 10 additions | 2 | `axisStep` (19,98 tops at 20; negatives); the tablet Dashboard without a target. Extended: the phone at text size 1.3 (no opening dialog, Wire Transfer reachable, the selected mode's radio icon); the tablet cart's Total Quantity; the Item form (Opening Stock -5 under the field, the keyboard closed after the dialog, the decimal mark in the not-a-number message) |
| Issue 11 additions | 3 | A negative bar draws a labelled axis below zero; on a tablet the new item beside the Item list has one Back; Setup keeps its scroll position after Back. Extended: `axisStep` of 1 and 3 is 1; POS-A14 cash plus card covering the total refused; the order summary shows Total Quantity |
| Issue 12 additions | 1 | `test/features/setup/ui/number_field_test.dart`: a blank `NumberField` reads as 0 with no error; a `mandatory` one shows "This field is mandatory." and its `*`. Extended: the invoice detail shows Total Quantity and its line amount at 14 in the theme's `onSurface`; an emptied Max Discount shows no error |
| Issue 13 additions | 4 | A column as wide as its text (an invoice number on one line); rows hold two lines at text size 2.0; the cash and card refusal on screen above Complete Order at 2.0 (no overflow on a 360x640 phone); the phone row editor over the tab bar with Done on screen. Extended: the tablet invoice's Amount column under the totals; `printable` turns a no-break space into a space; money literals in the UI tests use the no-break space; the Sales Analytics header test reads the column order, not fixed widths |
| Issue 14 additions | 8 | `test/core/widgets/date_field_test.dart`: the picker starts on Monday and reads a typed dd.mm.yyyy date; narrow report columns reach the window's edge; the phone Filters sheet has full-width fields in a scroll; the Value / Quantity check with no overflow at text size 2.0 on 360dp (the old header overflowed by 162 px); Save opens the Item tab in error; Stock Entry's purpose dropdown at 2.0; a Stock Entry row refuses 0 and -5; a Stock Reconciliation row refuses -1 and allows 0 |
| Issue 15 additions | 2 | A refused `RowEditorBody` Done shows "Cannot save" and does not call `onDone` (`number_field_test.dart`); the Value / Quantity toggle keeps its size and place at 360dp. Extended: a Stock Entry row shows no stock quantity at -5 and shows it at 2 |
| Issue 16 additions | 4 | A cleared Voucher # on a Stock Ledger opened from a Stock Entry shows the other entry again (`stock_ui_test.dart`); an extra unit with Conversion Factor 0: Done enabled, the message under the field and "Cannot save"; the Serial No Ledger filter matches part of a serial (`stock_db_test.dart`); a typed 31.02.2026 says "Not a valid date. Use dd.mm.yyyy." (`date_field_test.dart`) |
| Issue 17 additions | 6 | An open Stock Ledger shows an entry made afterwards; a submitted Stock Entry keeps its title at text size 2.0 on 412dp, the chip out of the app bar; a refused row Done, then a refused Save on Store Profile, each clear "This field is mandatory." once the field is filled (`stock_ui_test.dart`); the date range dialog with an invalid date and the keyboard up does not overflow at text size 1.15 and 2.0 (`date_field_test.dart`). Changed: issue 16's typed 31.02.2026 now says "Invalid date." |
| Issue 18 additions | 4 | Item-wise Sales and the Stock Ledger, each left open behind the Register while a sale is made through the Register's UI, show it when their tab is shown again (`dashboard_ui_test.dart`; Item-wise Sales failed on the old code); read-only settings say why, and an open Global Defaults locks after a submit made while the Setup tab is hidden (`app_test.dart`); a phone at text size 2.0 stacks the two discount fields of a cart line (`pos_ui_test.dart`). Changed: SET-A13 reads `watchAnySubmitted().first` and inserts with `customInsert(updates:)` |
| Issue 19 additions | 1 | With Allow User to Edit Discount on, a typed Discount (%) of 10 makes the line's Rate 22.50, and 150 shows "Rate cannot be negative." and leaves it at 22.50 (`pos_ui_test.dart`; on the old code it failed with `CircularDependencyError` thrown in `onChanged`) |
| Issue 20 additions | 10 | Each of the four themes keeps label on cell and on grouped background, label 2 on cell and cell 2, accent on cell, text on accent, error, success and warning on cell, label on a status tint and the snack bar action at 4.5:1 or more, with no surface tint; the contrast formula against a known value (`app_theme_test.dart`); Increase Contrast off and on gives the standard and the high-contrast scheme (`app_test.dart`); a Dashboard change shows "+100.0%" and its button reads "Up 100.0% from the previous period"; a phone at text size 2.0 shows one card per row (`dashboard_ui_test.dart`); Register items say "20.000 in Stock" and "Out of Stock" (`pos_ui_test.dart`). Changed: the rail tests expect labels at 600, 800 and 839dp; status chip colours; the Medium item detail test taps the list row |
| Issue 21 additions | 7 | `form_kit_test.dart`: a destructive `confirm` on a phone is a bottom sheet with a red action and no `FilledButton`, Cancel gives false and the action true; on a tablet an `AlertDialog` with a red `TextButton`, a tap outside gives false; a non-destructive one keeps the `FilledButton`; a `FormPage` with two empty mandatory fields shows no dialog and "Fix 2 fields to save.", then 1, then none, and saves; Delete is a red "Delete Mode of Payment" row after the fields, with no Delete tooltip in the bar; a `MasterList` has no FAB, an "Add Brand" tooltip and an expanded large title at text 1.0, a standard bar and no exception at 2.0. Changed: the refused-Done and refused-Save tests expect the banner instead of "Cannot save" (`number_field_test.dart`, `stock_ui_test.dart`, on purpose, D-120); Add tooltips read "Add Stock Entry" / "Add {document}"; app bar title finders accept the large title's two copies; icon finders for the app's own icons use the rounded names |
| Issue 25 changes | +6, -5 | Added: the wizard preselects the Philippines on an en_PH device and the United States on ja_JP (two runs); Store Profile: the Country sets the currency until a posting, then both lock; Store Profile keeps an older store's currency (Philippines with USD) on Save; locked formats ignore stored `currency_precision` and `first_day_of_week` (`singles_test.dart`); the time picker is 12-hour on a 24-hour device (`date_field_test.dart`). Rewritten: `format_test.dart` (one number format, `mm/dd/yyyy`, `h:mm a`, `parseNumber` with `.` only), `country_info_test.dart` (exactly PH and US), the date picker test (mm/dd/yyyy, Sunday first, a stored dd.mm.yyyy and Monday ignored), SET-B1 (US preselected, `USD · US Dollar`, no preview), SET-A12 (no format keys stored). Removed: the other seven Number Formats, the other Date and Time Formats, symbol on the right, `decimalMarkOf`, lakh and crore, the 248 countries' data checks |
| **Total** | **364** | The suite's own count at issue 25 (this table's rows were last summed at issue 21) |

Database tests run against an in-memory SQLite database with the real schema. Widget tests run the real widgets inside the app's theme and localisation. No test uses a mock.

### 10.3 Requirement trace

| Requirement | Test |
|---|---|
| SET-R1 | `app_test.dart`, "wizard gate (SET-R1)" |
| SET-R4, SET-A1 to A3 | `flt_test.dart` |
| SET-R5, SET-A4 | `format_test.dart` |
| SET-R6, SET-A5 to A7 | `naming_series_test.dart` |
| SET-R1, R3, A12 | `setup_db_test.dart`; `app_test.dart` wizard walk-through |
| SET-R2, A13; R7; R8; R13, A14, A16; R9, A15 | `setup_db_test.dart` |
| SET-R14 | `singles_test.dart`; `app_test.dart` (a settings page saves to `singles`) |
| SET-R9, A8 to A11; R12 | `tax_template_test.dart` |
| SET-R16, A17 | `data_import_test.dart`, `import_backup_test.dart` |
| SET-R17, A18; R18, A19 | `import_backup_test.dart`; emulator round trip (10.5) |
| SET-A20 | Emulator checks (10.5) |
| C-4 | `app_test.dart` "adaptive shell"; `list_detail_pane_test.dart`; `child_table_test.dart` |
| C-9, C-10 | `schema_test.dart` |
| C-2 | Release manifest inspection (10.4) |
| STK-R1 to R43, STK-A1 to A27 | `stock_logic_test.dart`, `stock_db_test.dart`, `stock_ui_test.dart`; emulator (10.5) |
| POS-R9 to R15, POS-A1 to A9, A11 to A14, A16 | `totals_test.dart`, `in_words_test.dart` |
| POS-R1 to R8, R16 to R21, POS-A10, A15, A17 to A25; STK-R11, R22, R24, R26, R27 on a sale | `pos_db_test.dart`, `sale_test.dart` |
| R4 §5 (screens and layouts) | `pos_ui_test.dart`; emulator (10.5) |
| DSH-R3, R6 buckets, A18 | `periods_test.dart` |
| DSH-R1, R2, R4 to R9, DSH-A1 to A17, A19; R5 §3 ceiling | `dashboard_db_test.dart` |
| DSH-R11 | `report_table_test.dart`; emulator (exports read back) |
| DSH-R12, A13, R5 §5 | `dashboard_ui_test.dart`; emulator (10.5) |
| DSH-R10 | Emulator (10.5) |
| INV-R1 to R11, INV-A10 to A22, A24 | `invoices_db_test.dart`; `invoices_ui_test.dart`; emulator (10.5) |
| INV-R12 to R23, INV-A1 to A9, A23 | `print_layout_test.dart`, `in_words_test.dart`, `invoice_pdf_test.dart`; emulator (10.5) |
| INV-R24, R5 §5 | Emulator (10.5) |

### 10.4 Build verification

- `flutter build apk --release` completed and wrote `app-release.apk`, 90.9 MB at issue 25, 90.8 MB at issues 18 and 17, 90.5 MB at issues 10, 9 and 8 (83.2 MB at issue 6, 81.8 MB at issue 5, 80.4 MB at issue 4, 75.0 MB at issue 3, 75.3 MB at issue 2, 68.9 MB at issue 1).
- The merged release manifest contains `android.permission.INTERNET` zero times (the printer plugin declares it; the release manifest removes it). Its `uses-permission` entries: `ACCESS_NETWORK_STATE`, `CAMERA`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, and since issue 7 `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`.

### 10.5 Device verification

Emulators only, started with `-gpu swiftshader_indirect` (P-1). Issue 2 checks:

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 360dp wide | Wizard: device country preselected; country search finds Philippines; currency follows; abbreviation RCS suggested; "Add your first item" lands on Stock. Relaunch skips the wizard. System Settings: Date Format changed, preview follows, Save shows "Saved". Tax created; template with a 12% row: Try it shows 120.00 on 1,000.00. POS Profile shows the seeded values; template chosen and saved. Backups: Back up now lists the backup in the chosen date format. |
| `Medium_Phone_API_36.1` | 360dp wide | SET-B9 round trip: Export to Downloads (454,656 bytes); app data cleared; wizard run with another store name; Restore from the exported file. The live database then held the original store name, template "VAT 12" and the POS Profile's link to it; a safety backup of the replaced data was taken first; Store Profile opened normally. |
| `Medium_Phone_API_36.1` | 360dp wide | Restore from the wizard: app data cleared; step 1 shows Restore from backup; the file picker opened; picking the exported backup landed on the Cash Register. The live database held the restored store, template and POS Profile; no backups folder was created. |
| `Medium_Tablet`, portrait | medium, 800dp | Wizard as a card; rail without labels; POS Profile form in two columns. |
| `Medium_Tablet`, landscape | expanded, 1280dp | Rail with labels; Setup workspace on the left, page on the right, chosen link highlighted; payment row editor as a side sheet. |

Logcat showed no Flutter error on either device. Four defects found in these checks were fixed before issue (section 10.6).

Issue 3 checks, phone only, after a cold boot, the old app uninstalled and the issue 3 APK installed:

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 360dp wide | Wizard: United States, USD, store "Test Store"; the last step says sales are tax-free "until a Sales Taxes and Charges Template is made the Default". Setup › Selling lists POS Settings, Mode of Payment, Price List, Selling Settings. POS Settings shows Payment Methods (Default Mode of Payment: Cash), Configurations (eight switches, Set Grand Total to Default Payment Method on, Always Ask, Grand Total), Print Settings (POS Receipt, None, None); a changed switch saves ("Saved"). Price List › Standard Selling switched off: Save refused with the Default Price List message. Logcat: 0 Flutter errors. On first open the top of POS Settings drew as garbled lines until a scroll repainted it, the emulator fault P-1. |

The tablet emulator was not run at issue 3. A first emulator session in software GL mode crashed ("UpdateLayeredWindowIndirect failed … A device attached to the system is not functioning"); the checks above ran on a restarted emulator.

Issue 4 checks. Each run followed the project's emulator procedure: `emulator -avd <AVD> -no-snapshot-load`, `adb uninstall com.rx_merchant.rx_merchant`, `flutter run --no-enable-impeller`. Taps and text were driven through `adb`; screens read through `uiautomator` and screenshots.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard (United States, USD) → Add your first item → Stock home. New item PARA500: name pre-filled from the code; barcode `4006381333932` as EAN shows the check-digit error, `…931` accepted; Opening Stock 100 at 2.00, Standard Selling Rate 5.00; saved with the strip "Stores: 100.000" and "Standard Selling · Nos: $ 5.00"; Default UOM and Maintain Stock locked with the reason. Item list row with price and stock. Material Issue: the barcode typed into Scan Barcode added the row at $ 2.00; qty 30; Submit → MAT-STE-2026-00002, Total Outgoing Value $ 60.00. Stock Ledger opened from the entry, filtered by voucher, pinned Date column. Stock Balance: opening 0, in 100 / $ 200, out 30 / $ 60, balance 70 / $ 140, rate 2.00. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Rail with labels; Item list on the left, item form in two columns. Stock Reconciliation: Fetch Items, row edited in the side sheet with live differences, Submit → MAT-RECO-2026-00001, Difference Amount $ 20.00. |
| `Medium_Tablet` | portrait, medium | Rail without labels; one pane; two-column form. |
| `Medium_Phone_API_36.1` | after the review fixes | Item SMOKE with opening stock 2 and re-order level 5: the Stock destination shows the badge 1. New Stock Entry switched to Material Transfer: Source Stores, Target empty. No runtime errors (Dart Tooling Daemon). |

Issue 5 checks, with the same procedure (hardware GPU mode, the emulator's default). Taps and text through `adb`; screens through `uiautomator` and screenshots; runtime errors through logcat and the Dart Tooling Daemon.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard (United States, USD, "Test Store"); item PARA500 with Opening Stock 100 at 2.00 and Standard Selling Rate 5.00; POS Settings: Allow User to Edit Rate and Discount on; Tax VAT and template "VAT 8" (8% On Net Total, Default). Register: opening cash 500; the item tapped three times is one line, 3 × $ 5.00, VAT $ 1.20, Grand Total $ 16.20. Item detail (bottom sheet): Discount 10% → Rate 4.50, Discount Amount 0.50. Add Discount 10% on Grand Total: Net Total 12.15, VAT 0.97, Additional Discount −1.46, Grand Total 13.12. Checkout: Cash pre-filled with 13.12; Credit Card 5 and Cash 10 → Change 1.88; Credit Card 20 shows the "change is given in cash only" refusal. Complete Order → `ACC-SINV-2026-00001`, Paid. |
| `Medium_Phone_API_36.1` | same | Two units saved as draft; the app force-stopped and relaunched: the session is still open, stock 97; Recent Orders › Draft 2 › Edit; Checkout; Complete Order → `ACC-SINV-2026-00002` (no gap). Stock Ledger: two Sales Invoice rows, value change −6.00 and −4.00 at 2.00. Close the POS: period, 2 invoices, Total Quantity 5, Net Total 22.15, taxes 1.77, Grand Total 23.92; Cash expected 518.92 (500 + 10 − 1.88 + 10.80), Credit Card 5.00; counted 518 → Difference −0.92 in the error colour. Submit (confirmed) → "Session closed. Backup saved."; `backups/TS-backup-20261117-124127.sqlite` written. "Cancel POS-CLO-2026-00001" reopened the session. The top of the closing page first drew garbled until a scroll (P-1). |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Rail with labels; selector on the left, cart and number pad on the right. Item GAUZE added; the pad set Quantity 5; the line's detail replaced the selector (Rate and discounts read-only, as POS Settings were off); Checkout in the left pane; Complete Order → `ACC-SINV-2026-00001`, summary on the left, a fresh cart on the right. |
| `Medium_Tablet` | portrait, medium | Rotated with 2 units in the cart: the cart kept them; rail without labels; selector and 340dp cart, no pad. Item detail and payment opened as side sheets (then on the trailing edge; moved to the leading edge after the spec review and checked by a widget test); Complete Order → `ACC-SINV-2026-00002`. |
| `Medium_Phone_API_36.1` | after the review fixes | Fresh install; the POS Opening Entry shows as an `AlertDialog`; Open; an empty catalogue shows "No items found". Logcat and the Dart Tooling Daemon: no runtime errors. |

Two defects found on the emulator were fixed before issue: a number field wrote to its text controller after it was disposed when a side sheet closed ("A TextEditingController was used after being disposed", four times in logcat; fixed in `LiveNumberField`, then checked with a hot reload: no errors), and the confirm dialog for cancelling a closing entry showed two "Cancel" buttons (the action now reads "Cancel POS-CLO-…"). Camera scanning was again not exercised; barcodes were typed.

Issue 6 checks, with the same procedure (hardware GPU mode). Taps and text through `adb`, screens through screenshots, exported CSVs read back with `adb shell run-as … cat`, runtime errors through logcat and the Dart Tooling Daemon.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard (United States, USD, "Test Store") → Add your first item → Dashboard: "Complete your first sale to see your dashboard" with Open Cash Register. Item PARA500, Opening Stock 100 at 2.00, Standard Selling Rate 5.00; register opened; 3 × $ 5.00 sold → `ACC-SINV-2026-00001`. Dashboard, Today: Net Sales $ 15.00, Invoices 1, Average Sale $ 15.00, Items Sold 3.000, Gross Profit $ 9.00 and 60.0%, Taxes $ 0.00, Returns 0, Stock Value $ 194.00; "Set a monthly sales target"; the period bar scrolls sideways. This Month: a trend of 17 days. Sales Trend's table view listed every day. The target link opened Store Profile; 60.00 saved; the goal card showed $ 60.00, $ 15.00 and Achievement 25.0%. Net Sales opened Sales Analytics (Total first, the row marked ●, its line drawn); Tree Type Item Group showed All Item Groups and Products. Its export began with From Date, To Date, Tree Type, Value or Qty, Range. Gross Profit's export: PARA500, 3, 15, 6, 9, 60, 5, 2. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Rail with labels; cards 4 per row; the target link beside Sales Trend; Sales by Item Group, Top Items and Payment Modes in one row. The Gauze bar opened Item-wise Sales with the filter bar in place (Item GAUZE). |
| `Medium_Tablet` | portrait, medium | Rail without labels; cards 4 per row; charts 2 per row. |
| `Medium_Phone_API_36.1` | after the review fixes | Fresh install, one sale; axis labels in the Number Format; Top Items' table row opened Item-wise Sales filtered to the item, its Date column without the time; the export's filter lines named the item (Item, PARA500). No runtime errors. |

Four defects found on the emulator were fixed before issue: the trend's axis started at the sale's value, not at zero; fl_chart's extra end labels overlapped the last regular labels on both axes; Sales Analytics drew nothing after the Tree Type changed (the default rows were taken from the previous result while the new one loaded); the Value filter's label read "Value" (now "Value or Qty", ERPNext's label).

Issue 7 checks, with the same procedure (hardware GPU mode). Taps and text through `adb`, screens through `uiautomator` and screenshots, runtime errors through logcat.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard (United States, USD, "Test Store"); item PARA500, 100 at 2.00, sells at 5.00; session with 500 cash; 3 sold → `ACC-SINV-2026-00001`; the summary offers Print Receipt. The POS Receipt preview: letter head, Sales Invoice, Invoice No. and Date, the line, totals, "USD Fifteen only.", Cash and Change, Code 128. Standard on A4 with 4 columns. Print opened Android's print dialog (ISO A4, page 1 of 1); Share offered `….pdf`. The invoice list and the invoice. Create › Return / Credit Note: 2 of 3 back, Refund 10.00 in Cash, confirmed → `ACC-SINV-RET-2026-00001`, Return; its receipt headed Credit Note with Return Against. Cancel of the sale refused ("A return has been made against this sale…"); the return cancelled; the sale Paid again; PARA500 at 97. Dashboard: Returns opened the list with Return; Invoices then with Paid and Credit Note Issued. Print Settings: the Nearby devices prompt, "No Bluetooth printer is paired", Bluetooth settings opened Android's Connected devices, Save → Saved. Letter Head: a header line added, the preview followed, saved. Recent Orders: Print Receipt and Return on the sale; Return opened the form. Closing entry: "Invoices: 1" opened the list with the POS Opening Entry chip. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Wizard, item GAUZE (50 at 3.00, sells at 8.00), 2 sold. The invoice beside the list, items as a `DataTable`; the print screen with its controls in a side panel. |
| `Medium_Tablet` | portrait, medium | Rail without labels; the return form in one pane. Logcat: no Flutter errors. |

Issue 20 checks, the CLAUDE.txt procedure (`-no-snapshot-load`, uninstall, `flutter run --no-enable-impeller`), hardware GPU mode. Taps and text through `adb`, screens through `uiautomator` (the same semantics TalkBack reads) and screenshots.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard (United States, "TestStore"); items APPL (50 at 2.00, sells at 25.00) and PEAR (no stock, 10.00). Blue accent, no tab pill, hairline above the tab bar, flat bordered cards. Register: "50.000 in Stock", and "Out of Stock" in red (read as "Pear, $ 10.00, Out of Stock"); the Stock list's dot green. One sale; Dashboard cards 2 per row. System Settings › Accessibility › Increase Contrast on, Save: darker accent and separators at once, Paid chip on its green tint; then dark appearance (HC dark). Text size 2.0: the Register shows its list, the cart totals stack, Dashboard cards 1 per row, nothing cut. Logcat: no Flutter errors. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Rail with labels, no pill; the Register grid 4 cells per row beside the cart and number pad. |
| `Medium_Tablet` | portrait, medium | Rail with labels; the grid 2 per row beside the 340dp cart. Text size 2.0: the list instead of the grid, totals stacked, the rail wider with whole labels. Logcat: no Flutter errors. |

Not checked at issue 20: the Dashboard change line on a device (no sale in a previous period; covered by a widget test), TalkBack itself (its tree was read through `uiautomator`), Increase Contrast in light on the tablet.

Issue 21 checks, the same procedure and method.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard (United States, "S2Store"). Tab bar: one filled rounded icon per tab, the selected one in the accent. Setup: a large "Setup" title that collapses into the bar on scroll, grouped inset sections with headers and chevrons. Mode of Payment: chevron Back, a "+" read as "Add Mode of Payment", no floating button. Wire Transfer: grouped fields, the red "Delete Mode of Payment" row last, no Delete in the bar; Delete opens an action sheet over the tab bar (title, body, red Delete, Cancel); swiping it down leaves the record. Name emptied and Save: no dialog, the banner "Fix 1 field to save." and "This field is mandatory."; typing removes the banner. Back with changes: the "Unsaved changes" sheet with red Discard Changes; Cancel keeps the form, Discard Changes leaves. Text 1.3: "Sales Taxes and Charges Template" on two lines in the expanded bar, not cut; text 2.0: the standard bar ("Sales Taxes and Ch…"), the grouped rows grow. Register: the compact bar, the menu behind a horizontal ellipsis lists Recent Orders, Save as Draft, Close Register…. Invoices and Dashboard: large titles. Dark: black grouped background, #1C1C1E cells. Item APPL (50 at 2.00, sells at 25.00): the Item form's sections grouped, "Delete Item" ends the Details tab. A sale (ACC-SINV-2026-00001); the invoice's ellipsis › Cancel opens the action sheet, Cancel leaves it Paid. Logcat: no Flutter errors. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Wizard ("TabStore"). Setup beside a page: the grouped workspace with a large title and no Back, the page's form in two columns, grouped, with the red Delete row; Delete opens a dialog with a red Delete `TextButton` and Cancel; a tap outside and Back both close it with no change. Stock › Item › Add Item: the Item list beside the form shows a large title and "+", and the only Back is the form's (D-95). |
| `Medium_Tablet` | portrait, medium, text 2.0 | The Mode of Payment form grouped, Delete row whole, rail labels whole. Logcat: no Flutter errors. Settings reset (text 1.0, rotation auto) and both emulators shut down. |

Not checked at issue 21: TalkBack itself (labels read through `uiautomator`: "Add Mode of Payment", "Fix 1 field to save.", the sheet's rows), Increase Contrast with the new grouped screens (the tokens are unchanged since issue 20), "Remove animations" (session S4), a real device.

Issue 22 checks (2026-12-03), the CLAUDE.txt flow (`-no-snapshot-load`, uninstall, `flutter run --no-enable-impeller`), taps and text through `adb`, screens read through `uiautomator` and screenshots.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard: "Restore from Backup", "Your Store", "All Set", "…until a Tax Profile is made the Default.", "Add Your First Item". Setup: Store Defaults, Register Settings, Payment Method, Sales Settings, Tax Profile, Item Tax Rate, Receipt Header, Receipt Title, Document Numbering. Document Numbering's list: Sales Invoice, Refund, Stock Movement, Stock Count, Open Register, Close Register, Item; Stock Movement keeps `MAT-STE-.YYYY.-`. Register Settings: Apply Discount On "Total", Print Format "Receipt". Data Import: an old-header CSV (Item Group, Default Unit of Measure) refused with "This file uses the old column names. Download the new template."; a new-header CSV (Category, Default Unit) imported item APPL. Stock: Category, Option, Stock Movement, Stock Count, Location; an empty list reads "No Stock Movement has been added yet."; a Stock In of 50 at 2 posted ("Post this document?", chip Posted, action Void) as MAT-STE-2026-00001; Stock History's Document Type reads "Stock Movement". A sale of 3 (Subtotal, Total, Change Due) as ACC-SINV-2026-00001; the receipt preview prints Subtotal, Total, Change Due. A refund of 1 ("Post this refund?", chip Refund; the sale shows Refunded) as ACC-SINV-RET-2026-00001; the Refund filter chip lists only it (stored status unchanged). Void on the refund: the action sheet reads "Void ACC-SINV-RET-2026-00001" over "Cancel" (issue 21's open wording item); chip Voided; Print says "Voided invoices cannot be printed. Turn on Allow Print for Voided in Print Settings." A Stock Count fetched from Stores and posted as MAT-RECO-2026-00001; its list row reads "Stock Count · 12/03/2026". Text 2.0 and dark: the Stock workspace and the Item form's Inventory tab (Costing Method, Allow Selling Below Zero, Default Location, "Read-only: this item already has stock history.") whole. Run log: no Flutter errors. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Wizard in the new words. Setup beside Payment Method: rows "Cash · Cash", "Credit Card · Bank", "Wire Transfer · Bank" (types through the label map); Wire Transfer's Type "Bank"; "Delete Payment Method" opens the dialog "Delete Wire Transfer? This cannot be undone." with Cancel and a red Delete; Cancel kept it. Run log: no Flutter errors. |

Not checked at issue 22: TalkBack itself, Increase Contrast (no colour changed), "Remove animations" (S4), the Standard PDF and 58mm thermal widths on a device (the receipt text tests cover wrapping), Data Export's file, a real device.

Issue 23 checks (2026-12-03), the same flow; taps and swipes through `adb`, screens read through `uiautomator` and screenshots; haptics read from `dumpsys vibrator_manager`.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard ("S4Store"); item SOAP (opening stock 20 at 10, selling 25) from Add Your First Item. Register: two taps on Soap put 2.000 × $ 25.00 in the cart; swiping the line left emptied the cart and showed "Removed Soap" with Undo over the bottom of the cart (gone after the default four seconds); Undo put the line back, 2.000 × $ 25.00 = $ 50.00. The line's detail opened at half height with its grabber; dragging the grabber up opened it to full height (TalkBack label "Collapse"), a tap on it brought it back to half ("Expand"). Checkout and Complete Order posted ACC-SINV-2026-00001. The vibrator log lists one effect from the app at each add-to-cart (13:39:18, 13:39:20, 13:39:57, 13:39:58) and one at the sale's completion (13:40:55). Dashboard: Net Sales, Invoices, Average Sale and Gross Profit on top; "More, Collapsed" opened to Items Sold 2.000, Taxes, Refunds 0, Stock Value $ 180.00; Sales Trend's "Show as Table" showed 12/03/2026 $ 50.00 in the card with "Show as Chart"; the Products row of Sales by Category's table opened Sales by Item. With "Remove animations" on (the three animation scales at 0), text 2.0 and dark: Register Settings, the Dashboard (the table toggle above Value / Quantity, no overflow); then Increase Contrast on: the Register's half-height item sheet. Run log: no Flutter errors. Settings reset afterwards. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Wizard ("TabS4"); item PEAR. Register: selector, cart and number pad; a cart line swiped away showed "Removed Pear" / Undo across the bottom, and Undo restored it. Sale ACC-SINV-2026-00001. Dashboard: the four figures in one row, More opening to Items Sold, Taxes, Refunds and Stock Value in one row. Run log: no Flutter errors. |

Not checked at issue 23: TalkBack itself (labels read through `uiautomator`; the chart table's rows are separate buttons in a widget semantics check), whether a page transition actually fades on the device (a widget test covers it; a screenshot cannot catch a transition), the refusal vibration (code path covered, not triggered on the device), a real device.

Issue 24 checks (2026-12-03), the same flow; taps and text through `adb`, screens read through `uiautomator` and screenshots, the export read with `run-as`.

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard ("P23Store"). Location: "All Locations" with "Main Store"; Category: "All Categories" with Products and Services; Price List: "Standard Prices". Store Defaults: the locked Default Currency reads in grey #636366 with "Set on Store Profile." under it. Item SOAP (opening stock 10 at 4, selling 25): the locked Default Unit reads in the same grey. Stock Settings › Allow Selling Below Zero on; item TAPE (no stock, selling 30). One sale of both, ACC-SINV-2026-00001. Dashboard: Sales by Category violet, Top Items olive, Payment Methods magenta; no blue. Gross Profit: the note above the table, TAPE's "No buying rate or unit cost." under "Cost Warning". Stock History's export: "Stock Movement" and "Sales Invoice" in the Document Type cells, numbers raw. Dark: Stock Settings' locked Default Costing Method readable. Run log: no Flutter errors. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Wizard ("TabP23TabStored", a typing slip); Store Defaults beside Setup: the locked Default Currency in grey; Price List "Standard Prices". Run log: no Flutter errors. |

Not checked at issue 24: the locked switch rows on the device after the `disabledColor` change (made after the phone run; the theme test covers it), five Sales Analytics lines at once (two items were sold; the slot test covers it), the version 1 to 2 step on a device (the backup test covers it), Increase Contrast on the device (the theme tests cover all four themes), TalkBack, a real device.

One defect found on the phone was fixed before issue: the cancel confirmation showed two "Cancel" buttons (the action now reads "Cancel ACC-SINV-…"). No thermal printer was available (P-18); camera scanning was again not exercised.

Issue 4: two defects found on the emulator were fixed before issue: the Default Unit of Measure was blank when a new item form first opened (the form now waits for its choices, D-22), and the report totals row crashed reports whose first column is a date. Camera scanning and photo capture were not exercised (no camera image on the emulator); barcodes were typed, as a hardware scanner types them.

Issue 25 checks (2026-12-04), run the CLAUDE.txt way (cold boot, `adb uninstall`, `flutter run --no-enable-impeller`); taps and text through `adb`, screens read through `uiautomator` and screenshots:

| Device | Window | Observed |
|---|---|---|
| `Medium_Phone_API_36.1` | 1080x2400, compact | Wizard Region: Country "United States" preselected (en-US device), "USD · US Dollar" under it; the dropdown lists only Philippines and United States; picking Philippines shows "PHP · Philippine Peso". Store "PHStore". Item SOAP: opening stock 10 at 4, selling rate typed `1,234.5` reads as `₱ 1,234.50`. The opening stock is a posting: Store Profile's Country and Default Currency are greyed with the lock note. System Settings: Language, Time Zone, Quantity Decimals, Rounding Method, Number of Backups, Increase Contrast only. Currency: code, Smallest Currency Fraction Value (set to 0.25, saved), preview `₱ 1,234.50`. Sale ACC-SINV-2026-00001: every amount `₱ 1,234.50`; receipt date `12/03/2026 8:11 PM`; In Words "PHP One Thousand, Two Hundred And Thirty-Four and Fifty Centavo only."; Invoices list `12/03/2026 8:11 PM · ₱ 1,234.50`. Stock Movement posting date: calendar starts on Sunday, typed field reads `12/03/2026`; the time picker shows AM/PM. Run log: no Flutter errors. |
| `Medium_Tablet` | 2560x1600 landscape, expanded | Wizard: United States preselected, "USD · US Dollar"; store "USStore". Store Defaults: "USD · US Dollar" (P-19 gone). Store Profile before any posting: picking Philippines turns Default Currency into "PHP · Philippine Peso" at once, note "Follows the Country."; after Save, Store Defaults reads "PHP · Philippine Peso". Run log: no Flutter errors. |

Not checked at issue 25: the 0.25 cash rounding on a sale (Add Discount is off by default and 1,234.50 is already a multiple; the rounding code is unchanged and tested); whether the emulator's 24-hour setting had reached the app when the time picker was opened (the status bar still read 8:13; the widget test covers the override); an older store's data on a device (the widget test covers Philippines with USD).

### 10.6 Code review

| Check | Tool | Result |
|---|---|---|
| Fallow (the project's named review tool) | `fallow dead-code`, `dupes`, `health` | "No issues found". Not meaningful: Fallow analyses TypeScript and JavaScript only. It found one file to analyse, the generated `graphify-out/graph.html`, and no Dart. |
| Unused code | `flutter analyze`, `dart fix --dry-run` | No issues; nothing to fix |
| Unused public declarations | Script over `lib/` | No dead code found. Every public declaration with no caller elsewhere in `lib/` is foundation code awaiting its feature milestone, and is covered by tests, directly or through the widget that uses it. |
| Unused dependencies | Script over `pubspec.yaml` | Six packages declared for later milestones (section 5.4); kept by design |
| Import cycles | Script over `lib/` | None between Dart files. `setup.drift` and `stock.drift` imported each other until issue 3 (D-5). |
| Over-engineering | Manual audit of all hand-written code | Nothing worth cutting. One unused constant, `AppSpacing.xs`, kept as part of the spacing scale. |
| Formatting | `dart format` | One test file reformatted |

Issue 2. The project names "flutter review" and Ponytail. No tool by that name exists, so the review was `flutter analyze`, `dart fix`, and the code-review skill: two independent reviewers of the working tree against `97bfd33`, one for standards (R1 sections 5 to 7 and a code-smell list), one against R2. Findings were fixed with the smallest change at the cause.

| Finding | Fix |
|---|---|
| Currency form saved Smallest Currency Fraction Value as 1 in `#.###,##` stores | The field shows the value in the Number Format |
| "7.5" typed in a `#.###` store saved 75 | `parseNumber` checks group sizes (D-26) |
| Deleting a tax row left later Reference Row # on the wrong row | `removeTaxRow` renumbers |
| Backups page offered 1 to 20 backups; System Settings allows more | Range follows the stored value |
| Errors other than refusals were not shown; a failed restore could leave the database closed | `attempt` shows any error; restore always reopens the database |
| A blank Abbreviation named backups "-backup-…" | `StoreProfile.abbr` falls back to initials |
| `.FY.` accepted in a naming series | Refused with a message |
| `modified_at` not set on three updates | Set |
| Screens queried the database directly; the Currency mapping existed twice | Query methods; `CountryInfo.toCurrency()` |
| Raw error text untranslated | Through a message |
| Emulator: wizard card filled the tablet height; Price List blank on first open; a Back arrow beside pages on tablets; Try it Total off a 360dp screen | Fixed (D-22 for the second) |

Left as they are, with reasons: link fields as dropdowns (D-20, P-11); stored option values untranslated (P-11); `FieldGrid` on pane width (D-21); the import log lists imported records only; the extra stock checks in Data Import (D-25); judgement-call code smells (three similar master pages, page slugs listed twice, short names).

Issue 3. Same process: `flutter analyze`, `dart fix`, a Ponytail review of the diff ("lean already", net −617 hand-written lines), and the code-review skill with a standards reviewer and a spec reviewer against `d5b4836`. No hard violations; fixes made with the smallest change at the cause:

| Finding | Fix |
|---|---|
| Every master delete ran the Default Price List check, so deleting a Tax could be refused for a price list reason | `deleteMaster` runs it only for `price_list` |
| A stored choice no longer offered (a Mode of Payment or Terms disabled since) showed blank and was written back on Save | `SinglesForm` reads such a value as blank; one widget test |
| A blank Default Mode of Payment read as blank, against its comment | Blank reads as Cash |
| SET-A14's delete case beside another enabled list was not tested; SET-A16's test had no label | Added; labelled |
| `c` and `_text` named vaguely | `choices`, `_optionalText` |

Left as they are, with reasons: the POS Settings choices are queried inside a UI provider, as the Selling Settings page already does; the `check()` helper exists on one page only; option strings appear in the page and in `PosSettings` comments; the choices provider is a `FutureProvider` (only one Setup page is open at a time, so the choices cannot go stale under it).

Issue 4. `flutter analyze`, `dart fix`, a Ponytail review (six findings, about −105 lines, all applied: an unused helper, a nine-thunk `copyWith`, a duplicate document list widget, a duplicate stream, a duplicate `exists` helper, an unused enum field), and the code-review skill with a standards reviewer and a spec reviewer against `65f427a`. Fixes, each at the cause:

| Finding | Fix |
|---|---|
| A serial number listed twice, or on two lines, was accepted | `LineProblem.duplicateSerial`; test |
| An old negative entry blocked every later posting of that item and warehouse | Negative stock refused only from the changed posting onward (D-33); test |
| Auto Fetch ordered serial numbers by `modified_at` | By when the unit came into the warehouse |
| STK-R10 step 3 and STK-R13's group walk had no database caller | `priceFor`, `itemTaxTemplateOf`; test |
| STK-R19: expiry neither mandatory nor defaulted; the batch form offered non-batch items | `saveBatch` defaults or refuses (`Refusal.expiryRequired`); pickers list batch or serial items only; test |
| A new Material Transfer started with source = target | Target cleared when switching to Transfer |
| Screens ran raw SQL | Queries moved to `data/stock_lists.dart`; the item strip became a provider |
| Submit was a `TextButton` | `FilledButton` (tonal) |
| Reconciliation quantity difference rounded at 9 decimals | Float Precision |
| A recost rewrote a Stock Entry without `modified_at` | Set |
| The posting-time rule was spelled out in four places; amended names in two | `postingSetByHand`, `amendedName(table, id)` |
| `core/widgets/adaptive_shell.dart` imported the stock feature | The router passes the count (D-38) |

Left as they are (issue 4), with reasons: forms read their own initial values with typed drift selects (only raw SQL was moved); `ReportTable` is no longer a `DataTable` (D-31); stored option values show as stored (P-11); stock refusals live in the app's one refusal enum (D-19) and carry positional arguments; the Default Valuation Method lock and the serial checks when cancelling an Issue or Transfer go slightly beyond R3 and follow ERPNext; the two document forms' confirm-save-run helpers stay separate because they save different things.

Issue 5. `flutter analyze`, `dart fix`, a Ponytail review (four findings, all applied: the cart re-read Stock Settings and the warehouse name from the database instead of the providers it had; an alias for redraw; a parameter of the closing page that only ever held one value; an `async` function with no `await`), and the code-review skill with a standards reviewer and a spec reviewer against `6ed71b8`. Fixes, each at the cause:

| Finding | Fix |
|---|---|
| A refused Complete Order (an expired batch) left the cart holding the id of a draft the transaction had rolled back; every later save was refused | `_keepOnFailure` restores the draft id; test: the same cart completes after the batch is changed |
| A discount on Grand Total put its rounding remainder on the Grand Total only, so Net Total + taxes was a cent short | The remainder goes to the last tax row (D-41); test (3 × 100, 8%, 10 off: 290.73 + 23.27 = 314.00) |
| The selector showed no price for an Item Price stored with the stock unit's id | The query takes either form |
| Grid columns came from the width alone (3 on a wide phone, 2 to 3 on a narrow Expanded window) | 2 on Compact, 2 to 3 on Medium, 4 or more on Expanded |
| Medium side sheets covered the cart | Leading edge (D-47); widget test |
| The payment panel showed the amount to pay under "Grand Total" | Grand Total and Rounded Total |
| A discount above Max Discount was refused only at Submit | Refused as it is typed, in the fields and on the number pad, with the reason |
| The opening was a card on Compact | An `AlertDialog` |
| Enter with one matching item added it even with Automatically Add Filtered Item To Cart off | Removed |
| The sale cost re-sync rounded in SQL; quantities totals were stored unrounded; some `flt` calls used the default Rounding Method | `flt` with the Rounding Method in force, everywhere in the feature |
| Number pad keys were about 44dp high on a phone | At least 48dp |
| The In Words test was under the POS tests | `test/core/numbers/in_words_test.dart` |
| The UOM menu could be built before the unit names had loaded (D-22) | It waits for both |
| A number field showed no error for text that is not a number | It shows "not a number" |
| The merge rule lived in the cart notifier; `({Sale sale, String name})` written six times; `pad` and `_line` named vaguely | `addToSale` in `logic/sale.dart` with a test; `Submitted`; `numberPad`, `_lineRefusal` |

Left as they are (issue 5), with reasons: Complete Order and Open submit without a dialog (D-39); Action on New Invoice applies when a held order replaces unsaved changes, the one place ERPNext's POS starts another invoice over a changed one; tapping an empty payment mode fills the amount due (D-48); the sale cost follows the ledger after backdating (D-44); serial and batch checks report one at a time (D-49); building the payment list for `settle` appears in four places; the data layer builds its own `Formats` because it cannot read providers; the stock check exists in the cart (on add) and in the Submit checks; option texts such as "Net Total" are stored as text (D-6).

Issue 6. `flutter analyze`, `dart fix`, a Ponytail review (two findings, about −10 lines, both applied: a switch repeating `_groupByText`; a one-caller helper), and the code-review skill with a standards reviewer and a spec reviewer against `861d78d`. Fixes, each at the cause:

| Finding | Fix |
|---|---|
| A 14dp bar was the only way to open Item-wise Sales from a chart (R1 §7.2, 48dp) | The bars' touch area widened to 48dp; the group and item tables open it on a row tap (D-59) |
| Axis labels used `NumberFormat.compact`, ignoring the Number Format (DSH-R11) | Through `Formats`, whole numbers without decimals |
| The dashboard showed a raw error text | A message, then the error |
| Sales Analytics drew a line in the error colour, which means "down" on the cards; R5 §5 names primary, secondary, tertiary and their containers | Those colours (D-58) |
| The dashboard screen and the report pages imported each other | `bucketLabel` and `percent` moved to `dashboard_charts.dart` |
| Nine item groups gave nine bars and no Other ("top 8 and Other") | Other from the ninth |
| The cost flag would mark a price-only credit note, which R5 says has no cost | Returns are not flagged (D-57); test |
| The export wrote values unrounded, such as an average rate at full float length | Rows rounded as shown before the table and the export |
| The export's Item and Item Group lines read the lists once and could be blank on a phone | The page watches them |
| Item-wise Sales' Date column showed the time | Date only |
| `_totals`, the per-line tax split and A19's "nothing else changes" were not tested | Totals % in a widget test; a two-line invoice; A19 also checks the group chart and the trend |

Left as they are, with reasons: Export sits in the report's filter row, not the app bar (R5 §5), as in every stock report (D-31); `SalesReportPage` reads the database directly, as the stock reports do; month labels are English (`yMMM`), as dates are (D-7); `achievement` lives in `data/` beside its query; switches on `SalesReport` stay in the page rather than on the enum; a `bool` for Value or Quantity; `ReportRows` and `subtreeIds` come from the stock reports; the group indent is made in the data layer, which also returns the depth; a group bar against its drill-down (D-56); `ReportFilters` reused by the stock reports (D-60).


Issue 7. `flutter analyze`, `dart fix`, a Ponytail review (six findings, about −40 lines, all applied: four invoice fields never read, a one-caller PDF wrapper, a second status-label switch, a hand-built filter beside `copy()`, a desktop-only exception branch, two helpers made public for no caller), and the code-review skill with a standards reviewer and a spec reviewer against `861d78d` (plan 05 files only). Fixes, each at the cause:

| Finding | Fix |
|---|---|
| Raw receipts printed `2 ? USD 1.50`: × is not ASCII | `printable` maps × to x; a test runs the clean step |
| Saving Print Settings with Bluetooth off wiped the saved printer | The saved printer stays a choice (D-76) |
| The Receipt printer button ignored the Letter Head switch | `printRaw(letterHead:)` |
| A sale made without a letter head printed none (INV-R14 "else the default") | `invoiceView` falls back to the default; test |
| An open list kept old filters when a new link arrived | The list is keyed by its query (D-72) |
| The closing entry's session filter was invisible and stuck; its link listed drafts and cancelled invoices | A removable session chip; the link names the submitted statuses |
| The Standard PDF printed In Words after the payments (INV-R18) | Before them |
| A serial return line's quantity stored without `flt` (C-8) | `flt` |
| Literal text on the test receipt (C-6) | Messages |
| The raw pipeline, scan-to-open, the "return exists" SQL, the warehouse filter, the totals block, the day text and a default were written twice | One each (`receiptJob`, `reportRaw`, `openScanned`, `_returned`, `usable`, the layout's totals, `toStorage`, `rawCharsPerLine`) |
| Invoice paths built by hand in eight places; the PDF guessed numeric columns from the column count | `invoicePath`, `returnPath`, `invoicesLink`; `PrintDoc.numeric` |
| Names: `refund` / `refundAmount`, `PosScreen.edit`; a misplaced doc comment; three unused messages | `refundPaidIn`, `heldOrderId`; moved; removed |

Left as they are (issue 7), with reasons: status names stay strings (C-11); the `#,##,###.##` literal and the three `_now` helpers; `_followRename` beside the price list's rename carry (other keys and tables); the symbol-to-code replacement exists for the PDF font and for the printer, two different limits; `from` / `to` passed together in one call site; the ESC/POS and receipt tests live in `print_layout_test.dart`; the detail pane's Back arrow on Expanded, as the stock and setup pages nested under their workspace have.

Issue 8. `flutter analyze`, `dart fix`, a Ponytail review ("Lean already": the diff itself removed eleven duplicated validate blocks and two hand-made row-editor button rows), and the code-review skill: a standards reviewer and a spec reviewer of the working tree against `6749be6`. Fixed:

| Finding | Fix |
|---|---|
| The Item form's new rules lived only in the UI, and the data layer skipped a negative opening silently (D-19) | `maxDiscountOk` in `stock/logic/stock_rules.dart`, used by the form and Data Import; `_openItem` passes a negative quantity on, so the entry's line checks refuse it |
| `1e12` written twice, once as its own fallback | `maxNumber` in `core/numbers/format.dart` |
| The refusal's message key did not follow the `refused*` names | `refusedNegativeOpeningAmount` |
| A bad number on another Item tab escaped Save: `TabBarView` disposes tabs out of view | `_KeptAlive` (now `FormTab`, D-104) keeps the tabs built (D-82); the widget test saves from another tab |
| Comma-decimal countries missed | Paraguay, Chad, Comoros, Haiti (D-80) |

Left as they are (issue 8), with reasons: the `showProblems` then `return false` lines in eight save handlers (two lines each); the Item form's own Opening Stock message beside the data layer's refusal (that text names a switch the form does not have); a switch or dropdown alone not counted as a change (D-78); the Item form keeps its own Scaffold (for its tabs) instead of `FormPage`.

Issue 12. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed), a Ponytail review ("Lean already. Ship.", net −0) and a read of the diff. Two findings, both in the theme fix (D-98), both fixed before issue: the first version took `theme.textTheme.bodyMedium`, which has no size until `Theme.of` localises it (caught by the new widget test: size null); the second took the typography's geometry, which has no colour, and Material 3's ListTile sets none by default, so the amount drew almost invisible (caught on the phone emulator; the test now also checks the colour). Left as they are, with reasons: the geometry is the English one (the app is English only, §12.2); a selected cart line's amount now takes the selection colour like its title, as ListTile intends; a blank Live field applies 0 while being retyped, as typing 0 would.

Issue 13. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed), a read of the diff and a Ponytail review (one finding, applied: the payment panel's `LayoutBuilder`, there only to read the panel's height for the refusal's cap, replaced by a third of the screen's height; net −2 lines). The emulator found one defect in the first version of the `ReportTable` fix, fixed before issue: rows sized by `textScaler.scale(48)` were still cut at text size 2.0, because Android scales large sizes less than small ones; rows now hold two measured lines (D-102). The new checkout test also showed the Checkout heading overflowing at 2.0 with the test font; it is `Flexible` now. Left as they are, with reasons: `ReportTable` measures on every build (one `TextPainter` per column; marked `ponytail:`); its `LayoutBuilder` stays, as a tablet pane is narrower than the window.

Issue 14. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed), a read of the diff and a Ponytail review ("Lean already. Ship.", net −0; one possible shrink in `ReportTable`'s two width folds left, a line at most). The first `ChartCard` fix used `Wrap`; the tablet's `IntrinsicHeight` grid could not lay it out (found by the tablet widget tests), so the header is an `OverflowBar`. Every new test was run against the old code first and failed there. Left as they are, with reasons: the local `box` alias in both `_FilterBar`s (one line each; renaming fifteen call sites adds nothing); `DefaultMaterialLocalizations` under the picker (the app is English only).

Issue 15. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed), a read of the diff and a Ponytail review ("Lean already. Ship.", net −0). Every new test was run against the old code first and failed there; the toggle test at first ran at text size 2.0, where both segments hit their half-width cap and the old code passed, so it runs at 1.0. The axis fix was made only after the phone emulator showed "10" past the chart at 2.0. Left as they are, with reasons: `Scrollable.ensureVisible` in Done (one line; it reaches a field scrolled away in a long sheet); `ensureVisible` is not added to Save, where the tab switch animates at the same time.

Issue 16. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed), a read of the diff (no findings; checked: a Barcode Type change re-validates the code, the text filters keep their state when the sheet rebuilds, Backups still uses the database for Back up now) and a Ponytail review (one shrink, applied: `serialLedgerReport`'s empty-text guard, since `'%%'` matches every row; net −1). Every new test was run against the old code first and failed there for the reason it checks.

Issue 17. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed); a Ponytail review (two shrinks, applied: `dbTickProvider`'s explicit type and import, and Global Defaults reading `submittedProvider` without one more nested `_when`, which had re-indented the whole form); a standards review (no hard violations; taken: the sales reports use the existing `salesTickProvider`, `_check` renamed `_autovalidate`, the test's 48 explained; left: the refusal shape repeated in `DiscardGuard` and `RowEditorBody`, older than this issue) and a spec review (taken: a read-only field's value was not greyed by `InputDecorator`, now a disabled `TextFormField`; the title test also checks the chip left the app bar; a refused Save got its own test). The phone emulator showed the first #1 fix still overflowing by 1 px; a widget test reproduces it ("overflowed by 20 pixels", the tester's figure) and passes on the final fix. Every new test was run against the old code first and failed there.

Issue 18. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed); a Ponytail review (lean already, nothing to cut); a standards review (no hard violations; left, with the reason: the Stock Ledger case sits in the Dashboard test beside the Item-wise case it mirrors, and the settings test in `app_test.dart` beside the other Global Defaults tests; the repeated add-to-cart steps in the POS tests are older than this issue) and a spec review (all four items implemented, no scope creep; taken: Global Defaults showed "Set on Store Profile." for a frame before the lock was known, now no note until then; STK-R43 says the hidden tab too; left: Stock Balance, Quick Stock Balance, Sales Analytics and Gross Profit have no hidden-tab test of their own, as they share the tested code; the three sales reports were checked on the phone emulator instead). Every new test was run against the old code first and failed there.

Issue 19. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed); a Ponytail review (the new test lost an assertion that checked nothing and builds its Rate finder once, applied); a standards review (no hard violations; taken: the number pad chose its snackbar by value, so a Rate above 100 refused for Max Discount would have said "Rate cannot be negative.", now by field; left, with the reason: the refusal rule appears in `setPrice` and in `ItemDetail`'s field checks, as the Max Discount rule already did; `setPrice` still returns a `bool`; `ref.container.read` silences the debug check rather than removing the cycle, D-112) and a spec review (taken: the Price List Rate field had no check, so a refused change was silent, now it shows the message; with a Price List Rate of 0 a discount above 100% was accepted, now refused; left: only the sheet's Discount (%) has a widget test, as all six entry points share `setPrice`; a held draft is not re-checked, D-112). The new test was run against the old code first and failed there.

Issue 20. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed); a Ponytail review (`_StockText`'s style parameter cut, applied); a standards review (taken: `WindowSize` and `largeText` read once in the item selector; one `bySelection(on, off)` helper for the bars and the switch; the redundant `bodyMedium` styles deleted (the default text style); `Colors.white`, `black`, `transparent` instead of hand-made constants; the test date through `toStorage`. Left, with the reason: the chart series' accent (P-22, S4's dashboard work); plan 00 §7 still describes the old theme (R12 Q8 updates it later); `StatusColors` in `core/widgets/` beside `status_chip.dart`; the column numbers are named in D-116); a spec review against R12 (taken: Expanded follows the pane too and both wider classes fall back to the list when fewer than two cells fit; the Stock list's stock dot was the accent, now green. Left: the snack bar and tint contrast checks go past the plan's list, kept).

Issue 21. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed). A Ponytail review: lean, nothing cut (the two `SliverAppBar` branches are different constructors; the `DeleteRow` case in `groupedChildren` is what lets the Item form end a tab with it). A standards review. Taken: the Checkout panel's hand-made chevron became `BackButton`, so it follows the theme. Left, with the reason: R1 §6.1's "Cancel asks in an `AlertDialog`" (Q13 supersedes it on phones; plans stay history, Q8, recorded in D-119); `GroupedSection` in `form_kit.dart` beside `MasterList` and `FormPage` (16 files already import the kit); the Setup and Stock workspaces' near-identical sections (the shape was already duplicated; the Stock one carries a badge); `surfaceDim` named in four places (it is the documented role, D-113); the nine delete confirmations (the destructive flag is the only change; S3 rewrites their messages); `thing` beside `onDelete` (matches the "Add {Thing}"/"Delete {Thing}" messages). A spec review. Taken: chevrons on the Item form's "Variant Of" and variant rows. Checked on the phone, not changed: a two-line large title at text 1.3 is not cut (D-118). Left: the search bar and filter chips now scroll away with the rows (D-118), a section's fields share one cell (D-121), the Low Stock row keeps its badge instead of a chevron, the field scroll moves only the field's own list.

Issue 22. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed). A Ponytail review: one line shrunk (a local used once in Data Import's refusal); `paymentTypeLabel` maps English to the same English and stays (Q18 and C-6 ask every stored value through a map). A standards review. Taken: the old-header refusal, written three times, moved into `pickCsv` (D-123); the tests moved to the files that mirror `lib/` (`stored_labels_test.dart`, `data_import_test.dart`); the new imports sorted. Left, with the reason: R1 §3.1, §3.5, §6.1, §6.5 and §7.1 still name ERPNext's words (the plans stay history, Q8; plan 00 §7 is updated in S4); keys such as `warehouse` hold the new words (keys stay, decided in R12 §3); the stock CSV columns are literals in their pages (each page owns its own three or four columns); option lists beside their label maps (one line each); `NamedMasterForm.choice` stays a record. A spec review. Taken: the Item list's empty state said "No orders match." (it shared `emptyList` with Recent Orders; now `emptyThing`); the Try It table and the Stock Count list showed stored values (now `chargeTypeText`, `_purposeText`); `itemTaxTemplateHelp` still said "template"; the header-matching test lost its Category case (restored). Left: the empty state reads "No {Thing} has been added yet." rather than "No {things} yet." (record names are singular titles; glossary nouns keep their capitals inside sentences, R12 §6 rule 4); the old-header refusal is tested at `usesOldHeaders` and checked on the phone, not through the file picker. Found on the phone and fixed: "Import Log", "Shelf Life in Days", "Print with Letterhead" (Apple's title style lower-cases short prepositions).

Issue 23. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed). A Ponytail review: the half-height sheet's copy of `showModalBottomSheet` folded into the one call (one `body` builder); a redundant guard in `CartNotifier.restore` removed. A standards review. Taken: bottom sheets no longer slide up under "Remove animations" (`sheetAnimationStyle: AnimationStyle.noAnimation`); `ChartCard`'s `_table` renamed `_showsTable` and its `w` alias removed. Left, with the reason: tabular figures are on the four places S4-4 names plus the chart tables (Roboto's digits are near-tabular already; the rest when a screen shows misalignment); the reduced-motion conditional appears in two files (one line each); `HapticFeedback.vibrate()` in both refusal branches of `attempt`; "Low Stock: n" joins two messages, as "Total Quantity: n" does; the More disclosure's chevron takes the accent when open (it is a control). A spec review. Taken: the grabber of the half-height sheet only dragged it down (the modal sheet's own handle); `_DetentSheet` now draws its own grabber, which drags between half and full height and switches on a tap, and the sheet no longer closes when it returns to half height (`shouldCloseOnMinExtent: false`), both found through the new widget test; the Undo SnackBar would have stayed until dismissed (Flutter keeps a SnackBar with an action) and covered Checkout on a phone, so it now uses the default duration (`persist: false`); plan 00 §7.1 keeps, in a short table, the rules of the old standard that are not about Material (child table, mandatory and number fields, field errors, report). Left: §7.2 (rail labels at Medium) and §7.3 (destination wording) were updated with §7.1 because they described the old standard.

Issue 24. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed). A Ponytail review: the colour-slot search shrunk to one expression; nothing else to cut. A standards review. Taken: the chart colours moved from literals in `status_colors.dart` into `AppTheme`'s tokens and `StatusColors.chart` (C-5). Left, with the reason: the two one-line disabled `style`s (`LiveNumberField`, `FieldKind.info`; a helper would be longer); the stock report's `exportAsShown` set repeats which kinds `_format` maps (three kinds, next to it); the slot search kept as one expression (Ponytail's choice); the seeded-name rename and the D-31 change are the owner's decisions, recorded here (D-122, D-135, D-136). A spec review. Taken: a gold series sat near the warning orange, now olive; the missing locked number-field test added; on the device, locked switch rows were still at 38%, now `ThemeData.disabledColor` (D-133). Left: Payment Methods on slot 3 rather than 0 (four charts, four colours, D-137); `hintStyle` locked too, for consistency.


Issue 25. `flutter analyze` (no issues), `dart fix --dry-run` (nothing), `dart format` (0 changed). A Ponytail review: the one-use `dateFormatHint` constant inlined; `firstDayOfWeekProvider` and the weekday parameter of `weekStart` now always carry Sunday but stay, as the owner's plan says; the Currency page's preview stays (the plan keeps it; it is the page's only sight of the symbol). A standards review (no hard violations). Taken: the "CODE · Name" currency label written three times became `CountryInfo.currencyLabel` and one `_currencyLabel` lookup; stale comments that still named the Number Format or System Settings' First Day of the Week; a test that wrote a value it never checked. Left: the `systemDates`/`_SystemDates` names (they still mean "the app's date picker settings"); `Formats.date`/`time` as thin wrappers (every screen formats through `Formats`); `beforeSave` adding `default_currency` to the saved values (documented at the call); the `'US'` fallback literal (the asset test pins the data); `lockedAfterSubmit` ("…posted in this currency.") under Country too, as the plan says. A spec review. Taken: Store Profile showed and, on any Save before a posting, wrote the Country's currency even for a store from before D-138 that had chosen another (Philippines with USD); the currency now follows the Country only when the Country is changed (test added, red first). Left: the plan's verification grep also finds the deliberate "old keys are ignored" comment and tests. Found by the test suite: a bundle-cached `loadString` Future outlived the widget test that started it and hung the next test's settings pages; the loader now passes `cache: false`.
---

## 11. User documentation

What the store owner can do with this build.

**Install.** Install the APK on an Android 7.0 or later phone or tablet.

**First start.** The app opens on the **Welcome** wizard.

1. **Language.** English is the only language. Tap **Next**. Moving from another device? Tap **Restore from Backup** and pick a backup file instead; the app opens on that store and skips the other steps.
2. **Region.** Your device's country is filled in. Tap **Country** to search for another. The currency follows the country; tap **Currency** to change it. The preview shows how dates and amounts will look. Tap **Next**.
3. **Your Store.** Type the store name. The abbreviation is suggested from its initials; it names your backup files. Tap **Next**.
4. **All Set.** Tap **Open Cash Register** or **Add Your First Item**. The app creates the store's starting records: the currency, the "Main Store" location, categories, units, the "Standard Prices" price list, and the Cash, Credit Card and Wire Transfer payment methods. Sales are tax-free until a Tax Profile is made the Default.

**Navigation.** The app shows five destinations. On a phone they are in a bar at the bottom. On a tablet they are in a rail at the side, with labels.

| Destination | Today |
|---|---|
| Register | The cash register; see below |
| Invoices | Every sale and refund: find, read, print, refund, void; see below |
| Stock | Items, prices, locations, stock movements, counts, batches, serial numbers and stock reports; see below |
| Dashboard | Sales, profit and the monthly goal for a period; see below |
| Setup | Every setup page; see below |

**Setup.** Grouped links: Store, Selling, Taxes, Stock, Printing, Data. On a tablet in landscape the links stay on the left and the page opens on the right.

| To | Go to |
|---|---|
| Rename the store, set the monthly sales target | Store Profile |
| Change rounding, Quantity Decimals, how many backups to keep | System Settings. Formats are fixed: `1,234.50`, `12/04/2026`, `3:45 PM`, weeks from Sunday |
| Change the store's country (and so its currency) | Store Profile › Country, before the first sale or stock posting: the Philippines (PHP) or the United States (USD) |
| Make text, borders and colours stand out more | System Settings › Accessibility › Increase Contrast, then Save |
| Hide the currency symbol | Store Defaults |
| Change the symbol or its side | Currency |
| Add a payment method such as GCash | Payment Method. Every enabled method is offered at the register; disable one to hide it |
| Choose the payment method pre-filled at checkout, and how the register behaves | Register Settings |
| Change the price list the register sells at | Sales Settings: Default Price List. The default list cannot be disabled or deleted until another is the default |
| Charge VAT | Tax: add "VAT". Tax Profile: add a profile with a row "On Subtotal", tax VAT, rate 12; check it in **Try It**; tick **Default**. The register applies the default profile. |
| Exempt some items from a tax | Item Tax Rate: Not Applicable for that tax; then assign it on the item's Tax tab or on its Category |
| Change how invoices are numbered | Document Numbering; Update Series moves the counter |
| Load many items | Data Import: Download Template, fill it in a spreadsheet, Choose File, Start Import. Problems are listed by row and column; nothing is imported until all are fixed. |
| Keep a copy of the data | Backups: Back Up Now, then the save icon to store the file somewhere other than the device |
| Print on paper | Print Settings: page size and what prints; Receipt Header: your logo, address lines and footer, one marked Default; Receipt Title: another title such as "Official Receipt"; Terms and Conditions: text copied into each sale (choose it on Register Settings) |
| Use a receipt printer | Pair the Bluetooth printer in Android's settings. Print Settings › Receipt Printer: Enable Raw Printing, choose the printer, paper width and characters per line, cut and drawer; Test Print. Allow Nearby devices when Android asks. |
| Bring data back | Backups: Restore from File; the current data is backed up first. On a new device, tap **Restore from Backup** on the wizard's first page instead of setting up. |

A record that is in use cannot be deleted: disable it instead.

**Stock.** Grouped links: Items and Pricing, Stock Transactions, Serial Numbers and Batches (after Stock Settings › Enable Serial Numbers and Batches for Items), Settings, Reports. A number on the Stock icon counts the items at or below their re-order level.

| To | Go to |
|---|---|
| Add an item | Item › Add Item: Item Code (Item Name follows), category and unit are filled in. On a new item, Opening Stock with a Unit Cost puts that stock into the Default Location, and Standard Selling Rate becomes its price. Save. |
| Find an item | Item: type part of the code, name or barcode, or tap the scan button and point the camera at the barcode |
| Add a barcode | Item › Details › Barcodes › Add Row. Choose EAN or UPC to have the number checked. A barcode can name a unit, so scanning a box barcode picks the Box. |
| Sell in boxes | Item › Inventory › Units: Box, Units per Pack 10. A unit used on a document keeps its Units per Pack. |
| Get warned when stock is low | Item › Inventory › Auto Reorder: location, Re-order Level, Re-order Qty. Low Stock lists every item at or below its level. |
| Set a price | Item Price (or Add Price on the item's strip): price list, unit, rate, optional validity dates and batch |
| Bring stock in | Stock Movement › Add › Stock In: scan or add items, quantity and rate; Additional Costs (freight) are spread over the items. Save, then Post. |
| Write stock off, or move it | Stock Movement › Stock Out, or Move Stock with a From Location and a To Location |
| Correct a posted entry | Open it › Void, then Amend: a copy opens as a draft and is named with -1 when posted |
| Count stock | Stock Count › Add: Fetch Items from Location, type the counted quantities (or turn on Scan Mode and scan each unit), Post. CSV Download / Upload works with a spreadsheet (columns Item Code, Location, Quantity, Unit Cost). |
| Enter a backdated document | Turn on Edit Posting Date and Time. A document that would leave stock below zero at any later point is refused, and the message says where. |
| Lock past stock | Stock Settings › Lock Stock Before |
| Make variants | Option: Color (Red RED, Green GRN), Size (Small S…). Item with Has Variants and those options › Variants › Multiple Variants: tick the values. Variants such as TSHIRT-RED-S are created; the template itself is never sold or stocked. |
| Track batches | Item › Inventory: Track Batches (with Automatically Create New Batch and a Batch Number Series, or type the Batch ID on the receipt), Has Expiry Date with Shelf Life In Days. An expired batch can leave only by Stock Out. |
| Track serial numbers | Item › Inventory: Track Serial Numbers and a Serial Number Series, or type them on the receipt: in the line's Serial Numbers / Batches, Create Serial Numbers from Range takes SN-01::50. Each unit leaves stock at its own cost. |
| See what you have | Reports: Stock Balance (by item and location, with values), Quick Stock Balance (one item, scan its barcode), Stock History (every movement; tap a row to open its document), and the batch, serial, price and low-stock reports. Every report exports to CSV. |

**Register.** Selling at the counter.

| To | Do |
|---|---|
| Start the day | Register: type the cash in the drawer as Cash's Starting Cash (others usually 0), tap **Open** |
| Sell | Tap an item, type or scan its barcode into the search (a Bluetooth or USB scanner types it for you), or tap the scan button. Tapping it again adds one more. On a phone, tap the bar at the bottom to see the cart. |
| Change a line | Tap it: quantity, unit, and (when Register Settings allows) rate and discount. On a phone the line opens at half height; drag the bar at its top, or scroll, to see all of it, and tap the bar to switch between half and full height. Swipe a line left to remove it; tap Undo in the message at the bottom to put it back. On a tablet in landscape the pad under the cart changes the selected line. |
| Discount the whole sale | **Add Discount**: a percentage or an amount, then **Apply Discount**; it comes off the Total or the Subtotal as Register Settings says |
| Take payment | **Checkout**: the default payment method starts with the amount to pay. Tap another method and type its amount to split. Change is given in cash; a card cannot be charged more than is due, and when a card pays it all, set Cash back to 0. **Complete Order**. |
| Sell a serialised item | Scan its serial number, or open the line and pick the serial numbers (Auto Fetch picks them for you) |
| Park a sale | Menu › **Save as Draft**. Menu (the ellipsis) › **Recent Orders** › Draft › Edit brings it back, at today's prices. |
| End the day | Menu › **Close Register…**: count each payment method and type the Counted Cash; the Difference shows any shortage. **Post** closes the register and backs up the data. A mistake? "Void POS-CLO-…" on the opening screen opens it again. |

After **Complete Order**, **Print Receipt** opens the receipt (or prints it at once on the receipt printer when Register Settings › Print Receipt on Order Complete is on). In Recent Orders a sale can be printed or refunded, and the scan button opens a receipt's invoice.

**Invoices.** Every sale and refund.

| To | Do |
|---|---|
| Find a sale | Tap the status chips, pick a date range, type part of the name, or scan the barcode at the foot of the receipt |
| Print or share it | Open it › the print icon. Choose Standard (full page) or Receipt, switch the receipt header on or off, then **Print** (any printer Android reaches), **Share** (the PDF to any app) or **Receipt Printer** |
| Take goods back | Open the sale › **Create › Refund** (or Refund in Recent Orders). Lower the quantity of what comes back, choose the location, type the refund per payment method (the default method is filled in), **Post**. The register must be open. For a price-only credit, turn Update Stock off and lower the rate. After the refund, **New Order** rings up an exchange. |
| Undo a mistaken sale | Open it › menu › **Void**, while the register is still open and before any refund. After closing the register, make a refund instead. A refund can be voided the same way while the register is open. |
| Continue a held order | Tap the draft: it opens in the register |


**Dashboard.** How the store is doing. It counts completed sales only, by the day they were sold; a held order counts once it is completed. Four figures are on top; tap **More** for Items Sold, Taxes, Refunds and Stock Value (it says "Low Stock: n" when stock is low). Tap **Show as Table** on a chart to read its figures as a list; a row opens what its bar opens.

| To | Do |
|---|---|
| Choose the period | Tap Today, Yesterday, This Week, This Month or This Year, or Custom to pick two dates. A week starts on Sunday. |
| Compare | Each card shows its change against the same days of the previous day, week, month or year, with its sign and an arrow: "+12.5%" in green when up, "−3.0%" in red when down |
| Set a sales goal | Tap "Set a Monthly Sales Target", or Setup › Store Profile › Monthly Sales Target. The goal card then shows this month's sales against it, whatever period is chosen. |
| See the figures behind a card | Tap Net Sales or Items Sold (Sales Analytics), Gross Profit (Gross Profit), Taxes (Sales by Item), or Stock Value and Low Stock (the stock reports) |
| Read a chart as numbers | Tap its title. In Sales by Category and Top Items, tap a bar or a row to see those sales line by line. |
| Compare items over time | Sales Analytics: Tree Type Item or Category, Value or Qty, a Range (Daily to Yearly). Tap rows to draw or hide their lines; on a phone the Total column comes first. |
| Check your margins | Gross Profit, grouped by Invoice, Item, Category or Brand. "No buying rate or unit cost." in the Cost Warning column means a stock item was sold at no cost, so that row's profit is too high: check its unit cost. A line above the table says so when any row has one. |
| Take a report away | The download button exports it to CSV; the first lines record the filters |

**Later starts.** The app opens on the Register destination. The Welcome screen does not appear again.

**Start again from scratch.** Clear the app's storage in Android settings, or uninstall and reinstall. This deletes all data.

**Dark theme.** Follows the device setting.

**Words.** The app uses plain words for ERPNext's names (section 2.4): Location for Warehouse, Category for Item Group, Stock Movement for Stock Entry, Post and Void for Submit and Cancel, Refund for Return / Credit Note, and so on. Only the words on screen, receipts and CSV files changed; document numbers such as ACC-SINV-2026-00001 keep their ERPNext prefixes. A CSV with the old column names (Warehouse, Valuation Rate, Item Group, UOM, Serial No, …) is refused: download the new template.


---

## 12. Problem report

### 12.1 Open problems

| ID | Problem | Effect | Status |
|---|---|---|---|
| P-1 | On the development machine's Android emulator in hardware GPU mode (seen again at issue 5 on the POS Closing Entry), the first app launch after the emulator boots, or after the display density changes, can draw the first screen after the wizard with text missing: once the app-bar title, twice part of the body text, once (on the tablet) rail icons and labels. It clears on the next repaint. | Cosmetic, on the emulator. | Open. Follows the emulator's GPU path: 2 of 2 trigger launches showed it in hardware mode (AMD integrated GPU); 0 of 3 trigger launches and 0 of 6 launches overall in software mode (`-gpu swiftshader_indirect`), same APK; 6 warm relaunches in hardware mode were clean. Small samples. The cause inside the emulator is not known. **Not checked on a real device.** |
| P-2 | `dart run build_runner build` prints one warning: `item` cannot be found for the foreign key of the `batch` table. | None. The SQL constraint is correct and the schema test passes. | Accepted (D-3). |
| P-3 | `modified_at` must be set by every update. | None: every update the Setup, Stock, Cash Register and Invoices features write sets it. | Open as a rule for later changes. |
| P-4 | The release build carries `ACCESS_NETWORK_STATE`, added by a plugin. | None: without `INTERNET` the app cannot connect. | Accepted. Removing it risks a crash in a plugin's background job. |
| P-5 | (Issue 1: the wizard was a placeholder.) | — | **Closed** at issue 2: the real wizard replaces it. |
| P-6 | The release build is signed with the debug key. | It cannot be published. | By design: the app is not being published. |
| P-7 | Generated localisation code is excluded from analysis. | A real problem in it would go unreported. | Accepted (D-11). |
| P-8 | No real device has been used. | Behaviour on real hardware is unverified. | Open. |
| P-9 | Restoring onto a fresh install needed the wizard first, because Setup is behind the wizard gate. | — | **Closed** in issue 2: the wizard's first step offers Restore from backup. |
| P-10 | Leaving a form with unsaved changes discards them without asking. | Edits can be lost by a stray Back; at issue 4 a stray Back on the emulator lost a Stock Entry draft. | **Closed** at issue 8 for typed fields and child-table rows (D-78); a change made only with a switch or dropdown is still not asked about. |
| P-11 | Two deviations from R1 §7.1 and §4: Setup link fields are dropdowns without "Create New" (D-20); stored option values show in English as stored. | Owner must create a master from its own page first. | Accepted for the dropdowns. The stored-values half is **closed** at issue 22: they are shown through label maps (D-122). |
| P-12 | The automatic backup on POS Closing submit (SET-R17) was not wired. | — | **Closed** at issue 5: `submitClosing` takes it. |
| P-13 | Schema version 1 was edited in place at issue 3 (D-29). A database or backup made before issue 3 still has the POS Profile tables and a NOT NULL `pos_profile_id` in `pos_opening_entry`, `pos_closing_entry` and `sales_invoice`. `checkRestorable` accepts such a backup, because its schema version is 1. | Setup works on it; opening a session or selling fails. | Open. Clear the app's data on every device that ran an earlier build, and do not restore backups taken before issue 3. |
| P-14 | Camera barcode scanning and item photos were not exercised: the emulator has no camera image. | Unverified on hardware; typed barcodes (the hardware-scanner path) were verified. | Open. Check on a real device that has never been online (the scan model is bundled). |
| P-15 | The engine replays a chain from its first entry (D-33). | Fine for one store; slow only if one item in one warehouse reaches hundreds of thousands of entries. | Accepted (R3's stated ceiling); marked `ponytail:` in `stock_ledger.dart`. |
| P-17 | Schema version 1 gained three indexes in place at issue 6 (D-51). A database or backup made before issue 6 lacks them; `checkRestorable` accepts it. | Correct figures, but the dashboard and the sales reports slow down as the invoices grow. | Open. Reinstall (the emulator procedure does), or create the indexes by hand on such a database. |
| P-16 | Sale-only stock rules were not wired (D-34). | — | **Closed**: at issue 5 for STK-R11, R22, R26 and R27 on a sale; at issue 7 for a sale return's incoming rate (D-64). |
| P-18 | Raw printing has not been tried on a real thermal printer: the ESC/POS bytes, cut, drawer kick, Code 128, the character width and the Bluetooth connection are checked by unit tests and the settings states only. | A printer may need another code page, command or width. | Open. Test print on the store's printer first; the PDF through Android's print dialog is the fallback. |
| P-19 | Global Defaults named the United States dollar "Dolar estadounidense": it took the first bundled country with that currency code, whose name is in Spanish (seen at issue 17). | The currency's name read in another language for currencies shared by several countries. | Closed at issue 25: only the Philippines and the United States remain, so USD is "US Dollar" (D-138). |
| P-20 | At text size 2.0 on the tablet, the Register's number pad segments (Quantity, Discount (%), Rate) wrap mid-word ("Quantit y", "Discou nt (%)") (seen at issue 18). | Harder to read at the largest text size; still usable. | Open; not part of bug report 11. |
| P-21 | Bug report 12 #2 and #3, not fixed at issue 19: greyed (read-only) fields are very faint with Android's high-contrast text on; Gross Profit's "Check" column has a header but no explanation (by design, plan 04). | Read-only values harder to read for low-vision users; a column whose meaning is not stated. | Closed at issue 24 (owner's decisions): locked fields in label 2 in every theme (D-133); the column is "Cost Warning", explained above the table (D-134). |
| P-22 | Charts still draw series in the accent blue (Sales Trend, Payment Modes, the first Sales Analytics series) and, in Sales Analytics, the 4th and 5th series in pale tints (`primaryContainer`, `tertiaryContainer`) that are hard to see on white (issue 20). | Blue no longer means only actions; two analytics lines are faint. | Closed at issue 24: a five-colour series palette with no accent or status hue, validated; stable colours in Sales Analytics (D-137). |
| P-23 | Two places still show ERPNext's words after issue 22: record names the wizard seeds ("All Item Groups", "Stores", "Standard Selling"), which are data the owner can rename; and report CSV exports, which keep stored values in their cells (Stock History's document type exports as "Stock Entry", D-31: the export keeps the raw value). | A reader of an exported report sees ERPNext names in a few cells; the column headers are the new words. | Closed at issue 24 (owner's decisions): new seeded names, renamed in existing stores by schema version 2 (D-135); exports write stored values in the app's words (D-136). |

### 12.2 Limits of this issue

- English is the only language.
- Backups kept only on the device are lost with it; Export copies them elsewhere.
- Schema version 2 has one data-only step (section 7.7); issue 3 changed version 1 without one (P-13).
- Recent Orders lists the newest 200 invoices; the Invoices list loads every invoice that matches its filters.

### 12.3 Not built yet

Every milestone of R1 is built. Left out on purpose, as the plans' sections 8 list them: the Print Format Builder, HTML letter heads, store credit, amending a cancelled invoice, In Words in other languages, printing stock documents and the closing entry, network or USB raw printing, email from the app.

---

## 13. Summary

Rx Merchant is an offline Android point-of-sale app for one store owner, modelled on ERPNext. At this issue every milestone is complete (M0 to M9), and the four sessions of the Apple Design Overhaul (S1 to S4, complete at issue 23) give it explicit colour tokens, four themes with an in-app Increase Contrast switch, a 14sp text floor and layouts that adapt at large text (S1), then Apple's platform conventions on Material widgets: rounded filled icons, large titles, Add in the toolbar, action-sheet confirmations for destructive actions, inline field errors, a Delete row at the end of forms and grouped inset sections (S2); plain words and one capitalization style (S3); undo after a swipe, three haptics, fades under "Remove animations", tabular figures, a half-height item sheet, chart tables in place and a four-figure Dashboard (S4). Setup: a first-run wizard that seeds the store; every settings page and master; Data Import and Export; Backup and Restore. Stock: the item catalogue with barcodes, units, prices, taxes, photos and variants; warehouses; Stock Entry and Stock Reconciliation; batches and serial numbers; the stock ledger engine; seven reports and a low-stock badge. Cash Register: sessions, a POS screen for phones and tablets, the totals engine, split payments with change, Submit with stock and cost, held orders, and the POS Closing Entry with its cash count and backup. Sales Dashboard: a period bar, four cards (four more under More) against the previous period, the monthly sales goal, four charts, and three sales reports with drill-down and CSV export. Invoices and Receipts: a filtered, scannable invoice list; the read-only invoice; Return / Credit Note with stock back at its cost; Cancel within the session; Standard and POS Receipt PDFs with preview, Print and Share; raw ESC/POS printing to a Bluetooth thermal printer; Setup › Printing. 355 automated tests pass, including every INV, DSH, POS and STK acceptance check; analysis is clean; the release build carries no internet permission; the main flows were checked on phone and tablet emulators; a Ponytail review, a standards review and a spec review were acted on. Issue 8 fixed the confirmed findings of an AI tester bug report (checkout layout, form validation, unsaved changes, number limits, country data). Issue 9 fixed the confirmed findings of the second report (checkout number pad in a sheet, the order summary's buttons, the pad's decimal key, number and date formats for every country, Max Discount's message, the Item list at large text, opening labels, Total Quantity). Issue 10 fixed the third report's confirmed findings and smaller issues (Total Quantity on the tablet cart, the opening card on phones, chart axes, the inline Opening Stock error, the keyboard after a dialog, the decimal mark in number errors, line amount size, the selected payment mode's icon, the currency search, the wizard progress bar). Issue 11 fixed the fourth report's confirmed findings (the quantity axis, cash that would all be change, Total Quantity in the order summary, the tablet's second Back, Setup's scroll position through the route parameters). Issue 12 fixed the fifth report's confirmed findings (the invoice detail's Total Quantity and line amount size, through the theme for every list; a blank number field read as 0, a mandatory one refused; an icon on the checkout refusal) and two polish items (Store Profile's currency name, Data Import's wording). Issue 13 fixed the sixth report's confirmed findings (report columns sized to their text and rows to the text size, so Item-wise Sales shows whole invoice numbers; the checkout refusal beside Complete Order; the phone row editor over the tab bar with Done always on screen; the tablet invoice's item table across the pane) and four polish items (Global Defaults' currency name, the currency symbol held to its amount, Data Import's date pattern, the Naming Series help). Issue 14 fixed the seventh report's confirmed findings (a full-width, scrolling report filter sheet on phones; report tables reaching their edge; a date picker that follows the Date Format and First Day of the Week; Save opening the Item tab in error; a check on the Value / Quantity toggle), the owner's decisions (row quantities refused before Done; a Stock Entry purpose dropdown) and two polish items (the POS Opening help, Data Import's notes size). Issue 15 fixed the eighth report's confirmed findings (a refused row Done now shows the Save dialog; the Value / Quantity toggle no longer changes width; the Backups dropdown spans the page) and three polish items (Data Import's note gap, the last axis label inside the chart, no stock quantity for a refused row Qty). Issue 16 fixed the ninth report's confirmed findings (the Voucher # and Serial No report filters apply as typed, so clearing them works; every row editor's Done waits for its pickers only and refuses a typed field in error with the Save dialog; "Not a valid date" for an impossible typed date, and the date range pickers follow System Settings; Backups links to System Settings for Number of Backups). Issue 17 fixed the tenth report's findings (the date range dialog no longer overflows: "Invalid date." on one line; open reports reload when the data changes; a document's status chip sits above the form, so its title stays at text size 2.0; a refused Save or Done re-checks the fields as they are typed; read-only settings fields are greyed, with Global Defaults' currency lock note). Issue 18 fixed the eleventh report's findings (the Dashboard's sales reports left open behind another tab reload after a sale or a return; settings pages left open lock as soon as a document is submitted; read-only settings fields say where their value comes from; the cart line's discount fields stack on a phone), checked on the phone and tablet emulators. Issue 22 (Apple Design Overhaul S3) shows every word in the glossary's plain words, labels in Title Case and messages in sentence case, on screens, receipts and CSV files; stored values are unchanged and shown through label maps; old-header CSV files are refused; an unexpected error gives a cause and a next step with its raw text under Details; 349 tests pass and the flows were checked on the phone and tablet emulators. Issue 19 fixed the twelfth report's major finding (typed line rates and discounts, in the sheet and on the number pad, never applied: a Riverpod debug dependency check threw inside the cart) and refuses a line change that would make the rate negative; checked on the phone and tablet emulators, and in the working tree for the owner to commit; no real device and no real thermal printer have been tested (P-8, P-18). Issue 24 closed the overhaul's three open items with the owner's decisions: locked fields readable in label 2, Gross Profit's "Cost Warning" explained, seeded records in the app's words (schema version 2 renames them in existing stores), exports in the app's words for stored values, and a validated chart palette with no accent or status hue. At issue 25 it serves the Philippines and the United States only: the currency follows the country, and numbers, dates, times, the week and money decimals are fixed to their shared norms (D-138).
