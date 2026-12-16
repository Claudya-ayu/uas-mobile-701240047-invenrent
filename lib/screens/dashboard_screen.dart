import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../providers/aset_provider.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AsetProvider>();
    final hariIni = DateFormat('dd MMMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            onPressed: () => p.loadAset(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => p.loadAset(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            Text(
              'Halo, Pengurus 👋',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(hariIni, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 16),
            if (p.state == LoadState.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: LoadingView(),
              )
            else if (p.state == LoadState.error)
              ErrorView(pesan: p.errorMessage, onRetry: () => p.loadAset())
            else ...[
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _StatCard(
                    label: 'Jenis Aset',
                    value: '${p.totalJenis}',
                    icon: Icons.inventory_2,
                    color: Colors.blue,
                  ),
                  _StatCard(
                    label: 'Total Unit',
                    value: '${p.totalUnit}',
                    icon: Icons.widgets,
                    color: Colors.teal,
                  ),
                  _StatCard(
                    label: 'Dipinjam',
                    value: '${p.totalDipinjam}',
                    icon: Icons.outbound,
                    color: Colors.orange,
                  ),
                  _StatCard(
                    label: 'Tersedia',
                    value: '${p.totalTersedia}',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Grafik Kondisi Aset',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (final k in Aset.kondisiList)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: _KondisiBar(
                            label: k,
                            jumlah: p.jumlahKondisi(k),
                            total: p.totalJenis,
                            warna: warnaKondisi(k),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 28),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _KondisiBar extends StatelessWidget {
  final String label;
  final int jumlah;
  final int total;
  final Color warna;

  const _KondisiBar({
    required this.label,
    required this.jumlah,
    required this.total,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    final rasio = total == 0 ? 0.0 : jumlah / total;
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: rasio,
              minHeight: 12,
              backgroundColor: warna.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(warna),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            '$jumlah',
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}