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
      appBar: AppBar(title: const Text('Daftar Aset')),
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
                border: OutlineInputBorder(),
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
      return const EmptyView(pesan: 'Aset tidak ditemukan.\nTambahkan aset baru dengan tombol +.');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      itemCount: data.length,
      itemBuilder: (context, i) {
        final a = data[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: warnaKondisi(a.kondisi),
              child: const Icon(Icons.inventory_2, color: Colors.white),
            ),
            title: Text(a.nama),
            subtitle: Text('Tersedia ${a.tersedia} dari ${a.total} unit  |  ${a.kondisi}'),
            trailing: const Icon(Icons.chevron_right),
            // mengirim data aset ke halaman detail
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