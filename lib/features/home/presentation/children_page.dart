import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_retry.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/l10n.dart';
import '../application/home_providers.dart';
import '../data/guardian_student.dart';
import 'person_avatar.dart';
import 'switch_child_sheet.dart';

/// A page about the children being viewed: the chosen one, or all of them. It carries the child
/// switcher and handles "still loading", "couldn't load" and "no children" for every such page.
class ChildrenPage extends ConsumerWidget {
  final String title;
  final Widget? top;

  /// Refreshes the page's own data. The list of children is only asked for again if it failed.
  final VoidCallback onRefresh;
  final List<Widget> Function(List<GuardianStudent> children) builder;
  const ChildrenPage({super.key, required this.title, this.top, required this.onRefresh, required this.builder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isStudent = ref.watch(isStudentProvider);
    final viewed = ref.watch(viewedChildrenProvider);
    return PageFrame(
      title: title,
      top: top,
      trailing: isStudent ? null : const ChildSwitcher(),
      onRefresh: () async {
        if (viewed.hasError) ref.invalidate(myChildrenProvider);
        onRefresh();
      },
      children: viewed.when(
        data: (children) => children.isEmpty
            ? [EmptyNote(isStudent ? l10n.studentRecordMissing : l10n.noChildrenLinkedHelp)]
            : builder(children),
        loading: () => const [LoadingBlock()],
        error: (e, st) => [
          ErrorRetry(
            title: isStudent ? l10n.loadDetailsFailed : l10n.loadChildrenFailed,
            error: e,
            onRetry: () => ref.invalidate(myChildrenProvider),
          ),
        ],
      ),
    );
  }
}

/// Whose data is on screen. Opens the list to change it when there is more than one child.
class ChildSwitcher extends ConsumerWidget {
  /// Adds the name beside the picture, for Home.
  final bool showName;
  const ChildSwitcher({super.key, this.showName = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final children = ref.watch(myChildrenProvider).maybeWhen(data: (c) => c, orElse: () => const <GuardianStudent>[]);
    final current = ref.watch(currentChildProvider);
    if (current == null) return const SizedBox.shrink();
    final all = ref.watch(isShowingAllProvider);
    final canSwitch = children.length > 1;
    final name = all ? l10n.allChildren : current.firstName;

    return Semantics(
      button: canSwitch,
      label: canSwitch ? '${l10n.switchChild}, $name' : name,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: canSwitch ? () => showSwitchChildSheet(context, ref) : null,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (all) const AllChildrenAvatar() else ChildAvatar(child: current),
                if (showName) ...[
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 170),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (!canSwitch) const SizedBox(width: 10),
                ],
                if (canSwitch) const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A child's picture and name above their part of a page that shows every child.
class ChildHeading extends StatelessWidget {
  final GuardianStudent child;
  const ChildHeading({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Row(
          children: [
            ChildAvatar(child: child, radius: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(child.studentName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
            if (child.classSection.isNotEmpty)
              Text(child.classSection, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          ],
        ),
      );
}
