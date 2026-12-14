import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../providers/aset_provider.dart';

class AsetFormScreen extends StatefulWidget {
  final Aset? aset;
  const AsetFormScreen({super.key, this.aset});

  @override
  State<AsetFormScreen> createState() => _AsetFormScreenState();
}

class _AsetFormScreenState extends State<AsetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _total;
  late final TextEditingController _ket;
  late String _kondisi;
  bool _menyimpan = false;

  bool get _modeUbah => widget.aset != null;

  @override
  void initState() {
    super.initState();
    final a = widget.aset;
    _nama = TextEditingController(text: a?.nama ?? '');
    _total = TextEditingController(text: a?.total.toString() ?? '');
    _ket = TextEditingController(text: a?.keterangan ?? '');
    _kondisi = a?.kondisi ?? Aset.kondisiList.first;
  }

  @override
  void dispose() {
    _nama.dispose();
    _total.dispose();
    _ket.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final provider = context.read<AsetProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final data = Aset(
      id: widget.aset?.id,
      nama: _nama.text.trim(),
      kondisi: _kondisi,
      total: int.parse(_total.text.trim()),
      keterangan: _ket.text.trim(),
    );

    try {
      if (_modeUbah) {
        await provider.ubah(data);
      } else {
        await provider.tambah(data);
      }
      navigator.pop();
      messenger.showSnackBar(SnackBar(
        content: Text(_modeUbah ? 'Aset berhasil diperbarui' : 'Aset berhasil ditambahkan'),
      ));
    } catch (e) {
      setState(() => _menyimpan = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeUbah ? 'Ubah Aset' : 'Tambah Aset')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nama,
              decoration: const InputDecoration(
                labelText: 'Nama aset',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nama aset wajib diisi';
                if (v.trim().length < 3) return 'Nama minimal 3 huruf';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _kondisi,
              decoration: const InputDecoration(
                labelText: 'Kondisi',
                border: OutlineInputBorder(),
              ),
              items: Aset.kondisiList
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _kondisi = v ?? _kondisi),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _total,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah total (unit)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final angka = int.tryParse((v ?? '').trim());
                if (angka == null) return 'Isi dengan angka';
                if (angka < 1) return 'Jumlah minimal 1';
                final dipinjam = widget.aset?.dipinjam ?? 0;
                if (angka < dipinjam) {
                  return 'Tidak boleh kurang dari yang sedang disewa ($dipinjam)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ket,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Keterangan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.save),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}