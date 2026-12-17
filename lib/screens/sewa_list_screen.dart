import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';
import '../widgets/common.dart';

class SewaListScreen extends StatelessWidget {
  const SewaListScreen({super.key});

  Future<void> _konfirmasiKembali(
    BuildContext context,
    int id,
    String nama,
  ) async {
    final sewaProv = context.read<SewaProvider>();
    final asetProv = context.read<AsetProvider>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kembalikan Barang?'),
        content: Text('Tandai "$nama" sebagai sudah dikembalikan hari ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kembalikan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await sewaProv.kembalikan(id);
    await asetProv.loadAset(showLoading: false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SewaProvider>();
    final data = p.filtered;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Sewa')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              onChanged: p.setQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari aset atau penyewa...',
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final f in FilterSewa.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_labelFilter(f)),
                      selected: p.filter == f,
                      onSelected: (_) => p.setFilter(f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _isi(context, p, data)),
        ],
      ),
    );
  }

  String _labelFilter(FilterSewa f) {
    switch (f) {
      case FilterSewa.semua:
        return 'Semua';
      case FilterSewa.aktif:
        return 'Aktif';
      case FilterSewa.dikembalikan:
        return 'Dikembalikan';
    }
  }

  Widget _isi(BuildContext context, SewaProvider p, List data) {
    if (p.state == LoadState.loading) {
      return const LoadingView();
    }
    if (p.state == LoadState.error) {
      return ErrorView(pesan: p.errorMessage, onRetry: () => p.loadSewa());
    }
    if (p.items.isEmpty) {
      return const EmptyView(
        pesan:
            'Belum ada riwayat sewa.\nSewakan aset dari halaman Detail Aset.',
      );
    }
    if (data.isEmpty) {
      return const EmptyView(
        pesan: 'Tidak ada transaksi yang cocok dengan pencarian/filter.',
      );
    }
    return RefreshIndicator(
      onRefresh: () => p.loadSewa(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        itemCount: data.length,
        itemBuilder: (context, i) {
          final s = data[i];
          final aktif = s.masihDipinjam;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.namaAset,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (aktif ? Colors.orange : Colors.green)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          s.status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: aktif
                                ? Colors.orange[800]
                                : Colors.green[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Penyewa: ${s.penyewa}'),
                  Text('Jumlah: ${s.jumlah} unit'),
                  Text('Tanggal sewa: ${formatTanggal(s.tglSewa)}'),
                  if (s.tglKembali != null)
                    Text('Tanggal kembali: ${formatTanggal(s.tglKembali!)}'),
                  if (aktif) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _konfirmasiKembali(
                          context,
                          s.id!,
                          s.namaAset,
                        ),
                        icon: const Icon(Icons.assignment_turned_in),
                        label: const Text('Kembalikan'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}