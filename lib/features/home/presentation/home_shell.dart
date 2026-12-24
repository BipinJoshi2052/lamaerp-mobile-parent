import 'package:flutter/material.dart';

import '../../account/account_tab.dart';
import '../../menu/menu_tab.dart';
import '../../placeholder/coming_soon_screen.dart';
import '../../../l10n/l10n.dart';
import 'home_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const HomeTab(),
          ComingSoonBody(title: l10n.fees, subtitle: l10n.feesSoon, icon: Icons.credit_card),
          ComingSoonBody(title: l10n.messages, subtitle: l10n.messagesSoon, icon: Icons.chat_bubble_outline),
          const MenuTab(),
          const AccountTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home), label: l10n.home),
          BottomNavigationBarItem(icon: const Icon(Icons.credit_card_outlined), activeIcon: const Icon(Icons.credit_card), label: l10n.fees),
          BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline), activeIcon: const Icon(Icons.chat_bubble), label: l10n.messages),
          BottomNavigationBarItem(icon: const Icon(Icons.grid_view_outlined), activeIcon: const Icon(Icons.grid_view), label: l10n.menu),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline), activeIcon: const Icon(Icons.person), label: l10n.account),
        ],
      ),
    );
  }
}
