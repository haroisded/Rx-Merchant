import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('defaults when nothing is stored', () {
    test('System Settings', () async {
      final s = SystemSettings(await db.readSingle(SystemSettings.doctype));
      expect(s.firstDayOfWeek, 'Sunday');
      expect(s.floatPrecision, 3);
      expect(s.currencyPrecision, 2);
      expect(s.roundingMethod, "Banker's Rounding");
      expect(s.numberOfBackups, 3);
      expect(s.setupComplete, isFalse);
    });

    test('Store Profile', () async {
      final s = StoreProfile(await db.readSingle(StoreProfile.doctype));
      expect(s.storeName, '');
      expect(s.abbr, '');
      expect(s.country, isNull);
      expect(s.defaultCurrency, isNull);
      expect(s.monthlySalesTarget, 0);
    });

    test('Store Profile abbreviation defaults to the initials of the name', () {
      expect(
        const StoreProfile({'store_name': 'Rx merchant Store'}).abbr,
        'RMS',
      );
      expect(
        const StoreProfile({'store_name': 'Rx Merchant', 'abbr': 'RX'}).abbr,
        'RX',
      );
      expect(
        const StoreProfile({'store_name': 'Rx Merchant', 'abbr': ' '}).abbr,
        'RM',
      );
    });

    test('Global Defaults', () async {
      final s = GlobalDefaults(await db.readSingle(GlobalDefaults.doctype));
      expect(s.hideCurrencySymbol, isFalse);
      expect(s.disableRoundedTotal, isFalse);
      expect(s.disableInWords, isFalse);
    });

    test('Selling Settings', () async {
      final s = SellingSettings(await db.readSingle(SellingSettings.doctype));
      expect(s.sellingPriceList, 'Standard Prices');
      expect(s.fallbackToDefaultPriceList, isFalse);
      expect(s.editablePriceListRate, isFalse);
      expect(s.validateSellingPrice, isFalse);
    });

    test('POS Settings', () async {
      final s = PosSettings(await db.readSingle(PosSettings.doctype));
      expect(s.defaultModeOfPayment, 'Cash');
      expect([
        s.hideImages,
        s.hideUnavailableItems,
        s.allowRateChange,
        s.autoAddItemToCart,
        s.allowDiscountChange,
        s.validateStockOnSave,
        s.printReceiptOnOrderComplete,
      ], everyElement(isFalse));
      expect(s.setGrandTotalToDefaultMop, isTrue);
      expect(s.actionOnNewInvoice, 'Always Ask');
      expect(s.applyDiscountOn, 'Grand Total');
      expect(s.printFormat, 'POS Receipt');
      expect(s.selectPrintHeading, isNull);
      expect(s.tcName, isNull);
    });

    test('POS Settings "None" saved blank reads as null', () {
      const s = PosSettings({'select_print_heading': '', 'tc_name': ''});
      expect((s.selectPrintHeading, s.tcName), (null, null));
    });

    test('Stock Settings', () async {
      final s = StockSettings(await db.readSingle(StockSettings.doctype));
      expect(s.itemNamingBy, 'Item Code');
      expect(s.itemGroup, 'Products');
      expect(s.stockUom, 'Nos');
      expect(s.defaultWarehouse, 'Main Store');
      expect(s.valuationMethod, 'FIFO');
      expect(s.showBarcodeField, isTrue);
      expect(s.autoInsertPriceListRateIfMissing, isTrue);
      expect(s.allowNegativeStock, isFalse);
      expect(s.autoIndent, isTrue);
      expect(s.stockFrozenUpto, isNull);
      expect(s.enableSerialAndBatchNoForItem, isFalse);
      expect(s.pickSerialAndBatchBasedOn, 'FIFO');
      expect(s.autoCreateSerialAndBatchBundleForOutward, isTrue);
    });

    test('Print Settings', () async {
      final s = PrintSettings(await db.readSingle(PrintSettings.doctype));
      expect(s.pdfPageSize, 'A4');
      expect(s.repeatHeaderFooter, isTrue);
      expect(s.withLetterhead, isTrue);
      expect(s.compactItemPrint, isTrue);
      expect(s.allowPrintForDraft, isTrue);
      expect(s.addDraftHeading, isTrue);
      expect(s.allowPrintForCancelled, isFalse);
      expect(s.printTaxesWithZeroAmount, isFalse);
      expect(s.enableRawPrinting, isFalse);
      expect(s.rawPrinterName, isNull);
      expect(s.rawPrinterAddress, isNull);
      expect(s.rawPaperWidth, '80mm');
      expect(s.rawCharsPerLine, 48);
      expect(s.rawCutPaper, isTrue);
      expect(s.rawOpenCashDrawer, isFalse);
    });

    test('Print Settings characters per line follows the paper width', () {
      expect(
        const PrintSettings({'raw_paper_width': '58mm'}).rawCharsPerLine,
        32,
      );
      expect(
        const PrintSettings({
          'raw_paper_width': '58mm',
          'raw_chars_per_line': '30',
        }).rawCharsPerLine,
        30,
      );
    });
  });

  test('written values are read back through the typed getters', () async {
    await db.writeSingle(SystemSettings.doctype, {
      'float_precision': 4,
      'setup_complete': true,
    });
    final s = SystemSettings(await db.readSingle(SystemSettings.doctype));
    expect(s.floatPrecision, 4);
    expect(s.setupComplete, isTrue);
    expect(s.numberOfBackups, 3, reason: 'unwritten keys keep their default');
  });

  test('locked formats ignore keys an older store saved (D-138)', () async {
    await db.writeSingle(SystemSettings.doctype, {
      'currency_precision': 3,
      'first_day_of_week': 'Monday',
    });
    final s = SystemSettings(await db.readSingle(SystemSettings.doctype));
    expect((s.currencyPrecision, s.firstDayOfWeek), (2, 'Sunday'));
  });

  test('writing a key twice keeps one row holding the last value', () async {
    await db.writeSingle(SystemSettings.doctype, {'language': 'fr'});
    await db.writeSingle(SystemSettings.doctype, {'language': 'de'});
    expect(await db.readSingle(SystemSettings.doctype), {'language': 'de'});
  });

  test('writing null clears the key so the default comes back', () async {
    await db.writeSingle(SystemSettings.doctype, {'language': 'fr'});
    await db.writeSingle(SystemSettings.doctype, {'float_precision': 5});
    await db.writeSingle(SystemSettings.doctype, {'float_precision': null});
    final s = SystemSettings(await db.readSingle(SystemSettings.doctype));
    expect(s.floatPrecision, 3);
  });

  test('the same field under two doctypes stays separate', () async {
    await db.writeSingle(StoreProfile.doctype, {'language': 'fr'});
    await db.writeSingle(SystemSettings.doctype, {'language': 'de'});
    expect(await db.readSingle(StoreProfile.doctype), {'language': 'fr'});
    expect(await db.readSingle(SystemSettings.doctype), {'language': 'de'});
  });

  test('watchSingle emits again after a write', () async {
    final precisions = db
        .watchSingle(SystemSettings.doctype)
        .map((m) => SystemSettings(m).floatPrecision);
    final seen = expectLater(precisions, emitsInOrder([3, 5]));
    await pumpEventQueue();
    await db.writeSingle(SystemSettings.doctype, {'float_precision': 5});
    await seen;
  });
}
