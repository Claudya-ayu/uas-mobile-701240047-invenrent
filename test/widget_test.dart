import 'package:flutter_test/flutter_test.dart';
import 'package:invenrent/models/aset.dart';
import 'package:invenrent/models/sewa.dart';

void main() {
  test('Aset toMap lalu fromMap menghasilkan data yang sama', () {
    const aset = Aset(id: 1, nama: 'Kipas Angin', kondisi: 'Baik', total: 2, keterangan: '-');
    final hasil = Aset.fromMap(aset.toMap());
    expect(hasil.nama, 'Kipas Angin');
    expect(hasil.total, 2);
    expect(hasil.kondisi, 'Baik');
  });

  test('stok tersedia = total dikurangi dipinjam', () {
    const aset = Aset(nama: 'Rak', kondisi: 'Baik', total: 9, dipinjam: 4);
    expect(aset.tersedia, 5);
  });

  test('Sewa baru berstatus Dipinjam dan masih dipinjam', () {
    const sewa = Sewa(asetId: 1, penyewa: 'Budi', jumlah: 1, tglSewa: '2026-12-14');
    expect(sewa.status, 'Dipinjam');
    expect(sewa.masihDipinjam, true);
  });
}