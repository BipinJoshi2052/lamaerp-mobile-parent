import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_prefs.dart';
import '../../core/theme/app_colors.dart';
import '../auth/application/auth_controller.dart';
import '../home/application/home_providers.dart';

class AccountTab extends ConsumerStatefulWidget {
  const AccountTab({super.key});
  @override
  ConsumerState<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends ConsumerState<AccountTab> {
  AppLanguage _language = AppLanguage.english;
  DateFormatPref _dateFormat = DateFormatPref.bikramSambatWithAd;

  @override
  void initState() {
    super.initState();
    AppPrefs.language.then((v) => mounted ? setState(() => _language = v) : null);
    AppPrefs.dateFormat.then((v) => mounted ? setState(() => _dateFormat = v) : null);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final childrenAsync = ref.watch(myChildrenProvider);

    return CustomScrollView(
      slivers: [
        const SliverAppBar(title: Text('Account'), floating: true, backgroundColor: Colors.white, foregroundColor: AppColors.textPrimary, elevation: 0),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.tileAmber,
                        child: Text(_initials(user?.name ?? ''), style: const TextStyle(color: AppColors.navyBase, fontWeight: FontWeight.w800, fontSize: 18)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text('${user?.role ?? ''} · ${user?.email ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Children', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 10),
              childrenAsync.when(
                data: (children) => children.isEmpty
                    ? const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No children linked yet.', style: TextStyle(color: AppColors.textSecondary))))
                    : Card(
                        child: Column(
                          children: children.asMap().entries.map((entry) {
                            final c = entry.value;
                            return Column(
                              children: [
                                if (entry.key > 0) const Divider(height: 1),
                                ListTile(
                                  leading: const Icon(Icons.person_outline),
                                  title: Text(c.studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  subtitle: Text(c.classSection.isEmpty ? (c.relation ?? '') : c.classSection),
                                  trailing: const Icon(Icons.chevron_right, size: 20),
                                  onTap: () => ref.read(selectedChildProvider.notifier).state = c,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
                error: (e, st) => const Text("Couldn't load your children.", style: TextStyle(color: AppColors.danger)),
              ),
              const SizedBox(height: 24),
              const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: const Text('Language'),
                      trailing: DropdownButton<AppLanguage>(
                        value: _language,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: AppLanguage.english, child: Text('English')),
                          DropdownMenuItem(value: AppLanguage.nepali, child: Text('नेपाली')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => _language = v);
                          AppPrefs.setLanguage(v);
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: const Text('Date format'),
                      subtitle: Text(_dateFormat == DateFormatPref.bikramSambatWithAd ? 'Bikram Sambat with AD' : 'AD only'),
                      onTap: () async {
                        final next = _dateFormat == DateFormatPref.bikramSambatWithAd ? DateFormatPref.adOnly : DateFormatPref.bikramSambatWithAd;
                        setState(() => _dateFormat = next);
                        await AppPrefs.setDateFormat(next);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
                  onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ),
              const SizedBox(height: 12),
            ]),
          ),
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}
