import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/providers.dart';
import '../data/guardian_student.dart';
import '../data/home_repository.dart';

final homeRepositoryProvider = Provider((ref) => HomeRepository(ref.watch(apiClientProvider)));

/// The signed-in guardian's linked children. A Student-role or Teacher-role user (who isn't a
/// guardian of anyone) simply gets an empty list back here — handled by the UI, not an error.
final myChildrenProvider = FutureProvider<List<GuardianStudent>>((ref) async {
  final result = await ref.watch(homeRepositoryProvider).fetchMyChildren();
  return result.data ?? [];
});

/// Which child's data the Home/Attendance/Homework/Results/Timetable tabs are currently showing.
/// Starts null; HomeShell sets it to the first child once myChildrenProvider resolves, and the
/// "Switch child" sheet updates it from there.
final selectedChildProvider = StateProvider<GuardianStudent?>((ref) => null);
