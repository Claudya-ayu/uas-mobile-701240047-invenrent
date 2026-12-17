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
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Sewa')),
      body: Builder(
        builder: (_) {
          if (p.state == LoadState.loading) return const LoadingView();
          if (p.state == LoadState.error) {
            return ErrorView(pesan: p.errorMessage, onRetry: () => p.loadSewa());
          }
          if (p.items.isEmpty) {
            return const EmptyView(
              pesan:
                  'Belum ada riwayat sewa.\nSewakan aset dari halaman Detail Aset.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => p.loadSewa(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              itemCount: p.items.length,
              itemBuilder: (context, i) {
                final s = p.items[i];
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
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
                        if (s.asal != '-')
                          Text('Asal: ${s.asal}'),
                        if (s.kontak != '-')
                          Text('Kontak: ${s.kontak}'),
                        Text('Jumlah: ${s.jumlah} unit'),
                        Text('Tanggal sewa: ${formatTanggal(s.tglSewa)}'),
                        if (s.tglRencanaKembali != null)
                          Text(
                            'Rencana kembali: ${formatTanggal(s.tglRencanaKembali!)}',
                          ),
                        if (s.tglKembali != null)
                          Text(
                            'Tanggal kembali: ${formatTanggal(s.tglKembali!)}',
                          ),
                        if (s.keperluan != '-')
                          Text('Keperluan: ${s.keperluan}'),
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
        },
      ),
    );
  }
}