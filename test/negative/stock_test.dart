import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/setup/data/setup_queries.dart';
import 'package:rx_merchant/features/setup/logic/tax_template.dart';
import 'package:rx_merchant/features/stock/data/stock_entry_db.dart';
import 'package:rx_merchant/features/stock/data/stock_masters.dart';
import 'package:rx_merchant/features/stock/data/stock_reconciliation_db.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';

import '../features/invoices/data/invoices_db_test.dart' show sell;
import '../features/pos/data/pos_db_test.dart' show cart, paid, register;
import '../features/setup/data/setup_db_test.dart' show seeded;
import '../features/stock/data/stock_db_test.dart'
    show idOf, move, newItem, noTables;
import 'support.dart';

// Models TM-MOV, TM-BAS, TM-CNT, TM-ITM, TM-PRI, TM-TAX and TM-MAS
// (02-test-models.md): what stock documents and master records refuse.

const receipt = StockPurpose.materialReceipt;
const issue = StockPurpose.materialIssue;
const transfer = StockPurpose.materialTransfer;

void main() {
  void nt(
    String id,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal,
    Arrange arrange, {
    String risk = 'H',
  }) => ruleCase(id, tech, risk, basis, item, input, refusal, arrange);

  Future<int> place(AppDatabase db, [String name = 'Main Store']) =>
      idOf(db, 'warehouse', name);

  Future<int> newPlace(AppDatabase db, String name, {int disabled = 0}) async =>
      db.saveWarehouse(
        WarehouseCompanion.insert(
          name: name,
          parentId: Value(await place(db, 'All Locations')),
          disabled: Value(disabled),
        ),
      );

  // ---- TM-MOV: a Stock Movement -------------------------------------------

  /// A movement of [line] (TEA: 10 in stock at 50), saved then posted.
  void movement(
    String n,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal, {
    StockPurpose purpose = receipt,
    double qty = 1,
    double rate = 50,
    bool allowZero = false,
    ItemCompanion? spoil,
    Future<(int?, int?)> Function(AppDatabase db)? places,
    List<(String, double)> costs = const [],
  }) => nt('MOV-$n', tech, basis, item, input, refusal, () async {
    final db = await seeded();
    final tea = await newItem(db, 'TEA');
    await move(db, receipt, tea, 10, rate: 50);
    if (spoil != null) await editItem(db, tea, spoil);
    final main = await place(db);
    final (from, to) = places != null
        ? await places(db)
        : (main, purpose == transfer ? await newPlace(db, 'Back Room') : main);
    final line = EntryLine(
      itemId: tea,
      sWarehouseId: from,
      tWarehouseId: to,
      qty: qty,
      uomId: await idOf(db, 'uom', 'Nos'),
      basicRate: rate,
      allowZero: allowZero,
    );
    return (
      db,
      () => db.transaction(() async {
        final id = await db.saveStockEntry(
          StockEntryCompanion.insert(
            purpose: purpose.value,
            postingDatetime: '',
          ),
          [line],
          costs,
        );
        await db.submitStockEntry(id);
      }),
    );
  });

  movement('01', dt, 'STK-R38', 'rule 1: a valid Stock In', '1 at 50', null);
  for (final (n, tech, qty, refusal) in [
    ('02', bva, 0.0, 'qtyNotPositive'),
    ('03', bva, 2.0, null),
    ('04', ep, -5.0, 'qtyNotPositive'),
    ('05', ep, 1.5, 'fraction'),
  ]) {
    movement(n, tech, 'STK-R3, R38', 'quantity', '$qty', refusal, qty: qty);
  }
  for (final (n, rate, refusal) in [
    ('06', -.01, 'zeroRate'),
    ('07', 0.0, 'zeroRate'),
    ('08', .01, null),
  ]) {
    movement(n, bva, 'STK-R33', 'unit cost', '$rate', refusal, rate: rate);
  }
  movement(
    '09',
    ep,
    'STK-R33',
    'unit cost 0, zero allowed',
    '0, Allow Zero Unit Cost on',
    null,
    rate: 0,
    allowZero: true,
  );
  movement(
    '10',
    ep,
    'STK-R33, Q6',
    'negative unit cost, zero allowed',
    '-50, Allow Zero Unit Cost on',
    '',
    rate: -50,
    allowZero: true,
  );
  for (final (n, qty, refusal) in [
    ('11', 9.0, null),
    ('12', 10.0, null),
    ('13', 11.0, 'negativeStock'),
  ]) {
    movement(
      n,
      qty < 10 ? bva : bvaDt,
      'STK-R34, DT-1',
      qty < 10
          ? 'Stock Out against 10 in stock'
          : 'DT-1 rule ${qty > 10 ? 2 : 1}: Stock Out against 10 in stock',
      '$qty',
      refusal,
      purpose: issue,
      qty: qty,
    );
  }
  movement(
    '25',
    dt,
    'STK-R34',
    'DT-1 rule 3: below zero, negative stock allowed',
    '11 of 10',
    null,
    purpose: issue,
    qty: 11,
    spoil: const ItemCompanion(allowNegativeStock: Value(1)),
  );
  movement(
    '14',
    dt,
    'STK-R38',
    'Stock In with no To Location',
    'To Location empty',
    'targetRequired',
    places: (db) async => (null, null),
  );
  movement(
    '15',
    dt,
    'STK-R38',
    'Stock Out with no From Location',
    'From Location empty',
    'sourceRequired',
    purpose: issue,
    places: (db) async => (null, null),
  );
  movement(
    '16',
    dt,
    'STK-R38',
    'Move Stock to the same location',
    'Main Store to Main Store',
    'sameWarehouse',
    purpose: transfer,
    places: (db) async => (await place(db), await place(db)),
  );
  movement(
    '17',
    dt,
    'STK-R1',
    'into a group location',
    'All Locations',
    'groupWarehouse',
    places: (db) async => (null, await place(db, 'All Locations')),
  );
  movement(
    '18',
    dt,
    'STK-R1',
    'into a disabled location',
    'Old Room, disabled',
    'groupWarehouse',
    places: (db) async => (null, await newPlace(db, 'Old Room', disabled: 1)),
  );
  for (final (n, item, refusal, spoil) in [
    (
      '19',
      'a disabled item',
      'itemDisabled',
      const ItemCompanion(disabled: Value(1)),
    ),
    (
      '20',
      'a template',
      'itemTemplate',
      const ItemCompanion(hasVariants: Value(1)),
    ),
    (
      '21',
      'an item without stock',
      'itemNotStock',
      const ItemCompanion(isStockItem: Value(0)),
    ),
    (
      '22',
      'End of Life yesterday',
      'itemEndOfLife',
      ItemCompanion(endOfLife: Value(day(-1))),
    ),
  ]) {
    movement(n, dt, 'STK-R6, R14', item, item, refusal, spoil: spoil);
  }
  movement(
    '23',
    ep,
    'STK-R39, Q6',
    'negative additional cost',
    'Freight -20 on 1 at 50',
    '',
    costs: [('Freight', -20)],
  );
  movement(
    '24',
    ep,
    'STK-R39, Q6',
    'additional cost that makes the value negative',
    'Freight -80 on 1 at 50',
    '',
    costs: [('Freight', -80)],
  );
  for (final (n, date, d, refusal) in [
    ('26', 'the day before', -1, null),
    ('27', 'the same day', 0, 'stockFrozen'),
    ('28', 'the day after', 1, 'stockFrozen'),
  ]) {
    nt(
      'MOV-$n',
      bva,
      'STK-R37',
      'stock frozen up to $date',
      'a Stock In today',
      refusal,
      () async {
        final db = await seeded();
        final tea = await newItem(db, 'TEA');
        await db.writeSingle(StockSettings.doctype, {
          'stock_frozen_upto': day(d),
        });
        return (
          db,
          () => db.transaction(
            () => move(db, receipt, tea, 1, rate: 50, day: day(0)),
          ),
        );
      },
    );
  }
  nt(
    'MOV-29',
    eg,
    'STK-R35',
    'Stock Out dated before the stock came in',
    'out 11/09, in 11/10',
    'negativeStock',
    () async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      await move(db, receipt, tea, 10, rate: 50);
      return (
        db,
        () => db.transaction(() => move(db, issue, tea, 1, day: '2026-11-09')),
      );
    },
  );
  nt(
    'MOV-30',
    eg,
    'STK-R36',
    'voiding a Stock In whose goods left since',
    'in 10, out 8, void the first',
    'negativeStock',
    () async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      final first = await move(db, receipt, tea, 10, rate: 50);
      await move(db, issue, tea, 8, day: '2026-11-11');
      return (db, () => db.cancelStockEntry(first));
    },
  );

  // ---- TM-BAS: batches and serial numbers ---------------------------------

  Future<AppDatabase> tracked() async {
    final db = await register();
    await db.writeSingle(StockSettings.doctype, {
      'enable_serial_and_batch_no_for_item': true,
      'auto_create_serial_and_batch_bundle_for_outward': false,
    });
    return db;
  }

  /// 2 PHONE in stock: SN-1 and SN-2.
  Future<(AppDatabase, int)> withPhones() async {
    final db = await tracked();
    final phone = await newItem(db, 'PHONE', serial: true);
    await move(
      db,
      receipt,
      phone,
      2,
      rate: 100,
      entries: [
        SbEntry(serialNo: 'SN-1'),
        SbEntry(serialNo: 'SN-2'),
      ],
    );
    return (db, phone);
  }

  for (final (n, tech, basis, item, qty, serials, refusal) in [
    ('01', ep, 'STK-R23', 'serials that match', 1.0, ['SN-1'], null),
    ('02', bva, 'STK-R23', 'one serial too few', 2.0, ['SN-1'], 'serialCount'),
    (
      '03',
      bva,
      'STK-R23',
      'one too many',
      1.0,
      ['SN-1', 'SN-2'],
      'serialCount',
    ),
    (
      '04',
      ep,
      'STK-R27',
      'the same twice',
      2.0,
      ['SN-1', 'SN-1'],
      'duplicateSerial',
    ),
    (
      '05',
      ep,
      'STK-R24',
      'unknown serial',
      1.0,
      ['SN-9'],
      'serialNotAvailable',
    ),
    ('06', ep, 'POS-R21', 'no serial, auto pick off', 1.0, <String>[], ''),
  ]) {
    nt('BAS-$n', tech, basis, item, 'sell $qty: $serials', refusal, () async {
      final (db, phone) = await withPhones();
      final sale = await cart(db, [(phone, qty, 200)]);
      sale.lines.single.entries.addAll([
        for (final s in serials) SbEntry(serialNo: s),
      ]);
      await paid(db, sale);
      return (db, () => db.submitSale(sale));
    });
  }
  nt(
    'BAS-07',
    ep,
    'STK-R25',
    'receiving a serial that is in stock',
    'SN-1 again',
    'serialExists',
    () async {
      final (db, phone) = await withPhones();
      return (
        db,
        () => db.transaction(
          () => move(
            db,
            receipt,
            phone,
            1,
            rate: 100,
            entries: [SbEntry(serialNo: 'SN-1')],
          ),
        ),
      );
    },
  );
  nt(
    'BAS-08',
    ep,
    'STK-R23',
    'a serial that belongs to another item',
    'SN-1 received as LAPTOP',
    '',
    () async {
      final (db, _) = await withPhones();
      final laptop = await newItem(db, 'LAPTOP', serial: true);
      return (
        db,
        () => db.transaction(
          () => move(
            db,
            receipt,
            laptop,
            1,
            rate: 100,
            entries: [SbEntry(serialNo: 'SN-1')],
          ),
        ),
      );
    },
  );

  /// 5 MILK in batch B1, which expires on [expiry].
  Future<(AppDatabase, int)> withMilk([String? expiry]) async {
    final db = await tracked();
    final milk = await newItem(db, 'MILK', batch: true);
    await db.saveBatch(
      BatchesCompanion.insert(
        batchId: 'B1',
        itemId: milk,
        expiryDate: Value(expiry),
      ),
    );
    await move(
      db,
      receipt,
      milk,
      5,
      rate: 10,
      entries: [SbEntry(batchNo: 'B1', qty: 5)],
    );
    return (db, milk);
  }

  for (final (n, tech, basis, item, qty, batch, batchQty, refusal) in [
    (
      '09',
      bva,
      'STK-R21',
      'batch quantity one short',
      3.0,
      'B1',
      2.0,
      'entriesQty',
    ),
    (
      '10',
      bvaDt,
      'STK-R21, R34',
      'DT-1 rule 4: batch quantity equal',
      3.0,
      'B1',
      3.0,
      null,
    ),
    (
      '11',
      bva,
      'STK-R21',
      'batch quantity one over',
      3.0,
      'B1',
      4.0,
      'entriesQty',
    ),
    ('12', ep, 'STK-R19', 'unknown batch', 1.0, 'B9', 1.0, 'batchNotFound'),
    ('18', bva, 'STK-R34', 'one below the batch', 4.0, 'B1', 4.0, null),
    ('19', bva, 'STK-R34', 'all of the batch', 5.0, 'B1', 5.0, null),
    (
      '13',
      bvaDt,
      'STK-R34',
      'DT-1 rule 5: one above the batch',
      6.0,
      'B1',
      6.0,
      'itemUnavailable',
    ),
  ]) {
    nt(
      'BAS-$n',
      tech,
      basis,
      item,
      'sell $qty: $batchQty of $batch',
      refusal,
      () async {
        final (db, milk) = await withMilk();
        final sale = await cart(db, [(milk, qty, 20)]);
        sale.lines.single.entries.add(SbEntry(batchNo: batch, qty: batchQty));
        await paid(db, sale);
        return (db, () => db.submitSale(sale));
      },
    );
  }
  for (final (n, date, d, refusal) in [
    ('14', 'yesterday', -1, 'expiredBatch'),
    ('15', 'today', 0, null),
    ('16', 'tomorrow', 1, null),
  ]) {
    nt(
      'BAS-$n',
      bva,
      'STK-R19, R22',
      'batch expiry $date',
      'sell 1',
      refusal,
      () async {
        final (db, milk) = await withMilk(day(d));
        final sale = await cart(db, [(milk, 1, 20)]);
        sale.lines.single.entries.add(SbEntry(batchNo: 'B1'));
        await paid(db, sale);
        return (db, () => db.submitSale(sale));
      },
    );
  }
  nt(
    'BAS-17',
    eg,
    'STK-R34',
    'a batch item with Allow Negative Stock on',
    'sell 6 of 5',
    '',
    () async {
      final (db, milk) = await withMilk();
      await db.writeSingle(StockSettings.doctype, {
        'allow_negative_stock': true,
      });
      final sale = await cart(db, [(milk, 6, 20)]);
      sale.lines.single.entries.add(SbEntry(batchNo: 'B1', qty: 6));
      await paid(db, sale);
      return (db, () => db.submitSale(sale));
    },
  );

  // ---- TM-CNT: a Stock Count ----------------------------------------------

  /// A count of TEA (10 in stock at 50), saved then posted.
  void count(
    String n,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal, {
    double qty = 8,
    double rate = 50,
    int rows = 1,
    bool batch = false,
    String at = 'Main Store',
  }) => nt('CNT-$n', tech, basis, item, input, refusal, () async {
    final db = await seeded();
    final tea = await newItem(db, 'TEA', batch: batch);
    if (!batch) await move(db, receipt, tea, 10, rate: 50);
    final where = await place(db, at);
    return (
      db,
      () => db.transaction(() async {
        final id = await db.saveStockReconciliation(
          StockReconciliationCompanion.insert(
            purpose: 'Stock Reconciliation',
            postingDatetime: '',
          ),
          [
            for (var i = 0; i < rows; i++)
              ReconciliationLine(
                itemId: tea,
                warehouseId: where,
                qty: qty,
                rate: rate,
              ),
          ],
        );
        await db.submitStockReconciliation(id);
      }),
    );
  });

  for (final (n, tech, qty, refusal) in [
    ('01', bva, -1.0, 'qtyNotPositive'),
    ('02', bva, 0.0, null),
    ('03', bva, 1.0, null),
    ('04', ep, 1.5, 'fraction'),
  ]) {
    count(
      n,
      tech,
      'STK-R42, R3',
      'counted quantity',
      '$qty',
      refusal,
      qty: qty,
    );
  }
  for (final (n, rate, refusal) in [
    ('05', -.01, 'zeroRate'),
    ('06', 0.0, 'zeroRate'),
    ('07', .01, null),
  ]) {
    count(n, bva, 'STK-R42', 'unit cost', '$rate', refusal, rate: rate);
  }
  count(
    '08',
    ep,
    'STK-R42',
    'same item twice',
    '2 rows',
    'duplicateRow',
    rows: 2,
  );
  count(
    '09',
    ep,
    'STK-R42',
    'a batch item',
    'TEA has batches',
    'batchOrSerialItem',
    batch: true,
  );
  count(
    '10',
    ep,
    'STK-R1',
    'a group location',
    'All Locations',
    'groupWarehouse',
    at: 'All Locations',
  );

  // ---- TM-ITM: item rules the form cannot check alone ---------------------

  Future<ItemCompanion> tea(AppDatabase db, String code) async =>
      ItemCompanion.insert(
        itemCode: code,
        itemName: code,
        itemGroupId: await idOf(db, 'item_group', 'Products'),
        stockUomId: await idOf(db, 'uom', 'Nos'),
      );

  nt(
    'ITM-01',
    ep,
    'STK-R4',
    'an Item Code in use',
    'TEA again',
    'duplicateName',
    () async {
      final db = await seeded();
      await newItem(db, 'TEA');
      final row = await tea(db, 'TEA');
      return (db, () => db.saveItem(row, noTables));
    },
  );
  for (final (n, item, change) in [
    ('02', 'Maintain Stock', const ItemCompanion(isStockItem: Value(0))),
    ('03', 'Has Batch', const ItemCompanion(hasBatchNo: Value(1))),
    ('04', 'Has Serial Number', const ItemCompanion(hasSerialNo: Value(1))),
    (
      '05',
      'Costing Method',
      const ItemCompanion(valuationMethod: Value('Moving Average')),
    ),
  ]) {
    nt(
      'ITM-$n',
      ep,
      'STK-R7',
      'change $item after stock moved',
      item,
      'frozenField',
      () async {
        final db = await seeded();
        final id = await newItem(db, 'TEA');
        await move(db, receipt, id, 1, rate: 50);
        return (
          db,
          () => db.saveItem(change.copyWith(id: Value(id)), noTables),
        );
      },
    );
  }
  nt(
    'ITM-06',
    ep,
    'STK-R7',
    'change Default Unit after stock moved',
    'Nos to Kg',
    'frozenField',
    () async {
      final db = await seeded();
      final id = await newItem(db, 'TEA');
      await move(db, receipt, id, 1, rate: 50);
      final kg = await idOf(db, 'uom', 'Kg');
      return (
        db,
        () => db.saveItem(
          ItemCompanion(id: Value(id), stockUomId: Value(kg)),
          noTables,
        ),
      );
    },
  );
  nt(
    'ITM-07',
    ep,
    'STK-R14',
    'make a stocked item a template',
    'Has Variants on',
    'hasVariantsLocked',
    () async {
      final db = await seeded();
      final id = await newItem(db, 'TEA');
      await move(db, receipt, id, 1, rate: 50);
      return (
        db,
        () => db.saveItem(
          ItemCompanion(id: Value(id), hasVariants: const Value(1)),
          noTables,
        ),
      );
    },
  );
  ItemTables withCode(String code, [String? type]) => (
    barcodes: [
      ItemBarcodeCompanion.insert(
        itemId: 0,
        barcode: code,
        barcodeType: Value(type),
      ),
    ],
    uoms: [],
    reorder: [],
    taxes: [],
    attributes: [],
  );
  nt(
    'ITM-08',
    ep,
    'STK-R8',
    "another item's barcode",
    '4800 of TEA',
    'barcodeTaken',
    () async {
      final db = await seeded();
      await db.saveItem(await tea(db, 'TEA'), withCode('4800'));
      final row = await tea(db, 'SOAP');
      return (db, () => db.saveItem(row, withCode('4800')));
    },
  );
  nt(
    'ITM-09',
    ep,
    'STK-R8',
    'an EAN with a wrong check digit',
    '4006381333932',
    'badBarcode',
    () async {
      final db = await seeded();
      final row = await tea(db, 'TEA');
      return (db, () => db.saveItem(row, withCode('4006381333932', 'EAN')));
    },
  );
  nt(
    'ITM-10',
    ep,
    '00-overview 6.2',
    'delete an item that was sold',
    'TEA',
    'referenced',
    () async {
      final db = await register();
      final id = await newItem(db, 'TEA');
      await move(db, receipt, id, 2, rate: 50);
      await sell(db, id, 1, 80);
      return (db, () => db.deleteMaster(db.item, id));
    },
  );

  // ---- TM-PRI: an item price ----------------------------------------------

  /// A price for TEA, which already has one valid 2026-12-10 to 2026-12-20.
  void price(
    String n,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal, {
    double rate = 10,
    String? from = '2027-01-01',
    String? upto,
    bool template = false,
    bool unit = false,
  }) => nt('PRI-$n', tech, basis, item, input, refusal, () async {
    final db = await seeded();
    final id = await newItem(db, 'TEA');
    final list = await idOf(db, 'price_list', 'Standard Prices');
    await db.saveItemPrice(
      ItemPriceCompanion.insert(
        itemId: id,
        priceListId: list,
        priceListRate: 10,
        validFrom: const Value('2026-12-10'),
        validUpto: const Value('2026-12-20'),
      ),
    );
    if (template) {
      await editItem(db, id, const ItemCompanion(hasVariants: Value(1)));
    }
    final nos = await idOf(db, 'uom', 'Nos');
    return (
      db,
      () => db.saveItemPrice(
        ItemPriceCompanion.insert(
          itemId: id,
          priceListId: list,
          priceListRate: rate,
          uomId: Value(unit ? nos : null),
          validFrom: Value(from),
          validUpto: Value(upto),
        ),
      ),
    );
  });

  price(
    '01',
    bva,
    'STK-R10',
    'starts on the last day of the other',
    'from 12/20/2026',
    'overlappingPrice',
    from: '2026-12-20',
  );
  price(
    '02',
    bva,
    'STK-R10',
    'starts the day after the other',
    'from 12/21/2026',
    null,
    from: '2026-12-21',
  );
  price(
    '03',
    bva,
    'STK-R10',
    'starts two days after the other',
    'from 12/22/2026',
    null,
    from: '2026-12-22',
  );
  price(
    '04',
    ep,
    'STK-R10',
    'open-ended over the other',
    'no dates',
    'overlappingPrice',
    from: null,
  );
  price(
    '05',
    ep,
    'STK-R10',
    'same dates, stock unit named',
    'Nos, no dates',
    'overlappingPrice',
    from: null,
    unit: true,
  );
  price(
    '06',
    ep,
    'STK-R14',
    'a price on a template',
    'TEA has variants',
    'template',
    template: true,
  );

  // ---- TM-TAX: rows of a Tax Profile --------------------------------------

  for (final (n, basis, item, rows, problem) in [
    (
      '01',
      'SET-R9',
      'one row on the subtotal',
      const [TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: 12)],
      null,
    ),
    (
      '02',
      'SET-R9',
      'no tax chosen',
      const [TaxRow(chargeType: ChargeType.onNetTotal, rate: 12)],
      TaxRowProblem.missingTax,
    ),
    (
      '03',
      'SET-R9',
      'first row refers to a previous row',
      const [
        TaxRow(chargeType: ChargeType.onPreviousRowAmount, taxId: 1, rowId: 1),
      ],
      TaxRowProblem.previousRowInFirstRow,
    ),
    (
      '04',
      'SET-R9',
      'no reference row',
      const [
        TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: 12),
        TaxRow(chargeType: ChargeType.onPreviousRowTotal, taxId: 1, rate: 2),
      ],
      TaxRowProblem.missingReferenceRow,
    ),
    (
      '05',
      'SET-R9',
      'reference row 0',
      const [
        TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: 12),
        TaxRow(
          chargeType: ChargeType.onPreviousRowTotal,
          taxId: 1,
          rate: 2,
          rowId: 0,
        ),
      ],
      TaxRowProblem.referenceRowNotEarlier,
    ),
    (
      '06',
      'SET-R9',
      'refers to itself',
      const [
        TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: 12),
        TaxRow(
          chargeType: ChargeType.onPreviousRowTotal,
          taxId: 1,
          rate: 2,
          rowId: 2,
        ),
      ],
      TaxRowProblem.referenceRowNotEarlier,
    ),
    (
      '07',
      'SET-R9',
      'a fixed amount included in the price',
      const [
        TaxRow(
          chargeType: ChargeType.actual,
          taxId: 1,
          taxAmount: 25,
          included: true,
        ),
      ],
      TaxRowProblem.actualIncluded,
    ),
    (
      '08',
      'SET-R9',
      'included, its reference row not',
      const [
        TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: 12),
        TaxRow(
          chargeType: ChargeType.onPreviousRowTotal,
          taxId: 1,
          rate: 2,
          rowId: 1,
          included: true,
        ),
      ],
      TaxRowProblem.includedReferenceNotIncluded,
    ),
  ]) {
    test(
      caseName(
        'TAX-$n',
        dt,
        problem == null ? 'V' : 'I',
        'H',
        basis,
        item,
        '${rows.length} row(s)',
        problem == null ? 'accepted' : 'refused (${problem.name})',
      ),
      () => expect([for (final (_, p) in validateTaxRows(rows)) p], [?problem]),
    );
  }

  for (final (n, rate, ok) in [
    ('09', -.01, false),
    ('10', 0.0, true),
    ('11', .01, true),
  ]) {
    final id = 'TAX-$n';
    test(
      caseName(
        id,
        bva,
        ok ? 'V' : 'I',
        'H',
        ok ? 'SET-R9' : 'SET-R9 silent, Q6',
        'tax rate',
        '$rate%',
        ok ? 'accepted' : 'refused',
      ),
      () => expect(
        validateTaxRows([
          TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: rate),
        ]),
        ok ? isEmpty : isNotEmpty,
      ),
      skip: runKnown ? null : known[id],
    );
  }

  // ---- TM-MAS: master records ---------------------------------------------

  void master(
    String n,
    String basis,
    String item,
    String input,
    String? refusal,
    Arrange arrange,
  ) => nt('MAS-$n', ep, basis, item, input, refusal, arrange, risk: 'N');

  for (final (n, what, save)
      in <(String, String, Future<void> Function(AppDatabase))>[
        ('01', 'unit', (db) => db.saveUom(UomCompanion.insert(name: 'Nos'))),
        (
          '02',
          'category',
          (db) => db.saveItemGroup(ItemGroupCompanion.insert(name: 'Products')),
        ),
        (
          '03',
          'location',
          (db) =>
              db.saveWarehouse(WarehouseCompanion.insert(name: 'Main Store')),
        ),
        (
          '04',
          'price list',
          (db) => db.savePriceList(
            PriceListCompanion.insert(name: 'Standard Prices'),
          ),
        ),
        (
          '05',
          'payment method',
          (db) =>
              db.saveModeOfPayment(ModeOfPaymentCompanion.insert(name: 'Cash')),
        ),
      ]) {
    master(
      n,
      '00-overview 6.2',
      'a $what name in use',
      what,
      'duplicateName',
      () async {
        final db = await seeded();
        return (db, () => save(db));
      },
    );
  }
  for (final (n, what, table, name) in [
    ('06', 'unit', 'uom', 'Nos'),
    ('07', 'category', 'item_group', 'Products'),
    ('08', 'payment method', 'mode_of_payment', 'Cash'),
  ]) {
    master(
      n,
      'STK-R2, SET-R8',
      'delete a $what in use',
      name,
      'referenced',
      () async {
        final db = await register();
        await newItem(db, 'TEA');
        final id = await idOf(db, table, name);
        final t = db.allTables.firstWhere((t) => t.actualTableName == table);
        return (db, () => db.deleteMaster(t, id));
      },
    );
  }
  master(
    '09',
    'STK-R2',
    'delete a category with sub-categories',
    'All Categories',
    'referenced',
    () async {
      final db = await seeded();
      final id = await idOf(db, 'item_group', 'All Categories');
      return (db, () => db.deleteMaster(db.itemGroup, id));
    },
  );
  for (final (n, item, disabled, isGroup) in [
    ('10', 'disable', 1, 0),
    ('11', 'make a group of', 0, 1),
  ]) {
    master(
      n,
      'STK-R1',
      '$item the default location',
      'Main Store',
      'defaultWarehouse',
      () async {
        final db = await seeded();
        final row = await (db.select(
          db.warehouse,
        )..where((w) => w.name.equals('Main Store'))).getSingle();
        return (
          db,
          () => db.saveWarehouse(
            row
                .toCompanion(false)
                .copyWith(disabled: Value(disabled), isGroup: Value(isGroup)),
          ),
        );
      },
    );
  }
  master(
    '12',
    'STK-R1',
    'delete the default location',
    'Main Store',
    'defaultWarehouse',
    () async {
      final db = await seeded();
      final id = await place(db);
      return (db, () => db.deleteWarehouse(id));
    },
  );
  master(
    '13',
    'STK-R1',
    'make a group of a location with stock',
    'Back Room',
    'warehouseHasLedger',
    () async {
      final db = await seeded();
      final back = await newPlace(db, 'Back Room');
      await move(db, receipt, await newItem(db, 'TEA'), 1, rate: 5, to: back);
      final row = await (db.select(
        db.warehouse,
      )..where((w) => w.id.equals(back))).getSingle();
      return (
        db,
        () => db.saveWarehouse(
          row.toCompanion(false).copyWith(isGroup: const Value(1)),
        ),
      );
    },
  );
  master(
    '16',
    'SET-R13',
    'disable the default price list',
    'Standard Prices',
    'defaultPriceList',
    () async {
      final db = await seeded();
      final id = await idOf(db, 'price_list', 'Standard Prices');
      return (
        db,
        () => db.savePriceList(
          PriceListCompanion(
            id: Value(id),
            name: const Value('Standard Prices'),
            enabled: const Value(0),
          ),
        ),
      );
    },
  );
  for (final (n, tech, current, refusal) in [
    ('17', bva, 1, 'seriesBelowUsed'),
    ('18', bva, 2, null),
  ]) {
    nt(
      'MAS-$n',
      tech,
      'SET-R7',
      'next number against 2 used',
      'set to $current',
      refusal,
      () async {
        final db = await seeded();
        final id = await newItem(db, 'TEA');
        await move(db, receipt, id, 1, rate: 5);
        await move(db, receipt, id, 1, rate: 5);
        return (db, () => db.updateSeries('MAT-STE-2026-', current));
      },
      risk: 'N',
    );
  }
}
