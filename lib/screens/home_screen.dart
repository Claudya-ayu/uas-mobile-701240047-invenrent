import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';
import 'aset_list_screen.dart';
import 'dashboard_screen.dart';
import 'sewa_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _halaman = const [
    DashboardScreen(),
    AsetListScreen(),
    SewaListScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AsetProvider>().loadAset();
      context.read<SewaProvider>().loadSewa();
    });
  }

  @override
  Widget build(BuildContext context) {
    final jumlahAktif = context
        .watch<SewaProvider>()
        .items
        .where((s) => s.masihDipinjam)
        .length;

    return Scaffold(
      body: IndexedStack(index: _index, children: _halaman),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Aset',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: jumlahAktif > 0,
              label: Text('$jumlahAktif'),
              child: const Icon(Icons.swap_horiz_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: jumlahAktif > 0,
              label: Text('$jumlahAktif'),
              child: const Icon(Icons.swap_horiz),
            ),
            label: 'Sewa',
          ),
        ],
      ),
    );
  }
}