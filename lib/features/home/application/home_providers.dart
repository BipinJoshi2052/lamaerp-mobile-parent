import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_kind.dart';
import '../../../core/config/brand.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/app_colors.dart';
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

/// The one child to show when not showing all: the picked child, else the first one. Always one of the
/// signed-in user's own children.
final currentChildProvider = Provider<GuardianStudent?>((ref) {
  final picked = ref.watch(selectedChildProvider);
  final children = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c, orElse: () => const <GuardianStudent>[]);
  for (final c in children) {
    if (c.studentUserId == picked?.studentUserId) return c;
  }
  return children.isEmpty ? null : children.first;
});

/// The colour that stands for one child everywhere, from their place in the list.
final childColorsProvider = Provider.family<ChildColors, String>((ref, studentUserId) {
  final children = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c, orElse: () => const <GuardianStudent>[]);
  return ChildColors.at(children.indexWhere((c) => c.studentUserId == studentUserId));
});

/// The school's name for headings. An app made for one school already knows it.
final schoolNameProvider = Provider<String>((ref) {
  if (AppInfo.schoolCode != null) return Brand.schoolName;
  final auth = ref.watch(authControllerProvider);
  return auth.tenant?.name ?? auth.user?.tenantIdentifier ?? '';
});

/// The person's choice of "All children", which is also what the app opens with. Read
/// [isShowingAllProvider] instead: this is true for a parent of one child too.
final showAllChildrenProvider = StateProvider<bool>((ref) {
  ref.watch(sessionUserIdProvider);
  return true;
});

/// Whether pages are showing every child together. Never for someone with only one.
final isShowingAllProvider = Provider<bool>((ref) {
  final count = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c.length, orElse: () => 0);
  return count > 1 && ref.watch(showAllChildrenProvider);
});

/// The children whose data is on screen: all of them, or the chosen one.
final viewedChildrenProvider = Provider<AsyncValue<List<GuardianStudent>>>((ref) {
  final all = ref.watch(isShowingAllProvider);
  final current = ref.watch(currentChildProvider);
  return ref.watch(myChildrenProvider).whenData((children) => all ? children : [?current]);
});

/// Shows every child together on every page.
void selectAllChildren(WidgetRef ref) => ref.read(showAllChildrenProvider.notifier).state = true;

/// Shows just this child on every page.
void selectChild(WidgetRef ref, GuardianStudent child) {
  ref.read(selectedChildProvider.notifier).state = child;
  ref.read(showAllChildrenProvider.notifier).state = false;
}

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
