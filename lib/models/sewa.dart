class Sewa {
  final int? id;
  final int asetId;
  final String namaAset; // hasil join, tidak disimpan di tabel sewa
  final String penyewa;
  final String asal;
  final String kontak;
  final int jumlah;
  final String tglSewa;
  final String? tglRencanaKembali;
  final String? tglKembali;
  final String keperluan;
  final String status;

  const Sewa({
    this.id,
    required this.asetId,
    this.namaAset = '',
    required this.penyewa,
    this.asal = '-',
    this.kontak = '-',
    required this.jumlah,
    required this.tglSewa,
    this.tglRencanaKembali,
    this.tglKembali,
    this.keperluan = '-',
    this.status = 'Dipinjam',
  });

  bool get masihDipinjam => status == 'Dipinjam';

  factory Sewa.fromMap(Map<String, dynamic> map) {
    return Sewa(
      id: map['id'] as int?,
      asetId: map['aset_id'] as int,
      namaAset: (map['nama_aset'] ?? '') as String,
      penyewa: map['penyewa'] as String,
      asal: (map['asal'] ?? '-') as String,
      kontak: (map['kontak'] ?? '-') as String,
      jumlah: map['jumlah'] as int,
      tglSewa: map['tgl_sewa'] as String,
      tglRencanaKembali: map['tgl_rencana_kembali'] as String?,
      tglKembali: map['tgl_kembali'] as String?,
      keperluan: (map['keperluan'] ?? '-') as String,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'aset_id': asetId,
      'penyewa': penyewa,
      'asal': asal,
      'kontak': kontak,
      'jumlah': jumlah,
      'tgl_sewa': tglSewa,
      'tgl_rencana_kembali': tglRencanaKembali,
      'tgl_kembali': tglKembali,
      'keperluan': keperluan,
      'status': status,
    };
  }
}