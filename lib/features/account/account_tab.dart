import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/files/attachments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/error_retry.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/l10n.dart';
import '../auth/application/auth_controller.dart';
import '../auth/presentation/sign_out.dart';
import '../home/application/home_providers.dart';
import '../home/data/guardian_student.dart';
import '../home/presentation/person_avatar.dart';
import 'alert_topics.dart';
import 'settings_card.dart';

class AccountTab extends ConsumerWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isStudent = ref.watch(isStudentProvider);
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final childrenAsync = ref.watch(myChildrenProvider);

    return PageFrame(
      title: l10n.profile,
      onRefresh: () async {
        ref.invalidate(privateImageProvider);
        ref.invalidate(myPhotoUrlProvider);
        ref.invalidate(myChildrenProvider);
      },
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                PersonAvatar(
                  name: user?.name ?? '',
                  photoUrl: ref.watch(myPhotoUrlProvider).maybeWhen(data: (u) => u, orElse: () => null),
                  radius: 26,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text([user?.role ?? '', user?.email ?? ''].where((t) => t.isNotEmpty).join(', '), style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SectionTitle(isStudent ? l10n.myClass : l10n.children),
        childrenAsync.when(
          data: (children) => children.isEmpty
              ? Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      isStudent ? l10n.studentRecordMissing : l10n.noChildrenLinked,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              : _Children(children: children),
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
          error: (e, st) => ErrorRetry(
            title: isStudent ? l10n.loadClassFailed : l10n.loadChildrenFailed,
            error: e,
            onRetry: () => ref.invalidate(myChildrenProvider),
          ),
        ),
        if (!isStudent) ...[
          const SizedBox(height: 12),
          SoftCard(
            onTap: () => context.push('/add-child'),
            child: Row(
              children: [
                Icon(Icons.person_add_alt_outlined, color: AppColors.primary),
                const SizedBox(width: 14),
                Expanded(child: Text(l10n.addChild, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        ],
        SectionTitle(l10n.settings),
        SettingsCard(
          extra: [
            ListTile(
              leading: const Icon(Icons.notifications_none_rounded),
              title: Text(l10n.alerts),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (context) => const SafeArea(child: SingleChildScrollView(child: AlertTopics())),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: BorderSide(color: AppColors.danger)),
            onPressed: () => confirmSignOut(context, ref),
            icon: const Icon(Icons.logout),
            label: Text(l10n.signOut),
          ),
        ),
        const SizedBox(height: 12),
        const AppVersion(),
      ],
    );
  }
}

/// Whose data the app shows. Tapping a name changes it on every page, so the choice is marked here
/// and a message says it was made.
class _Children extends ConsumerWidget {
  final List<GuardianStudent> children;
  const _Children({required this.children});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final several = children.length > 1;
    final all = ref.watch(isShowingAllProvider);
    final current = ref.watch(currentChildProvider);

    void say(String text) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
    Widget? mark(bool chosen) => !several
        ? null
        : chosen
            ? Icon(Icons.check_circle_rounded, color: AppColors.primary, semanticLabel: l10n.showingNow)
            : Icon(Icons.circle_outlined, color: AppColors.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (several)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(l10n.childrenHint, style: TextStyle(fontSize: 14, height: 1.35, color: AppColors.textSecondary)),
          ),
        Card(
          child: Column(
            children: [
              if (several) ...[
                ListTile(
                  leading: const AllChildrenAvatar(),
                  title: Text(l10n.allChildren, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: mark(all),
                  onTap: () {
                    selectAllChildren(ref);
                    say(l10n.nowShowingAll);
                  },
                ),
                const Divider(height: 1),
              ],
              for (final (i, c) in children.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  leading: ChildAvatar(child: c),
                  title: Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(c.classSection.isEmpty ? (c.relation ?? '') : c.classSection),
                  trailing: mark(!all && c.studentUserId == current?.studentUserId),
                  onTap: several
                      ? () {
                          selectChild(ref, c);
                          say(l10n.nowShowing(c.studentName));
                        }
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
