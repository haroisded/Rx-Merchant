import '../../l10n/app_localizations.dart';

// Stored option values are ERPNext's English names and never change (Q18);
// these show them in the app's words, like `statusLabel` in status_chip.dart.
// A value outside a map shows as stored.

/// A Payment Method's Type (`mode_of_payment.type`).
String paymentTypeLabel(AppLocalizations l, String v) => switch (v) {
  'Cash' => l.paymentTypeCash,
  'Bank' => l.paymentTypeBank,
  'General' => l.paymentTypeGeneral,
  'Phone' => l.paymentTypePhone,
  _ => v,
};

/// An item's or Stock Settings' valuation method.
String costingMethodLabel(AppLocalizations l, String v) => switch (v) {
  'FIFO' => l.costingFifo,
  'Moving Average' => l.costingMovingAverage,
  _ => v,
};

/// Stock Settings' Pick Serial / Batch Based On.
String pickBasisLabel(AppLocalizations l, String v) => switch (v) {
  'FIFO' => l.pickFifo,
  'LIFO' => l.pickLifo,
  'Expiry' => l.pickExpiry,
  _ => v,
};

/// System Settings' Rounding Method.
String roundingLabel(AppLocalizations l, String v) => switch (v) {
  "Banker's Rounding" => l.roundingBankers,
  'Commercial Rounding' => l.roundingCommercial,
  _ => v,
};

/// Register Settings' Apply Discount On.
String discountOnLabel(AppLocalizations l, String v) => switch (v) {
  'Grand Total' => l.grandTotal,
  'Net Total' => l.netTotal,
  _ => v,
};

/// A print format's name.
String printFormatLabel(AppLocalizations l, String v) => switch (v) {
  'POS Receipt' => l.formatPosReceipt,
  'Standard' => l.formatStandard,
  _ => v,
};

/// A document type: Document Numbering's list and the stock history's
/// voucher type.
String docTypeLabel(AppLocalizations l, String v) => switch (v) {
  'Sales Invoice' => l.salesInvoice,
  'Sales Invoice Return' => l.returnCreditNote,
  'Stock Entry' => l.stockEntry,
  'Stock Reconciliation' => l.stockReconciliation,
  'POS Opening Entry' => l.posOpeningEntry,
  'POS Closing Entry' => l.posClosingEntry,
  'Item' => l.item,
  _ => v,
};
