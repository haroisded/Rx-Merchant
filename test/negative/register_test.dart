import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/features/invoices/data/returns_db.dart';
import 'package:rx_merchant/features/pos/data/pos_closing_db.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/pos/logic/sale.dart';
import 'package:rx_merchant/features/stock/data/stock_entry_db.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';

import '../features/invoices/data/invoices_db_test.dart' show giveBack, sell;
import '../features/pos/data/pos_db_test.dart'
    show cart, invoice, paid, receipt, register;
import '../features/setup/data/setup_db_test.dart' show seeded;
import '../features/stock/data/stock_db_test.dart' show idOf, move, newItem;
import 'support.dart';

// Models TM-QTY, TM-ADD, TM-PAY, TM-SUB, TM-REF, TM-VOI and TM-SES
// (02-test-models.md): what Complete Order, Refund, Void, Open and Close
// Register refuse. One invalid value per case (29119-4, 5.1).

/// An open register with TEA: 10 in stock at a cost of 50.
Future<(AppDatabase, int)> withTea() async {
  final db = await register();
  final tea = await newItem(db, 'TEA');
  await move(db, receipt, tea, 10, rate: 50);
  return (db, tea);
}

void main() {
  void nt(
    String id,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal,
    Arrange arrange,
  ) => ruleCase(id, tech, 'H', basis, item, input, refusal, arrange);

  Future<int> cash(AppDatabase db) => idOf(db, 'mode_of_payment', 'Cash');

  // ---- TM-QTY: the quantity of a sale line --------------------------------

  for (final (n, tech, basis, item, unit, qty, refusal) in [
    ('01', bva, 'POS-R5', 'whole unit: 1', 'Nos', 1.0, null),
    ('02', bva, 'POS-R5', 'whole unit: 2', 'Nos', 2.0, null),
    ('03', bva, 'POS-R16.2', 'whole unit: 0', 'Nos', 0.0, 'qtyNotPositive'),
    ('04', ep, 'POS-R16.2', 'negative', 'Nos', -1.0, 'qtyNotPositive'),
    ('05', ep, 'STK-R3', 'fraction, whole unit', 'Nos', 1.5, 'fraction'),
    ('06', bva, 'STK-R3', 'just above a whole', 'Nos', 1.001, 'fraction'),
    ('14', bva, 'STK-R3', 'just below a whole', 'Nos', .999, 'fraction'),
    ('07', bva, 'POS-R16.7', 'one below the stock', 'Nos', 9.0, null),
    ('08', bva, 'POS-R16.7', 'all of the stock', 'Nos', 10.0, null),
    ('09', bva, 'POS-R16.7', 'one above stock', 'Nos', 11.0, 'itemUnavailable'),
    ('10', ep, 'POS-R5', 'fraction, divisible unit', 'Kg', 1.5, null),
    ('11', bva, 'POS-R5', 'divisible unit: smallest', 'Kg', .001, null),
    ('12', bva, 'POS-R5', 'divisible unit: next', 'Kg', .002, null),
    ('13', bva, 'Q6', 'divisible unit: rounds to 0.000', 'Kg', .0004, ''),
  ]) {
    nt('QTY-$n', tech, basis, item, '$qty $unit of 10', refusal, () async {
      final db = await register();
      final id = await newItem(db, 'TEA');
      final uom = await idOf(db, 'uom', unit);
      await editItem(db, id, ItemCompanion(stockUomId: Value(uom)));
      final entry = await db.saveStockEntry(
        StockEntryCompanion.insert(purpose: receipt.value, postingDatetime: ''),
        [
          EntryLine(
            itemId: id,
            tWarehouseId: await idOf(db, 'warehouse', 'Main Store'),
            qty: 10,
            uomId: uom,
            basicRate: 50,
          ),
        ],
        const [],
        posting: '2026-11-10 10:00:00',
      );
      await db.submitStockEntry(entry);
      final sale = await paid(db, await cart(db, [(id, qty, 80)]));
      return (db, () => db.submitSale(sale));
    });
  }

  // ---- TM-ADD: Additional Discount on a total of 1,000.00 -----------------

  for (final (n, tech, item, pct, amount, refusal) in [
    ('01', bva, 'percent 0', 0.0, 0.0, null),
    ('02', bva, 'percent 0.01', .01, 0.0, null),
    ('03', bva, 'percent -0.01', -.01, 0.0, ''),
    ('04', ep, 'negative percent', -10.0, 0.0, ''),
    ('05', bva, 'percent 99.99', 99.99, 0.0, null),
    ('06', bva, 'percent 100', 100.0, 0.0, null),
    ('07', bva, 'percent 100.01', 100.01, 0.0, ''),
    ('08', ep, 'percent above 100', 150.0, 0.0, ''),
    ('09', bva, 'amount 0.01', 0.0, .01, null),
    ('10', bva, 'amount -0.01', 0.0, -.01, ''),
    ('11', ep, 'negative amount', 0.0, -50.0, ''),
    ('12', bva, 'amount a centavo below the total', 0.0, 999.99, null),
    ('13', bva, 'amount equal to the total', 0.0, 1000.0, null),
    ('14', bva, 'amount a centavo above the total', 0.0, 1000.01, ''),
    ('15', ep, 'amount above the total', 0.0, 1500.0, ''),
  ]) {
    nt(
      'ADD-$n',
      tech,
      refusal == null ? 'POS-R13' : 'POS-R13 silent, Q6',
      item,
      pct != 0 ? '$pct% of 1,000.00' : '$amount off 1,000.00',
      refusal,
      () async {
        final (db, tea) = await withTea();
        final sale = await cart(db, [(tea, 1, 1000)]);
        sale
          ..additionalDiscountPercentage = pct
          ..discountAmount = amount;
        await paid(db, sale);
        return (db, () => db.submitSale(sale));
      },
    );
  }

  // ---- TM-PAY: payments for an amount to pay of 754.90 --------------------

  for (final (n, tech, item, cash, card, refusal) in [
    ('01', bva, 'cash a centavo short', 754.89, 0.0, 'paymentShort'),
    ('02', bva, 'cash exact', 754.90, 0.0, null),
    ('03', bva, 'cash a centavo over', 754.91, 0.0, null),
    ('04', bva, 'card a centavo short', 0.0, 754.89, 'paymentShort'),
    ('05', bva, 'card exact', 0.0, 754.90, null),
    ('06', bva, 'card a centavo over', 0.0, 754.91, 'nonCashOverpaid'),
    ('07', dt, 'DT-2 rule 1: card above due', 0.0, 800.0, 'nonCashOverpaid'),
    ('08', dt, 'DT-2 rule 2: both short', 300.0, 400.0, 'paymentShort'),
    ('09', dt, 'DT-2 rule 3: cash too', 754.90, 754.90, 'nonCashOverpaid'),
    ('10', dt, 'DT-2 rule 4: card, cash, change', 300.0, 500.0, null),
    ('11', ep, 'no payment', 0.0, 0.0, 'paymentShort'),
  ]) {
    nt(
      'PAY-$n',
      tech,
      'POS-R15',
      item,
      'cash $cash, card $card',
      refusal,
      () async {
        final (db, tea) = await withTea();
        final sale = await cart(
          db,
          [(tea, 1, 754.90)],
          pay: {'Cash': cash, 'Credit Card': card},
        );
        return (db, () => db.submitSale(sale));
      },
    );
  }
  nt(
    'PAY-12',
    eg,
    'SET-R8',
    'payment method disabled after it was entered',
    'card 80, then Credit Card disabled',
    '',
    () async {
      final (db, tea) = await withTea();
      final sale = await cart(db, [(tea, 1, 80)], pay: {'Credit Card': 80});
      await (db.update(db.modeOfPayment)
            ..where((m) => m.name.equals('Credit Card')))
          .write(const ModeOfPaymentCompanion(enabled: Value(0)));
      return (db, () => db.submitSale(sale));
    },
  );
  nt(
    'PAY-13',
    eg,
    'sys-doc 6.6',
    'cash at the number limit',
    'cash 1,000,000,000,000 for 80.00',
    '',
    () async {
      final (db, tea) = await withTea();
      final sale = await cart(db, [(tea, 1, 80)], pay: {'Cash': 1e12});
      return (db, () => db.submitSale(sale));
    },
  );

  // ---- TM-SUB: POS-R16 as a decision table, one false condition a rule ----

  /// A sale of 2 TEA at 80, paid, that meets every condition until [spoil].
  void submit(
    String n,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal, [
    ItemCompanion? spoil,
    double discount = 0,
  ]) => nt('SUB-$n', tech, basis, item, input, refusal, () async {
    final (db, tea) = await withTea();
    final sale = await paid(db, await cart(db, [(tea, 2, 80)]));
    if (spoil != null) await editItem(db, tea, spoil);
    sale.lines.single.discountPercentage = discount;
    return (db, () => db.submitSale(sale));
  });

  submit('01', dt, 'POS-R16', 'rule 1: all conditions true', '2 x 80', null);
  nt(
    'SUB-02',
    dt,
    'POS-R16.1',
    'rule 2: no open register',
    '2 x 80',
    'noOpenSession',
    () async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      await move(db, receipt, tea, 10, rate: 50);
      final sale = await paid(db, await cart(db, [(tea, 2, 80)]));
      return (db, () => db.submitSale(sale));
    },
  );
  nt(
    'SUB-03',
    dt,
    'POS-R16.2',
    'rule 3: no lines',
    'empty cart',
    'emptyCart',
    () async {
      final (db, _) = await withTea();
      final sale = await db.newSale();
      return (db, () => db.submitSale(sale));
    },
  );
  submit(
    '04',
    dt,
    'POS-R16.3',
    'rule 4: item disabled meanwhile',
    'TEA disabled',
    'itemDisabled',
    const ItemCompanion(disabled: Value(1)),
  );
  submit(
    '05',
    dt,
    'POS-R16.3',
    'rule 5: not a sales item',
    'TEA not for sale',
    'notSalesItem',
    const ItemCompanion(isSalesItem: Value(0)),
  );
  submit(
    '06',
    dt,
    'POS-R16.3',
    'rule 6: a template',
    'TEA has variants',
    'itemTemplate',
    const ItemCompanion(hasVariants: Value(1)),
  );
  for (final (n, date, d, refusal) in [
    ('07', 'yesterday', -1, 'itemEndOfLife'),
    ('08', 'today', 0, null),
    ('09', 'tomorrow', 1, null),
  ]) {
    submit(
      n,
      refusal == null ? bva : bvaDt,
      'POS-R16.3, STK-R6',
      'rule 7: End of Life $date',
      'End of Life $date',
      refusal,
      ItemCompanion(endOfLife: Value(day(d))),
    );
  }
  for (final (n, pct, refusal) in [
    ('10', 9.99, null),
    ('11', 10.0, null),
    ('12', 10.01, 'discountAboveMax'),
  ]) {
    submit(
      n,
      refusal == null ? bva : bvaDt,
      'POS-R16.5',
      'rule 8: item discount with Max Discount 10',
      '$pct%',
      refusal,
      const ItemCompanion(maxDiscount: Value(10)),
      pct,
    );
  }
  for (final (n, rate, refusal) in [
    ('13', 49.99, 'belowValuationRate'),
    ('14', 50.0, null),
    ('15', 50.01, null),
  ]) {
    nt(
      'SUB-$n',
      refusal == null ? bva : bvaDt,
      'POS-R16.6',
      'rule 9: price against a cost of 50, check on',
      'price $rate',
      refusal,
      () async {
        final (db, tea) = await withTea();
        await db.writeSingle(SellingSettings.doctype, {
          'validate_selling_price': true,
        });
        final sale = await paid(db, await cart(db, [(tea, 1, rate)]));
        return (db, () => db.submitSale(sale));
      },
    );
  }
  nt(
    'SUB-16',
    dt,
    'POS-R16.7',
    'rule 10: two lines together above the stock',
    '6 + 5 of 10',
    'itemUnavailable',
    () async {
      final (db, tea) = await withTea();
      final sale = await paid(db, await cart(db, [(tea, 6, 80), (tea, 5, 90)]));
      return (db, () => db.submitSale(sale));
    },
  );
  nt(
    'SUB-17',
    dt,
    'POS-R16',
    'two conditions false: both reported',
    'TEA disabled and unpaid',
    'itemDisabled, paymentShort',
    () async {
      final (db, tea) = await withTea();
      final sale = await cart(db, [(tea, 2, 80)]);
      await editItem(db, tea, const ItemCompanion(disabled: Value(1)));
      return (db, () => db.submitSale(sale));
    },
  );
  nt(
    'SUB-18',
    eg,
    'sys-doc 6.6, Q6',
    'a total beyond the number limit',
    '999,999,999 x 999,999,999',
    '',
    () async {
      final db = await register();
      final fee = await newItem(db, 'FEE');
      await editItem(db, fee, const ItemCompanion(isStockItem: Value(0)));
      final sale = await paid(
        db,
        await cart(db, [(fee, 999999999, 999999999)]),
      );
      return (db, () => db.submitSale(sale));
    },
  );

  // ---- TM-REF: a refund of a sale of 7 TEA at 80 (560.00) -----------------

  void refund(
    String n,
    String tech,
    String basis,
    String item,
    String input,
    String? refusal, {
    List<double>? qty,
    Future<void> Function(AppDatabase db, int sale, Sale ret)? spoil,
  }) => nt('REF-$n', tech, basis, item, input, refusal, () async {
    final (db, tea) = await withTea();
    final sale = await sell(db, tea, 7, 80);
    final ret = await giveBack(db, sale, qty);
    await spoil?.call(db, sale, ret);
    return (db, () => db.submitReturn(ret));
  });

  for (final (n, tech, item, qty, refusal) in [
    ('01', bva, 'one below what was sold', 6.0, null),
    ('17', bva, 'quantity 1', 1.0, null),
    ('18', bva, 'quantity 2', 2.0, null),
    ('02', bvaDt, 'DT-5 rule 4: all that was sold', 7.0, null),
    ('03', bvaDt, 'DT-5 rule 5: one above', 8.0, 'returnTooMuch'),
  ]) {
    refund(n, tech, 'INV-R6', item, '$qty of 7', refusal, qty: [qty]);
  }
  for (final (n, tech, item, qty) in [
    ('04', bva, 'quantity 0', 0.0),
    ('05', ep, 'a positive quantity', 1.0),
  ]) {
    refund(
      n,
      tech,
      'INV-R6',
      item,
      '$qty',
      'returnTooMuch',
      spoil: (_, _, ret) async => ret.lines.single.qty = qty,
    );
  }
  refund(
    '07',
    dt,
    'INV-R8',
    'no lines',
    'every line removed',
    'nothingToReturn',
    spoil: (_, _, ret) async {
      ret.lines.clear();
      ret.payments.clear();
    },
  );
  refund(
    '08',
    dt,
    'INV-R6',
    'a line that was not on the sale',
    'line of another sale',
    'returnTooMuch',
    spoil: (_, _, ret) async => ret.lines.single.againstLineId = 999,
  );
  for (final (n, rate) in [('09', 80.01), ('10', 79.99)]) {
    refund(
      n,
      bva,
      'INV-R6',
      'rate a centavo off, goods coming back',
      '$rate for 80.00',
      'returnRate',
      spoil: (_, _, ret) async => ret.lines.single.rate = rate,
    );
  }
  for (final (n, amount) in [('11', 559.99), ('12', 560.01)]) {
    refund(
      n,
      bva,
      'INV-R7',
      'refund a centavo off',
      '$amount of 560.00',
      'refundNotEqual',
      spoil: (db, _, ret) async => ret.payments[await cash(db)] = -amount,
    );
  }
  refund(
    '13',
    ep,
    'SET-R8, INV-R7',
    'refund in a disabled payment method',
    'Cash disabled',
    'modeDisabled',
    spoil: (db, _, _) =>
        (db.update(db.modeOfPayment)..where((m) => m.name.equals('Cash')))
            .write(const ModeOfPaymentCompanion(enabled: Value(0))),
  );
  refund(
    '14',
    dt,
    'INV-R5, DT-5 rule 6',
    'register closed',
    'refund after closing',
    'noOpenSession',
    spoil: (db, _, _) async => db.submitClosing({await cash(db): 1060}),
  );
  refund(
    '15',
    dt,
    'INV-R8',
    'the sale was voided meanwhile',
    'sale voided',
    'returnOriginal',
    spoil: (db, sale, _) => db.cancelInvoice(sale),
  );
  refund(
    '16',
    eg,
    'INV-R6',
    'the same refund posted twice',
    '7 of 7, again',
    'returnTooMuch',
    spoil: (db, sale, _) async => db.submitReturn(await giveBack(db, sale)),
  );

  refund(
    '06',
    ep,
    'INV-R7, Q6',
    'a negative amount in one payment method',
    'cash 660, card -100 of 560.00',
    '',
    spoil: (db, _, ret) async {
      ret.payments[await cash(db)] = -660;
      ret.payments[await idOf(db, 'mode_of_payment', 'Credit Card')] = 100;
    },
  );

  // ---- TM-VOI: DT-5, and what else stops a void ---------------------------

  nt(
    'VOI-01',
    dt,
    'INV-R10, DT-5 rule 1',
    'register open, no refund',
    'void the sale',
    null,
    () async {
      final (db, tea) = await withTea();
      final sale = await sell(db, tea, 2, 80);
      return (db, () => db.cancelInvoice(sale));
    },
  );
  nt(
    'VOI-02',
    dt,
    'INV-R10, DT-5 rule 2',
    'a refund exists',
    'void the sale',
    'cancelHasReturns',
    () async {
      final (db, tea) = await withTea();
      final sale = await sell(db, tea, 2, 80);
      await db.submitReturn(await giveBack(db, sale, [1]));
      return (db, () => db.cancelInvoice(sale));
    },
  );
  nt(
    'VOI-03',
    dt,
    'INV-R10, DT-5 rule 3',
    'register closed',
    'void the sale',
    'cancelSessionClosed',
    () async {
      final (db, tea) = await withTea();
      final sale = await sell(db, tea, 2, 80);
      await db.submitClosing({await cash(db): 660});
      return (db, () => db.cancelInvoice(sale));
    },
  );
  nt(
    'VOI-04',
    dt,
    'INV-R11',
    'the refunded goods were sold again',
    'void the refund',
    'negativeStock',
    () async {
      final (db, tea) = await withTea();
      final sale = await sell(db, tea, 10, 80);
      final name = await db.submitReturn(await giveBack(db, sale, [2]));
      await sell(db, tea, 2, 80);
      final ret = (await invoice(db, name)).id;
      return (db, () => db.cancelInvoice(ret));
    },
  );
  for (final (n, date, d, refusal) in [
    ('05', 'the day before the sale', -1, null),
    ('06', 'the day of the sale', 0, 'stockFrozen'),
    ('07', 'the day after the sale', 1, 'stockFrozen'),
  ]) {
    nt(
      'VOI-$n',
      bva,
      'STK-R37',
      'stock frozen up to $date',
      'void the sale',
      refusal,
      () async {
        final (db, tea) = await withTea();
        final sale = await sell(db, tea, 2, 80);
        await db.writeSingle(StockSettings.doctype, {
          'stock_frozen_upto': day(d),
        });
        return (db, () => db.cancelInvoice(sale));
      },
    );
  }

  // ---- TM-SES: starting cash and counted cash -----------------------------

  for (final (n, tech, amount, refusal) in [
    ('01', bva, -.01, 'negativeOpeningAmount'),
    ('02', bva, 0.0, null),
    ('03', bva, .01, null),
    ('04', ep, -50.0, 'negativeOpeningAmount'),
  ]) {
    nt(
      'SES-$n',
      tech,
      'POS-R2',
      'starting cash',
      'Cash $amount',
      refusal,
      () async {
        final db = await seeded();
        final mode = await cash(db);
        return (db, () => db.openSessionWith({mode: amount}));
      },
    );
  }
  for (final (n, tech, amount, refusal) in [
    ('05', bva, -.01, ''),
    ('06', bva, 0.0, null),
    ('07', bva, .01, null),
    ('08', ep, -500.0, ''),
  ]) {
    nt(
      'SES-$n',
      tech,
      refusal == null ? 'POS-R20' : 'POS-R20 silent, Q6',
      'counted cash',
      'Cash $amount',
      refusal,
      () async {
        final (db, _) = await withTea();
        final mode = await cash(db);
        return (db, () => db.submitClosing({mode: amount}));
      },
    );
  }
}
