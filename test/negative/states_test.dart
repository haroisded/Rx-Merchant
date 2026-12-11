import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/features/invoices/data/returns_db.dart';
import 'package:rx_merchant/features/pos/data/pos_closing_db.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/stock/data/stock_entry_db.dart';
import 'package:rx_merchant/features/stock/data/stock_masters.dart';
import 'package:rx_merchant/features/stock/data/stock_reconciliation_db.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';

import '../features/invoices/data/invoices_db_test.dart' show giveBack, sell;
import '../features/pos/data/pos_db_test.dart'
    show cart, invoice, paid, receipt, register;
import '../features/setup/data/setup_db_test.dart' show seeded;
import '../features/stock/data/stock_db_test.dart' show idOf, move, newItem;
import 'support.dart';

// State tables TM-SRG, TM-SIN, TM-SMV, TM-SCT and TM-SSN (02-test-models.md):
// every event in every state, so all transitions, valid and invalid, are
// covered (29119-4, 5.2.8.2). An invalid event leaves every table as it was.

/// What one entry of a state table does: the database, the event, and the
/// state afterwards.
typedef Entry = ({
  AppDatabase db,
  Future<void> Function() event,
  Future<String> Function() state,
});

void main() {
  /// [table] is start state -> event -> finish state, null when the event is
  /// not valid in that state.
  void stateTable(
    String model,
    String basis,
    Map<String, Map<String, String?>> table,
    Future<Entry> Function(String start, String event) arrange,
  ) {
    var n = 0;
    for (final MapEntry(key: start, value: events) in table.entries) {
      for (final MapEntry(key: event, value: finish) in events.entries) {
        final id = '$model-${'${++n}'.padLeft(2, '0')}';
        test(
          caseName(
            id,
            st,
            finish == null ? 'I' : 'V',
            'H',
            basis,
            '$start, $event',
            event,
            finish ?? 'refused, still $start',
          ),
          () async {
            final e = await arrange(start, event);
            expect(await e.state(), start, reason: 'start state');
            if (finish == null) {
              await expectRefused(e.db, e.event);
            } else {
              await expectAccepted(e.event);
            }
            expect(await e.state(), finish ?? start);
          },
          skip: runKnown ? null : known[id],
        );
      }
    }
  }

  Future<int> cash(AppDatabase db) => idOf(db, 'mode_of_payment', 'Cash');

  // ---- TM-SRG: the register -----------------------------------------------

  stateTable(
    'SRG',
    'POS-R1, R2, R20',
    const {
      'Never opened': {
        'Open': 'Open',
        'Sell': null,
        'Hold an order': null,
        'Close': null,
        'Void last closing': null,
      },
      'Open': {
        'Open': null,
        'Sell': 'Open',
        'Hold an order': 'Open',
        'Close': 'Closed',
        'Void last closing': null,
      },
      'Closed': {
        'Open': 'Open',
        'Sell': null,
        'Hold an order': null,
        'Close': null,
        'Void last closing': 'Open',
      },
    },
    (start, event) async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      await move(db, receipt, tea, 10, rate: 50);
      final mode = await cash(db);
      if (start != 'Never opened') await db.openSessionWith({mode: 500});
      if (start == 'Closed') await db.submitClosing({mode: 500});
      final sale = await paid(db, await cart(db, [(tea, 1, 80)]));
      return (
        db: db,
        event: () async {
          switch (event) {
            case 'Open':
              await db.openSessionWith({mode: 500});
            case 'Sell':
              await db.submitSale(sale);
            case 'Hold an order':
              await db.saveSale(sale);
            case 'Close':
              await db.submitClosing({mode: 500});
            case 'Void last closing':
              await db.cancelLastClosing();
          }
        },
        state: () async {
          final all = await db.select(db.posOpeningEntry).get();
          return all.isEmpty ? 'Never opened' : all.last.status;
        },
      );
    },
  );

  // ---- TM-SIN: a sales invoice --------------------------------------------

  stateTable(
    'SIN',
    'INV-R3 to R5, R10, R11, POS-R18',
    const {
      'Draft': {
        'Edit': 'Draft',
        'Complete': 'Paid',
        'Refund': null,
        'Void': null,
        'Delete': 'Deleted',
      },
      'Paid': {
        'Edit': null,
        'Complete': null,
        'Refund': 'Credit Note Issued',
        'Void': 'Cancelled',
        'Delete': null,
      },
      'Credit Note Issued': {
        'Edit': null,
        'Complete': null,
        'Refund': 'Credit Note Issued',
        'Void': null,
        'Delete': null,
      },
      'Return': {
        'Edit': null,
        'Complete': null,
        'Refund': null,
        'Void': 'Cancelled',
        'Delete': null,
      },
      'Cancelled': {
        'Edit': null,
        'Complete': null,
        'Refund': null,
        'Void': null,
        'Delete': null,
      },
    },
    (start, event) async {
      final db = await register();
      final tea = await newItem(db, 'TEA');
      await move(db, receipt, tea, 10, rate: 50);
      final sale = await paid(db, await cart(db, [(tea, 4, 80)]));
      final int id;
      if (start == 'Draft') {
        id = await db.saveSale(sale);
      } else {
        final sold = await sell(db, tea, 4, 80);
        switch (start) {
          case 'Credit Note Issued':
            await db.submitReturn(await giveBack(db, sold, [1]));
            id = sold;
          case 'Return':
            final name = await db.submitReturn(await giveBack(db, sold, [1]));
            id = (await invoice(db, name)).id;
          case 'Cancelled':
            await db.cancelInvoice(sold);
            id = sold;
          default:
            id = sold;
        }
      }
      sale.id = id;
      return (
        db: db,
        event: () async {
          switch (event) {
            case 'Edit':
              await db.saveSale(sale);
            case 'Complete':
              await db.submitSale(sale);
            case 'Refund':
              await db.submitReturn(await giveBack(db, id, [1]));
            case 'Void':
              await db.cancelInvoice(id);
            case 'Delete':
              await db.deleteSale(id);
          }
        },
        state: () async =>
            (await (db.select(
              db.salesInvoice,
            )..where((s) => s.id.equals(id))).getSingleOrNull())?.status ??
            'Deleted',
      );
    },
  );

  // ---- TM-SMV and TM-SCT: a stock movement and a stock count --------------

  String word(int? docstatus) =>
      const {0: 'Draft', 1: 'Posted', 2: 'Voided'}[docstatus] ?? 'Deleted';

  stateTable(
    'SMV',
    'STK-R28, R41',
    const {
      'Draft': {
        'Edit': 'Draft',
        'Post': 'Posted',
        'Void': null,
        'Amend': null,
        'Delete': 'Deleted',
      },
      'Posted': {
        'Edit': null,
        'Post': null,
        'Void': 'Voided',
        'Amend': null,
        'Delete': null,
      },
      'Voided': {
        'Edit': null,
        'Post': null,
        'Void': null,
        'Amend': 'Voided',
        'Delete': null,
      },
    },
    (start, event) async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      final line = EntryLine(
        itemId: tea,
        tWarehouseId: await idOf(db, 'warehouse', 'Main Store'),
        qty: 5,
        uomId: await idOf(db, 'uom', 'Nos'),
        basicRate: 50,
      );
      final header = StockEntryCompanion.insert(
        purpose: receipt.value,
        postingDatetime: '',
      );
      final id = await db.saveStockEntry(header, [line], const []);
      if (start != 'Draft') await db.submitStockEntry(id);
      if (start == 'Voided') await db.cancelStockEntry(id);
      return (
        db: db,
        event: () async {
          switch (event) {
            case 'Edit':
              await db.saveStockEntry(header.copyWith(id: Value(id)), [
                line..qty = 6,
              ], const []);
            case 'Post':
              await db.submitStockEntry(id);
            case 'Void':
              await db.cancelStockEntry(id);
            case 'Amend':
              await db.amendStockEntry(id);
            case 'Delete':
              await db.deleteStockEntry(id);
          }
        },
        state: () async => word(
          (await (db.select(
            db.stockEntry,
          )..where((e) => e.id.equals(id))).getSingleOrNull())?.docstatus,
        ),
      );
    },
  );

  stateTable(
    'SCT',
    'STK-R42, 00-overview 6.1',
    const {
      'Draft': {
        'Edit': 'Draft',
        'Post': 'Posted',
        'Void': null,
        'Amend': null,
        'Delete': 'Deleted',
      },
      'Posted': {'Edit': null, 'Post': null, 'Void': 'Voided', 'Amend': null},
      'Voided': {'Edit': null, 'Post': null, 'Void': null, 'Amend': 'Voided'},
    },
    (start, event) async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      final line = ReconciliationLine(
        itemId: tea,
        warehouseId: await idOf(db, 'warehouse', 'Main Store'),
        qty: 5,
        rate: 50,
      );
      final header = StockReconciliationCompanion.insert(
        purpose: 'Stock Reconciliation',
        postingDatetime: '',
      );
      final id = await db.saveStockReconciliation(header, [line]);
      if (start != 'Draft') await db.submitStockReconciliation(id);
      if (start == 'Voided') await db.cancelStockReconciliation(id);
      return (
        db: db,
        event: () async {
          switch (event) {
            case 'Edit':
              await db.saveStockReconciliation(header.copyWith(id: Value(id)), [
                line..qty = 6,
              ]);
            case 'Post':
              await db.submitStockReconciliation(id);
            case 'Void':
              await db.cancelStockReconciliation(id);
            case 'Amend':
              await db.amendStockReconciliation(id);
            case 'Delete':
              // What the form's Delete runs; it is offered on a draft only.
              await (db.delete(
                db.stockReconciliation,
              )..where((x) => x.id.equals(id))).go();
          }
        },
        state: () async => word(
          (await (db.select(
            db.stockReconciliation,
          )..where((e) => e.id.equals(id))).getSingleOrNull())?.docstatus,
        ),
      );
    },
  );

  // ---- TM-SSN: a serial number --------------------------------------------

  stateTable(
    'SSN',
    'STK-R24, R25, POS-R21',
    const {
      'Inactive': {
        'Receive': 'Available',
        'Sell': null,
        'Stock Out': null,
        'Move': null,
        'Refund': null,
      },
      'Available': {
        'Receive': null,
        'Sell': 'Delivered',
        'Stock Out': 'Delivered',
        'Move': 'Available',
        'Refund': null,
      },
      'Delivered': {
        'Receive': null,
        'Sell': null,
        'Stock Out': null,
        'Move': null,
        'Refund': 'Available',
      },
    },
    (start, event) async {
      final db = await register();
      await db.writeSingle(StockSettings.doctype, {
        'enable_serial_and_batch_no_for_item': true,
      });
      final phone = await newItem(db, 'PHONE', serial: true);
      // A second unit, so the stock itself never runs out.
      await move(
        db,
        receipt,
        phone,
        1,
        rate: 100,
        entries: [SbEntry(serialNo: 'SN-2')],
      );
      await db.saveSerialNo(
        SerialNoCompanion.insert(serialNo: 'SN-1', itemId: phone),
      );
      Future<int> shift(StockPurpose p, [int? to]) => db.transaction(
        () => move(
          db,
          p,
          phone,
          1,
          rate: 100,
          to: to,
          day: day(0),
          entries: [SbEntry(serialNo: 'SN-1')],
        ),
      );
      final back = await db.saveWarehouse(
        WarehouseCompanion.insert(name: 'Back Room'),
      );
      if (start != 'Inactive') {
        await move(
          db,
          receipt,
          phone,
          1,
          rate: 100,
          entries: [SbEntry(serialNo: 'SN-1')],
        );
      }
      Future<String> sellIt(String serial) async {
        final sale = await cart(db, [(phone, 1, 200)]);
        sale.lines.single.entries.add(SbEntry(serialNo: serial));
        return db.submitSale(await paid(db, sale));
      }

      // The sale a refund goes against: of SN-1 once delivered, else SN-2.
      int? sold;
      if (start == 'Delivered') {
        sold = (await invoice(db, await sellIt('SN-1'))).id;
      } else if (event == 'Refund') {
        sold = (await invoice(db, await sellIt('SN-2'))).id;
      }
      return (
        db: db,
        event: () async {
          switch (event) {
            case 'Receive':
              await shift(receipt);
            case 'Sell':
              await sellIt('SN-1');
            case 'Stock Out':
              await shift(StockPurpose.materialIssue);
            case 'Move':
              await shift(StockPurpose.materialTransfer, back);
            case 'Refund':
              final ret = await giveBack(db, sold!);
              ret.lines.single.entries = [SbEntry(serialNo: 'SN-1')];
              await db.submitReturn(ret);
          }
        },
        state: () async => (await (db.select(
          db.serialNo,
        )..where((s) => s.serialNo.equals('SN-1'))).getSingle()).status,
      );
    },
  );
}
