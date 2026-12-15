import 'package:flutter_test/flutter_test.dart';
import 'package:invenrent/models/aset.dart';

void main() {
  test('stok tersedia = total dikurangi dipinjam', () {
    const aset = Aset(
      nama: 'Kipas Angin',
      kondisi: 'Baik',
      total: 5,
      dipinjam: 2,
    );
    expect(aset.tersedia, 3);
  });

  test('aset baru tanpa pinjaman, tersedia = total', () {
    const aset = Aset(
      nama: 'Mouse',
      kondisi: 'Cukup Baik',
      total: 4,
    );
    expect(aset.tersedia, 4);
  });
}