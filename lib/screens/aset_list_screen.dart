import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../providers/aset_provider.dart';
import '../widgets/common.dart';
import 'aset_detail_screen.dart';
import 'aset_form_screen.dart';

class AsetListScreen extends StatelessWidget {
  const AsetListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AsetProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Aset'),
        actions: [
          PopupMenuButton<SortMode>(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan',
            initialValue: p.sortMode,
            onSelected: p.setSort,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: SortMode.namaAsc,
                child: Text('Nama A–Z'),
              ),
              PopupMenuItem(
                value: SortMode.namaDesc,
                child: Text('Nama Z–A'),
              ),
              PopupMenuItem(
                value: SortMode.tersediaDesc,
                child: Text('Stok tersedia terbanyak'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AsetFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Aset'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: p.setQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama aset...',
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Semua'),
                    selected: p.filterKondisi == null,
                    onSelected: (_) => p.setFilter(null),
                  ),
                ),
                for (final k in Aset.kondisiList)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(k),
                      selected: p.filterKondisi == k,
                      onSelected: (_) => p.setFilter(k),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _isi(context, p)),
        ],
      ),
    );
  }

  Widget _isi(BuildContext context, AsetProvider p) {
    if (p.state == LoadState.loading) {
      return const LoadingView();
    }
    if (p.state == LoadState.error) {
      return ErrorView(pesan: p.errorMessage, onRetry: () => p.loadAset());
    }
    final data = p.filtered;
    if (data.isEmpty) {
      return const EmptyView(
        pesan: 'Aset tidak ditemukan.\nTambahkan aset baru dengan tombol +.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      itemCount: data.length,
      itemBuilder: (context, i) {
        final a = data[i];
        final warna = warnaKondisi(a.kondisi);
        return Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            leading: Hero(
              tag: 'aset-${a.id}',
              child: CircleAvatar(
                backgroundColor: warna.withValues(alpha: 0.15),
                child: Icon(Icons.inventory_2, color: warna),
              ),
            ),
            title: Text(
              a.nama,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      a.kondisi,
                      style: TextStyle(
                        fontSize: 11,
                        color: warna,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'Tersedia ${a.tersedia}/${a.total} unit',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AsetDetailScreen(aset: a)),
            ),
          ),
        );
      },
    );
  }
}