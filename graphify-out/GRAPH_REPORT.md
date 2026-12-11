# Graph Report - rx_merchant  (2026-12-11)

## Corpus Check
- 165 files · ~144,019 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3180 nodes · 5293 edges · 127 communities (120 shown, 4 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7ab04d96`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- singles.dart
- report_table.dart
- router.dart
- invoice.dart
- formats.dart
- stock_test.dart
- _return
- files_test.dart
- receipt_text.dart
- Stock Valuation Methods
- Spacing Constants
- stock_reconciliation_db.dart
- MainActivity
- Project README
- data_import.dart
- settings_pages.dart
- tax_template_pages.dart
- totals.dart
- simple_masters.dart
- escpos.dart
- data_pages.dart
- setup_queries.dart
- form_kit.dart
- tax_template.dart
- wizard_screen.dart
- setup_screen.dart
- item_pages.dart
- dashboard_db_test.dart
- ../../../core/numbers/format.dart
- stock_entry_page.dart
- State
- ConsumerState
- Sale Cart Model
- StatelessWidget
- app.dart
- sales_report_pages.dart
- package:drift/drift.dart
- stock_masters_pages.dart
- stores.dart
- stock_reconciliation_page.dart
- dashboard_charts.dart
- _PrintPageState
- serial_batch_editor.dart
- stock_documents.dart
- stock_screen.dart
- Barcode Validation
- stock_db_test.dart
- report_pages.dart
- tree_masters.dart
- Stock Entry Database
- stock_masters.dart
- stock_reports.dart
- stock_providers.dart
- stock_rules.dart
- Stock Ledger Posting
- printing_pages.dart
- return_form.dart
- package:rx_merchant/core/db/app_database.dart
- stores_db.dart
- Stock List Queries
- appDatabaseProvider
- pos_ui_test.dart
- date_field.dart
- dashboard_screen.dart
- POS Sale Database
- build
- sales_reports.dart
- support.dart
- app_theme_test.dart
- cart_panel.dart
- List
- serials.dart
- format.dart
- pos_providers.dart
- print_layout.dart
- periods.dart
- naming_series_page.dart
- pump.dart
- pos_screen.dart
- pos_widgets.dart
- child_table.dart
- stores_screen.dart
- item_selector.dart
- fixes_test.dart
- closing_page.dart
- ../../../core/widgets/spacing.dart
- dashboard_providers.dart
- Float Rounding
- back_menu_anchor.dart
- package:flutter_test/flutter_test.dart
- providers.dart
- l10n/app_localizations.dart
- dashboard_db.dart
- invoice_pdf_test.dart
- dashboard_ui_test.dart
- posSettingsProvider
- package:go_router/go_router.dart
- print_page.dart
- backup.dart
- Item Tax Row Editor
- SalesTaxesTemplatePage
- invoices_screen.dart
- invoice_pdf.dart
- window_size.dart
- scan.dart
- ../../../core/db/app_database.dart
- status_chip_test.dart
- invoice_detail.dart
- print_masters.dart
- returns_db.dart
- store_switch.dart
- storesProvider
- formatsProvider
- print_layout_test.dart
- pos_db_test.dart
- stored_labels.dart
- build
- fixes_screens_test.dart
- String?
- typedef
- Tax Row Editor
- package:material_ui/material_ui.dart
- status_colors.dart
- app_database.dart

## God Nodes (most connected - your core abstractions)
1. `formatsProvider` - 92 edges
2. `appDatabaseProvider` - 82 edges
3. `warehousesProvider` - 28 edges
4. `AppDatabase` - 27 edges
5. `_return` - 27 edges
6. `itemRowsProvider` - 25 edges
7. `posSettingsProvider` - 20 edges
8. `_int` - 19 edges
9. `cartProvider` - 19 edges
10. `stockSettingsProvider` - 19 edges

## Surprising Connections (you probably didn't know these)
- `editor` --references--> `formatsProvider`  [EXTRACTED]
  test/negative/fixes_screens_test.dart → lib/core/db/providers.dart
- `main` --references--> `formatsProvider`  [EXTRACTED]
  test/negative/fixes_screens_test.dart → lib/core/db/providers.dart
- `DashboardDb` --extends--> `AppDatabase`  [EXTRACTED]
  lib/features/dashboard/data/dashboard_db.dart → lib/core/db/app_database.dart
- `InvoiceDb` --extends--> `AppDatabase`  [EXTRACTED]
  lib/features/invoices/data/invoice_db.dart → lib/core/db/app_database.dart
- `PrintMasters` --extends--> `AppDatabase`  [EXTRACTED]
  lib/features/invoices/data/print_masters.dart → lib/core/db/app_database.dart

## Import Cycles
- None detected.

## Communities (127 total, 4 thin omitted)

### Community 0 - "singles.dart"
Cohesion: 0.03
Nodes (72): abbr, actionOnNewInvoice, addDraftHeading, allowDiscountChange, allowNegativeStock, allowPrintForCancelled, allowPrintForDraft, allowRateChange (+64 more)

### Community 1 - "report_table.dart"
Cohesion: 0.05
Nodes (44): child_table.dart, figures.dart, InheritedWidget, _BesideDetail, build, detail, list, ListDetailPane (+36 more)

### Community 2 - "router.dart"
Cohesion: 0.05
Nodes (37): core/widgets/adaptive_shell.dart, features/dashboard/ui/dashboard_providers.dart, features/dashboard/ui/dashboard_screen.dart, features/dashboard/ui/sales_report_pages.dart, features/invoices/ui/invoice_providers.dart, features/invoices/ui/invoices_screen.dart, features/pos/ui/pos_providers.dart, features/pos/ui/pos_screen.dart (+29 more)

### Community 3 - "invoice.dart"
Cohesion: 0.04
Nodes (45): against, amount, batches, changeAmount, description, discountAmount, discountPercentage, docstatus (+37 more)

### Community 4 - "formats.dart"
Cohesion: 0.12
Nodes (15): CurrencyData?, ../db/singles.dart, flt.dart, format.dart, GlobalDefaults, currency, date, defaults (+7 more)

### Community 5 - "stock_test.dart"
Cohesion: 0.06
Nodes (40): ../features/invoices/data/invoices_db_test.dart, ../features/pos/data/pos_db_test.dart, ../features/stock/data/stock_db_test.dart, package:rx_merchant/features/pos/data/pos_closing_db.dart, package:rx_merchant/features/pos/logic/sale.dart, package:rx_merchant/features/stock/data/stock_entry_db.dart, package:rx_merchant/features/stock/data/stock_reconciliation_db.dart, package:rx_merchant/features/stock/logic/stock_documents.dart (+32 more)

### Community 6 - "_return"
Cohesion: 0.12
Nodes (15): _below1000, cents, groups, hundreds, moneyInWords, _ones, out, parts (+7 more)

### Community 7 - "files_test.dart"
Cohesion: 0.08
Nodes (27): Directory, package:rx_merchant/core/db/stores.dart, package:rx_merchant/features/setup/data/seed.dart, ../../setup/data/setup_db_test.dart, dir, main, store, cafe (+19 more)

### Community 8 - "receipt_text.dart"
Cohesion: 0.12
Nodes (16): center, indent, last, left, line, lines, out, pair (+8 more)

### Community 9 - "Stock Valuation Methods"
Cohesion: 0.09
Nodes (21): fifo,
  movingAverage,, _addLayer, _bySerial, _fromQueue, fromSetting, issue, method, precision (+13 more)

### Community 10 - "Spacing Constants"
Cohesion: 0.25
Nodes (7): AppSpacing, lg, md, sm, unit, xs, static const double

### Community 11 - "stock_reconciliation_db.dart"
Cohesion: 0.08
Nodes (25): ../../../core/naming/naming_series.dart, cancellableClosing, cancelLastClosing, changeModeOf, ClosingDraft, _heldOrders, PosClosingDb, posClosingType (+17 more)

### Community 12 - "MainActivity"
Cohesion: 0.47
Nodes (3): MainActivity, FlutterActivity, FlutterEngine

### Community 17 - "data_import.dart"
Cohesion: 0.04
Nodes (55): barcode, barcodes, barcodeType, brand, brands, Col, ColumnKind, columns (+47 more)

### Community 18 - "settings_pages.dart"
Cohesion: 0.06
Nodes (32): Iterable, _countryNamed, createState, _currencyLabel, db, doctype, _enabledPriceListsProvider, _field (+24 more)

### Community 19 - "tax_template_pages.dart"
Cohesion: 0.05
Nodes (42): class, ItemTaxTemplateData?, _amount, chargeTypeText, createState, db, _description, _disabled (+34 more)

### Community 20 - "totals.dart"
Cohesion: 0.03
Nodes (58): double get, addToLastRow, amount, base, c, _Calc, computeTotals, disableRoundedTotal (+50 more)

### Community 21 - "simple_masters.dart"
Cohesion: 0.09
Nodes (23): CurrencyCompanion?, _choice, createState, CurrencyPage, db, dispose, _edit, _formKey (+15 more)

### Community 22 - "escpos.dart"
Cohesion: 0.11
Nodes (17): _align, _ascii, _bold, cut, drawer, escCut, escDrawer, escInit (+9 more)

### Community 23 - "data_pages.dart"
Cohesion: 0.05
Nodes (40): ../data/data_import_db.dart, ImportRecordType, ImportType, attempt, _body, _busy, chooseBackup, _chooseFile (+32 more)

### Community 24 - "setup_queries.dart"
Cohesion: 0.07
Nodes (28): ../../../core/db/singles.dart, country_info.dart, completeSetup, defaultNamingSeries, _fractionalUoms, SetupSeed, _wholeNumberUoms, addCurrency (+20 more)

### Community 25 - "form_kit.dart"
Cohesion: 0.04
Nodes (51): ../data/refusal.dart, GlobalKey, a, actions, attempt, _autovalidate, belowZero, build (+43 more)

### Community 26 - "tax_template.dart"
Cohesion: 0.10
Nodes (20): ChargeType, description, effectiveRate, included, isPreviousRow, method, negative, of (+12 more)

### Community 27 - "wizard_screen.dart"
Cohesion: 0.07
Nodes (26): ../data/backup.dart, ../data/country_info.dart, _abbr, _abbrEdited, build, _busy, _canGoOn, _country (+18 more)

### Community 28 - "setup_screen.dart"
Cohesion: 0.10
Nodes (19): ../../../core/widgets/large_title_scaffold.dart, data_pages.dart, form_kit.dart, ../../invoices/ui/printing_pages.dart, build, id, page, path (+11 more)

### Community 29 - "item_pages.dart"
Cohesion: 0.03
Nodes (77): int? _shelfLife,, ItemData?, _attributes, _Barcode, _barcodes, _batchSeries, _chip, _code (+69 more)

### Community 30 - "dashboard_db_test.dart"
Cohesion: 0.07
Nodes (28): await, package:rx_merchant/features/dashboard/data/sales_reports.dart, package:rx_merchant/features/dashboard/logic/periods.dart, a, b, cancel, day1, day2 (+20 more)

### Community 31 - "../../../core/numbers/format.dart"
Cohesion: 0.15
Nodes (12): ../../../core/numbers/format.dart, double d when, _cell, d, DataImportDb, exportRows, _ids, ImportLogLine (+4 more)

### Community 32 - "stock_entry_page.dart"
Cohesion: 0.04
Nodes (53): int? _from,, _act, _allowZero, _amount, _CostEditor, _CostEditorState, _costs, createState (+45 more)

### Community 33 - "State"
Cohesion: 0.11
Nodes (28): AutomaticKeepAliveClientMixin, LiveNumberField, _LiveNumberFieldState, DiscardGuard, FormPage, _FormPageState, FormTab, _FormTabState (+20 more)

### Community 34 - "ConsumerState"
Cohesion: 0.08
Nodes (32): ConsumerState, ConsumerStatefulWidget, _LetterHeadForm, _LetterHeadFormState, _TermsForm, _TermsFormState, _ClosingPageState, BackupsPage (+24 more)

### Community 35 - "Sale Cart Model"
Cohesion: 0.05
Nodes (40): additionalDiscountPercentage, addToSale, againstLineId, batchNo, dirty, discountAmount, discountOnNetTotal, discountPercentage (+32 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.08
Nodes (23): ReportFilters, build, status, StatusChip, statusLabel, _FirstSale, InvoicesScreen, NumberPad (+15 more)

### Community 37 - "app.dart"
Cohesion: 0.04
Nodes (47): Brightness, Color error, success,, ../../../core/widgets/status_colors.dart, Duration get, accent, _android, App, AppTheme (+39 more)

### Community 38 - "sales_report_pages.dart"
Cohesion: 0.08
Nodes (24): ../../../core/widgets/link_field.dart, ../../../core/widgets/report_table.dart, ../data/sales_reports.dart, _changed, _chart, _Col, createState, _data (+16 more)

### Community 39 - "package:drift/drift.dart"
Cohesion: 0.08
Nodes (26): _, @DriftDatabase, ../db/app_database.dart, AppDatabase, SinglesAccess, counter, DefaultSeries, NamingSeries (+18 more)

### Community 40 - "stock_masters_pages.dart"
Cohesion: 0.04
Nodes (54): BatchRow?, BrandData, ItemAttributeData?, ItemPriceData?, _abbr, attribute, batch, _batchesProvider (+46 more)

### Community 41 - "stores.dart"
Cohesion: 0.05
Nodes (42): build, close, damagedCopy, db, deleteStoreFiles, file, found, fromJson (+34 more)

### Community 42 - "stock_reconciliation_page.dart"
Cohesion: 0.05
Nodes (40): ../data/stock_entry_db.dart, ../data/stock_reconciliation_db.dart, _act, _at, createState, _csvHeader, _currentQty, _currentRate (+32 more)

### Community 43 - "dashboard_charts.dart"
Cohesion: 0.08
Nodes (25): ../../../core/widgets/figures.dart, action, _axisLabel, axisStep, bars, bucketLabel, build, chart (+17 more)

### Community 44 - "_PrintPageState"
Cohesion: 0.16
Nodes (16): build, InvoiceDetail, invoiceViewProvider, build, pdfFontsProvider, printAfterSale, _PrintPageState, printSettingsProvider (+8 more)

### Community 45 - "serial_batch_editor.dart"
Cohesion: 0.06
Nodes (33): _add, _batch, build, _changed, createState, _csvHeader, dispose, _edit (+25 more)

### Community 46 - "stock_documents.dart"
Cohesion: 0.06
Nodes (32): allowZero, basicRate, batchNo, currentQty, currentRate, entries, EntryLine, factor (+24 more)

### Community 47 - "stock_screen.dart"
Cohesion: 0.12
Nodes (16): ../../../core/widgets/list_detail_pane.dart, item_pages.dart, id, page, path, query, selected, stockPage (+8 more)

### Community 48 - "Barcode Validation"
Cohesion: 0.40
Nodes (4): _checkDigitOk, digitsOnly, sum, validBarcode

### Community 49 - "stock_db_test.dart"
Cohesion: 0.05
Nodes (40): Exception, int? to,
  List, all, args, detail, _foreignKey, _primaryKey, reason (+32 more)

### Community 50 - "report_pages.dart"
Cohesion: 0.07
Nodes (27): ../data/stock_ledger.dart, _Col, createState, _date, _f, _Filter, _filters, _format (+19 more)

### Community 51 - "tree_masters.dart"
Cohesion: 0.07
Nodes (31): AsyncValue, ../data/stock_masters.dart, ItemGroupData?, all, createState, _disabled, dispose, _flat (+23 more)

### Community 52 - "Stock Entry Database"
Cohesion: 0.07
Nodes (27): amendedName, amendStockEntry, availableEntries, cancelStockEntry, _checkEntries, _clearLines, createBatch, currencyPrecision (+19 more)

### Community 53 - "stock_masters.dart"
Cohesion: 0.08
Nodes (24): _checkBarcodes, _checkDefaultWarehouse, _checkItemChange, createVariants, _defaultWarehouseName, deleteWarehouse, hasLedger, itemTaxTemplateOf (+16 more)

### Community 54 - "stock_reports.dart"
Cohesion: 0.08
Nodes (23): batchBalanceReport, batchId, from, itemGroupId, itemId, itemPriceStockReport, _lowStock, lowStockReport (+15 more)

### Community 55 - "stock_providers.dart"
Cohesion: 0.09
Nodes (36): ../data/stock_lists.dart, ../data/stock_reports.dart, StockSettings, ItemTaxTemplatePage, itemTaxTemplatesProvider, build, _details, _ItemFormState (+28 more)

### Community 56 - "stock_rules.dart"
Cohesion: 0.10
Nodes (19): base, BatchStatus, best, defaultExpiry, given, isWhole, itemTaxTemplateFor, left (+11 more)

### Community 57 - "Stock Ledger Posting"
Cohesion: 0.11
Nodes (17): cancelLedger, Chain, Changes, checkNotFrozen, _never, _passOnTransferRates, postLedger, rebuildBins (+9 more)

### Community 58 - "printing_pages.dart"
Cohesion: 0.06
Nodes (32): ../data/print_masters.dart, LetterHeadData?, createState, db, _default, _disabled, dispose, _footer (+24 more)

### Community 59 - "return_form.dart"
Cohesion: 0.08
Nodes (25): core/db/providers.dart, _apply, createState, _draft, _error, _form, initState, _line (+17 more)

### Community 60 - "package:rx_merchant/core/db/app_database.dart"
Cohesion: 0.07
Nodes (30): DropdownMenu, ListTile, NavigationDestination, NavigationRail, package:drift/native.dart, package:rx_merchant/core/db/app_database.dart, package:rx_merchant/core/db/singles.dart, package:rx_merchant/core/naming/naming_series.dart (+22 more)

### Community 61 - "stores_db.dart"
Cohesion: 0.11
Nodes (17): ../../../core/numbers/formats.dart, ../../dashboard/data/dashboard_db.dart, ../../dashboard/logic/periods.dart, backupFolder, backUpStore, damaged, db, deleteStore (+9 more)

### Community 62 - "Stock List Queries"
Cohesion: 0.14
Nodes (13): BatchListRow, idByName, ItemRow, PriceRow, SerialListRow, StockLists, StripChip, valuationMethodLocked (+5 more)

### Community 63 - "appDatabaseProvider"
Cohesion: 0.15
Nodes (30): appDatabaseProvider, dbTickProvider, firstDayOfWeekProvider, salesTickProvider, build, _load, _SalesReportPageState, CartNotifier (+22 more)

### Community 64 - "pos_ui_test.dart"
Cohesion: 0.05
Nodes (39): ../core/widgets/pump.dart, ../data/stock_db_test.dart, FilledButton, package:rx_merchant/app.dart, package:rx_merchant/core/numbers/formats.dart, package:rx_merchant/core/widgets/child_table.dart, package:rx_merchant/features/pos/ui/item_detail.dart, package:rx_merchant/features/setup/ui/form_kit.dart (+31 more)

### Community 65 - "date_field.dart"
Cohesion: 0.07
Nodes (26): DefaultMaterialLocalizations, build, DateField, dateHelpText, enabled, firstDayOfWeekIndex, formatCompactDate, formats (+18 more)

### Community 66 - "dashboard_screen.dart"
Cohesion: 0.09
Nodes (22): dashboard_charts.dart, dashboard_providers.dart, double?, before, _Body, createState, d, detail (+14 more)

### Community 67 - "POS Sale Database"
Cohesion: 0.06
Nodes (31): ../../../core/numbers/in_words.dart, _batchIdOf, _checkSaleEntries, _clearChildren, deleteSale, deliverSerials, _entriesOf, formats (+23 more)

### Community 68 - "build"
Cohesion: 0.18
Nodes (15): singleProvider, dashboardProvider, periodProvider, _BodyState, build, DashboardScreen, build, countryInfoProvider (+7 more)

### Community 69 - "sales_reports.dart"
Cohesion: 0.11
Nodes (18): dashboard_db.dart, _int, Analytics, byGroup, grossProfit, groupBy, itemGroupId, itemId (+10 more)

### Community 70 - "support.dart"
Cohesion: 0.10
Nodes (20): dart:async, Arrange, before, bvaDt, caseName, day, editItem, ep (+12 more)

### Community 71 - "app_theme_test.dart"
Cohesion: 0.18
Nodes (10): EditableText, MaterialPageRoute, package:flutter/rendering.dart, package:rx_merchant/features/pos/ui/pos_widgets.dart, RenderParagraph, contrast, main, themes (+2 more)

### Community 72 - "cart_panel.dart"
Cohesion: 0.09
Nodes (22): byPercent, check, createState, didUpdateWidget, _discountDialog, _field, form, formats (+14 more)

### Community 73 - "List"
Cohesion: 0.20
Nodes (9): actions, backgroundColor, build, LargeTitleScaffold, sliverCentered, slivers, title, List (+1 more)

### Community 74 - "serials.dart"
Cohesion: 0.25
Nodes (7): from, m, maxRange, prefix, serialRange, to, width

### Community 75 - "format.dart"
Cohesion: 0.08
Nodes (23): _date, dot, fixed, formatCurrency, formatDate, formatNumber, formatTime, fraction (+15 more)

### Community 76 - "pos_providers.dart"
Cohesion: 0.07
Nodes (27): AppDatabase get, PosSettings, SellingSettings, add, build, changed, _db, list (+19 more)

### Community 77 - "print_layout.dart"
Cohesion: 0.04
Nodes (46): @DataClassName, IntColumn get, invoice.dart, barcode, columns, compact, discountOf, footer (+38 more)

### Community 78 - "periods.dart"
Cohesion: 0.11
Nodes (18): bucketsOf, dayIndex, dayOf, first, lengthOf, out, parseDay, Period (+10 more)

### Community 79 - "naming_series_page.dart"
Cohesion: 0.10
Nodes (24): ../../../core/widgets/stored_labels.dart, ../data/seed.dart, ../data/setup_queries.dart, build, createState, current, db, digits (+16 more)

### Community 80 - "pump.dart"
Cohesion: 0.14
Nodes (13): package:flutter_riverpod/misc.dart, package:rx_merchant/core/db/providers.dart, package:rx_merchant/l10n/app_localizations.dart, app, build, dir, height, pumpAndSettle (+5 more)

### Community 81 - "pos_screen.dart"
Cohesion: 0.06
Nodes (30): closing_page.dart, item_detail.dart, item_selector.dart, Submitted, _cartOpen, _checkout, _compact, createState (+22 more)

### Community 82 - "pos_widgets.dart"
Cohesion: 0.07
Nodes (27): build, createState, didUpdateWidget, dispose, enabled, _error, _focus, formats (+19 more)

### Community 83 - "child_table.dart"
Cohesion: 0.09
Nodes (23): bool get, build, builder, ChildTable, createState, detent, _DetentSheet, _DetentSheetState (+15 more)

### Community 84 - "stores_screen.dart"
Cohesion: 0.09
Nodes (24): CustomPainter, ../data/stores_db.dart, ago, build, _cardsProvider, color, createState, _DashedBorder (+16 more)

### Community 85 - "item_selector.dart"
Cohesion: 0.12
Nodes (16): RegisterItem, _add, _autoAdd, _clear, createState, _descendants, dispose, _group (+8 more)

### Community 86 - "fixes_test.dart"
Cohesion: 0.05
Nodes (41): DateTime, ../features/setup/data/setup_db_test.dart, package:rx_merchant/features/setup/data/backup.dart, package:rx_merchant/features/setup/data/data_import_db.dart, package:rx_merchant/features/setup/data/refusal.dart, package:rx_merchant/features/setup/logic/data_import.dart, package:rx_merchant/features/stock/logic/barcode.dart, package:rx_merchant/features/stock/logic/serials.dart (+33 more)

### Community 87 - "closing_page.dart"
Cohesion: 0.12
Nodes (16): ../../invoices/data/invoice_db.dart, build, ClosingPage, compact, _counted, createState, _draft, errorColor (+8 more)

### Community 88 - "../../../core/widgets/spacing.dart"
Cohesion: 0.06
Nodes (40): cart_panel.dart, ../../../core/widgets/spacing.dart, ../../../core/widgets/status_chip.dart, ../data/pos_closing_db.dart, ../data/pos_db.dart, FormState, ../../invoices/logic/print_layout.dart, ../../invoices/ui/invoice_providers.dart (+32 more)

### Community 89 - "dashboard_providers.dart"
Cohesion: 0.12
Nodes (16): ../data/dashboard_db.dart, buckets, build, choice, choose, Dashboard, dashboardPath, db (+8 more)

### Community 90 - "Float Rounding"
Cohesion: 0.17
Nodes (11): dart:math, flt, fromSetting, method, _relativeError, rounded, RoundingMethod, scale (+3 more)

### Community 91 - "back_menu_anchor.dart"
Cohesion: 0.14
Nodes (14): ChildBackButtonDispatcher?, _back, BackMenuAnchor, _BackMenuAnchorState, build, builder, _closed, createState (+6 more)

### Community 92 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.06
Nodes (31): package:flutter_test/flutter_test.dart, package:rx_merchant/core/numbers/flt.dart, package:rx_merchant/core/numbers/in_words.dart, package:rx_merchant/features/dashboard/data/dashboard_db.dart, package:rx_merchant/features/invoices/data/invoice_db.dart, package:rx_merchant/features/invoices/data/print_masters.dart, package:rx_merchant/features/invoices/data/returns_db.dart, package:rx_merchant/features/invoices/logic/returns.dart (+23 more)

### Community 93 - "providers.dart"
Cohesion: 0.17
Nodes (11): app_database.dart, Future, code, db, id, storeClosing, SystemSettings, Formats (+3 more)

### Community 94 - "l10n/app_localizations.dart"
Cohesion: 0.10
Nodes (20): l10n/app_localizations.dart, build, errorText, label, LinkField, mandatory, onChanged, onCreateNew (+12 more)

### Community 95 - "dashboard_db.dart"
Cohesion: 0.12
Nodes (15): achievement, Bar, _bars, DashboardDb, Figures, hasAnySale, monthlySales, paymentModes (+7 more)

### Community 96 - "invoice_pdf_test.dart"
Cohesion: 0.22
Nodes (8): package:pdf/pdf.dart, package:pdf/widgets.dart, package:rx_merchant/features/invoices/logic/print_layout.dart, package:rx_merchant/features/invoices/ui/invoice_pdf.dart, _doc, font, _fonts, main

### Community 97 - "dashboard_ui_test.dart"
Cohesion: 0.05
Nodes (40): dart:typed_data, ../../dashboard/data/dashboard_db_test.dart, Icon, package:rx_merchant/core/numbers/format.dart, package:rx_merchant/features/dashboard/ui/dashboard_charts.dart, package:rx_merchant/features/dashboard/ui/dashboard_screen.dart, package:rx_merchant/features/dashboard/ui/sales_report_pages.dart, package:rx_merchant/features/pos/data/pos_db.dart (+32 more)

### Community 98 - "posSettingsProvider"
Cohesion: 0.14
Nodes (26): build, ReturnForm, _ReturnFormState, build, _LinePadState, build, ItemDetail, build (+18 more)

### Community 99 - "package:go_router/go_router.dart"
Cohesion: 0.25
Nodes (7): AdaptiveShell, build, _go, navigationShell, stockBadge, package:go_router/go_router.dart, StatefulNavigationShell

### Community 100 - "print_page.dart"
Cohesion: 0.08
Nodes (25): invoice_pdf.dart, PrintSettings, address, createState, doc, _format, invoiceId, l (+17 more)

### Community 101 - "backup.dart"
Cohesion: 0.09
Nodes (21): core/db/stores.dart, File, backupDirectory, backupsRoot, checkRestorable, databasePath, _deleteSideFiles, deviceBackups (+13 more)

### Community 104 - "invoices_screen.dart"
Cohesion: 0.10
Nodes (21): ../../../core/widgets/date_field.dart, invoice_detail.dart, invoiceListProvider, build, createState, dispose, _filters, id (+13 more)

### Community 105 - "invoice_pdf.dart"
Cohesion: 0.10
Nodes (19): bold, doc, footer, header, invoiceDocument, loadPdfFonts, logo, of (+11 more)

### Community 106 - "window_size.dart"
Cohesion: 0.33
Nodes (5): compact,

  
  medium,, expanded, largeText, of, WindowSize

### Community 107 - "scan.dart"
Cohesion: 0.20
Nodes (10): ../../../core/widgets/child_table.dart, build, createState, _done, onScanned, scanBarcode, ScanButton, _ScanSheet (+2 more)

### Community 108 - "../../../core/db/app_database.dart"
Cohesion: 0.08
Nodes (25): ../../../core/db/app_database.dart, ../data/invoice_db.dart, from, hashCode, InvoiceDb, InvoiceFilters, invoiceIdByName, invoiceView (+17 more)

### Community 109 - "status_chip_test.dart"
Cohesion: 0.06
Nodes (28): @immutable, Chip, StatusColors, package:rx_merchant/core/widgets/link_field.dart, package:rx_merchant/core/widgets/list_detail_pane.dart, package:rx_merchant/core/widgets/report_table.dart, package:rx_merchant/core/widgets/status_chip.dart, package:rx_merchant/core/widgets/status_colors.dart (+20 more)

### Community 110 - "invoice_detail.dart"
Cohesion: 0.12
Nodes (15): ../../../core/widgets/back_menu_anchor.dart, core/widgets/window_size.dart, ../data/returns_db.dart, invoice_providers.dart, Invoice, _cancel, doc, id (+7 more)

### Community 111 - "print_masters.dart"
Cohesion: 0.22
Nodes (8): _followRename, _now, PrintMasters, saveLetterHead, savePrintHeading, saveTerms, _Value, ../../setup/data/setup_queries.dart

### Community 112 - "returns_db.dart"
Cohesion: 0.07
Nodes (26): _batchesFit, cancelInvoice, _returnable, ReturnDraft, _returned, returnProblems, ReturnsDb, salesReturnType (+18 more)

### Community 113 - "store_switch.dart"
Cohesion: 0.15
Nodes (13): cover_photo.dart, storeImageProvider, build, image, name, StoreCover, _storeName, StoreSwitchTile (+5 more)

### Community 114 - "storesProvider"
Cohesion: 0.13
Nodes (19): AsyncNotifier, appDirectoryProvider, currentStoreProvider, Registry, _save, StoresNotifier, storesProvider, sync (+11 more)

### Community 115 - "formatsProvider"
Cohesion: 0.09
Nodes (40): ConsumerWidget, formatsProvider, storeCurrencyProvider, BarsChart, LinesChart, _GoalCard, _NumberCard, _PeriodBar (+32 more)

### Community 116 - "print_layout_test.dart"
Cohesion: 0.18
Nodes (10): package:rx_merchant/features/invoices/logic/escpos.dart, package:rx_merchant/features/invoices/logic/invoice.dart, package:rx_merchant/features/invoices/logic/receipt_text.dart, _invoice, itemName, _layout, main, _options (+2 more)

### Community 117 - "pos_db_test.dart"
Cohesion: 0.08
Nodes (22): dart:convert, dart:io, Map, cart, db, invoice, main, openSessionWith (+14 more)

### Community 118 - "stored_labels.dart"
Cohesion: 0.25
Nodes (7): costingMethodLabel, discountOnLabel, docTypeLabel, paymentTypeLabel, pickBasisLabel, printFormatLabel, roundingLabel

### Community 120 - "build"
Cohesion: 0.67
Nodes (3): _backupsProvider, build, Route /setup/system-settings

### Community 121 - "fixes_screens_test.dart"
Cohesion: 0.05
Nodes (41): ../features/pos/ui/pos_ui_test.dart, ../features/stock/ui/stock_ui_test.dart, FilePickerPlatform, package:file_picker/file_picker.dart, package:rx_merchant/features/pos/ui/pos_providers.dart, package:rx_merchant/features/stock/ui/serial_batch_editor.dart, PlatformFile, Route /pos/closing (+33 more)

### Community 122 - "String?"
Cohesion: 0.67
Nodes (3): CurrentStore, String?, _OpenStore

### Community 123 - "typedef"
Cohesion: 0.12
Nodes (15): ../../../core/numbers/flt.dart, openSystemSettings, Printer, PrinterState, sendRaw, _settings, AttributeValue, combinations (+7 more)

### Community 125 - "package:material_ui/material_ui.dart"
Cohesion: 0.29
Nodes (5): app.dart, tabular, main, package:flutter_riverpod/flutter_riverpod.dart, package:material_ui/material_ui.dart

### Community 126 - "status_colors.dart"
Cohesion: 0.18
Nodes (10): Color, chart, chartColors, copyWith, lerp, of, success, successContainer (+2 more)

### Community 127 - "app_database.dart"
Cohesion: 0.20
Nodes (9): ../../features/stock/data/batch_table.dart, int get, migration, _renameSeeds, schemaVersion, storeId, version, MigrationStrategy get (+1 more)

## Knowledge Gaps
- **2132 isolated node(s):** `_Tokens`, `AppTheme`, `brightness`, `accent`, `onFill` (+2127 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2345 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_return` connect `_return` to `router.dart`, `receipt_text.dart`, `data_import.dart`, `escpos.dart`, `data_pages.dart`, `form_kit.dart`, `tax_template.dart`, `stores.dart`, `stock_documents.dart`, `stock_db_test.dart`, `stock_providers.dart`, `stock_rules.dart`, `package:rx_merchant/core/db/app_database.dart`, `pos_ui_test.dart`, `pos_providers.dart`, `periods.dart`, `item_selector.dart`, `../../../core/widgets/spacing.dart`, `providers.dart`, `dashboard_ui_test.dart`, `invoice_pdf.dart`, `returns_db.dart`, `pos_db_test.dart`, `typedef`?**
  _High betweenness centrality (0.057) - this node is a cross-community bridge._
- **Why does `_int` connect `sales_reports.dart` to `singles.dart`, `stock_entry_page.dart`, `Sale Cart Model`, `invoices_screen.dart`, `stock_masters_pages.dart`, `stock_reconciliation_page.dart`, `../../../core/db/app_database.dart`, `stock_documents.dart`, `pos_screen.dart`, `pos_widgets.dart`, `tax_template_pages.dart`, `report_pages.dart`, `item_selector.dart`, `stock_reports.dart`, `tree_masters.dart`, `../../../core/widgets/spacing.dart`, `tax_template.dart`, `item_pages.dart`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **Why does `Formats` connect `providers.dart` to `stock_entry_page.dart`, `date_field.dart`, `formats.dart`, `serial_batch_editor.dart`, `pos_widgets.dart`, `tax_template_pages.dart`, `item_pages.dart`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **What connects `_Tokens`, `AppTheme`, `brightness` to the rest of the system?**
  _2132 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `singles.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0273972602739726 - nodes in this community are weakly interconnected._
- **Should `report_table.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.04541062801932367 - nodes in this community are weakly interconnected._
- **Should `router.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05405405405405406 - nodes in this community are weakly interconnected._