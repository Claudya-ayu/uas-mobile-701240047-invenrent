import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;
  final IconData ikon;

  const EmptyView({
    super.key,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
    this.ikon = Icons.inventory_2_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
            if (labelAksi != null && onAksi != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAksi,
                icon: const Icon(Icons.add),
                label: Text(labelAksi!),
              ),
            ],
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
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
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

String formatTanggal(String iso) {
  return DateFormat('dd/MM/yyyy').format(DateTime.parse(iso));
}