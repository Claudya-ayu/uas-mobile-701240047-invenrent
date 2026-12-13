import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';
import '../widgets/common.dart';
import 'aset_form_screen.dart';
import 'sewa_form_screen.dart';

class AsetDetailScreen extends StatelessWidget {
  final Aset aset;
  const AsetDetailScreen({super.key, required this.aset});

  Future<void> _hapus(BuildContext context, Aset a) async {
    final asetProvider = context.read<AsetProvider>();
    final sewaProvider = context.read<SewaProvider>();
    final navigator = Navigator.of(context);

    // dialog konfirmasi sebelum hapus (wajib di instruksi)
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus aset?'),
        content: Text('Aset ${a.nama} beserta riwayat sewanya akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (ya == true) {
      await asetProvider.hapus(a.id!);
      await sewaProvider.loadSewa(showLoading: false);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ambil data terbaru dari provider (supaya ikut berubah setelah diedit)
    final a = context
        .watch<AsetProvider>()
        .items
        .firstWhere((x) => x.id == aset.id, orElse: () => aset);
    final bisaDisewa = a.tersedia > 0 && a.kondisi != 'Tidak Baik';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Aset')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(a.nama, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _baris('Kondisi', a.kondisi, warna: warnaKondisi(a.kondisi)),
                _baris('Jumlah total', '${a.total} unit'),
                _baris('Sedang disewa', '${a.dipinjam} unit'),
                _baris('Tersedia', '${a.tersedia} unit'),
                _baris('Keterangan', a.keterangan.isEmpty ? '-' : a.keterangan),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: bisaDisewa
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SewaFormScreen(aset: a)),
                    )
                : null,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Sewakan'),
          ),
          if (!bisaDisewa)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Aset tidak bisa disewakan (stok habis atau kondisi Tidak Baik).',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AsetFormScreen(aset: a)),
            ),
            icon: const Icon(Icons.edit),
            label: const Text('Ubah'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _hapus(context, a),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            icon: const Icon(Icons.delete),
            label: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai, {Color? warna}) {
    return ListTile(
      dense: true,
      title: Text(label),
      trailing: Text(
        nilai,
        style: TextStyle(fontWeight: FontWeight.bold, color: warna),
      ),
    );
  }
}