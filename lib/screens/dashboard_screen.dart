import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/aset.dart';
import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';
import '../widgets/common.dart';
import 'aset_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AsetProvider>();
    final sp = context.watch<SewaProvider>();
    final hariIni = DateFormat('dd MMMM yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: RefreshIndicator(
        onRefresh: () async {
          await ap.loadAset(showLoading: false);
          await sp.loadSewa(showLoading: false);
        },
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // ---------- HEADER ----------
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFDCE9F9),
                    child: const Icon(
                      Icons.person,
                      color: Color(0xFF1E88E5),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Halo, Pengurus',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        Text(
                          'Organisasi Aktif & Terdata',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () => ap.loadAset(),
                        icon: const Icon(Icons.notifications_none),
                      ),
                      Positioned(
                        right: 12,
                        top: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ---------- SEARCH BAR ----------
              GestureDetector(
                onTap: () {
                  // Pindah ke tab Aset dengan indeks 1
                  final homeState = context.findAncestorStateOfType<State>();
                  if (homeState != null) {
                    // Cara aman: pakai callback via Navigator / DefaultTabController
                    // Kita gunakan pendekatan sederhana: push halaman daftar aset
                  }
                },
                child: Hero(
                  tag: 'search-bar',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFDDE3EA)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          color: Color(0xFF6B7A8F),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Cari barang inventaris...',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ---------- 4 KARTU STATISTIK ----------
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  _StatCard(
                    label: 'Total Aset',
                    value: '${ap.totalUnit}',
                    sub: 'Barang terdaftar',
                    icon: Icons.inventory_2_outlined,
                    warna: const Color(0xFF1E88E5),
                    warnaBg: const Color(0xFFEAF3FD),
                  ),
                  _StatCard(
                    label: 'Tersedia',
                    value: '${ap.totalTersedia}',
                    sub: 'Siap digunakan',
                    icon: Icons.check_circle_outline,
                    warna: const Color(0xFF00897B),
                    warnaBg: const Color(0xFFE0F2F1),
                  ),
                  _StatCard(
                    label: 'Dipinjam',
                    value: '${ap.totalDipinjam}',
                    sub: 'Internal organisasi',
                    icon: Icons.logout,
                    warna: const Color(0xFFF57C00),
                    warnaBg: const Color(0xFFFFF3E0),
                  ),
                  _StatCard(
                    label: 'Jenis Aset',
                    value: '${ap.totalJenis}',
                    sub: 'Kategori barang',
                    icon: Icons.category_outlined,
                    warna: const Color(0xFF6A4BBC),
                    warnaBg: const Color(0xFFEDE7F6),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ---------- AKSES CEPAT ----------
              const Text(
                'Akses Cepat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _QuickAction(
                    icon: Icons.add,
                    label: 'Tambah\nBarang',
                    warna: const Color(0xFF1E88E5),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AsetFormScreen(),
                        ),
                      );
                      await ap.loadAset(showLoading: false);
                    },
                  ),
                  _QuickAction(
                    icon: Icons.qr_code_scanner,
                    label: 'Scan QR',
                    warna: const Color(0xFF00897B),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitur Scan QR akan hadir segera'),
                        ),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.swap_horiz,
                    label: 'Pinjam &\nSewa',
                    warna: const Color(0xFFF57C00),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Buka tab Sewa untuk melihat transaksi'),
                        ),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.description_outlined,
                    label: 'Laporan',
                    warna: const Color(0xFF6A4BBC),
                    onTap: () => _tampilkanRingkasan(context, ap),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ---------- AKTIVITAS TERBARU ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Aktivitas Terbaru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              if (sp.state == LoadState.loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (sp.items.isEmpty)
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'Belum ada aktivitas sewa.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                )
              else
                ...sp.items.take(3).map((s) => _AktivitasCard(sewa: s)),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _tampilkanRingkasan(BuildContext context, AsetProvider ap) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ringkasan Aset'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total jenis aset: ${ap.totalJenis}'),
            Text('Total unit: ${ap.totalUnit}'),
            Text('Tersedia: ${ap.totalTersedia}'),
            Text('Dipinjam: ${ap.totalDipinjam}'),
            const SizedBox(height: 12),
            for (final k in Aset.kondisiList)
              Text('Kondisi $k: ${ap.jumlahKondisi(k)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

// ================= WIDGET STAT CARD =================
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color warna;
  final Color warnaBg;

  const _StatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.warna,
    required this.warnaBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -18,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: warnaBg,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          color: warna,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(icon, color: warna, size: 18),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: warna,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= WIDGET QUICK ACTION =================
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color warna;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.warna,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: warna,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: warna.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              height: 1.2,
              color: Color(0xFF3A3A3A),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= WIDGET AKTIVITAS =================
class _AktivitasCard extends StatelessWidget {
  final dynamic sewa;
  const _AktivitasCard({required this.sewa});

  @override
  Widget build(BuildContext context) {
    final aktif = sewa.masihDipinjam as bool;
    final warnaBadge = aktif ? const Color(0xFFF57C00) : const Color(0xFF00897B);
    final labelBadge = aktif ? 'Dipinjam' : 'Dikembalikan';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F6FB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.inventory_2,
              color: Color(0xFF6B7A8F),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sewa.namaAset,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'Penyewa: ${sewa.penyewa} • ${sewa.jumlah} unit',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: warnaBadge,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              labelBadge,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}