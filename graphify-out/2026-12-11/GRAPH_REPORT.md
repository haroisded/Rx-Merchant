# Graph Report - rx_merchant  (2026-12-11)

## Corpus Check
- 164 files · ~142,892 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3163 nodes · 5262 edges · 132 communities (125 shown, 4 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ad756cbf`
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
- sales_reports.dart
- receipt_text.dart
- Stock Valuation Methods
- Spacing Constants
- stock_reconciliation_db.dart
- Android Main Activity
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
- appDatabaseProvider
- Sale Cart Model
- StatelessWidget
- app.dart
- sales_report_pages.dart
- AppDatabase
- stock_masters_pages.dart
- stores.dart
- stock_reconciliation_page.dart
- dashboard_charts.dart
- package:flutter_test/flutter_test.dart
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
- recent_orders.dart
- package:drift/drift.dart
- stores_db.dart
- Stock List Queries
- warehousesProvider
- stock_ui_test.dart
- date_field.dart
- dashboard_screen.dart
- POS Sale Database
- build
- batch_table.dart
- support.dart
- screens_test.dart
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
- package:flutter_riverpod/flutter_riverpod.dart
- dashboard_providers.dart
- Float Rounding
- return_form.dart
- invoices_db_test.dart
- providers.dart
- list_detail_pane.dart
- dashboard_db.dart
- country_info.dart
- dashboard_ui_test.dart
- posSettingsProvider
- package:material_ui/material_ui.dart
- print_page.dart
- backup.dart
- Item Tax Row Editor
- SalesTaxesTemplatePage
- invoices_screen.dart
- invoice_pdf.dart
- ../../../core/db/app_database.dart
- ValueChanged
- invoice_db.dart
- pos_ui_test.dart
- invoice_detail.dart
- refusal.dart
- returns_db.dart
- store_switch.dart
- storesProvider
- formatsProvider
- print_layout_test.dart
- pos_db_test.dart
- Batches
- l10n/app_localizations.dart
- build
- fixes_screens_test.dart
- status_chip_test.dart
- typedef
- Tax Row Editor
- ../../../core/widgets/spacing.dart
- status_colors.dart
- app_database.dart
- String?
- pos_closing_db.dart
- main
- naming_series.dart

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
- `_OpenStore` --inherits--> `CurrentStore`  [EXTRACTED]
  test/core/widgets/pump.dart → lib/core/db/stores.dart
- `main` --references--> `currentStoreProvider`  [EXTRACTED]
  test/negative/fixes_screens_test.dart → lib/core/db/stores.dart
- `DefaultSeries` --extends--> `AppDatabase`  [EXTRACTED]
  lib/core/naming/naming_series.dart → lib/core/db/app_database.dart

## Import Cycles
- None detected.

## Communities (132 total, 4 thin omitted)

### Community 0 - "singles.dart"
Cohesion: 0.03
Nodes (72): abbr, actionOnNewInvoice, addDraftHeading, allowDiscountChange, allowNegativeStock, allowPrintForCancelled, allowPrintForDraft, allowRateChange (+64 more)

### Community 1 - "report_table.dart"
Cohesion: 0.06
Nodes (33): child_table.dart, figures.dart, _body, build, columns, createState, dispose, emptyText (+25 more)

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

### Community 7 - "sales_reports.dart"
Cohesion: 0.11
Nodes (17): dashboard_db.dart, Analytics, byGroup, grossProfit, groupBy, itemGroupId, itemId, itemWiseSales (+9 more)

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
Cohesion: 0.14
Nodes (13): ../../../core/naming/naming_series.dart, amendStockReconciliation, cancelStockReconciliation, fetchItems, fillCurrent, reconciliationLines, saveStockReconciliation, stockReconciliationType (+5 more)

### Community 12 - "Android Main Activity"
Cohesion: 0.60
Nodes (3): MainActivity, FlutterActivity, FlutterEngine

### Community 17 - "data_import.dart"
Cohesion: 0.04
Nodes (55): barcode, barcodes, barcodeType, brand, brands, Col, ColumnKind, columns (+47 more)

### Community 18 - "settings_pages.dart"
Cohesion: 0.07
Nodes (31): Iterable, _countryNamed, createState, _currencyLabel, db, doctype, _enabledPriceListsProvider, _field (+23 more)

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
Cohesion: 0.09
Nodes (21): addCurrency, _checkPriceLists, _defaultPriceListName, deleteMaster, exists, highestUsedNumber, itemTaxTemplateRows, _now (+13 more)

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
Cohesion: 0.10
Nodes (30): AutomaticKeepAliveClientMixin, LiveNumberField, _LiveNumberFieldState, DiscardGuard, FormPage, _FormPageState, FormTab, _FormTabState (+22 more)

### Community 34 - "appDatabaseProvider"
Cohesion: 0.06
Nodes (58): ConsumerState, ConsumerStatefulWidget, appDatabaseProvider, dbTickProvider, storeCurrencyProvider, salesTickProvider, _SalesReportPageState, _LetterHeadForm (+50 more)

### Community 35 - "Sale Cart Model"
Cohesion: 0.05
Nodes (40): additionalDiscountPercentage, addToSale, againstLineId, batchNo, dirty, discountAmount, discountOnNetTotal, discountPercentage (+32 more)

### Community 36 - "StatelessWidget"
Cohesion: 0.11
Nodes (18): ReportFilters, _FirstSale, InvoicesScreen, NumberPad, TotalRow, _RecordTypePicker, DeleteRow, FieldGrid (+10 more)

### Community 37 - "app.dart"
Cohesion: 0.06
Nodes (33): Brightness, Color error, success,, ../../../core/widgets/status_colors.dart, Duration get, accent, _android, App, AppTheme (+25 more)

### Community 38 - "sales_report_pages.dart"
Cohesion: 0.08
Nodes (24): ../../../core/widgets/link_field.dart, ../../../core/widgets/report_table.dart, ../data/sales_reports.dart, _changed, _chart, _Col, createState, _data (+16 more)

### Community 39 - "AppDatabase"
Cohesion: 0.13
Nodes (15): _, @DriftDatabase, AppDatabase, SinglesAccess, InvoiceDb, ReturnsDb, PosDb, Backups (+7 more)

### Community 40 - "stock_masters_pages.dart"
Cohesion: 0.04
Nodes (53): BatchRow?, BrandData, ItemAttributeData?, ItemPriceData?, _abbr, attribute, batch, _batchesProvider (+45 more)

### Community 41 - "stores.dart"
Cohesion: 0.05
Nodes (42): build, close, damagedCopy, db, deleteStoreFiles, file, found, fromJson (+34 more)

### Community 42 - "stock_reconciliation_page.dart"
Cohesion: 0.05
Nodes (40): ../data/stock_entry_db.dart, ../data/stock_reconciliation_db.dart, _act, _at, createState, _csvHeader, _currentQty, _currentRate (+32 more)

### Community 43 - "dashboard_charts.dart"
Cohesion: 0.08
Nodes (25): ../../../core/widgets/figures.dart, action, _axisLabel, axisStep, bars, bucketLabel, build, chart (+17 more)

### Community 44 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.07
Nodes (26): DateTime, package:flutter_test/flutter_test.dart, package:rx_merchant/core/numbers/format.dart, package:rx_merchant/core/numbers/in_words.dart, package:rx_merchant/features/setup/logic/data_import.dart, package:rx_merchant/features/stock/logic/barcode.dart, package:rx_merchant/features/stock/logic/serials.dart, package:rx_merchant/features/stock/logic/stock_rules.dart (+18 more)

### Community 45 - "serial_batch_editor.dart"
Cohesion: 0.06
Nodes (33): SbEntry, _add, _batch, build, _changed, createState, _csvHeader, dispose (+25 more)

### Community 46 - "stock_documents.dart"
Cohesion: 0.06
Nodes (31): allowZero, basicRate, batchNo, currentQty, currentRate, entries, EntryLine, factor (+23 more)

### Community 47 - "stock_screen.dart"
Cohesion: 0.12
Nodes (16): ../../../core/widgets/list_detail_pane.dart, item_pages.dart, id, page, path, query, selected, stockPage (+8 more)

### Community 48 - "Barcode Validation"
Cohesion: 0.40
Nodes (4): _checkDigitOk, digitsOnly, sum, validBarcode

### Community 49 - "stock_db_test.dart"
Cohesion: 0.08
Nodes (25): int? to,
  List, ItemTables, package:rx_merchant/features/stock/data/stock_ledger.dart, package:rx_merchant/features/stock/data/stock_reports.dart, allowNegative, batch, binOf, day (+17 more)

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
Cohesion: 0.12
Nodes (16): ../data/stock_lists.dart, ../data/stock_reports.dart, StockSettings, b, db, i, it, itemStripProvider (+8 more)

### Community 56 - "stock_rules.dart"
Cohesion: 0.10
Nodes (19): base, BatchStatus, best, defaultExpiry, given, isWhole, itemTaxTemplateFor, left (+11 more)

### Community 57 - "Stock Ledger Posting"
Cohesion: 0.11
Nodes (17): cancelLedger, Chain, Changes, checkNotFrozen, _never, _passOnTransferRates, postLedger, rebuildBins (+9 more)

### Community 58 - "printing_pages.dart"
Cohesion: 0.07
Nodes (35): ../data/print_masters.dart, LetterHeadData?, build, createState, db, _default, _disabled, dispose (+27 more)

### Community 59 - "recent_orders.dart"
Cohesion: 0.17
Nodes (11): ../../../core/widgets/status_chip.dart, ../../invoices/ui/invoice_providers.dart, ../../invoices/ui/invoices_screen.dart, ../../invoices/ui/print_page.dart, createState, _keep, onEdit, _query (+3 more)

### Community 60 - "package:drift/drift.dart"
Cohesion: 0.07
Nodes (32): DropdownMenu, ListTile, NavigationDestination, NavigationRail, package:drift/drift.dart, package:drift/native.dart, package:rx_merchant/core/db/app_database.dart, package:rx_merchant/core/naming/naming_series.dart (+24 more)

### Community 61 - "stores_db.dart"
Cohesion: 0.11
Nodes (17): ../../../core/numbers/formats.dart, ../../dashboard/data/dashboard_db.dart, ../../dashboard/logic/periods.dart, backupFolder, backUpStore, damaged, db, deleteStore (+9 more)

### Community 62 - "Stock List Queries"
Cohesion: 0.14
Nodes (13): BatchListRow, idByName, ItemRow, PriceRow, SerialListRow, StockLists, StripChip, valuationMethodLocked (+5 more)

### Community 63 - "warehousesProvider"
Cohesion: 0.16
Nodes (33): build, priceListsProvider, itemTaxTemplatesProvider, build, _details, _inventory, _ItemFormState, ItemPage (+25 more)

### Community 64 - "stock_ui_test.dart"
Cohesion: 0.14
Nodes (13): ../data/stock_db_test.dart, package:rx_merchant/features/stock/data/stock_masters.dart, ScrollableState, db, height, main, newRow, pumpAndSettle (+5 more)

### Community 65 - "date_field.dart"
Cohesion: 0.07
Nodes (27): DefaultMaterialLocalizations, build, DateField, dateHelpText, enabled, firstDayOfWeekIndex, formatCompactDate, formats (+19 more)

### Community 66 - "dashboard_screen.dart"
Cohesion: 0.09
Nodes (22): dashboard_charts.dart, dashboard_providers.dart, double?, before, _Body, createState, d, detail (+14 more)

### Community 67 - "POS Sale Database"
Cohesion: 0.06
Nodes (31): ../../../core/numbers/in_words.dart, _batchIdOf, _checkSaleEntries, _clearChildren, deleteSale, deliverSerials, _entriesOf, formats (+23 more)

### Community 68 - "build"
Cohesion: 0.18
Nodes (15): singleProvider, dashboardProvider, periodProvider, _BodyState, build, DashboardScreen, build, countryInfoProvider (+7 more)

### Community 69 - "batch_table.dart"
Cohesion: 0.14
Nodes (13): IntColumn get, batchId, createdAt, disabled, expiryDate, id, itemId, manufacturingDate (+5 more)

### Community 70 - "support.dart"
Cohesion: 0.10
Nodes (20): dart:async, Arrange, before, bvaDt, caseName, day, editItem, ep (+12 more)

### Community 71 - "screens_test.dart"
Cohesion: 0.11
Nodes (17): ../features/pos/ui/pos_ui_test.dart, ../features/stock/ui/stock_ui_test.dart, package:rx_merchant/features/pos/ui/pos_providers.dart, Route /pos/closing, argsOf, at, field, item (+9 more)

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
Nodes (26): AppDatabase get, PosSettings, SellingSettings, add, build, changed, _db, list (+18 more)

### Community 77 - "print_layout.dart"
Cohesion: 0.07
Nodes (29): invoice.dart, barcode, columns, compact, discountOf, footer, full, head (+21 more)

### Community 78 - "periods.dart"
Cohesion: 0.10
Nodes (19): bucketsOf, dayIndex, dayOf, first, lengthOf, out, parseDay, Period (+11 more)

### Community 79 - "naming_series_page.dart"
Cohesion: 0.10
Nodes (24): ../../../core/widgets/stored_labels.dart, ../data/seed.dart, ../data/setup_queries.dart, build, createState, current, db, digits (+16 more)

### Community 80 - "pump.dart"
Cohesion: 0.09
Nodes (21): package:flutter_riverpod/misc.dart, package:rx_merchant/core/db/providers.dart, package:rx_merchant/l10n/app_localizations.dart, ../../setup/data/setup_db_test.dart, app, build, dir, height (+13 more)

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
Nodes (23): CustomPainter, ../data/stores_db.dart, ago, build, _cardsProvider, color, createState, _DashedBorder (+15 more)

### Community 85 - "item_selector.dart"
Cohesion: 0.12
Nodes (15): RegisterItem, _add, _autoAdd, _clear, createState, _descendants, dispose, _group (+7 more)

### Community 86 - "fixes_test.dart"
Cohesion: 0.05
Nodes (51): dart:io, dart:typed_data, ../../dashboard/data/dashboard_db_test.dart, Directory, ../features/setup/data/setup_db_test.dart, package:rx_merchant/core/db/stores.dart, package:rx_merchant/features/setup/data/backup.dart, package:rx_merchant/features/setup/data/data_import_db.dart (+43 more)

### Community 87 - "closing_page.dart"
Cohesion: 0.08
Nodes (24): ../data/pos_closing_db.dart, ../data/pos_db.dart, FormState, ../../invoices/data/invoice_db.dart, build, ClosingPage, compact, _counted (+16 more)

### Community 88 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.09
Nodes (22): app.dart, cart_panel.dart, _int, Sale, name, onNewOrder, sale, createState (+14 more)

### Community 89 - "dashboard_providers.dart"
Cohesion: 0.12
Nodes (17): ../data/dashboard_db.dart, buckets, build, choice, choose, Dashboard, dashboardPath, db (+9 more)

### Community 90 - "Float Rounding"
Cohesion: 0.17
Nodes (11): dart:math, flt, fromSetting, method, _relativeError, rounded, RoundingMethod, scale (+3 more)

### Community 91 - "return_form.dart"
Cohesion: 0.07
Nodes (27): _apply, createState, _draft, _error, _form, initState, _line, _lines (+19 more)

### Community 92 - "invoices_db_test.dart"
Cohesion: 0.06
Nodes (28): package:rx_merchant/core/numbers/flt.dart, package:rx_merchant/features/dashboard/data/dashboard_db.dart, package:rx_merchant/features/invoices/data/invoice_db.dart, package:rx_merchant/features/invoices/data/print_masters.dart, package:rx_merchant/features/invoices/data/returns_db.dart, package:rx_merchant/features/invoices/logic/returns.dart, package:rx_merchant/features/pos/logic/totals.dart, package:rx_merchant/features/setup/logic/tax_template.dart (+20 more)

### Community 93 - "providers.dart"
Cohesion: 0.17
Nodes (11): app_database.dart, Future, code, db, id, storeClosing, SystemSettings, Formats (+3 more)

### Community 94 - "list_detail_pane.dart"
Cohesion: 0.17
Nodes (11): InheritedWidget, _BesideDetail, build, detail, list, ListDetailPane, _listWidth, updateShouldNotify (+3 more)

### Community 95 - "dashboard_db.dart"
Cohesion: 0.12
Nodes (15): achievement, Bar, _bars, DashboardDb, Figures, hasAnySale, monthlySales, paymentModes (+7 more)

### Community 96 - "country_info.dart"
Cohesion: 0.12
Nodes (15): code, CountryInfo, currency, currencyLabel, currencyName, fraction, fractionUnits, loadCountryInfo (+7 more)

### Community 97 - "dashboard_ui_test.dart"
Cohesion: 0.07
Nodes (28): Icon, package:rx_merchant/features/dashboard/ui/dashboard_charts.dart, package:rx_merchant/features/dashboard/ui/dashboard_screen.dart, package:rx_merchant/features/dashboard/ui/sales_report_pages.dart, package:rx_merchant/features/pos/data/pos_db.dart, package:rx_merchant/router.dart, ../../pos/ui/pos_ui_test.dart, db (+20 more)

### Community 98 - "posSettingsProvider"
Cohesion: 0.13
Nodes (29): build, _ReturnFormState, build, CartPanel, _LinePadState, build, ItemDetail, _changed (+21 more)

### Community 99 - "package:material_ui/material_ui.dart"
Cohesion: 0.12
Nodes (14): compact,

  
  medium,, AdaptiveShell, build, _go, navigationShell, stockBadge, tabular, expanded (+6 more)

### Community 100 - "print_page.dart"
Cohesion: 0.08
Nodes (25): invoice_pdf.dart, PrintSettings, address, createState, doc, _format, invoiceId, l (+17 more)

### Community 101 - "backup.dart"
Cohesion: 0.09
Nodes (21): core/db/stores.dart, File, backupDirectory, backupsRoot, checkRestorable, databasePath, _deleteSideFiles, deviceBackups (+13 more)

### Community 104 - "invoices_screen.dart"
Cohesion: 0.08
Nodes (28): core/db/providers.dart, ../../../core/widgets/date_field.dart, ../data/invoice_db.dart, invoice_detail.dart, db, invoiceListProvider, invoicePath, invoicesLink (+20 more)

### Community 105 - "invoice_pdf.dart"
Cohesion: 0.10
Nodes (19): bold, doc, footer, header, invoiceDocument, loadPdfFonts, logo, of (+11 more)

### Community 106 - "../../../core/db/app_database.dart"
Cohesion: 0.12
Nodes (16): ../../../core/db/app_database.dart, ../../../core/db/singles.dart, country_info.dart, _followRename, _now, PrintMasters, saveLetterHead, savePrintHeading (+8 more)

### Community 107 - "ValueChanged"
Cohesion: 0.10
Nodes (18): ../../../core/widgets/child_table.dart, build, errorText, label, LinkField, mandatory, onChanged, onCreateNew (+10 more)

### Community 108 - "invoice_db.dart"
Cohesion: 0.12
Nodes (16): from, hashCode, InvoiceFilters, invoiceIdByName, invoiceView, _line, of, operator (+8 more)

### Community 109 - "pos_ui_test.dart"
Cohesion: 0.05
Nodes (40): ../core/widgets/pump.dart, EditableText, FilledButton, MaterialPageRoute, package:flutter/rendering.dart, package:rx_merchant/app.dart, package:rx_merchant/core/db/singles.dart, package:rx_merchant/core/numbers/formats.dart (+32 more)

### Community 110 - "invoice_detail.dart"
Cohesion: 0.12
Nodes (15): core/widgets/window_size.dart, ../data/returns_db.dart, invoice_providers.dart, Invoice, _cancel, doc, id, inv (+7 more)

### Community 111 - "refusal.dart"
Cohesion: 0.13
Nodes (15): Exception, all, args, detail, _foreignKey, _primaryKey, reason, Refusal (+7 more)

### Community 112 - "returns_db.dart"
Cohesion: 0.07
Nodes (27): _batchesFit, cancelInvoice, _returnable, ReturnDraft, _returned, returnProblems, salesReturnType, _serialsAvailable (+19 more)

### Community 113 - "store_switch.dart"
Cohesion: 0.15
Nodes (13): cover_photo.dart, storeImageProvider, build, image, name, StoreCover, _storeName, StoreSwitchTile (+5 more)

### Community 114 - "storesProvider"
Cohesion: 0.16
Nodes (18): AsyncNotifier, appDirectoryProvider, currentStoreProvider, Registry, _save, StoresNotifier, storesProvider, sync (+10 more)

### Community 115 - "formatsProvider"
Cohesion: 0.08
Nodes (40): ConsumerWidget, formatsProvider, BarsChart, LinesChart, _GoalCard, _NumberCard, _PeriodBar, _FilterBar (+32 more)

### Community 116 - "print_layout_test.dart"
Cohesion: 0.11
Nodes (18): package:pdf/pdf.dart, package:pdf/widgets.dart, package:rx_merchant/features/invoices/logic/escpos.dart, package:rx_merchant/features/invoices/logic/invoice.dart, package:rx_merchant/features/invoices/logic/print_layout.dart, package:rx_merchant/features/invoices/logic/receipt_text.dart, package:rx_merchant/features/invoices/ui/invoice_pdf.dart, _invoice (+10 more)

### Community 117 - "pos_db_test.dart"
Cohesion: 0.14
Nodes (13): cart, db, invoice, main, openSessionWith, paid, pay, receipt (+5 more)

### Community 118 - "Batches"
Cohesion: 0.67
Nodes (3): @DataClassName, Batches, Table

### Community 119 - "l10n/app_localizations.dart"
Cohesion: 0.13
Nodes (13): l10n/app_localizations.dart, build, status, StatusChip, statusLabel, costingMethodLabel, discountOnLabel, docTypeLabel (+5 more)

### Community 120 - "build"
Cohesion: 0.67
Nodes (3): _backupsProvider, build, Route /setup/system-settings

### Community 121 - "fixes_screens_test.dart"
Cohesion: 0.06
Nodes (30): dart:convert, FilePickerPlatform, package:file_picker/file_picker.dart, package:rx_merchant/features/stock/ui/serial_batch_editor.dart, PlatformFile, arb, _jargon, main (+22 more)

### Community 122 - "status_chip_test.dart"
Cohesion: 0.06
Nodes (28): @immutable, Chip, StatusColors, package:rx_merchant/core/widgets/link_field.dart, package:rx_merchant/core/widgets/list_detail_pane.dart, package:rx_merchant/core/widgets/report_table.dart, package:rx_merchant/core/widgets/status_chip.dart, package:rx_merchant/core/widgets/status_colors.dart (+20 more)

### Community 123 - "typedef"
Cohesion: 0.12
Nodes (15): ../../../core/numbers/flt.dart, openSystemSettings, Printer, PrinterState, sendRaw, _settings, AttributeValue, combinations (+7 more)

### Community 125 - "../../../core/widgets/spacing.dart"
Cohesion: 0.18
Nodes (10): ../../../core/widgets/spacing.dart, build, CoverPhotoField, db, image, onChanged, _pick, select (+2 more)

### Community 126 - "status_colors.dart"
Cohesion: 0.18
Nodes (10): Color, chart, chartColors, copyWith, lerp, of, success, successContainer (+2 more)

### Community 127 - "app_database.dart"
Cohesion: 0.20
Nodes (9): ../../features/stock/data/batch_table.dart, int get, migration, _renameSeeds, schemaVersion, storeId, version, MigrationStrategy get (+1 more)

### Community 128 - "String?"
Cohesion: 0.67
Nodes (3): CurrentStore, Notifier, String?

### Community 129 - "pos_closing_db.dart"
Cohesion: 0.17
Nodes (11): cancellableClosing, cancelLastClosing, changeModeOf, ClosingDraft, _heldOrders, PosClosingDb, posClosingType, ReconciliationRow (+3 more)

### Community 130 - "main"
Cohesion: 0.67
Nodes (3): Route /setup/backups, Route /stock/stock-reconciliation/new, main

### Community 131 - "naming_series.dart"
Cohesion: 0.22
Nodes (8): ../db/app_database.dart, counter, DefaultSeries, NamingSeries, nextName, parseSeries, resolved, two

## Knowledge Gaps
- **2123 isolated node(s):** `_Tokens`, `AppTheme`, `brightness`, `accent`, `onFill` (+2118 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2333 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_return` connect `_return` to `router.dart`, `receipt_text.dart`, `data_import.dart`, `escpos.dart`, `data_pages.dart`, `form_kit.dart`, `tax_template.dart`, `stores.dart`, `stock_documents.dart`, `stock_db_test.dart`, `stock_providers.dart`, `stock_rules.dart`, `package:drift/drift.dart`, `stock_ui_test.dart`, `pos_providers.dart`, `periods.dart`, `item_selector.dart`, `package:flutter_riverpod/flutter_riverpod.dart`, `providers.dart`, `dashboard_ui_test.dart`, `invoice_pdf.dart`, `pos_ui_test.dart`, `returns_db.dart`, `pos_db_test.dart`, `typedef`?**
  _High betweenness centrality (0.068) - this node is a cross-community bridge._
- **Why does `_int` connect `package:flutter_riverpod/flutter_riverpod.dart` to `singles.dart`, `stock_entry_page.dart`, `Sale Cart Model`, `sales_reports.dart`, `invoices_screen.dart`, `stock_masters_pages.dart`, `stock_reconciliation_page.dart`, `invoice_db.dart`, `stock_documents.dart`, `pos_screen.dart`, `pos_widgets.dart`, `tax_template_pages.dart`, `report_pages.dart`, `item_selector.dart`, `stock_reports.dart`, `tree_masters.dart`, `tax_template.dart`, `item_pages.dart`?**
  _High betweenness centrality (0.021) - this node is a cross-community bridge._
- **Why does `formatsProvider` connect `formatsProvider` to `appDatabaseProvider`, `posSettingsProvider`, `build`, `main`, `invoices_screen.dart`, `cart_panel.dart`, `stock_masters_pages.dart`, `dashboard_charts.dart`, `pos_providers.dart`, `settings_pages.dart`, `item_pages.dart`, `closing_page.dart`, `build`, `fixes_screens_test.dart`, `printing_pages.dart`, `return_form.dart`, `providers.dart`, `warehousesProvider`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **What connects `_Tokens`, `AppTheme`, `brightness` to the rest of the system?**
  _2123 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `singles.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0273972602739726 - nodes in this community are weakly interconnected._
- **Should `report_table.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.06060606060606061 - nodes in this community are weakly interconnected._
- **Should `router.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05405405405405406 - nodes in this community are weakly interconnected._