import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/guardian_student.dart';
import '../data/home_repository.dart';

final homeRepositoryProvider = Provider((ref) => HomeRepository(ref.watch(apiClientProvider)));

/// Who is signed in. Anything that holds one user's data must watch this, so it resets when a
/// different person signs in on the same device.
final sessionUserIdProvider = Provider<String?>((ref) => ref.watch(authControllerProvider.select((s) => s.user?.userId)));

/// Students read their own data from the backend's `/me` endpoints. The `/student/{id}` ones used
/// for a guardian's children are refused to them.
final isStudentProvider = Provider<bool>((ref) => ref.watch(authControllerProvider.select((s) => s.user?.isStudent ?? false)));

/// The signed-in guardian's linked children, or just themselves for a student. A teacher who isn't
/// a guardian of anyone gets an empty list — handled by the UI, not an error.
final myChildrenProvider = FutureProvider<List<GuardianStudent>>((ref) async {
  final userId = ref.watch(sessionUserIdProvider);
  final isStudent = ref.watch(isStudentProvider);
  final repo = ref.watch(homeRepositoryProvider);
  if (userId == null) return const [];
  final result = isStudent ? await repo.fetchMyself() : await repo.fetchMyChildren();
  return result.dataOrThrow;
});

/// The child picked in "Switch child"; null until one is. Read [currentChildProvider] instead to
/// know whose data to show.
final selectedChildProvider = StateProvider<GuardianStudent?>((ref) {
  ref.watch(sessionUserIdProvider);
  return null;
});

/// Whose data Home and Menu are showing: the picked child, else the first one. Always one of the
/// signed-in user's own children.
final currentChildProvider = Provider<GuardianStudent?>((ref) {
  final picked = ref.watch(selectedChildProvider);
  final children = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c, orElse: () => const <GuardianStudent>[]);
  for (final c in children) {
    if (c.studentUserId == picked?.studentUserId) return c;
  }
  return children.isEmpty ? null : children.first;
});

/// When true, the Home/Attendance/Homework/Results/Timetable screens show every linked child
/// grouped together instead of just `selectedChildProvider`'s one. Independent of
/// `selectedChildProvider` so switching back to "just one child" remembers which one.
final showAllChildrenProvider = StateProvider<bool>((ref) {
  ref.watch(sessionUserIdProvider);
  return false;
});

/// Sentinel passed as the `studentUserId`/`studentId` route segment for Attendance/Homework/
/// Results/Timetable/Leave when "All children" is selected — a literal GUID can never collide
/// with this.
const allChildrenRouteSegment = 'all';

/// The signed-in user's own photo. A student's is on their student record; everyone else's is on
/// their user profile.
final myPhotoUrlProvider = FutureProvider<String?>((ref) async {
  final userId = ref.watch(sessionUserIdProvider);
  final isStudent = ref.watch(isStudentProvider);
  final repo = ref.watch(homeRepositoryProvider);
  if (userId == null) return null;
  if (isStudent) {
    final me = await ref.watch(myChildrenProvider.future);
    if (me.isNotEmpty && me.first.photoUrl != null) return me.first.photoUrl;
  }
  return repo.fetchMyPhotoUrl();
});
