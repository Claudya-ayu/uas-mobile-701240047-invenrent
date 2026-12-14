import 'package:flutter_test/flutter_test.dart';
import 'package:invenrent/models/aset.dart';

void main() {
  test('stok tersedia dihitung dari total dikurangi dipinjam', () {
    const aset = Aset(
      nama: 'Kipas Angin',
      kondisi: 'Baik',
      total: 5,
      dipinjam: 2,
    );
    expect(aset.tersedia, 3);
  });
}