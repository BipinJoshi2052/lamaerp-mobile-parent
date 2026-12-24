double _money(Object? v) => (v as num?)?.toDouble() ?? 0;

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

String _symbol(Object? v) {
  final s = (v as String?)?.trim() ?? '';
  return s.isEmpty ? 'Rs.' : s;
}

class FeeInvoiceItem {
  final String description;
  final int quantity;
  final double amount, balance;

  FeeInvoiceItem.fromJson(Map json)
      : description = json['description'] as String? ?? '',
        quantity = json['qty'] as int? ?? 1,
        amount = _money(json['amount']),
        balance = _money(json['balance']);
}

/// One row of GET /api/fees/fee-invoices (FeeInvoiceListItemDto).
class FeeInvoice {
  final String id; // the record's id, for API calls
  final String number; // what's printed on the bill; the API calls this one "id"
  final String status; // Draft, Unpaid, Partial, Paid, Overdue, Cancelled
  final String period, currency;
  final DateTime? issued, dueDate;
  final double amount, paid, discount, due;
  final List<FeeInvoiceItem> items;

  FeeInvoice.fromJson(Map json)
      : id = json['invoiceId'] as String,
        number = json['id'] as String? ?? '',
        status = json['status'] as String? ?? '',
        period = (json['installment'] ?? json['periodName']) as String? ?? '',
        currency = _symbol(json['currencySymbol']),
        issued = _date(json['issuedDate']),
        dueDate = _date(json['dueDate']),
        amount = _money(json['amount']),
        paid = _money(json['paid']),
        discount = _money(json['paymentDiscount']),
        due = _money(json['due']),
        items = ((json['items'] as List?) ?? const []).map((e) => FeeInvoiceItem.fromJson(e as Map)).toList();

  bool get isDraft => status == 'Draft';
  bool get isCancelled => status == 'Cancelled';
}

/// A receipt, from GET /api/fees/fee-invoices/{id}/payments (FeePaymentDetailDto).
class FeePayment {
  final String number, method, status;
  final DateTime? date;

  /// The part of this payment that went to the invoice being viewed. One payment can settle
  /// several invoices, so the payment's own total could be more than this bill.
  final double appliedAmount;

  FeePayment.fromJson(Map json, {required String invoiceId})
      : number = json['paymentNumber'] as String? ?? '',
        method = json['method'] as String? ?? '',
        status = json['status'] as String? ?? '',
        date = _date(json['paymentDate']),
        appliedAmount = ((json['linkedInvoices'] as List?) ?? const [])
            .map((e) => e as Map)
            .where((e) => e['invoiceId'] == invoiceId)
            .fold(0.0, (sum, e) => sum + _money(e['allocatedInThisPayment']));
}

/// Everything the Fees page shows for one student. Totals follow the portal's own Fees page:
/// cancelled invoices are listed but never counted, and earlier dues are added to what's owed.
class StudentFees {
  final List<FeeInvoice> invoices;
  final double previousDue, advance;

  /// True when previous dues couldn't be read, so [totalDue] may be too low.
  final bool isIncomplete;

  StudentFees({
    required List<FeeInvoice> invoices,
    required this.previousDue,
    required this.advance,
    this.isIncomplete = false,
  }) : invoices = invoices.where((i) => !i.isDraft).toList();

  Iterable<FeeInvoice> get _counted => invoices.where((i) => !i.isCancelled);

  double get totalInvoiced => _counted.fold(0, (s, i) => s + i.amount);
  double get totalPaid => _counted.fold(0, (s, i) => s + i.paid);
  double get totalDue => _counted.fold(0.0, (s, i) => s + i.due) + previousDue;
  String get currency => invoices.isEmpty ? 'Rs.' : invoices.first.currency;
}
