# Graph Report - rx_merchant  (2026-12-03)

## Corpus Check
- 146 files · ~115,958 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 2812 nodes · 4575 edges · 134 communities (124 shown, 7 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4d9482aa`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- singles.dart
- report_table.dart
- router.dart
- Invoice Model
- formats.dart
- format.dart
- returns_db.dart
- sales_reports.dart
- in_words.dart
- Stock Valuation Methods
- Spacing Constants
- tax_template_test.dart
- Android Main Activity
- Project README
- data_import.dart
- settings_pages.dart
- tax_template_pages.dart
- Sale Totals Calculation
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
- data_import_db.dart
- stock_entry_page.dart
- State
- ConsumerStatefulWidget
- Sale Cart Model
- StatelessWidget
- app.dart
- sales_report_pages.dart
- AppDatabase
- stock_masters_pages.dart
- package:material_ui/material_ui.dart
- stock_reconciliation_page.dart
- appDatabaseProvider
- import_backup_test.dart
- serial_batch_editor.dart
- stock_documents.dart
- stock_screen.dart
- Barcode Validation
- stock_db_test.dart
- report_pages.dart
- tree_masters.dart
- Stock Entry Database
- Stock Masters Data
- stock_reports.dart
- stock_providers.dart
- stock_rules.dart
- Stock Ledger Posting
- printing_pages.dart
- core/db/providers.dart
- app_test.dart
- stock_reconciliation_db.dart
- Stock List Queries
- status_chip_test.dart
- pos_ui_test.dart
- date_field.dart
- dashboard_screen.dart
- POS Sale Database
- build
- pos_closing_db.dart
- build
- list_detail_pane.dart
- cart_panel.dart
- List
- Serial Number Ranges
- dashboard_charts.dart
- pos_providers.dart
- print_layout.dart
- periods.dart
- naming_series_page.dart
- _return
- pos_screen.dart
- pos_widgets.dart
- pos_db_test.dart
- returns.dart
- item_selector.dart
- dart:io
- closing_page.dart
- VoidCallback?
- dashboard_providers.dart
- Float Rounding
- refusal.dart
- invoices_db_test.dart
- providers.dart
- receipt_text.dart
- dashboard_db.dart
- country_info.dart
- dashboard_ui_test.dart
- ConsumerState
- ValueChanged
- print_page.dart
- ../../../core/numbers/format.dart
- Item Tax Row Editor
- SalesTaxesTemplatePage
- invoices_screen.dart
- invoice_pdf.dart
- _ValueEditor
- package:drift/drift.dart
- invoice_db.dart
- package:flutter_test/flutter_test.dart
- invoice_detail.dart
- backup.dart
- return_form.dart
- invoice_pdf_test.dart
- setup_db_test.dart
- formatsProvider
- print_layout_test.dart
- ../../../core/db/app_database.dart
- ../../../core/db/singles.dart
- stored_labels.dart
- build
- build
- String?
- typedef
- Tax Row Editor
- window_size.dart
- status_colors.dart
- int get
- systemSettingsProvider
- pump.dart
- package:flutter_riverpod/flutter_riverpod.dart
- _FormTabState
- _MotionAwareTransitions
- _CostEditor

## God Nodes (most connected - your core abstractions)
1. `formatsProvider` - 93 edges
2. `appDatabaseProvider` - 81 edges
3. `warehousesProvider` - 28 edges
4. `AppDatabase` - 27 edges
5. `_return` - 25 edges
6. `itemRowsProvider` - 25 edges
7. `posSettingsProvider` - 20 edges
8. `_int` - 19 edges
9. `cartProvider` - 19 edges
10. `stockSettingsProvider` - 19 edges

## Surprising Connections (you probably didn't know these)
- `DefaultSeries` --extends--> `AppDatabase`  [EXTRACTED]
  lib/core/naming/naming_series.dart → lib/core/db/app_database.dart
- `NamingSeries` --extends--> `AppDatabase`  [EXTRACTED]
  lib/core/naming/naming_series.dart → lib/core/db/app_database.dart
- `DashboardDb` --extends--> `AppDatabase`  [EXTRACTED]
  lib/features/dashboard/data/dashboard_db.dart → lib/core/db/app_database.dart
- `PrintMasters` --extends--> `AppDatabase`  [EXTRACTED]
  lib/features/invoices/data/print_masters.dart → lib/core/db/app_database.dart
- `PosClosingDb` --extends--> `AppDatabase`  [EXTRACTED]
  lib/features/pos/data/pos_closing_db.dart → lib/core/db/app_database.dart

## Import Cycles
- None detected.

## Communities (134 total, 7 thin omitted)

### Community 0 - "singles.dart"
Cohesion: 0.03
Nodes (76): abbr, actionOnNewInvoice, addDraftHeading, allowDiscountChange, allowNegativeStock, allowPrintForCancelled, allowPrintForDraft, allowRateChange (+68 more)

### Community 1 - "report_table.dart"
Cohesion: 0.06
Nodes (32): child_table.dart, figures.dart, _body, build, columns, createState, dispose, emptyText (+24 more)

### Community 2 - "router.dart"
Cohesion: 0.10
Nodes (20): core/widgets/adaptive_shell.dart, features/dashboard/ui/dashboard_providers.dart, features/dashboard/ui/dashboard_screen.dart, features/dashboard/ui/sales_report_pages.dart, features/invoices/ui/invoice_providers.dart, features/invoices/ui/invoices_screen.dart, features/pos/ui/pos_providers.dart, features/pos/ui/pos_screen.dart (+12 more)

### Community 3 - "Invoice Model"
Cohesion: 0.04
Nodes (46): DateTime, against, amount, batches, changeAmount, description, discountAmount, discountPercentage (+38 more)

### Community 4 - "formats.dart"
Cohesion: 0.12
Nodes (16): CurrencyData?, ../db/singles.dart, flt.dart, format.dart, GlobalDefaults, currency, date, decimalMark (+8 more)

### Community 5 - "format.dart"
Cohesion: 0.07
Nodes (28): cut, decimalMarkOf, decimalPart, decimalSeparator, dot, fixed, formatCurrency, formatDate (+20 more)

### Community 6 - "returns_db.dart"
Cohesion: 0.12
Nodes (16): _batchesFit, cancelInvoice, _returnable, ReturnDraft, _returned, returnProblems, salesReturnType, _serialsAvailable (+8 more)

### Community 7 - "sales_reports.dart"
Cohesion: 0.11
Nodes (17): dashboard_db.dart, _int, Analytics, byGroup, grossProfit, groupBy, itemGroupId, itemId (+9 more)

### Community 8 - "in_words.dart"
Cohesion: 0.12
Nodes (16): _below1000, cents, groups, hundreds, indian, moneyInWords, _ones, out (+8 more)

### Community 9 - "Stock Valuation Methods"
Cohesion: 0.09
Nodes (21): fifo,
  movingAverage,, _addLayer, _bySerial, _fromQueue, fromSetting, issue, method, precision (+13 more)

### Community 10 - "Spacing Constants"
Cohesion: 0.25
Nodes (7): AppSpacing, lg, md, sm, unit, xs, static const double

### Community 11 - "tax_template_test.dart"
Cohesion: 0.18
Nodes (9): package:rx_merchant/core/numbers/flt.dart, package:rx_merchant/features/setup/logic/tax_template.dart, bankers, commercial, main, main, qty, row (+1 more)

### Community 12 - "Android Main Activity"
Cohesion: 0.60
Nodes (3): MainActivity, FlutterActivity, FlutterEngine

### Community 17 - "data_import.dart"
Cohesion: 0.04
Nodes (53): barcode, barcodes, barcodeType, brand, brands, Col, ColumnKind, columns (+45 more)

### Community 18 - "settings_pages.dart"
Cohesion: 0.06
Nodes (32): Iterable, createState, dateFormats, db, doctype, _enabledPriceListsProvider, _field, FieldKind (+24 more)

### Community 19 - "tax_template_pages.dart"
Cohesion: 0.05
Nodes (42): class, ItemTaxTemplateData?, _amount, chargeTypeText, createState, db, _description, _disabled (+34 more)

### Community 20 - "Sale Totals Calculation"
Cohesion: 0.04
Nodes (56): double get, addToLastRow, amount, c, _Calc, computeTotals, disableRoundedTotal, discount (+48 more)

### Community 21 - "simple_masters.dart"
Cohesion: 0.08
Nodes (24): CurrencyCompanion?, FormState, _choice, createState, CurrencyPage, db, dispose, _edit (+16 more)

### Community 22 - "escpos.dart"
Cohesion: 0.11
Nodes (17): _align, _ascii, _bold, cut, drawer, escCut, escDrawer, escInit (+9 more)

### Community 23 - "data_pages.dart"
Cohesion: 0.06
Nodes (35): ../data/backup.dart, ../data/data_import_db.dart, ImportRecordType, ImportType, _body, _busy, _chooseFile, copy (+27 more)

### Community 24 - "setup_queries.dart"
Cohesion: 0.10
Nodes (20): addCurrency, _checkPriceLists, _defaultPriceListName, deleteMaster, exists, highestUsedNumber, itemTaxTemplateRows, _now (+12 more)

### Community 25 - "form_kit.dart"
Cohesion: 0.04
Nodes (54): ../data/refusal.dart, GlobalKey, a, actions, attempt, _autovalidate, build, cancel (+46 more)

### Community 26 - "tax_template.dart"
Cohesion: 0.10
Nodes (20): bool get, ChargeType, description, effectiveRate, included, isPreviousRow, method, of (+12 more)

### Community 27 - "wizard_screen.dart"
Cohesion: 0.08
Nodes (24): ../../../core/widgets/link_field.dart, ../data/country_info.dart, _abbr, _abbrEdited, build, _busy, _canGoOn, _country (+16 more)

### Community 28 - "setup_screen.dart"
Cohesion: 0.11
Nodes (18): ../../../core/widgets/list_detail_pane.dart, data_pages.dart, form_kit.dart, ../../invoices/ui/printing_pages.dart, build, id, page, path (+10 more)

### Community 29 - "item_pages.dart"
Cohesion: 0.03
Nodes (73): int? _shelfLife,, ItemData?, _attributes, _Barcode, _barcodes, _batchSeries, _code, _combos (+65 more)

### Community 30 - "dashboard_db_test.dart"
Cohesion: 0.07
Nodes (28): await, package:rx_merchant/features/dashboard/data/sales_reports.dart, package:rx_merchant/features/dashboard/logic/periods.dart, a, b, cancel, day1, day2 (+20 more)

### Community 31 - "data_import_db.dart"
Cohesion: 0.17
Nodes (11): double d when, _cell, d, DataImportDb, exportRows, _ids, ImportLogLine, importLookups (+3 more)

### Community 32 - "stock_entry_page.dart"
Cohesion: 0.04
Nodes (51): int? _from,, _act, _allowZero, _amount, _costs, createState, db, _description (+43 more)

### Community 33 - "State"
Cohesion: 0.12
Nodes (25): ChartCard, _ChartCardState, LiveNumberField, _LiveNumberFieldState, DiscardGuard, FormPage, _FormPageState, _AttributeEditor (+17 more)

### Community 34 - "ConsumerStatefulWidget"
Cohesion: 0.08
Nodes (25): ConsumerStatefulWidget, _LetterHeadForm, _LetterHeadFormState, _TermsForm, _TermsFormState, BackupsPage, _BackupsPageState, DataImportPage (+17 more)

### Community 35 - "Sale Cart Model"
Cohesion: 0.05
Nodes (40): additionalDiscountPercentage, addToSale, againstLineId, batchNo, dirty, discountAmount, discountOnNetTotal, discountPercentage (+32 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.12
Nodes (16): DateField, ReportFilters, _FirstSale, InvoicesScreen, TotalRow, _RecordTypePicker, DeleteRow, FieldGrid (+8 more)

### Community 37 - "app.dart"
Cohesion: 0.07
Nodes (26): Brightness, Color chart2,, Color error, success,, ../../../core/widgets/status_colors.dart, Duration get, accent, _android, AppTheme (+18 more)

### Community 38 - "sales_report_pages.dart"
Cohesion: 0.08
Nodes (24): ../../../core/widgets/report_table.dart, ../data/sales_reports.dart, Future, _changed, _chart, _Col, createState, _data (+16 more)

### Community 39 - "AppDatabase"
Cohesion: 0.14
Nodes (14): _, @DriftDatabase, AppDatabase, SinglesAccess, SalesReports, InvoiceDb, ReturnsDb, PosDb (+6 more)

### Community 40 - "stock_masters_pages.dart"
Cohesion: 0.05
Nodes (43): BatchRow?, BrandData, ItemAttributeData?, ItemPriceData?, _abbr, attribute, batch, _batchId (+35 more)

### Community 41 - "package:material_ui/material_ui.dart"
Cohesion: 0.12
Nodes (15): l10n/app_localizations.dart, AdaptiveShell, build, _go, navigationShell, stockBadge, tabular, build (+7 more)

### Community 42 - "stock_reconciliation_page.dart"
Cohesion: 0.05
Nodes (40): ../data/stock_entry_db.dart, ../data/stock_reconciliation_db.dart, _act, _at, createState, _csvHeader, _currentQty, _currentRate (+32 more)

### Community 43 - "appDatabaseProvider"
Cohesion: 0.19
Nodes (25): AsyncNotifier, appDatabaseProvider, dbTickProvider, CartNotifier, _inventory, _load, _save, build (+17 more)

### Community 44 - "import_backup_test.dart"
Cohesion: 0.08
Nodes (21): package:rx_merchant/features/setup/data/backup.dart, package:rx_merchant/features/setup/data/data_import_db.dart, package:rx_merchant/features/setup/data/refusal.dart, package:rx_merchant/features/setup/logic/data_import.dart, package:rx_merchant/features/stock/logic/barcode.dart, package:rx_merchant/features/stock/logic/serials.dart, package:rx_merchant/features/stock/logic/stock_rules.dart, package:rx_merchant/features/stock/logic/valuation.dart (+13 more)

### Community 45 - "serial_batch_editor.dart"
Cohesion: 0.07
Nodes (31): _add, _batch, build, _changed, createState, _csvHeader, dispose, _edit (+23 more)

### Community 46 - "stock_documents.dart"
Cohesion: 0.06
Nodes (32): allowZero, basicRate, batchNo, currentQty, currentRate, entries, EntryLine, factor (+24 more)

### Community 47 - "stock_screen.dart"
Cohesion: 0.12
Nodes (15): ../../../core/widgets/large_title_scaffold.dart, item_pages.dart, id, page, path, query, selected, stockPage (+7 more)

### Community 48 - "Barcode Validation"
Cohesion: 0.40
Nodes (4): _checkDigitOk, digitsOnly, sum, validBarcode

### Community 49 - "stock_db_test.dart"
Cohesion: 0.07
Nodes (26): int? to,
  List, ItemTables, package:rx_merchant/features/stock/data/stock_ledger.dart, package:rx_merchant/features/stock/data/stock_reconciliation_db.dart, package:rx_merchant/features/stock/data/stock_reports.dart, allowNegative, batch, binOf (+18 more)

### Community 50 - "report_pages.dart"
Cohesion: 0.07
Nodes (27): ../data/stock_ledger.dart, _Col, createState, _date, _f, _Filter, _filters, _format (+19 more)

### Community 51 - "tree_masters.dart"
Cohesion: 0.07
Nodes (29): AsyncValue, ../data/stock_masters.dart, ItemGroupData?, all, createState, _disabled, dispose, _flat (+21 more)

### Community 52 - "Stock Entry Database"
Cohesion: 0.07
Nodes (27): amendedName, amendStockEntry, availableEntries, cancelStockEntry, _checkEntries, _clearLines, createBatch, currencyPrecision (+19 more)

### Community 53 - "Stock Masters Data"
Cohesion: 0.08
Nodes (24): _checkBarcodes, _checkDefaultWarehouse, _checkItemChange, createVariants, _defaultWarehouseName, deleteWarehouse, hasLedger, itemTaxTemplateOf (+16 more)

### Community 54 - "stock_reports.dart"
Cohesion: 0.04
Nodes (46): build, builder, ChildTable, createState, detent, _DetentSheet, _DetentSheetState, dispose (+38 more)

### Community 55 - "stock_providers.dart"
Cohesion: 0.07
Nodes (36): dart:typed_data, ../data/stock_lists.dart, ../data/stock_reports.dart, StockSettings, build, _shown, ItemTaxTemplatePage, itemTaxTemplatesProvider (+28 more)

### Community 56 - "stock_rules.dart"
Cohesion: 0.10
Nodes (19): base, BatchStatus, best, defaultExpiry, given, isWhole, itemTaxTemplateFor, left (+11 more)

### Community 57 - "Stock Ledger Posting"
Cohesion: 0.11
Nodes (17): cancelLedger, Chain, Changes, checkNotFrozen, _never, _passOnTransferRates, postLedger, rebuildBins (+9 more)

### Community 58 - "printing_pages.dart"
Cohesion: 0.06
Nodes (36): ../data/print_masters.dart, LetterHeadData?, build, createState, db, _default, _disabled, dispose (+28 more)

### Community 59 - "core/db/providers.dart"
Cohesion: 0.06
Nodes (43): cart_panel.dart, core/db/providers.dart, ../../../core/widgets/spacing.dart, ../../../core/widgets/status_chip.dart, ../data/pos_closing_db.dart, ../data/pos_db.dart, ../../invoices/ui/invoice_providers.dart, ../../invoices/ui/invoices_screen.dart (+35 more)

### Community 60 - "app_test.dart"
Cohesion: 0.09
Nodes (22): ListTile, NavigationDestination, NavigationRail, package:drift/native.dart, package:rx_merchant/core/db/app_database.dart, package:rx_merchant/core/db/providers.dart, package:rx_merchant/core/naming/naming_series.dart, required double width,
  bool (+14 more)

### Community 61 - "stock_reconciliation_db.dart"
Cohesion: 0.14
Nodes (13): amendStockReconciliation, cancelStockReconciliation, fetchItems, fillCurrent, reconciliationLines, saveStockReconciliation, StockReconciliationDb, stockReconciliationType (+5 more)

### Community 62 - "Stock List Queries"
Cohesion: 0.14
Nodes (13): BatchListRow, idByName, ItemRow, PriceRow, SerialListRow, StockLists, StripChip, valuationMethodLocked (+5 more)

### Community 63 - "status_chip_test.dart"
Cohesion: 0.10
Nodes (20): @immutable, Chip, StatusColors, MaterialPageRoute, package:rx_merchant/app.dart, package:rx_merchant/core/widgets/status_chip.dart, package:rx_merchant/core/widgets/status_colors.dart, package:rx_merchant/core/widgets/stored_labels.dart (+12 more)

### Community 64 - "pos_ui_test.dart"
Cohesion: 0.07
Nodes (26): ../data/stock_db_test.dart, FilledButton, package:rx_merchant/features/pos/ui/item_detail.dart, package:rx_merchant/features/stock/data/stock_masters.dart, ScrollableState, ../../setup/data/setup_db_test.dart, db, height (+18 more)

### Community 65 - "date_field.dart"
Cohesion: 0.07
Nodes (27): DefaultMaterialLocalizations, build, dateHelpText, enabled, firstDayOfWeekIndex, formatCompactDate, formats, invalidDate (+19 more)

### Community 66 - "dashboard_screen.dart"
Cohesion: 0.09
Nodes (22): dashboard_charts.dart, dashboard_providers.dart, double?, before, _Body, createState, d, detail (+14 more)

### Community 67 - "POS Sale Database"
Cohesion: 0.06
Nodes (31): ../../../core/numbers/in_words.dart, _batchIdOf, _checkSaleEntries, _clearChildren, deleteSale, deliverSerials, _entriesOf, formats (+23 more)

### Community 68 - "build"
Cohesion: 0.22
Nodes (13): singleProvider, periodProvider, _BodyState, build, build, countryInfoProvider, GlobalDefaultsPage, StoreProfilePage (+5 more)

### Community 69 - "pos_closing_db.dart"
Cohesion: 0.15
Nodes (12): ../../../core/naming/naming_series.dart, cancellableClosing, cancelLastClosing, changeModeOf, ClosingDraft, _heldOrders, PosClosingDb, posClosingType (+4 more)

### Community 70 - "build"
Cohesion: 0.13
Nodes (23): build, ItemDetail, _changed, _submit, registerItemsProvider, sellingSettingsProvider, PriceListPage, priceListsProvider (+15 more)

### Community 71 - "list_detail_pane.dart"
Cohesion: 0.17
Nodes (11): InheritedWidget, _BesideDetail, build, detail, list, ListDetailPane, _listWidth, updateShouldNotify (+3 more)

### Community 72 - "cart_panel.dart"
Cohesion: 0.10
Nodes (19): byPercent, createState, didUpdateWidget, _discountDialog, _field, formats, _key, l (+11 more)

### Community 73 - "List"
Cohesion: 0.20
Nodes (9): actions, backgroundColor, build, LargeTitleScaffold, sliverCentered, slivers, title, List (+1 more)

### Community 74 - "Serial Number Ranges"
Cohesion: 0.29
Nodes (6): from, m, prefix, serialRange, to, width

### Community 75 - "dashboard_charts.dart"
Cohesion: 0.09
Nodes (22): action, _axisLabel, axisStep, bars, bucketLabel, build, chart, chartHeight (+14 more)

### Community 76 - "pos_providers.dart"
Cohesion: 0.07
Nodes (26): AppDatabase get, PosSettings, SellingSettings, add, build, changed, _db, list (+18 more)

### Community 77 - "print_layout.dart"
Cohesion: 0.04
Nodes (47): @DataClassName, IntColumn get, invoice.dart, barcode, columns, compact, discountOf, footer (+39 more)

### Community 78 - "periods.dart"
Cohesion: 0.10
Nodes (19): bucketsOf, dayIndex, dayOf, first, lengthOf, out, parseDay, Period (+11 more)

### Community 79 - "naming_series_page.dart"
Cohesion: 0.10
Nodes (24): ../../../core/widgets/stored_labels.dart, ../data/seed.dart, ../data/setup_queries.dart, build, createState, current, db, digits (+16 more)

### Community 80 - "_return"
Cohesion: 0.22
Nodes (8): ../../../core/numbers/flt.dart, _return, AttributeValue, combinations, numericValues, plainNumber, r, variantCode

### Community 81 - "pos_screen.dart"
Cohesion: 0.07
Nodes (29): closing_page.dart, item_detail.dart, item_selector.dart, Submitted, _cartOpen, _checkout, _compact, createState (+21 more)

### Community 82 - "pos_widgets.dart"
Cohesion: 0.09
Nodes (21): ../../../core/widgets/figures.dart, build, createState, didUpdateWidget, dispose, enabled, _error, _focus (+13 more)

### Community 83 - "pos_db_test.dart"
Cohesion: 0.07
Nodes (26): package:rx_merchant/features/pos/data/pos_closing_db.dart, package:rx_merchant/features/pos/logic/sale.dart, package:rx_merchant/features/pos/logic/totals.dart, package:rx_merchant/features/stock/data/stock_entry_db.dart, package:rx_merchant/features/stock/logic/stock_documents.dart, cart, db, invoice (+18 more)

### Community 84 - "returns.dart"
Cohesion: 0.14
Nodes (13): f, method, need, out, ReturnBasis, returned, scaleReturn, share (+5 more)

### Community 85 - "item_selector.dart"
Cohesion: 0.12
Nodes (16): dart:async, RegisterItem, _add, _autoAdd, _clear, createState, _descendants, dispose (+8 more)

### Community 86 - "dart:io"
Cohesion: 0.20
Nodes (9): dart:convert, dart:io, package:rx_merchant/features/setup/ui/settings_pages.dart, main, arb, _jargon, main, messages (+1 more)

### Community 87 - "closing_page.dart"
Cohesion: 0.12
Nodes (15): ../../invoices/data/invoice_db.dart, build, ClosingPage, compact, _counted, createState, _draft, errorColor (+7 more)

### Community 88 - "VoidCallback?"
Cohesion: 0.20
Nodes (9): build, errorText, label, LinkField, mandatory, onChanged, onCreateNew, value (+1 more)

### Community 89 - "dashboard_providers.dart"
Cohesion: 0.11
Nodes (19): ../data/dashboard_db.dart, buckets, build, choice, choose, Dashboard, dashboardPath, dashboardProvider (+11 more)

### Community 90 - "Float Rounding"
Cohesion: 0.17
Nodes (11): dart:math, flt, fromSetting, method, _relativeError, rounded, RoundingMethod, scale (+3 more)

### Community 91 - "refusal.dart"
Cohesion: 0.17
Nodes (11): all, args, detail, _foreignKey, _primaryKey, reason, Refusal, toString (+3 more)

### Community 92 - "invoices_db_test.dart"
Cohesion: 0.08
Nodes (25): package:rx_merchant/features/dashboard/data/dashboard_db.dart, package:rx_merchant/features/invoices/data/invoice_db.dart, package:rx_merchant/features/invoices/data/print_masters.dart, package:rx_merchant/features/invoices/data/returns_db.dart, package:rx_merchant/features/invoices/logic/returns.dart, package:rx_merchant/features/pos/data/pos_db.dart, package:rx_merchant/features/pos/ui/pos_widgets.dart, ../../pos/data/pos_db_test.dart (+17 more)

### Community 93 - "providers.dart"
Cohesion: 0.25
Nodes (7): app_database.dart, code, db, SystemSettings, Formats, ../numbers/formats.dart, singles.dart

### Community 94 - "receipt_text.dart"
Cohesion: 0.12
Nodes (16): center, indent, last, left, line, lines, out, pair (+8 more)

### Community 95 - "dashboard_db.dart"
Cohesion: 0.12
Nodes (16): achievement, Bar, _bars, DashboardDb, Figures, hasAnySale, monthlySales, paymentModes (+8 more)

### Community 96 - "country_info.dart"
Cohesion: 0.11
Nodes (17): bytes, code, CountryInfo, currency, currencyName, currencyPrecision, dateFormat, fraction (+9 more)

### Community 97 - "dashboard_ui_test.dart"
Cohesion: 0.10
Nodes (19): package:rx_merchant/core/numbers/format.dart, package:rx_merchant/features/dashboard/ui/dashboard_charts.dart, package:rx_merchant/features/dashboard/ui/dashboard_screen.dart, package:rx_merchant/features/dashboard/ui/sales_report_pages.dart, package:rx_merchant/router.dart, main, db, home (+11 more)

### Community 98 - "ConsumerState"
Cohesion: 0.12
Nodes (30): ConsumerState, _PrintPageState, build, _ReturnFormState, build, CartPanel, _LinePadState, _ClosingPageState (+22 more)

### Community 99 - "ValueChanged"
Cohesion: 0.20
Nodes (9): ../../../core/widgets/child_table.dart, build, createState, _done, onScanned, scanBarcode, ScanButton, package:mobile_scanner/mobile_scanner.dart (+1 more)

### Community 100 - "print_page.dart"
Cohesion: 0.08
Nodes (25): invoice_pdf.dart, PrintSettings, address, createState, doc, _format, invoiceId, l (+17 more)

### Community 101 - "../../../core/numbers/format.dart"
Cohesion: 0.20
Nodes (9): ../../../core/numbers/format.dart, _followRename, _now, PrintMasters, saveLetterHead, savePrintHeading, saveTerms, _Value (+1 more)

### Community 104 - "invoices_screen.dart"
Cohesion: 0.10
Nodes (21): ../../../core/widgets/date_field.dart, invoice_detail.dart, invoiceListProvider, build, createState, dispose, _filters, id (+13 more)

### Community 105 - "invoice_pdf.dart"
Cohesion: 0.10
Nodes (19): bold, doc, footer, header, invoiceDocument, loadPdfFonts, logo, of (+11 more)

### Community 107 - "package:drift/drift.dart"
Cohesion: 0.20
Nodes (9): ../db/app_database.dart, counter, DefaultSeries, NamingSeries, nextName, parseSeries, resolved, two (+1 more)

### Community 108 - "invoice_db.dart"
Cohesion: 0.12
Nodes (16): from, hashCode, InvoiceFilters, invoiceIdByName, invoiceView, _line, of, operator (+8 more)

### Community 109 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.08
Nodes (26): ../../../core/widgets/pump.dart, package:flutter_test/flutter_test.dart, package:rx_merchant/core/db/singles.dart, package:rx_merchant/core/numbers/formats.dart, package:rx_merchant/core/numbers/in_words.dart, package:rx_merchant/core/widgets/child_table.dart, package:rx_merchant/core/widgets/date_field.dart, package:rx_merchant/core/widgets/list_detail_pane.dart (+18 more)

### Community 110 - "invoice_detail.dart"
Cohesion: 0.12
Nodes (16): ../../../core/numbers/formats.dart, core/widgets/window_size.dart, ../data/returns_db.dart, invoice_providers.dart, Invoice, _cancel, doc, id (+8 more)

### Community 111 - "backup.dart"
Cohesion: 0.12
Nodes (15): File, backupDirectory, Backups, checkRestorable, close, databasePath, out, restoreDatabase (+7 more)

### Community 112 - "return_form.dart"
Cohesion: 0.11
Nodes (18): _apply, createState, _draft, _error, initState, _line, _lines, _name (+10 more)

### Community 113 - "invoice_pdf_test.dart"
Cohesion: 0.22
Nodes (8): package:pdf/pdf.dart, package:pdf/widgets.dart, package:rx_merchant/features/invoices/logic/print_layout.dart, package:rx_merchant/features/invoices/ui/invoice_pdf.dart, _doc, font, _fonts, main

### Community 114 - "setup_db_test.dart"
Cohesion: 0.15
Nodes (12): Exception, RefusedAll, RefusedException, package:rx_merchant/features/setup/data/country_info.dart, package:rx_merchant/features/setup/data/seed.dart, package:rx_merchant/features/setup/data/setup_queries.dart, completeSetup, db (+4 more)

### Community 115 - "formatsProvider"
Cohesion: 0.08
Nodes (39): ConsumerWidget, formatsProvider, BarsChart, LinesChart, salesTickProvider, _GoalCard, _NumberCard, _PeriodBar (+31 more)

### Community 116 - "print_layout_test.dart"
Cohesion: 0.18
Nodes (10): package:rx_merchant/features/invoices/logic/escpos.dart, package:rx_merchant/features/invoices/logic/invoice.dart, package:rx_merchant/features/invoices/logic/receipt_text.dart, _invoice, itemName, _layout, main, _options (+2 more)

### Community 117 - "../../../core/db/app_database.dart"
Cohesion: 0.25
Nodes (7): ../../../core/db/app_database.dart, ../data/invoice_db.dart, db, invoicePath, invoicesLink, invoicesPath, returnPath

### Community 118 - "../../../core/db/singles.dart"
Cohesion: 0.25
Nodes (7): ../../../core/db/singles.dart, country_info.dart, completeSetup, defaultNamingSeries, _fractionalUoms, SetupSeed, _wholeNumberUoms

### Community 119 - "stored_labels.dart"
Cohesion: 0.25
Nodes (7): costingMethodLabel, discountOnLabel, docTypeLabel, paymentTypeLabel, pickBasisLabel, printFormatLabel, roundingLabel

### Community 120 - "build"
Cohesion: 0.67
Nodes (3): _backupsProvider, build, Route /setup/system-settings

### Community 121 - "build"
Cohesion: 0.18
Nodes (11): storeCurrencyProvider, totalsRows, build, _CurrencyPageState, taxesProvider, TaxPage, build, _ItemTaxTemplateForm (+3 more)

### Community 122 - "String?"
Cohesion: 0.20
Nodes (9): package:rx_merchant/core/widgets/link_field.dart, String?, cleared, created, field, groups, main, picked (+1 more)

### Community 123 - "typedef"
Cohesion: 0.25
Nodes (7): openSystemSettings, Printer, PrinterState, sendRaw, _settings, package:print_bluetooth_thermal/print_bluetooth_thermal.dart, typedef

### Community 125 - "window_size.dart"
Cohesion: 0.33
Nodes (5): compact,

  
  medium,, expanded, largeText, of, WindowSize

### Community 126 - "status_colors.dart"
Cohesion: 0.22
Nodes (8): Color, copyWith, lerp, of, success, successContainer, warning, warningContainer

### Community 127 - "int get"
Cohesion: 0.29
Nodes (6): ../../features/stock/data/batch_table.dart, int get, migration, schemaVersion, MigrationStrategy get, package:drift_flutter/drift_flutter.dart

### Community 128 - "systemSettingsProvider"
Cohesion: 0.40
Nodes (6): App, build, systemSettingsProvider, build, _LoadingScreen, routerProvider

### Community 129 - "pump.dart"
Cohesion: 0.29
Nodes (6): package:rx_merchant/l10n/app_localizations.dart, height, pumpAndSettle, pumpInApp, pumpWidget, width

### Community 130 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.50
Nodes (3): app.dart, main, package:flutter_riverpod/flutter_riverpod.dart

### Community 131 - "_FormTabState"
Cohesion: 0.67
Nodes (3): AutomaticKeepAliveClientMixin, FormTab, _FormTabState

## Knowledge Gaps
- **1870 isolated node(s):** `_Tokens`, `AppTheme`, `brightness`, `accent`, `onFill` (+1865 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2074 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_return` connect `_return` to `router.dart`, `in_words.dart`, `data_import.dart`, `escpos.dart`, `form_kit.dart`, `tax_template.dart`, `stock_documents.dart`, `stock_db_test.dart`, `stock_providers.dart`, `stock_rules.dart`, `core/db/providers.dart`, `pos_ui_test.dart`, `pos_providers.dart`, `periods.dart`, `pos_db_test.dart`, `returns.dart`, `item_selector.dart`, `invoices_db_test.dart`, `providers.dart`, `receipt_text.dart`, `dashboard_ui_test.dart`, `invoice_pdf.dart`, `setup_db_test.dart`?**
  _High betweenness centrality (0.070) - this node is a cross-community bridge._
- **Why does `_int` connect `sales_reports.dart` to `singles.dart`, `stock_entry_page.dart`, `Sale Cart Model`, `invoices_screen.dart`, `stock_masters_pages.dart`, `stock_reconciliation_page.dart`, `invoice_db.dart`, `stock_documents.dart`, `pos_screen.dart`, `pos_widgets.dart`, `tax_template_pages.dart`, `report_pages.dart`, `item_selector.dart`, `stock_reports.dart`, `tree_masters.dart`, `tax_template.dart`, `core/db/providers.dart`, `item_pages.dart`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Why does `formatsProvider` connect `formatsProvider` to `ConsumerState`, `ConsumerStatefulWidget`, `build`, `build`, `invoices_screen.dart`, `cart_panel.dart`, `dashboard_charts.dart`, `appDatabaseProvider`, `pos_providers.dart`, `return_form.dart`, `settings_pages.dart`, `item_pages.dart`, `stock_providers.dart`, `closing_page.dart`, `build`, `build`, `printing_pages.dart`, `providers.dart`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **What connects `_Tokens`, `AppTheme`, `brightness` to the rest of the system?**
  _1870 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `singles.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.025974025974025976 - nodes in this community are weakly interconnected._
- **Should `report_table.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0625 - nodes in this community are weakly interconnected._
- **Should `router.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.09523809523809523 - nodes in this community are weakly interconnected._