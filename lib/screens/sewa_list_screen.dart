import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sewa.dart';
import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';
import '../widgets/common.dart';

class SewaListScreen extends StatelessWidget {
  const SewaListScreen({super.key});

  Future<void> _kembalikan(BuildContext context, Sewa s) async {
    final sewaProvider = context.read<SewaProvider>();
    final asetProvider = context.read<AsetProvider>();

    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kembalikan barang?'),
        content: Text('${s.jumlah} unit ${s.namaAset} dari ${s.penyewa} ditandai sudah kembali.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, kembalikan'),
          ),
        ],
      ),
    );

    if (ya == true) {
      await sewaProvider.kembalikan(s.id!);
      await asetProvider.loadAset(showLoading: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SewaProvider>();

    Widget isi;
    if (p.state == LoadState.loading) {
      isi = const LoadingView();
    } else if (p.state == LoadState.error) {
      isi = ErrorView(pesan: p.errorMessage, onRetry: () => p.loadSewa());
    } else if (p.items.isEmpty) {
      isi = const EmptyView(
        pesan: 'Belum ada penyewaan.\nBuka detail aset lalu tekan Sewakan.',
      );
    } else {
      isi = ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: p.items.length,
        itemBuilder: (context, i) {
          final s = p.items[i];
          return Card(
            child: ListTile(
              title: Text('${s.namaAset} (${s.jumlah} unit)'),
              subtitle: Text(
                'Penyewa: ${s.penyewa}\n'
                'Sewa: ${formatTanggal(s.tglSewa)}'
                '${s.tglKembali != null ? '  |  Kembali: ${formatTanggal(s.tglKembali!)}' : ''}',
              ),
              isThreeLine: true,
              trailing: s.masihDipinjam
                  ? TextButton(
                      onPressed: () => _kembalikan(context, s),
                      child: const Text('Kembalikan'),
                    )
                  : const Chip(label: Text('Selesai')),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penyewaan')),
      body: isi,
    );
  }
}