class Aset {
  final int? id;
  final String nama;
  final String kondisi;
  final int total;
  final String keterangan;
  // dihitung dari tabel sewa, tidak disimpan di tabel aset
  final int dipinjam;

  static const List<String> kondisiList = ['Baik', 'Cukup Baik', 'Tidak Baik'];

  const Aset({
    this.id,
    required this.nama,
    required this.kondisi,
    required this.total,
    this.keterangan = '',
    this.dipinjam = 0,
  });

  int get tersedia => total - dipinjam;

  factory Aset.fromMap(Map<String, dynamic> map) {
    return Aset(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      kondisi: map['kondisi'] as String,
      total: map['total'] as int,
      keterangan: (map['keterangan'] ?? '') as String,
      dipinjam: (map['dipinjam'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'kondisi': kondisi,
      'total': total,
      'keterangan': keterangan,
    };
  }
}