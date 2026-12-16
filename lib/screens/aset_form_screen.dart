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
    _nama = TextEditingController(text: widget.aset?.nama ?? '');
    _total = TextEditingController(text: widget.aset?.total.toString() ?? '');
    _ket = TextEditingController(text: widget.aset?.keterangan ?? '');
    _kondisi = widget.aset?.kondisi ?? Aset.kondisiList.first;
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

    final p = context.read<AsetProvider>();
    final aset = Aset(
      id: widget.aset?.id,
      nama: _nama.text.trim(),
      kondisi: _kondisi,
      total: int.parse(_total.text.trim()),
      keterangan: _ket.text.trim().isEmpty ? '-' : _ket.text.trim(),
    );
    if (_modeUbah) {
      await p.ubah(aset);
    } else {
      await p.tambah(aset);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Aset' : 'Tambah Aset'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nama,
              decoration: const InputDecoration(
                labelText: 'Nama Aset',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama aset wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _kondisi,
              decoration: const InputDecoration(
                labelText: 'Kondisi',
                prefixIcon: Icon(Icons.tune),
              ),
              items: Aset.kondisiList
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _kondisi = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _total,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total Unit',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Total wajib diisi';
                final n = int.tryParse(v.trim());
                if (n == null) return 'Harus berupa angka';
                if (n < 1) return 'Minimal 1 unit';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ket,
              decoration: const InputDecoration(
                labelText: 'Keterangan (opsional)',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: _menyimpan
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}