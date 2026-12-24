import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/providers.dart';
import '../home/application/home_providers.dart';
import 'fee_models.dart';

/// One student's fees, by their user id. The backend allows this for the student themselves and
/// for their linked guardians.
final studentFeesProvider = FutureProvider.autoDispose.family<StudentFees, String>((ref, studentUserId) async {
  ref.watch(sessionUserIdProvider);
  final api = ref.watch(apiClientProvider);

  // The two extras never throw, so starting them first is safe even if the invoices fail.
  final previousDueRequest = _previousDue(api, studentUserId);
  final advanceRequest = _advance(api, studentUserId);
  final invoices = await _allInvoices(api, studentUserId);
  final previousDue = await previousDueRequest;
  final advance = await advanceRequest;

  return StudentFees(
    invoices: invoices,
    previousDue: previousDue ?? 0,
    advance: advance,
    isIncomplete: previousDue == null,
  );
});

final invoicePaymentsProvider = FutureProvider.autoDispose.family<List<FeePayment>, String>((ref, invoiceId) async {
  ref.watch(sessionUserIdProvider);
  final result = await ref.watch(apiClientProvider).get(
        '/api/fees/fee-invoices/$invoiceId/payments',
        fromData: (d) => (d as List)
            .map((e) => FeePayment.fromJson(e as Map, invoiceId: invoiceId))
            .where((p) => p.status == 'Success')
            .toList(),
      );
  return result.dataOrThrow;
});

/// The API returns at most 100 at a time, and the totals need every invoice.
Future<List<FeeInvoice>> _allInvoices(ApiClient api, String studentUserId) async {
  final all = <FeeInvoice>[];
  for (var page = 1; ; page++) {
    final result = await api.get<Map>(
      '/api/fees/fee-invoices',
      query: {'userId': studentUserId, 'page': page, 'pageSize': 100},
      fromData: (d) => d as Map,
    );
    // Throws rather than returning a partial list: totals built from some invoices would be wrong.
    final data = result.dataOrThrow;
    all.addAll(((data['items'] as List?) ?? const []).map((e) => FeeInvoice.fromJson(e as Map)));
    if (page >= (data['totalPages'] as int? ?? 1)) return all;
  }
}

/// What was owed from before the school started using the system. Null when it can't be read.
Future<double?> _previousDue(ApiClient api, String studentUserId) async {
  final years = await api.get<List>('/api/billing/fiscal-years', fromData: (d) => d as List);
  if (!years.ok) return null;
  final active = years.dataOrThrow.map((e) => e as Map).where((e) => e['isActive'] == true);
  if (active.isEmpty) return 0; // same as the portal: no active fiscal year, nothing to look up
  final result = await api.get<double>(
    '/api/fees/students/$studentUserId/previous-due',
    query: {'fiscalYearId': active.first['id']},
    fromData: (d) => ((d as Map)['amount'] as num?)?.toDouble() ?? 0,
  );
  return result.ok ? result.dataOrThrow : null;
}

/// Money paid ahead that isn't used on an invoice yet. Shown for information and never part of the
/// amount due, so a failure just hides it.
Future<double> _advance(ApiClient api, String studentUserId) async {
  final result = await api.get<double>(
    '/api/fees/students/$studentUserId/advance',
    fromData: (d) => ((d as Map)['availableAdvance'] as num?)?.toDouble() ?? 0,
  );
  return result.data ?? 0;
}
