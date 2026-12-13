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
  final _jumlah = TextEditingController(text: '1');
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;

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
    if (hasil != null && mounted) {
      setState(() => _tanggal = hasil);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final sewaProvider = context.read<SewaProvider>();
    final asetProvider = context.read<AsetProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final sewa = Sewa(
      asetId: widget.aset.id!,
      penyewa: _penyewa.text.trim(),
      jumlah: int.parse(_jumlah.text.trim()),
      tglSewa: DateFormat('yyyy-MM-dd').format(_tanggal),
    );

    try {
      await sewaProvider.tambah(sewa);
      // stok tersedia berubah, jadi muat ulang data aset
      await asetProvider.loadAset(showLoading: false);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Penyewaan berhasil dicatat')),
      );
    } catch (e) {
      setState(() => _menyimpan = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.aset;
    return Scaffold(
      appBar: AppBar(title: const Text('Sewakan Aset')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(a.nama, style: Theme.of(context).textTheme.titleLarge),
            Text('Stok tersedia: ${a.tersedia} unit'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _penyewa,
              decoration: const InputDecoration(
                labelText: 'Nama penyewa',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama penyewa wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlah,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah unit',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final angka = int.tryParse((v ?? '').trim());
                if (angka == null) return 'Isi dengan angka';
                if (angka < 1) return 'Jumlah minimal 1';
                if (angka > a.tersedia) return 'Melebihi stok tersedia (${a.tersedia})';
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              leading: const Icon(Icons.calendar_today),
              title: Text('Tanggal sewa: ${DateFormat('dd/MM/yyyy').format(_tanggal)}'),
              onTap: _pilihTanggal,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.check),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Penyewaan'),
            ),
          ],
        ),
      ),
    );
  }
}