import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/home_providers.dart';
import '../../account/account_tab.dart';
import '../../menu/menu_tab.dart';
import '../../placeholder/coming_soon_screen.dart';
import 'home_tab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Auto-select the first child once the list loads, so every tab has something to show
    // without the user having to open "Switch child" first.
    ref.listen(myChildrenProvider, (prev, next) {
      next.whenData((children) {
        if (children.isNotEmpty && ref.read(selectedChildProvider) == null) {
          ref.read(selectedChildProvider.notifier).state = children.first;
        }
      });
    });

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeTab(),
          ComingSoonBody(title: 'Fees', subtitle: "Self-service fee payment isn't wired up yet.", icon: Icons.credit_card),
          ComingSoonBody(title: 'Messages', subtitle: "Teacher-parent messaging isn't wired up yet.", icon: Icons.chat_bubble_outline),
          MenuTab(),
          AccountTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card_outlined), activeIcon: Icon(Icons.credit_card), label: 'Fees'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), activeIcon: Icon(Icons.grid_view), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
