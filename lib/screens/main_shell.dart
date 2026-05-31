import 'package:flutter/material.dart';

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
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.secondary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: _NavIcon(Icons.checklist_outlined),
            activeIcon: _NavIcon(Icons.checklist_outlined, active: true),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(Icons.account_balance_wallet_outlined),
            activeIcon:
                _NavIcon(Icons.account_balance_wallet_outlined, active: true),
            label: 'Finance',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(Icons.folder_outlined),
            activeIcon: _NavIcon(Icons.folder_outlined, active: true),
            label: 'Groups',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(Icons.settings_outlined),
            activeIcon: _NavIcon(Icons.settings_outlined, active: true),
            label: 'Settings',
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
