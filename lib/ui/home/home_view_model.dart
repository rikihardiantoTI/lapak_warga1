import 'package:flutter/foundation.dart';

import '../../data/services/lapak_warga_service.dart';
import '../../domain/models/lapak_item.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required this.service});

  final LapakWargaService service;
  List<LapakItem> _listings = const [];
  bool isLoading = true;
  Object? error;
  bool _isDisposed = false;

  List<LapakItem> get listings => _listings;

  Future<void> load() async {
    if (_isDisposed) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final listings = await service.loadMainData();
      if (_isDisposed) return;
      _listings = listings;
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
