import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class EmptyView extends StatelessWidget {
  final String pesan;
  const EmptyView({super.key, required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String pesan;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.pesan, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 12),
            Text('Terjadi kesalahan: $pesan', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

Color warnaKondisi(String kondisi) {
  switch (kondisi) {
    case 'Baik':
      return Colors.green;
    case 'Cukup Baik':
      return Colors.orange;
    default:
      return Colors.red;
  }
}

// ubah '2026-12-14' menjadi '14/12/2026'
String formatTanggal(String iso) {
  return DateFormat('dd/MM/yyyy').format(DateTime.parse(iso));
}