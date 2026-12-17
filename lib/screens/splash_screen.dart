import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/aset_provider.dart';
import '../providers/sewa_provider.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    final asetProv = context.read<AsetProvider>();
    final sewaProv = context.read<SewaProvider>();

    // Muat data awal sambil splash tampil, minimal 2,5 detik
    await Future.wait([
      asetProv.loadAset(),
      sewaProv.loadSewa(),
      Future.delayed(const Duration(milliseconds: 2500)),
    ]);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A1F3D),
              Color(0xFF10375C),
              Color(0xFF0E2A47),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Dekorasi lingkaran cahaya (pengganti garis jaringan)
              Positioned(
                top: -80,
                right: -60,
                child: _Lingkaran(
                  ukuran: 220,
                  warna: const Color(0xFFFFA726).withValues(alpha: 0.08),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -80,
                child: _Lingkaran(
                  ukuran: 260,
                  warna: const Color(0xFF1E88E5).withValues(alpha: 0.08),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo dalam kotak kaca
                    Container(
                      width: 150,
                      height: 150,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        color: Colors.white.withValues(alpha: 0.08),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1E88E5)
                                .withValues(alpha: 0.35),
                            blurRadius: 40,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.asset(
                          'icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Judul
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                        children: [
                          TextSpan(
                            text: 'Inven',
                            style: TextStyle(color: Colors.white),
                          ),
                          TextSpan(
                            text: 'Rent',
                            style: TextStyle(color: Color(0xFFFFA726)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sistem Inventaris & Penyewaan Organisasi',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.75),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 56),
                    // Loading
                    const _LoadingTitik(),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat data organisasi...',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              // Versi di bawah
              Positioned(
                left: 0,
                right: 0,
                bottom: 20,
                child: Column(
                  children: [
                    Text(
                      'v1.0.0  •  Didukung oleh Organisasi',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kelola Aset Lebih Praktis & Teratur',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Lingkaran extends StatelessWidget {
  final double ukuran;
  final Color warna;

  const _Lingkaran({required this.ukuran, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: warna,
      ),
    );
  }
}

class _LoadingTitik extends StatefulWidget {
  const _LoadingTitik();

  @override
  State<_LoadingTitik> createState() => _LoadingTitikState();
}

class _LoadingTitikState extends State<_LoadingTitik>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const warna = [
      Color(0xFFFFA726),
      Color(0xFF1E88E5),
      Color(0xFFFFA726),
      Color(0xFF1E88E5),
    ];
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(4, (i) {
            final fase = (_controller.value + i * 0.25) % 1.0;
            final skala = 0.5 + 0.5 * (1 - (fase * 2 - 1).abs());
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.scale(
                scale: skala,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: warna[i].withValues(alpha: 0.4 + 0.6 * skala),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}