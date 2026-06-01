import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'finance_screen.dart';
import 'group_list_screen.dart';
import 'setting_screen.dart';
import 'tasks_screen.dart';

/// Shell utama aplikasi: [BottomNavigationBar] dengan 4 tab.
///
/// Tiap tab adalah Scaffold tersendiri (punya AppBar/FAB masing-masing) yang
/// ditumpuk dalam [IndexedStack] agar state-nya terjaga saat berpindah tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// Tab default saat app dibuka = Groups (index 2).
  int _index = 2;

  static const _tabs = <Widget>[
    TasksScreen(),
    FinanceScreen(),
    GroupListScreen(),
    SettingScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.secondary,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: const _NavIcon(Icons.checklist_outlined),
            activeIcon: const _NavIcon(Icons.checklist_outlined, active: true),
            label: l10n.tabTasks,
          ),
          BottomNavigationBarItem(
            icon: const _NavIcon(Icons.account_balance_wallet_outlined),
            activeIcon: const _NavIcon(
                Icons.account_balance_wallet_outlined,
                active: true),
            label: l10n.tabFinance,
          ),
          BottomNavigationBarItem(
            icon: const _NavIcon(Icons.folder_outlined),
            activeIcon: const _NavIcon(Icons.folder_outlined, active: true),
            label: l10n.tabGroups,
          ),
          BottomNavigationBarItem(
            icon: const _NavIcon(Icons.settings_outlined),
            activeIcon: const _NavIcon(Icons.settings_outlined, active: true),
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}

/// Ikon tab. Saat [active], ikon diberi latar teal tipis berbentuk pill.
class _NavIcon extends StatelessWidget {
  const _NavIcon(this.icon, {this.active = false});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) return Icon(icon);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon),
    );
  }
}
