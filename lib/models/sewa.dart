class Sewa {
  final int? id;
  final int asetId;
  final String namaAset; // hasil join, tidak disimpan di tabel sewa
  final String penyewa;
  final int jumlah;
  final String tglSewa;
  final String? tglKembali;
  final String status;

  const Sewa({
    this.id,
    required this.asetId,
    this.namaAset = '',
    required this.penyewa,
    required this.jumlah,
    required this.tglSewa,
    this.tglKembali,
    this.status = 'Dipinjam',
  });

  bool get masihDipinjam => status == 'Dipinjam';

  factory Sewa.fromMap(Map<String, dynamic> map) {
    return Sewa(
      id: map['id'] as int?,
      asetId: map['aset_id'] as int,
      namaAset: (map['nama_aset'] ?? '') as String,
      penyewa: map['penyewa'] as String,
      jumlah: map['jumlah'] as int,
      tglSewa: map['tgl_sewa'] as String,
      tglKembali: map['tgl_kembali'] as String?,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'aset_id': asetId,
      'penyewa': penyewa,
      'jumlah': jumlah,
      'tgl_sewa': tglSewa,
      'tgl_kembali': tglKembali,
      'status': status,
    };
  }
}