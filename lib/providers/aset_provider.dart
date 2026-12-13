import 'package:flutter/foundation.dart';

import '../models/aset.dart';
import '../services/database_service.dart';

enum LoadState { loading, ready, error }

class AsetProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Aset> _items = [];
  LoadState state = LoadState.loading;
  String errorMessage = '';
  String query = '';
  String? filterKondisi;

  List<Aset> get items => _items;

  // daftar setelah dipengaruhi pencarian dan filter
  List<Aset> get filtered {
    return _items.where((a) {
      final cocokNama = a.nama.toLowerCase().contains(query.toLowerCase());
      final cocokKondisi = filterKondisi == null || a.kondisi == filterKondisi;
      return cocokNama && cocokKondisi;
    }).toList();
  }

  // angka ringkasan untuk Beranda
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