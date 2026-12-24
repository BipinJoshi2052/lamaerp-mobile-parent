import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/dates/app_dates.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/features/fees/fee_models.dart';

void main() {
  FeeInvoice invoice(String status, num amount, num paid, {num discount = 0}) => FeeInvoice.fromJson({
        'invoiceId': 'guid-$status',
        'id': 'INV-2083-0001',
        'status': status,
        'amount': amount,
        'paid': paid,
        'paymentDiscount': discount,
        'due': amount - paid - discount,
      });

  test('totals skip drafts and cancelled invoices, and add previous due', () {
    final fees = StudentFees(
      invoices: [
        invoice('Partial', 1000, 400, discount: 100),
        invoice('Paid', 500, 500),
        invoice('Cancelled', 9000, 0),
        invoice('Draft', 7000, 0),
      ],
      previousDue: 250.5,
      advance: 300,
    );
    expect(fees.totalInvoiced, 1500);
    expect(fees.totalPaid, 900);
    expect(fees.totalDue, 750.5);
    // Cancelled stays visible, a draft never does.
    expect(fees.invoices.map((i) => i.status), ['Partial', 'Paid', 'Cancelled']);
  });

  test('keeps the record id and the printed number apart', () {
    final i = invoice('Paid', 1, 1);
    expect(i.id, 'guid-Paid');
    expect(i.number, 'INV-2083-0001');
  });

  test('a receipt shows only the part applied to this invoice', () {
    final p = FeePayment.fromJson({
      'paymentNumber': 'RCP-1',
      'status': 'Success',
      'amount': 5000,
      'linkedInvoices': [
        {'invoiceId': 'a', 'allocatedInThisPayment': 2000},
        {'invoiceId': 'b', 'allocatedInThisPayment': 3000},
      ],
    }, invoiceId: 'a');
    expect(p.appliedAmount, 2000);
  });

  test('money', () {
    const en = AppDates(DateFormatPref.adOnly);
    const ne = AppDates(DateFormatPref.adOnly, AppLanguage.nepali);
    expect(en.money(12500), 'Rs. 12,500.00');
    expect(en.money(-100.5), '-Rs. 100.50');
    expect(ne.money(12500), 'Rs. १२,५००.००');
  });
}
