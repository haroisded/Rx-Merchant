// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rx Merchant';

  @override
  String get navCashRegister => 'Register';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get navStock => 'Stock';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navSetup => 'Setup';

  @override
  String get wizardTitle => 'Welcome';

  @override
  String get startupError => 'The database could not be opened.';

  @override
  String get createNew => 'Create New';

  @override
  String get addRow => 'Add Row';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusSubmitted => 'Posted';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusReturn => 'Refund';

  @override
  String get statusCreditNoteIssued => 'Refunded';

  @override
  String get statusCancelled => 'Voided';

  @override
  String get languageName => 'English';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get search => 'Search';

  @override
  String get done => 'Done';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get none => 'None';

  @override
  String get export => 'Export';

  @override
  String get emptyList => 'No orders match.';

  @override
  String get disabled => 'Disabled';

  @override
  String get enabled => 'Enabled';

  @override
  String get isDefault => 'Default';

  @override
  String get name => 'Name';

  @override
  String get title => 'Title';

  @override
  String get type => 'Type';

  @override
  String get description => 'Description';

  @override
  String get preview => 'Preview';

  @override
  String get problemsTitle => 'Cannot Save';

  @override
  String fixFieldsToSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fix $count fields to save.',
      one: 'Fix 1 field to save.',
    );
    return '$_temp0';
  }

  @override
  String get mandatoryField => 'This field is mandatory.';

  @override
  String get notANumber =>
      'Not a number, or too large. Use \".\" for decimals.';

  @override
  String get notAWholeNumber => 'Enter a whole number.';

  @override
  String get notBelowZero => 'Must be 0 or more.';

  @override
  String get wholeDays => 'Enter whole days, 0 or more, or leave it blank.';

  @override
  String get refusedNegativeAmount =>
      'A price, cost, tax rate or amount is below 0. It must be 0 or more.';

  @override
  String get refusedNegativeTax =>
      'A tax on this sale is below 0. Correct it in Tax Profile or Item Tax Rate.';

  @override
  String get refusedSaleDiscount =>
      'The discount on the whole sale must be 0 to 100%, and no more than the total.';

  @override
  String get refusedTooLarge =>
      'The total or a payment is too large. Amounts must stay below 1,000,000,000,000.';

  @override
  String get refusedClosingBeforeOpening =>
      'The closing time is before the register was opened. The device\'s date or time looks wrong: correct it in Android Settings, then close again.';

  @override
  String get discountPercentRange => 'Enter 0 to 100.';

  @override
  String discountAmountRange(String total) {
    return 'Enter 0 to $total.';
  }

  @override
  String valuesInRange(int count, String values) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString values',
      one: '1 value',
    );
    return '$_temp0: $values';
  }

  @override
  String get invalidDate => 'Invalid date.';

  @override
  String get deleteTitle => 'Delete?';

  @override
  String deleteBody(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String addThing(String thing) {
    return 'Add $thing';
  }

  @override
  String deleteThing(String thing) {
    return 'Delete $thing';
  }

  @override
  String newRecord(String doctype) {
    return 'New $doctype';
  }

  @override
  String fieldMissing(String field) {
    return '$field is mandatory.';
  }

  @override
  String rowProblem(int row, String problem) {
    return 'Row $row: $problem';
  }

  @override
  String rowNumber(int number) {
    return 'Row $number';
  }

  @override
  String get lockedAfterSubmit =>
      'Locked: documents have been posted in this currency.';

  @override
  String get setOnStoreProfile => 'Set on Store Profile.';

  @override
  String get followsCountry => 'Follows the Country.';

  @override
  String get fromDeviceSettings => 'From the device\'s settings.';

  @override
  String get refusedDuplicateName => 'A record with this name already exists.';

  @override
  String get refusedReferenced =>
      'This record is used elsewhere. Disable it instead of deleting it.';

  @override
  String get refusedDefaultPriceList =>
      'This is the Default Price List in Sales Settings, which the Cash Register sells from. It must stay enabled. Choose another Default Price List first.';

  @override
  String refusedSeriesBelowUsed(String number) {
    return 'Number $number is already used in this series. Set $number or higher.';
  }

  @override
  String get refusedNotABackup =>
      'This file is damaged or is not a backup of this app. Nothing was changed.';

  @override
  String get refusedBackupTooNew =>
      'This backup comes from a newer version of the app. Update the app first.';

  @override
  String get refusedSessionOpen => 'Close the register before restoring.';

  @override
  String refusedStoreNameTaken(String name) {
    return 'A store named $name already exists on this device.';
  }

  @override
  String get wizardLanguage => 'Language';

  @override
  String get wizardRegion => 'Region';

  @override
  String get wizardStore => 'Your Store';

  @override
  String get wizardDone => 'All Set';

  @override
  String wizardDoneBody(String store) {
    return '$store is ready to sell. Sales are tax-free until a Tax Profile is made the Default.';
  }

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get openCashRegister => 'Open Cash Register';

  @override
  String get addFirstItem => 'Add Your First Item';

  @override
  String get groupStore => 'Store';

  @override
  String get groupSelling => 'Selling';

  @override
  String get groupTaxes => 'Taxes';

  @override
  String get groupStock => 'Stock';

  @override
  String get groupPrinting => 'Printing';

  @override
  String get groupData => 'Data';

  @override
  String get storeProfile => 'Store Profile';

  @override
  String get systemSettings => 'System Settings';

  @override
  String get globalDefaults => 'Store Defaults';

  @override
  String get currency => 'Currency';

  @override
  String get posSettings => 'Register Settings';

  @override
  String get modeOfPayment => 'Payment Method';

  @override
  String get priceList => 'Price List';

  @override
  String get sellingSettings => 'Sales Settings';

  @override
  String get tax => 'Tax';

  @override
  String get salesTaxesTemplate => 'Tax Profile';

  @override
  String get itemTaxTemplate => 'Item Tax Rate';

  @override
  String get stockSettings => 'Stock Settings';

  @override
  String get printSettings => 'Print Settings';

  @override
  String get letterHead => 'Receipt Header';

  @override
  String get printHeading => 'Receipt Title';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get namingSeries => 'Document Numbering';

  @override
  String get dataImport => 'Data Import';

  @override
  String get dataExport => 'Data Export';

  @override
  String get backups => 'Backups';

  @override
  String get sectionStore => 'Store';

  @override
  String get sectionSalesGoal => 'Sales Goal';

  @override
  String get sectionRegion => 'Region';

  @override
  String get sectionNumbers => 'Numbers';

  @override
  String get sectionBackups => 'Backups';

  @override
  String get sectionDefaults => 'Defaults';

  @override
  String get storeName => 'Store Name';

  @override
  String get abbreviation => 'Abbreviation';

  @override
  String get country => 'Country';

  @override
  String get defaultCurrency => 'Default Currency';

  @override
  String get monthlySalesTarget => 'Monthly Sales Target';

  @override
  String get language => 'Language';

  @override
  String get timeZone => 'Time Zone';

  @override
  String get floatPrecision => 'Quantity Decimals';

  @override
  String get roundingMethod => 'Rounding Method';

  @override
  String get numberOfBackups => 'Number of Backups';

  @override
  String get hideCurrencySymbol => 'Hide Currency Symbol';

  @override
  String get disableRoundedTotal => 'Disable Rounded Total';

  @override
  String get disableInWords => 'Disable In Words';

  @override
  String get defaultPriceList => 'Default Price List';

  @override
  String get fallbackToDefaultPriceList => 'Use Default Price List as Fallback';

  @override
  String get editablePriceListRate => 'Allow Editing Price List Rate in Sales';

  @override
  String get validateSellingPrice => 'Check Selling Price Against Unit Cost';

  @override
  String get currencyCode => 'Currency';

  @override
  String get smallestCurrencyFractionValue =>
      'Smallest Currency Fraction Value';

  @override
  String get priceNotUomDependent => 'Same Price for Every Unit';

  @override
  String get salesTaxesAndCharges => 'Taxes and Charges';

  @override
  String get taxRate => 'Tax Rate';

  @override
  String get taxAmount => 'Tax Amount';

  @override
  String get amountPerUnit => 'Amount per Unit';

  @override
  String get referenceRow => 'Reference Row #';

  @override
  String get includedInBasicRate => 'Included in Price';

  @override
  String get tryIt => 'Try It';

  @override
  String get tryItFixRows => 'Fix the rows above to see the amounts.';

  @override
  String get netTotal => 'Subtotal';

  @override
  String get totalQuantity => 'Total Quantity';

  @override
  String get amount => 'Amount';

  @override
  String get total => 'Total';

  @override
  String get taxRowMissingTax => 'Tax is mandatory.';

  @override
  String get taxRowPreviousRowInFirstRow =>
      'The first row cannot be On Previous Row Amount or On Previous Row Total.';

  @override
  String get taxRowMissingReferenceRow =>
      'Reference Row # is mandatory for this type.';

  @override
  String get taxRowReferenceRowNotEarlier =>
      'Reference Row # must point to an earlier row.';

  @override
  String get taxRowActualIncluded =>
      'A Fixed Amount row cannot be included in the price.';

  @override
  String get taxRowIncludedReferenceNotIncluded =>
      'The referenced row must also be included in the price.';

  @override
  String get taxRowNegative => 'The rate or amount must be 0 or more.';

  @override
  String get taxRowDuplicateTax => 'This tax is already in another row.';

  @override
  String get taxRates => 'Tax Rates';

  @override
  String get notApplicable => 'Not Applicable';

  @override
  String get itemTaxTemplateHelp =>
      'A rate here replaces the rate of the same tax for the items given this Item Tax Rate. Not Applicable removes the tax; a rate of 0 keeps the item taxable at zero.';

  @override
  String get paymentMethods => 'Payment Methods';

  @override
  String get defaultModeOfPayment => 'Default Payment Method';

  @override
  String get configurations => 'Configurations';

  @override
  String get hideImages => 'Hide Images';

  @override
  String get hideUnavailableItems => 'Hide Unavailable Items';

  @override
  String get allowRateChange => 'Allow User to Edit Rate';

  @override
  String get autoAddItemToCart => 'Automatically Add Filtered Item to Cart';

  @override
  String get allowDiscountChange => 'Allow User to Edit Discount';

  @override
  String get validateStockOnSave => 'Validate Stock on Save';

  @override
  String get setGrandTotalToDefaultMop => 'Set Total to Default Payment Method';

  @override
  String get printReceiptOnOrderComplete => 'Print Receipt on Order Complete';

  @override
  String get actionOnNewInvoice => 'Action on New Invoice';

  @override
  String get printFormat => 'Print Format';

  @override
  String get applyDiscountOn => 'Apply Discount On';

  @override
  String get documentType => 'Document';

  @override
  String get seriesList => 'Series List';

  @override
  String get newPattern => 'New Series';

  @override
  String get namingSeriesHelp =>
      'The first series is the default. In a series, \".YYYY.\", \".YY.\", \".MM.\" and \".DD.\" become the posting date\'s year, two-digit year, month and day. \"#####\" is the counter, one digit per \"#\"; with no \"#\", it has 5 digits.';

  @override
  String get namingSeriesNeedsOne => 'A document needs at least one series.';

  @override
  String nextNameExample(String name) {
    return 'Next name: $name';
  }

  @override
  String get updateSeries => 'Update Series';

  @override
  String get prefix => 'Prefix';

  @override
  String get currentValue => 'Current Value';

  @override
  String get newCurrentValue => 'New Current Value';

  @override
  String get recordType => 'Document Type';

  @override
  String get insertNewRecords => 'Insert New Records';

  @override
  String get updateExistingRecords => 'Update Existing Records';

  @override
  String mandatoryColumns(String columns) {
    return 'Mandatory columns: $columns';
  }

  @override
  String get importNotes =>
      'In the file, numbers use a dot for decimals and dates are YYYY‑MM‑DD; Maintain Stock and Is Sales Item are 1 or 0. Opening stock is entered through a Stock Count.';

  @override
  String get downloadTemplate => 'Download Template';

  @override
  String get chooseFile => 'Choose File…';

  @override
  String get startImport => 'Start Import';

  @override
  String fileRows(String file, int count) {
    return '$file: $count rows';
  }

  @override
  String mapColumn(String header) {
    return 'Column \"$header\" is';
  }

  @override
  String get doNotImport => 'Do Not Import';

  @override
  String importWarnings(int count) {
    return 'Problems ($count). Nothing was imported; fix the file and choose it again.';
  }

  @override
  String importLog(int count) {
    return 'Import Log ($count)';
  }

  @override
  String get row => 'Row';

  @override
  String get column => 'Column';

  @override
  String get problem => 'Problem';

  @override
  String get value => 'Value';

  @override
  String get created => 'Created';

  @override
  String get updated => 'Updated';

  @override
  String get importMissing => 'Missing mandatory value.';

  @override
  String get importDuplicate => 'Duplicate name.';

  @override
  String get importNotFound => 'Record not found.';

  @override
  String get importUnknownLink => 'Does not exist.';

  @override
  String get importBadValue => 'Not an allowed value.';

  @override
  String get importBadDate =>
      'Not a valid date, or Valid Upto is before Valid From.';

  @override
  String get importBadBarcode => 'Not a valid barcode for this Barcode Type.';

  @override
  String get importOverlappingPrice =>
      'Overlaps another price for the same item, price list and unit.';

  @override
  String exportedRows(int count) {
    return '$count rows exported.';
  }

  @override
  String get backupWarning =>
      'Backups kept only on this device are lost with the device. Export them to another place.';

  @override
  String get backUpNow => 'Back Up Now';

  @override
  String get restoreFromFile => 'Restore from File';

  @override
  String get backedUp => 'Backup taken.';

  @override
  String get noBackups => 'No backups yet.';

  @override
  String sizeKb(String size) {
    return '$size KB';
  }

  @override
  String get restore => 'Restore';

  @override
  String get restoreTitle => 'Restore from a backup?';

  @override
  String get restoreBody =>
      'The current data is backed up first and then replaced by the file you choose.';

  @override
  String get restored => 'Restored.';

  @override
  String get namingSeriesNoFiscalYear =>
      'There is no Fiscal Year: use .YYYY. instead of .FY.';

  @override
  String get unexpectedError =>
      'This couldn\'t be completed. Try again; if it keeps failing, back up your data and restart the app.';

  @override
  String get wizardRestoreHint =>
      'Moving from another device, or bringing back a deleted store? Restore a backup instead of setting up again.';

  @override
  String get restoreFromBackup => 'Restore from Backup';

  @override
  String get groupItemsAndPricing => 'Items and Pricing';

  @override
  String get groupStockTransactions => 'Stock Transactions';

  @override
  String get groupSerialAndBatch => 'Serial Numbers and Batches';

  @override
  String get groupSettings => 'Settings';

  @override
  String get groupReports => 'Reports';

  @override
  String get item => 'Item';

  @override
  String get itemGroup => 'Category';

  @override
  String get itemPrice => 'Item Price';

  @override
  String get brand => 'Brand';

  @override
  String get itemAttribute => 'Option';

  @override
  String get stockEntry => 'Stock Movement';

  @override
  String get stockReconciliation => 'Stock Count';

  @override
  String get serialNo => 'Serial Number';

  @override
  String get batch => 'Batch';

  @override
  String get warehouse => 'Location';

  @override
  String get uom => 'Unit';

  @override
  String get reportStockLedger => 'Stock History';

  @override
  String get reportStockBalance => 'Stock Balance';

  @override
  String get reportQuickStockBalance => 'Quick Stock Balance';

  @override
  String get reportBatchBalance => 'Batch Balance History';

  @override
  String get reportSerialNoLedger => 'Serial Number History';

  @override
  String get reportItemPriceStock => 'Item Price Stock';

  @override
  String get reportLowStock => 'Low Stock';

  @override
  String get all => 'All';

  @override
  String get edit => 'Edit';

  @override
  String get create => 'Create';

  @override
  String get download => 'Download';

  @override
  String get upload => 'Upload';

  @override
  String get scan => 'Scan';

  @override
  String get scanBarcode => 'Scan Barcode';

  @override
  String get filters => 'Filters';

  @override
  String get fromDate => 'From Date';

  @override
  String get toDate => 'To Date';

  @override
  String get date => 'Date';

  @override
  String get status => 'Status';

  @override
  String get note => 'Note';

  @override
  String get rate => 'Rate';

  @override
  String get qty => 'Qty';

  @override
  String get quantity => 'Quantity';

  @override
  String get items => 'Items';

  @override
  String get totals => 'Totals';

  @override
  String get purpose => 'Purpose';

  @override
  String get remarks => 'Remarks';

  @override
  String get moreInformation => 'More Information';

  @override
  String get submit => 'Post';

  @override
  String get submitTitle => 'Post this document?';

  @override
  String get submitBody =>
      'A posted document changes stock and cannot be edited. To change it later, void it and amend it.';

  @override
  String get cancelDocument => 'Void';

  @override
  String get cancelTitle => 'Void this document?';

  @override
  String get cancelBody =>
      'Its stock movements are reversed. The document stays, marked Voided.';

  @override
  String get amend => 'Amend';

  @override
  String get noItems => 'Add at least one item.';

  @override
  String get noEntries => 'No entries for these filters.';

  @override
  String get treeView => 'Tree View';

  @override
  String get listView => 'List View';

  @override
  String get addChild => 'Add Child';

  @override
  String get isGroup => 'Is Group';

  @override
  String get image => 'Image';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get choosePhoto => 'Choose Photo';

  @override
  String get chooseWarehouseFirst => 'Choose the Default Location first.';

  @override
  String get csvRowInvalid =>
      'Item Code, Location, Quantity or Unit Cost is missing, not found or not a number.';

  @override
  String get validFrom => 'Valid From';

  @override
  String get validUpto => 'Valid Upto';

  @override
  String get validUptoBeforeFrom => 'Valid Upto is before Valid From.';

  @override
  String get inLabel => 'In';

  @override
  String get outLabel => 'Out';

  @override
  String draftNumber(int id) {
    return 'Draft $id';
  }

  @override
  String pageOf(int page, int pages) {
    return '$page of $pages';
  }

  @override
  String barcodeNotFound(String code) {
    return 'No item has the barcode $code.';
  }

  @override
  String csvHeadersChanged(String columns) {
    return 'The file must have these columns, spelled exactly: $columns.';
  }

  @override
  String rowsLoaded(String count) {
    return '$count rows loaded';
  }

  @override
  String get itemCode => 'Item Code';

  @override
  String get itemCodeBySeries =>
      'Item Code (set on save from Document Numbering)';

  @override
  String get itemName => 'Item Name';

  @override
  String get defaultUom => 'Default Unit';

  @override
  String get maintainStock => 'Maintain Stock';

  @override
  String get hasVariants => 'Has Variants';

  @override
  String get openingStock => 'Opening Stock';

  @override
  String get valuationRate => 'Unit Cost';

  @override
  String get standardSellingRate => 'Standard Selling Rate';

  @override
  String get barcodes => 'Barcodes';

  @override
  String get barcode => 'Barcode';

  @override
  String get barcodeType => 'Barcode Type';

  @override
  String get badBarcodeHelp =>
      'EAN needs 13 digits with a valid check digit; UPC needs 12 digits.';

  @override
  String get shelfLifeInDays => 'Shelf Life in Days';

  @override
  String get endOfLife => 'End of Life';

  @override
  String get warrantyPeriodDays => 'Warranty Period (in Days)';

  @override
  String get valuationMethod => 'Costing Method';

  @override
  String get asInStockSettings => 'As in Stock Settings';

  @override
  String get allowNegativeStock => 'Allow Selling Below Zero';

  @override
  String get defaultWarehouse => 'Default Location';

  @override
  String get unitsOfMeasure => 'Units';

  @override
  String get conversionFactor => 'Units per Pack';

  @override
  String get autoReorder => 'Auto Reorder';

  @override
  String get reorderLevel => 'Re-order Level';

  @override
  String get reorderQty => 'Re-order Qty';

  @override
  String get hasBatchNo => 'Track Batches';

  @override
  String get createNewBatch => 'Automatically Create New Batch';

  @override
  String get batchNumberSeries => 'Batch Number Series';

  @override
  String get hasExpiryDate => 'Has Expiry Date';

  @override
  String get hasSerialNo => 'Track Serial Numbers';

  @override
  String get serialNoSeries => 'Serial Number Series';

  @override
  String get defaultSalesUom => 'Default Sales Unit';

  @override
  String get maxDiscount => 'Max Discount (%)';

  @override
  String get isSalesItem => 'Is Sales Item';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabInventory => 'Inventory';

  @override
  String get tabVariants => 'Variants';

  @override
  String get tabSales => 'Sales';

  @override
  String get tabTax => 'Tax';

  @override
  String get importFrozen =>
      'Cannot change: this item already has stock history.';

  @override
  String get importTemplate => 'A template has no price. Price its variants.';

  @override
  String get lockedAfterStock =>
      'Read-only: this item already has stock history.';

  @override
  String get addItem => 'Add Item';

  @override
  String get importItems => 'Import Items';

  @override
  String get searchItems => 'Item Code, Item Name or barcode';

  @override
  String get addPrice => 'Add Price';

  @override
  String get stockLevels => 'Stock Levels';

  @override
  String get itemTaxHelp =>
      'The rate whose Valid From is the latest on or before the sale applies; without one, the Category\'s rate applies.';

  @override
  String get itemCodificationTitle => 'Item Codification';

  @override
  String get itemCodificationHelp =>
      'For a small catalogue, keep the Item Code and Item Name the same. For a large one, use a meaningful code scheme, for example a group prefix and a running number, and keep the description in the Item Name.';

  @override
  String get variantOf => 'Variant Of';

  @override
  String get variants => 'Variants';

  @override
  String get attributes => 'Options';

  @override
  String get singleVariant => 'Single Variant';

  @override
  String get multipleVariants => 'Multiple Variants';

  @override
  String get variantsHelp =>
      'Turn on Has Variants to make this item a template, then add its options.';

  @override
  String variantsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variants created',
      one: '1 variant created',
      zero: 'No new variants: they all exist',
    );
    return '$_temp0';
  }

  @override
  String variantsToCreate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variants',
      one: '1 variant',
      zero: 'Tick at least one value per option',
    );
    return '$_temp0';
  }

  @override
  String get attributeName => 'Option Name';

  @override
  String get numericValues => 'Numeric Values';

  @override
  String get fromRange => 'From Range';

  @override
  String get toRange => 'To Range';

  @override
  String get increment => 'Increment';

  @override
  String get attributeValues => 'Option Values';

  @override
  String get attributeValue => 'Option Value';

  @override
  String get badNumericRange =>
      'The range must give 1 to 1,000 values: Increment above 0 and To Range at or above From Range.';

  @override
  String get attributeNeedsValues => 'Add at least one value.';

  @override
  String get mustBeWholeNumber => 'Must be a whole number.';

  @override
  String get warehouseName => 'Location Name';

  @override
  String get parentWarehouse => 'Parent Location';

  @override
  String get warehouseType => 'Location Type';

  @override
  String get itemGroupName => 'Category Name';

  @override
  String get parentItemGroup => 'Parent Category';

  @override
  String get itemNamingBy => 'Item Naming By';

  @override
  String get defaultItemGroup => 'Default Category';

  @override
  String get defaultStockUom => 'Default Stock Unit';

  @override
  String get defaultValuationMethod => 'Default Costing Method';

  @override
  String get lockedValuationMethod =>
      'Locked: items that follow this method already have stock.';

  @override
  String get sectionStockTransactions => 'Stock Transactions Settings';

  @override
  String get showBarcodeField => 'Show Barcode Field';

  @override
  String get autoInsertPriceListRate =>
      'Auto Insert Price List Rate if Missing';

  @override
  String get showLowStockAlerts => 'Show Low-Stock Alerts';

  @override
  String get stockFrozenUpto => 'Lock Stock Before';

  @override
  String get enableSerialAndBatch =>
      'Enable Serial Numbers and Batches for Items';

  @override
  String get pickSerialBatchBasedOn => 'Pick Serial Numbers and Batches By';

  @override
  String get autoCreateBundleForOutward =>
      'Pick Serial Numbers and Batches Automatically on Stock Out';

  @override
  String get batchId => 'Batch ID';

  @override
  String get manufacturingDate => 'Manufacturing Date';

  @override
  String get expiryDate => 'Expiry Date';

  @override
  String get batchNotSet => 'Not Set';

  @override
  String get batchNotExpired => 'Not Expired';

  @override
  String get batchExpired => 'Expired';

  @override
  String get warrantyExpiryDate => 'Warranty Expiry Date';

  @override
  String get serialBatchEntries => 'Serial Numbers / Batches';

  @override
  String get autoFetch => 'Auto Fetch';

  @override
  String get createSerialsFromRange => 'Create Serial Numbers from Range';

  @override
  String get serialRange => 'Range';

  @override
  String get badSerialRange =>
      'Type a range such as SN-01::10, of at most 1,000 numbers.';

  @override
  String serialScannedTwice(String serial) {
    return '$serial is already in the list.';
  }

  @override
  String serialStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'Inactive': 'Inactive',
      'Available': 'Available',
      'Delivered': 'Delivered',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String get materialReceipt => 'Stock In';

  @override
  String get materialIssue => 'Stock Out';

  @override
  String get materialTransfer => 'Move Stock';

  @override
  String get editPostingDateTime => 'Edit Posting Date and Time';

  @override
  String get postingDateTime => 'Posting Date and Time';

  @override
  String get defaultSourceWarehouse => 'Default From Location';

  @override
  String get defaultTargetWarehouse => 'Default To Location';

  @override
  String get sourceWarehouse => 'From Location';

  @override
  String get targetWarehouse => 'To Location';

  @override
  String get stockQty => 'Qty in Stock Unit';

  @override
  String get basicRatePerStockUom => 'Rate per Stock Unit';

  @override
  String get allowZeroValuationRate => 'Allow Zero Unit Cost';

  @override
  String get additionalCosts => 'Additional Costs';

  @override
  String get totalOutgoingValue => 'Total Outgoing Value';

  @override
  String get totalIncomingValue => 'Total Incoming Value';

  @override
  String get totalAdditionalCosts => 'Total Additional Costs';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get isOpening => 'Is Opening';

  @override
  String get scanMode => 'Scan Mode';

  @override
  String get fetchItems => 'Fetch Items from Location';

  @override
  String get currentQty => 'Current Qty';

  @override
  String get currentValuationRate => 'Current Unit Cost';

  @override
  String get quantityDifference => 'Quantity Difference';

  @override
  String get amountDifference => 'Amount Difference';

  @override
  String get differenceAmount => 'Difference Amount';

  @override
  String get stockUom => 'Stock Unit';

  @override
  String get inQty => 'In Qty';

  @override
  String get outQty => 'Out Qty';

  @override
  String get balanceQty => 'Balance Qty';

  @override
  String get incomingRate => 'Incoming Rate';

  @override
  String get balanceValue => 'Balance Value';

  @override
  String get valueChange => 'Value Change';

  @override
  String get voucherType => 'Document Type';

  @override
  String get voucherNo => 'Document #';

  @override
  String get openingQty => 'Opening Qty';

  @override
  String get openingValue => 'Opening Value';

  @override
  String get inValue => 'In Value';

  @override
  String get outValue => 'Out Value';

  @override
  String get inOrOut => 'In / Out';

  @override
  String get availableQty => 'Available Qty';

  @override
  String get actualQty => 'Actual Qty';

  @override
  String get shortage => 'Shortage';

  @override
  String get lineMissingItem => 'Item is missing.';

  @override
  String get lineQtyNotPositive => 'Quantity must be above zero.';

  @override
  String get conversionFactorNotPositive =>
      'Units per Pack must be above zero.';

  @override
  String get lineSourceRequired => 'From Location is mandatory.';

  @override
  String get lineTargetRequired => 'To Location is mandatory.';

  @override
  String get lineSameWarehouse =>
      'From Location and To Location cannot be the same.';

  @override
  String get lineGroupWarehouse =>
      'A group or disabled location cannot be used in a transaction.';

  @override
  String get lineFraction => 'Quantity cannot be a fraction.';

  @override
  String get lineItemDisabled => 'Item is disabled.';

  @override
  String get lineItemEndOfLife => 'Item has reached its End of Life.';

  @override
  String get lineItemTemplate =>
      'Item is a template: choose one of its variants.';

  @override
  String get lineItemNotStock => 'Item does not maintain stock.';

  @override
  String get maxDiscountRange => 'Max Discount (%) must be between 0 and 100.';

  @override
  String get openingStockNegative => 'Opening Stock cannot be negative.';

  @override
  String get openingNeedsValuationRate =>
      'Opening Stock needs a Unit Cost above zero.';

  @override
  String get refusedNegativeOpeningAmount =>
      'Starting Cash cannot be negative.';

  @override
  String get lineZeroRate =>
      'Unit Cost is mandatory. Tick Allow Zero Unit Cost to receive at zero.';

  @override
  String get lineSerialCount =>
      'The quantity must be a whole number equal to the number of serial numbers.';

  @override
  String get lineEntriesQty =>
      'The Serial Numbers / Batches must add up to the quantity.';

  @override
  String get lineBatchOrSerialItem =>
      'Batch and serial number items are counted with a Stock Movement (Stock In or Stock Out), not here.';

  @override
  String get lineDuplicateRow =>
      'This item and location are already on another row.';

  @override
  String lineFractionAt(int row) {
    return 'Quantity cannot be a fraction at row $row';
  }

  @override
  String refusedNegativeStock(
    String item,
    String warehouse,
    String available,
    String needed,
    String date,
    String voucher,
  ) {
    return '$needed units of $item needed in Location $warehouse on $date for $voucher to complete this transaction. Available then: $available.';
  }

  @override
  String refusedNegativeBatch(
    String batch,
    String item,
    String warehouse,
    String date,
    String voucher,
  ) {
    return 'Batch $batch of $item would go below zero in Location $warehouse on $date for $voucher.';
  }

  @override
  String refusedStockFrozen(String date) {
    return 'Stock is locked up to $date: nothing on or before it can be posted or voided.';
  }

  @override
  String get refusedHasVariantsLocked =>
      'Has Variants cannot change once the item has variants or stock.';

  @override
  String refusedTemplate(String item) {
    return '$item is a template: it has no price and cannot be moved.';
  }

  @override
  String refusedUnitInUse(String uom) {
    return '$uom is used on a document: it cannot be removed or have its Units per Pack changed.';
  }

  @override
  String refusedBarcodeTaken(String item) {
    return 'This barcode belongs to item $item.';
  }

  @override
  String refusedBadBarcode(String barcode) {
    return '$barcode is not a valid barcode for its type.';
  }

  @override
  String get refusedDefaultWarehouse =>
      'This is the Default Location in Stock Settings, which the Cash Register sells from. It must stay enabled and cannot be a group. Choose another Default Location first.';

  @override
  String get refusedWarehouseHasLedger =>
      'A location with stock history cannot become a group.';

  @override
  String refusedBatchRequired(String item) {
    return 'Enter a Batch for $item, or turn on Automatically Create New Batch.';
  }

  @override
  String refusedSerialRequired(String item) {
    return 'Enter the serial numbers of $item, or set its Serial Number Series.';
  }

  @override
  String refusedNotEnoughEntries(String item) {
    return 'Not enough serial numbers or batches of $item in the From Location. Choose them in Serial Numbers / Batches.';
  }

  @override
  String refusedExpiredBatch(String batch) {
    return 'Batch $batch has expired: it can leave stock only through Stock Out.';
  }

  @override
  String refusedBatchNotFound(String batch) {
    return 'Batch $batch does not exist for this item.';
  }

  @override
  String refusedSerialNotAvailable(String serial) {
    return 'Serial Number $serial is not Available in the From Location.';
  }

  @override
  String refusedSerialExists(String serial) {
    return 'Serial Number $serial already exists in stock.';
  }

  @override
  String refusedSerialMovedSince(String serial) {
    return 'Serial Number $serial has moved since this entry. Void the later documents first.';
  }

  @override
  String get refusedDocstatus =>
      'This document has changed since it was opened. Open it again.';

  @override
  String get lineDuplicateSerial =>
      'A serial number is listed twice. Each serial number is one unit and can be on one line only.';

  @override
  String refusedExpiryRequired(String batch) {
    return 'Batch $batch needs an Expiry Date: its item has Has Expiry Date and no Shelf Life in Days to work it out from.';
  }

  @override
  String get posOpeningEntry => 'Open Register';

  @override
  String get posClosingEntry => 'Close Register';

  @override
  String get openingAmount => 'Starting Cash';

  @override
  String get openingHelp =>
      'Count what is in the drawer for each payment method, then open the register to start selling. Leave 0 if the drawer starts empty.';

  @override
  String get openSession => 'Open';

  @override
  String cancelLastClosing(String name) {
    return 'Void $name';
  }

  @override
  String get cancelClosingBody => 'The register it closed opens again.';

  @override
  String get searchItemHint => 'Search by item code, serial number or barcode';

  @override
  String get noItemsFound => 'No items found.';

  @override
  String get cartEmpty => 'Scan or tap an item to start a sale.';

  @override
  String get addDiscount => 'Add Discount';

  @override
  String get checkout => 'Checkout';

  @override
  String get grandTotal => 'Total';

  @override
  String get roundedTotal => 'Rounded Total';

  @override
  String get roundingAdjustment => 'Rounding Adjustment';

  @override
  String get discountPercentage => 'Discount (%)';

  @override
  String get discountAmount => 'Discount Amount';

  @override
  String get additionalDiscount => 'Additional Discount';

  @override
  String get percentage => 'Percentage';

  @override
  String get priceListRate => 'Price List Rate';

  @override
  String get paidAmount => 'Paid Amount';

  @override
  String get toBePaid => 'To Be Paid';

  @override
  String get changeAmount => 'Change Due';

  @override
  String get completeOrder => 'Complete Order';

  @override
  String get newOrder => 'New Order';

  @override
  String get inWords => 'In Words';

  @override
  String get recentOrders => 'Recent Orders';

  @override
  String get saveAsDraft => 'Save as Draft';

  @override
  String get closeRegister => 'Close Register…';

  @override
  String get applyDiscount => 'Apply Discount';

  @override
  String get remove => 'Remove';

  @override
  String removedLine(String item) {
    return 'Removed $item';
  }

  @override
  String get undo => 'Undo';

  @override
  String get unsavedChangesTitle => 'Unsaved Changes';

  @override
  String get unsavedChangesBody =>
      'The current sale has changes that are not saved.';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get discardChanges => 'Discard Changes';

  @override
  String get unsavedFormBody => 'This form has changes that are not saved.';

  @override
  String heldOrdersRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count held orders remain; closing does not change them.',
      one: '1 held order remains; closing does not change it.',
      zero: 'No held orders.',
    );
    return '$_temp0';
  }

  @override
  String invoiceCount(int count) {
    return 'Invoices: $count';
  }

  @override
  String get periodStartDate => 'Period Start Date';

  @override
  String get periodEndDate => 'Period End Date';

  @override
  String get paymentReconciliation => 'Payments by Method';

  @override
  String get expectedAmount => 'Expected Amount';

  @override
  String get closingAmount => 'Counted Cash';

  @override
  String get difference => 'Difference';

  @override
  String get totalTaxesAndCharges => 'Total Taxes and Charges';

  @override
  String get closedWithBackup => 'Register closed. Backup saved.';

  @override
  String closedBackupFailed(String error) {
    return 'Register closed, but the backup failed: $error';
  }

  @override
  String get draftSaved => 'Saved as draft.';

  @override
  String draftName(int id) {
    return 'Draft $id';
  }

  @override
  String get lineNeedsEntries =>
      'Serial numbers and batches are picked when you post.';

  @override
  String get refusedNoOpenSession => 'Open the register first.';

  @override
  String get refusedAnotherSessionOpen =>
      'The register is already open. Close it before opening it again.';

  @override
  String get refusedEmptyCart => 'Add at least one item to the cart.';

  @override
  String refusedItemUnavailable(
    String item,
    String warehouse,
    String available,
    String needed,
  ) {
    return 'Item is unavailable: $needed of $item needed in Location $warehouse; available: $available.';
  }

  @override
  String refusedPaymentShort(String toPay, String paid) {
    return 'Partial payment is not allowed: paid $paid of $toPay.';
  }

  @override
  String get refusedNonCashOverpaid =>
      'Change is given in cash only: card or bank payments cannot be more than the amount due, and once they cover it, clear the cash amount.';

  @override
  String get refusedNotLatestClosing =>
      'Only the latest register closing can be voided, and only while the register has not been opened since.';

  @override
  String get lineNotSalesItem => 'Item is not a sales item.';

  @override
  String get lineDiscountAboveMax =>
      'Discount is above the item\'s Max Discount (%).';

  @override
  String get lineRateNegative => 'Rate cannot be negative.';

  @override
  String get lineDiscountNegative =>
      'Discount cannot be negative. To charge more, change the Rate.';

  @override
  String get lineCostNegative => 'Unit Cost cannot be negative.';

  @override
  String get lineTooManySerials =>
      'More than 1,000 serial numbers. Put the rest on another line or entry.';

  @override
  String get lineBelowValuationRate =>
      'Selling rate is below the item\'s unit cost.';

  @override
  String get periodToday => 'Today';

  @override
  String get periodYesterday => 'Yesterday';

  @override
  String get periodThisWeek => 'This Week';

  @override
  String get periodThisMonth => 'This Month';

  @override
  String get periodThisYear => 'This Year';

  @override
  String get periodCustom => 'Custom';

  @override
  String get netSales => 'Net Sales';

  @override
  String get averageSale => 'Average Sale';

  @override
  String get itemsSold => 'Items Sold';

  @override
  String get grossProfit => 'Gross Profit';

  @override
  String get grossProfitPercent => 'Gross Profit %';

  @override
  String get taxes => 'Taxes';

  @override
  String get returns => 'Refunds';

  @override
  String get stockValue => 'Stock Value';

  @override
  String get totalMonthlySales => 'Total Monthly Sales';

  @override
  String get achievement => 'Achievement';

  @override
  String get setSalesTarget => 'Set a Monthly Sales Target';

  @override
  String get salesTrend => 'Sales Trend';

  @override
  String get salesByItemGroup => 'Sales by Category';

  @override
  String get topItems => 'Top Items';

  @override
  String get paymentModes => 'Payment Methods';

  @override
  String get other => 'Other';

  @override
  String get noSalesInPeriod => 'No sales in this period.';

  @override
  String get showAsTable => 'Show as Table';

  @override
  String get showAsChart => 'Show as Chart';

  @override
  String get moreFigures => 'More';

  @override
  String get firstSaleHint => 'Complete your first sale to see your dashboard';

  @override
  String get reportSalesAnalytics => 'Sales Analytics';

  @override
  String get reportItemWiseSales => 'Sales by Item';

  @override
  String get treeType => 'Tree Type';

  @override
  String get rangeLabel => 'Range';

  @override
  String get rangeDaily => 'Daily';

  @override
  String get rangeWeekly => 'Weekly';

  @override
  String get rangeMonthly => 'Monthly';

  @override
  String get rangeQuarterly => 'Quarterly';

  @override
  String get rangeYearly => 'Yearly';

  @override
  String quarterOf(int quarter, int year) {
    return 'Q$quarter $year';
  }

  @override
  String get groupBy => 'Group By';

  @override
  String get invoice => 'Invoice';

  @override
  String get sellingAmount => 'Selling Amount';

  @override
  String get buyingAmount => 'Buying Amount';

  @override
  String get averageSellingRate => 'Average Selling Rate';

  @override
  String get check => 'Cost Warning';

  @override
  String get costMissing => 'No buying rate or unit cost.';

  @override
  String get costWarningNote =>
      'Rows with a cost warning have no buying rate or unit cost, so their gross profit is too high.';

  @override
  String get netAmount => 'Net Amount';

  @override
  String get notSet => 'Not Set';

  @override
  String get valueOrQty => 'Value or Qty';

  @override
  String get dashboardLoadError => 'The sales figures could not be read.';

  @override
  String get refusedReturnOriginal =>
      'Only a posted sale can be refunded, and a refund cannot be refunded again.';

  @override
  String get refusedNothingToReturn =>
      'Nothing is coming back. Set the quantity of at least one line.';

  @override
  String refusedReturnTooMuch(int row, String left) {
    return 'Row $row: at most $left can still be refunded.';
  }

  @override
  String refusedReturnRate(int row) {
    return 'Row $row: a refund keeps the original rate. To credit part of the price, turn Update Stock off and lower the rate.';
  }

  @override
  String refusedReturnEntries(int row) {
    return 'Row $row: choose one serial number or batch quantity per unit, from those sold on this line and not yet refunded.';
  }

  @override
  String refusedRefundNotEqual(String amount, String entered) {
    return 'The refund must be $amount in full; $entered is entered.';
  }

  @override
  String refusedModeDisabled(String mode) {
    return '$mode is disabled.';
  }

  @override
  String get refusedCancelSessionClosed =>
      'The register has closed since this sale, so the drawer has been counted. Make a refund instead.';

  @override
  String get refusedCancelHasReturns =>
      'A refund has been made against this sale. Void the refund first, or make another refund.';

  @override
  String get invoicesEmpty =>
      'Sales you complete at the Cash Register appear here.';

  @override
  String get dateRange => 'Date Range';

  @override
  String noInvoiceNamed(String name) {
    return 'No invoice is named $name.';
  }

  @override
  String get returnAgainst => 'Refund Against';

  @override
  String get returnCreditNote => 'Refund';

  @override
  String get print => 'Print';

  @override
  String get printReceipt => 'Print Receipt';

  @override
  String get share => 'Share';

  @override
  String get payments => 'Payments';

  @override
  String get priceOnlyCredit => 'Price-only credit: no goods came back.';

  @override
  String get cancelInvoiceBody =>
      'Its stock movements are reversed and its payments leave the register\'s expected amounts. The invoice keeps its number, marked Voided.';

  @override
  String get included => 'included';

  @override
  String get salesInvoice => 'Sales Invoice';

  @override
  String get creditNote => 'Refund';

  @override
  String get draftMark => 'DRAFT';

  @override
  String get cancelledMark => 'VOIDED';

  @override
  String get invoiceNo => 'Invoice No.';

  @override
  String get serialNumberColumn => 'Sr';

  @override
  String get discountLabel => 'Discount';

  @override
  String get formatStandard => 'Standard';

  @override
  String get formatPosReceipt => 'Receipt';

  @override
  String get receiptPrinter => 'Receipt Printer';

  @override
  String get printerUnreachable =>
      'The receipt printer could not be reached. The sale is saved; print the PDF instead.';

  @override
  String get receiptSent => 'Sent to the receipt printer.';

  @override
  String get printDraftNotAllowed =>
      'Drafts cannot be printed. Turn on Allow Print for Draft in Print Settings.';

  @override
  String get printCancelledNotAllowed =>
      'Voided invoices cannot be printed. Turn on Allow Print for Voided in Print Settings.';

  @override
  String get pdfPageSize => 'PDF Page Size';

  @override
  String get repeatHeaderFooter => 'Repeat Header and Footer in PDF';

  @override
  String get withLetterhead => 'Print with Letterhead';

  @override
  String get compactItemPrint => 'Compact Item Print';

  @override
  String get allowPrintForDraft => 'Allow Print for Draft';

  @override
  String get addDraftHeading =>
      'Always Add \"Draft\" Heading to Printed Drafts';

  @override
  String get allowPrintForCancelled => 'Allow Print for Voided';

  @override
  String get printTaxesWithZeroAmount => 'Print Taxes with Zero Amount';

  @override
  String get enableRawPrinting => 'Enable Raw Printing';

  @override
  String get paperWidth => 'Paper Width';

  @override
  String get charsPerLine => 'Characters per Line';

  @override
  String get cutPaper => 'Cut Paper After Printing';

  @override
  String get openCashDrawer => 'Open Cash Drawer After Printing';

  @override
  String get bluetoothNoPermission =>
      'Rx Merchant may not use Bluetooth. Allow Nearby devices for the app to list the receipt printer.';

  @override
  String get bluetoothOff =>
      'Bluetooth is off. Turn it on to use the receipt printer.';

  @override
  String get noPairedPrinters =>
      'No Bluetooth printer is paired. Pair the printer in Android\'s Bluetooth settings first.';

  @override
  String get bluetoothSettings => 'Bluetooth Settings';

  @override
  String get appPermissions => 'App Permissions';

  @override
  String get refresh => 'Refresh';

  @override
  String get testPrint => 'Test Print';

  @override
  String get sampleItem => 'Sample Item';

  @override
  String get logo => 'Logo';

  @override
  String get headerText => 'Header';

  @override
  String get headerTextHelp =>
      'Lines under the logo: store name, address, phone, tax ID';

  @override
  String get footerText => 'Footer';

  @override
  String get termsHelp =>
      'Copied into each sale when it starts; printed after the totals.';

  @override
  String get updateStock => 'Update Stock';

  @override
  String get updateStockOn => 'The goods come back into stock.';

  @override
  String get updateStockOff => 'Nothing moves in stock: a price-only credit.';

  @override
  String get receivingWarehouse => 'Receiving Location';

  @override
  String get refundAmount => 'Refund';

  @override
  String get refundPaidIn => 'Refund Paid In';

  @override
  String returnable(String qty) {
    return 'Still refundable: $qty';
  }

  @override
  String rateAtMost(String rate) {
    return 'At most $rate';
  }

  @override
  String get submitReturnTitle => 'Post this refund?';

  @override
  String submitReturnBody(String amount) {
    return 'Refund $amount now. The refund is numbered and cannot be edited; it can be voided while the register is open.';
  }

  @override
  String get allReturned => 'Everything on this sale has been refunded.';

  @override
  String get sectionAccessibility => 'Accessibility';

  @override
  String get increaseContrast => 'Increase Contrast';

  @override
  String get increaseContrastHelp =>
      'Makes text, borders and colors stand out more.';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String inStock(String qty) {
    return '$qty in Stock';
  }

  @override
  String changeUp(String percent) {
    return 'Up $percent from the previous period';
  }

  @override
  String changeDown(String percent) {
    return 'Down $percent from the previous period';
  }

  @override
  String get details => 'Details';

  @override
  String emptyThing(String thing) {
    return 'No $thing has been added yet.';
  }

  @override
  String get importOldHeaders =>
      'This file uses the old column names. Download the new template.';

  @override
  String get chargeActual => 'Fixed Amount';

  @override
  String get chargeOnNetTotal => 'On Subtotal';

  @override
  String get chargeOnPreviousRowAmount => 'On Previous Row Amount';

  @override
  String get chargeOnPreviousRowTotal => 'On Previous Row Total';

  @override
  String get chargeOnItemQuantity => 'On Item Quantity';

  @override
  String get paymentTypeCash => 'Cash';

  @override
  String get paymentTypeBank => 'Bank';

  @override
  String get paymentTypeGeneral => 'General';

  @override
  String get paymentTypePhone => 'Phone';

  @override
  String get costingFifo => 'FIFO (Oldest First)';

  @override
  String get costingMovingAverage => 'Moving Average';

  @override
  String get pickFifo => 'Oldest First';

  @override
  String get pickLifo => 'Newest First';

  @override
  String get pickExpiry => 'Earliest Expiry';

  @override
  String get roundingBankers => 'Round Half to Even';

  @override
  String get roundingCommercial => 'Round Half Up';

  @override
  String get stores => 'Stores';

  @override
  String get newStore => 'New Store';

  @override
  String get newStoreHint => 'Set up a store, or restore one from a backup.';

  @override
  String storeOpened(String when) {
    return 'Opened $when';
  }

  @override
  String openedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return 'Opened $_temp0';
  }

  @override
  String openedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return 'Opened $_temp0';
  }

  @override
  String openedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return 'Opened $_temp0';
  }

  @override
  String storeFigures(int count, String sales) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Items',
      one: '1 Item',
    );
    return '$_temp0 · $sales today';
  }

  @override
  String get editStore => 'Edit Store';

  @override
  String get backUp => 'Back Up';

  @override
  String get deleteStore => 'Delete Store';

  @override
  String deleteStoreTitle(String store) {
    return 'Back Up $store First?';
  }

  @override
  String get deleteStoreBody =>
      'Deleting the store removes its items, stock and sales from this device. A backup keeps a copy you can restore from New Store.';

  @override
  String get backUpAndDelete => 'Back Up and Delete';

  @override
  String get deleteWithoutBackup => 'Delete Without Backup';

  @override
  String refusedStoreRegisterOpen(String store) {
    return 'Close the register of $store before deleting it.';
  }

  @override
  String storeDeleted(String store) {
    return '$store deleted.';
  }

  @override
  String get switchStore => 'Switch Store';

  @override
  String get coverPhoto => 'Cover Photo';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get removePhotoBody => 'The store\'s card shows its initials instead.';

  @override
  String get appliesToAllStores => 'Applies to all stores.';

  @override
  String get backupsOnDevice => 'Backups on This Device';

  @override
  String get unnamedStore => 'Unnamed Store';

  @override
  String get storeDamaged =>
      'This store can\'t be read. Restore one of its backups.';

  @override
  String get restoreBackup => 'Restore a Backup';

  @override
  String get restoreDamagedBody =>
      'The backup takes the place of the store\'s damaged file. Sales made after the backup are not in it. The damaged file is kept on this device.';

  @override
  String deleteDamagedTitle(String store) {
    return 'Delete $store?';
  }

  @override
  String get deleteDamagedBody =>
      'The store can\'t be read, so it can\'t be backed up first. Its earlier backups stay and can be restored from New Store.';
}
