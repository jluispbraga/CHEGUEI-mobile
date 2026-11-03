import 'package:flutter/material.dart';
import '../../app_config.dart';
import '../../models/employee.dart';
import '../../services/session_service.dart';
import '../login/login_screen.dart';
import 'clock_tab.dart';
import 'mirror_tab.dart';

class HomeScreen extends StatefulWidget {
  final Employee employee;
  const HomeScreen({super.key, required this.employee});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _dataVersion = ValueNotifier<int>(0);

  @override void dispose() { _dataVersion.dispose(); super.dispose(); }

  Future<void> _logout() async { await SessionService.clear(); if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); }

  @override Widget build(BuildContext context) {
    final name = widget.employee.name;
    final firstName = name.split(' ').first;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: Padding(padding: const EdgeInsets.all(10), child: CircleAvatar(backgroundColor: kColorPrimary, child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(firstName.isNotEmpty ? 'Olá, $firstName' : 'Olá!', style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, fontWeight: FontWeight.w800, color: kColorTextPrimary)),
          if (widget.employee.enterprise != null)
            Text(widget.employee.enterprise!, style: const TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond)),
        ]),
        actions: [IconButton(icon: const Icon(Icons.logout_rounded), tooltip: 'Sair', onPressed: _logout)],
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: kColorBorder)),
      ),
      body: IndexedStack(index: _tab, children: [
        ClockTab(employee: widget.employee, dataVersion: _dataVersion, onOpenMirror: () => setState(() => _tab = 1)),
        MirrorTab(employee: widget.employee, dataVersion: _dataVersion),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: kColorPrimary.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.fingerprint_rounded), selectedIcon: Icon(Icons.fingerprint_rounded, color: kColorPrimary), label: 'Ponto'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded, color: kColorPrimary), label: 'Espelho'),
        ],
      ),
    );
  }
}
