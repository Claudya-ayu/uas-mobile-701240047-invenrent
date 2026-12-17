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
    _ProfilTab(),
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
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Barang',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: jumlahAktif > 0,
              label: Text('$jumlahAktif'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: jumlahAktif > 0,
              label: Text('$jumlahAktif'),
              child: const Icon(Icons.receipt_long),
            ),
            label: 'Transaksi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _ProfilTab extends StatelessWidget {
  const _ProfilTab();

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AsetProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          const Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: Color(0xFFDCE9F9),
              child: Icon(
                Icons.person,
                size: 52,
                color: Color(0xFF1E88E5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Pengurus Organisasi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'InvenRent v1.0.0',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Total Aset Terdaftar'),
              trailing: Text(
                '${ap.totalUnit} unit',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('Jenis Aset'),
              trailing: Text(
                '${ap.totalJenis}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang Aplikasi'),
              subtitle: const Text(
                'Sistem inventaris & penyewaan barang organisasi berbasis Flutter + SQLite.',
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              await ap.loadAset();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data dimuat ulang')),
                );
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Muat Ulang Data'),
          ),
        ],
      ),
    );
  }
}