import 'package:flutter/foundation.dart';

import '../models/sewa.dart';
import '../services/database_service.dart';
import 'aset_provider.dart';

class SewaProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Sewa> _items = [];
  LoadState state = LoadState.loading;
  String errorMessage = '';

  List<Sewa> get items => _items;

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