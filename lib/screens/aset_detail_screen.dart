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

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final asetProv = context.read<AsetProvider>();
    final sewaProv = context.read<SewaProvider>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Aset?'),
        content: Text(
          'Aset "${aset.nama}" akan dihapus beserta seluruh riwayat sewanya. '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await asetProv.hapus(aset.id!);
    await sewaProv.loadSewa(showLoading: false);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final warna = warnaKondisi(aset.kondisi);
    final sewaProv = context.watch<SewaProvider>();
    final riwayat = sewaProv.items
        .where((s) => s.asetId == aset.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(aset.nama)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: 'aset-${aset.id}',
                        child: CircleAvatar(
                          radius: 26,
                          backgroundColor: warna.withValues(alpha: 0.15),
                          child: Icon(
                            Icons.inventory_2,
                            color: warna,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              aset.nama,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              aset.kondisi,
                              style: TextStyle(
                                color: warna,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  _InfoRow(label: 'Total unit', value: '${aset.total}'),
                  _InfoRow(
                    label: 'Sedang dipinjam',
                    value: '${aset.dipinjam}',
                  ),
                  _InfoRow(
                    label: 'Tersedia',
                    value: '${aset.tersedia}',
                    tebal: true,
                  ),
                  _InfoRow(label: 'Keterangan', value: aset.keterangan),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AsetFormScreen(aset: aset),
                    ),
                  ),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _konfirmasiHapus(context),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: aset.tersedia > 0
                ? () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SewaFormScreen(aset: aset),
                      ),
                    );
                    if (context.mounted) {
                      await context
                          .read<AsetProvider>()
                          .loadAset(showLoading: false);
                    }
                  }
                : null,
            icon: const Icon(Icons.outbound),
            label: Text(
              aset.tersedia > 0
                  ? 'Sewakan (${aset.tersedia} tersedia)'
                  : 'Stok habis',
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Riwayat Sewa (${riwayat.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          if (riwayat.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'Belum pernah disewakan.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ),
            )
          else
            ...riwayat.map((s) {
              final aktif = s.masihDipinjam;
              return Card(
                child: ListTile(
                  leading: Icon(
                    aktif ? Icons.outbound : Icons.assignment_turned_in,
                    color: aktif ? Colors.orange : Colors.green,
                  ),
                  title: Text(s.penyewa),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s.jumlah} unit • ${s.asal}'),
                      Text('Pinjam: ${formatTanggal(s.tglSewa)}'),
                      if (s.tglKembali != null)
                        Text('Kembali: ${formatTanggal(s.tglKembali!)}'),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (aktif ? Colors.orange : Colors.green)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: aktif ? Colors.orange[800] : Colors.green[800],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool tebal;

  const _InfoRow({
    required this.label,
    required this.value,
    this.tebal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}