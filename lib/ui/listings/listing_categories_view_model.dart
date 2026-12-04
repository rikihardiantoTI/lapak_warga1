import 'package:flutter/foundation.dart';

import '../../data/services/lapak_warga_service.dart';
import '../../domain/models/lapak_item.dart';

class ListingCategoriesViewModel extends ChangeNotifier {
  ListingCategoriesViewModel({required this.service});

  final LapakWargaService service;
  List<LapakItem> _listings = const [];
  int _selectedCategory = 0;
  bool isLoading = true;
  Object? error;
  bool _isDisposed = false;

  static const categories = ['Semua', 'Jual Beli', 'Jasa Tukang'];
  int get selectedCategory => _selectedCategory;
  List<LapakItem> get listings {
    if (_selectedCategory == 0) return _listings;
    final category = categories[_selectedCategory];
    return _listings.where((item) => item.kategori == category).toList();
  }

  List<LapakItem> get allListings => _listings;

  Future<void> load() async {
    if (_isDisposed) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _listings = await service.loadMainData();
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void selectCategory(int index) {
    if (index < 0 || index >= categories.length || index == _selectedCategory) {
      return;
    }
    _selectedCategory = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
