import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../providers/aset_provider.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AsetProvider>();

    Widget isi;
    if (p.state == LoadState.loading) {
      isi = const LoadingView();
    } else if (p.state == LoadState.error) {
      isi = ErrorView(pesan: p.errorMessage, onRetry: () => p.loadAset());
    } else if (p.items.isEmpty) {
      isi = const EmptyView(pesan: 'Belum ada data aset.');
    } else {
      isi = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _kartu(context, 'Jenis aset', '${p.totalJenis}', Icons.category),
              _kartu(context, 'Total unit', '${p.totalUnit}', Icons.inventory),
              _kartu(context, 'Tersedia', '${p.totalTersedia}', Icons.check_circle),
              _kartu(context, 'Sedang disewa', '${p.totalDipinjam}', Icons.shopping_bag),
            ],
          ),
          const SizedBox(height: 24),
          Text('Kondisi aset', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final k in Aset.kondisiList) _batang(p, k),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('InvenRent')),
      body: isi,
    );
  }

  Widget _kartu(BuildContext context, String judul, String nilai, IconData ikon) {
    final lebar = (MediaQuery.of(context).size.width - 32 - 12) / 2;
    return SizedBox(
      width: lebar,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon),
              const SizedBox(height: 8),
              Text(nilai, style: Theme.of(context).textTheme.headlineMedium),
              Text(judul),
            ],
          ),
        ),
      ),
    );
  }

  Widget _batang(AsetProvider p, String kondisi) {
    final jumlah = p.jumlahKondisi(kondisi);
    final nilai = p.totalJenis == 0 ? 0.0 : jumlah / p.totalJenis;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$kondisi: $jumlah jenis'),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: nilai,
            minHeight: 10,
            color: warnaKondisi(kondisi),
            borderRadius: BorderRadius.circular(5),
          ),
        ],
      ),
    );
  }
}