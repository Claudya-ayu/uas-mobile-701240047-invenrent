import 'package:flutter/foundation.dart';

import '../models/sewa.dart';
import '../services/database_service.dart';
import 'aset_provider.dart';

enum FilterSewa { semua, aktif, dikembalikan }

class SewaProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Sewa> _items = [];
  LoadState state = LoadState.loading;
  String errorMessage = '';
  String query = '';
  FilterSewa filter = FilterSewa.semua;

  List<Sewa> get items => _items;

  List<Sewa> get filtered {
    return _items.where((s) {
      final q = query.toLowerCase();
      final cocokQuery = q.isEmpty ||
          s.namaAset.toLowerCase().contains(q) ||
          s.penyewa.toLowerCase().contains(q) ||
          s.asal.toLowerCase().contains(q);
      final cocokFilter = switch (filter) {
        FilterSewa.semua => true,
        FilterSewa.aktif => s.masihDipinjam,
        FilterSewa.dikembalikan => !s.masihDipinjam,
      };
      return cocokQuery && cocokFilter;
    }).toList();
  }

  int get jumlahAktif => _items.where((s) => s.masihDipinjam).length;

  Future<void> loadSewa({bool showLoading = true}) async {
    if (showLoading) {
      state = LoadState.loading;
      notifyListeners();
    }
    try {
      _items = await _db.getSewa();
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

  void setFilter(FilterSewa value) {
    filter = value;
    notifyListeners();
  }

  Future<void> tambah(Sewa sewa) async {
    await _db.insertSewa(sewa);
    await loadSewa(showLoading: false);
  }

  Future<void> kembalikan(int id) async {
    final hariIni = DateTime.now().toIso8601String().substring(0, 10);
    await _db.kembalikanSewa(id, hariIni);
    await loadSewa(showLoading: false);
  }
}