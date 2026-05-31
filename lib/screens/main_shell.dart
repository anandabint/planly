import 'package:flutter/material.dart';

import 'group_list_screen.dart';
import 'setting_screen.dart';

/// Warna tab aktif pada bottom navigation (navy, warna brand utama).
const _navy = Color(0xFF002451);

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
    _ComingSoon(title: 'Tasks', icon: Icons.checklist_outlined),
    _ComingSoon(title: 'Finance', icon: Icons.account_balance_wallet_outlined),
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
        selectedItemColor: _navy,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_outlined),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Finance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_outlined),
            label: 'Groups',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// Placeholder untuk tab yang belum dikembangkan ("Segera hadir").
class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: color),
            const SizedBox(height: 16),
            Text(
              'Segera hadir',
              style: TextStyle(color: color, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
