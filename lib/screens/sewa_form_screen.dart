import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../models/sewa.dart';
import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';

class SewaFormScreen extends StatefulWidget {
  final Aset aset;
  const SewaFormScreen({super.key, required this.aset});

  @override
  State<SewaFormScreen> createState() => _SewaFormScreenState();
}

class _SewaFormScreenState extends State<SewaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _penyewa = TextEditingController();
  final _jumlah = TextEditingController();
  late DateTime _tanggal;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _tanggal = DateTime.now();
  }

  @override
  void dispose() {
    _penyewa.dispose();
    _jumlah.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final sewaProv = context.read<SewaProvider>();
    final asetProv = context.read<AsetProvider>();

    final sewa = Sewa(
      asetId: widget.aset.id!,
      penyewa: _penyewa.text.trim(),
      jumlah: int.parse(_jumlah.text.trim()),
      tglSewa: DateFormat('yyyy-MM-dd').format(_tanggal),
      status: 'Dipinjam',
    );
    await sewaProv.tambah(sewa);
    await asetProv.loadAset(showLoading: false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.aset;
    return Scaffold(
      appBar: AppBar(title: const Text('Form Sewa')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2),
                title: Text(a.nama),
                subtitle: Text('Tersedia ${a.tersedia} dari ${a.total} unit'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _penyewa,
              decoration: const InputDecoration(
                labelText: 'Nama Penyewa',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama penyewa wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _jumlah,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah unit',
                prefixIcon: const Icon(Icons.numbers),
                helperText: 'Maksimal ${a.tersedia} unit',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Jumlah wajib diisi';
                final n = int.tryParse(v.trim());
                if (n == null) return 'Harus berupa angka';
                if (n < 1) return 'Minimal 1';
                if (n > a.tersedia) {
                  return 'Melebihi stok tersedia (${a.tersedia})';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Sewa',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(DateFormat('dd/MM/yyyy').format(_tanggal)),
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
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Sewa'),
            ),
          ],
        ),
      ),
    );
  }
}