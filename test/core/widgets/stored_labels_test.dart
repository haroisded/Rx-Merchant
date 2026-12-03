import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/widgets/status_chip.dart';
import 'package:rx_merchant/core/widgets/stored_labels.dart';
import 'package:rx_merchant/l10n/app_localizations_en.dart';

void main() {
  test('stored values show in plain words; unknown ones as stored (Q18)', () {
    final l = AppLocalizationsEn();
    expect(statusLabel(l, 'Submitted'), 'Posted');
    expect(statusLabel(l, 'Cancelled'), 'Voided');
    expect(statusLabel(l, 'Credit Note Issued'), 'Refunded');
    expect(docTypeLabel(l, 'Stock Entry'), 'Stock Movement');
    expect(docTypeLabel(l, 'POS Closing Entry'), 'Close Register');
    expect(costingMethodLabel(l, 'FIFO'), 'FIFO (Oldest First)');
    expect(discountOnLabel(l, 'Net Total'), 'Subtotal');
    expect(paymentTypeLabel(l, 'Wallet'), 'Wallet');
  });
}
