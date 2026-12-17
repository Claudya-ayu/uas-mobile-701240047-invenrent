import 'package:flutter/foundation.dart';

import '../models/aset.dart';
import '../services/database_service.dart';

enum LoadState { loading, ready, error }

enum SortMode { namaAsc, namaDesc, tersediaDesc }

class AsetProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Aset> _items = [];
  LoadState state = LoadState.loading;
  String errorMessage = '';
  String query = '';
  String? filterKondisi;
  SortMode sortMode = SortMode.namaAsc;

  List<Aset> get items => _items;

  List<Aset> get filtered {
    final hasil = _items.where((a) {
      final cocokNama = a.nama.toLowerCase().contains(query.toLowerCase());
      final cocokKondisi = filterKondisi == null || a.kondisi == filterKondisi;
      return cocokNama && cocokKondisi;
    }).toList();

    switch (sortMode) {
      case SortMode.namaAsc:
        hasil.sort((a, b) =>
            a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      case SortMode.namaDesc:
        hasil.sort((a, b) =>
            b.nama.toLowerCase().compareTo(a.nama.toLowerCase()));
      case SortMode.tersediaDesc:
        hasil.sort((a, b) => b.tersedia.compareTo(a.tersedia));
    }
    return hasil;
  }

  int get totalJenis => _items.length;
  int get totalUnit => _items.fold(0, (sum, a) => sum + a.total);
  int get totalDipinjam => _items.fold(0, (sum, a) => sum + a.dipinjam);
  int get totalTersedia => totalUnit - totalDipinjam;

  int jumlahKondisi(String kondisi) =>
      _items.where((a) => a.kondisi == kondisi).length;

  Future<void> loadAset({bool showLoading = true}) async {
    if (showLoading) {
      state = LoadState.loading;
      notifyListeners();
    }
    try {
      _items = await _db.getAset();
      state = LoadState.ready;
    } catch (e) {
      state = LoadState.error;
      errorMessage = e.toString();
    }
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setFilter(String? kondisi) {
    filterKondisi = kondisi;
    notifyListeners();
  }

  void setSort(SortMode mode) {
    sortMode = mode;
    notifyListeners();
  }

  Future<void> tambah(Aset aset) async {
    await _db.insertAset(aset);
    await loadAset(showLoading: false);
  }

  Future<void> ubah(Aset aset) async {
    await _db.updateAset(aset);
    await loadAset(showLoading: false);
  }

  Future<void> hapus(int id) async {
    await _db.deleteAset(id);
    await loadAset(showLoading: false);
  }
}