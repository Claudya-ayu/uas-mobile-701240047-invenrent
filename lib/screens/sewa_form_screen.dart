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
  final _asal = TextEditingController();
  final _kontak = TextEditingController();
  final _jumlah = TextEditingController();
  final _keperluan = TextEditingController();
  late DateTime _tanggalSewa;
  DateTime? _tanggalRencana;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _tanggalSewa = DateTime.now();
  }

  @override
  void dispose() {
    _penyewa.dispose();
    _asal.dispose();
    _kontak.dispose();
    _jumlah.dispose();
    _keperluan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggalSewa() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalSewa,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tanggalSewa = hasil);
  }

  Future<void> _pilihTanggalRencana() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalRencana ?? _tanggalSewa.add(const Duration(days: 3)),
      firstDate: _tanggalSewa,
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tanggalRencana = hasil);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final sewaProv = context.read<SewaProvider>();
    final asetProv = context.read<AsetProvider>();

    final sewa = Sewa(
      asetId: widget.aset.id!,
      penyewa: _penyewa.text.trim(),
      asal: _asal.text.trim().isEmpty ? '-' : _asal.text.trim(),
      kontak: _kontak.text.trim().isEmpty ? '-' : _kontak.text.trim(),
      jumlah: int.parse(_jumlah.text.trim()),
      tglSewa: DateFormat('yyyy-MM-dd').format(_tanggalSewa),
      tglRencanaKembali: _tanggalRencana == null
          ? null
          : DateFormat('yyyy-MM-dd').format(_tanggalRencana!),
      keperluan: _keperluan.text.trim().isEmpty ? '-' : _keperluan.text.trim(),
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
              controller: _asal,
              decoration: const InputDecoration(
                labelText: 'Asal Organisasi / Divisi',
                prefixIcon: Icon(Icons.business_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kontak,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. WA / HP',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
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
              onTap: _pilihTanggalSewa,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Sewa',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(DateFormat('dd/MM/yyyy').format(_tanggalSewa)),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pilihTanggalRencana,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Rencana Kembali (opsional)',
                  prefixIcon: const Icon(Icons.event_available_outlined),
                  suffixIcon: _tanggalRencana == null
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () =>
                              setState(() => _tanggalRencana = null),
                        ),
                ),
                child: Text(
                  _tanggalRencana == null
                      ? 'Belum ditentukan'
                      : DateFormat('dd/MM/yyyy').format(_tanggalRencana!),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _keperluan,
              decoration: const InputDecoration(
                labelText: 'Keperluan / Acara (opsional)',
                prefixIcon: Icon(Icons.event_note_outlined),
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