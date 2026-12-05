import 'package:flutter/foundation.dart';

import '../../data/services/lapak_warga_service.dart';
import '../../domain/models/lapak_item.dart';

class ListingCategoriesViewModel extends ChangeNotifier {
  ListingCategoriesViewModel({required this.service});

  final LapakWargaService service;
  List<LapakItem> _listings = const [];
  int _selectedCategory = 0;
  String _searchQuery = '';
  bool _openOnly = false;
  bool isLoading = true;
  Object? error;
  bool _isDisposed = false;

  static const categories = ['Semua', 'Jual Beli', 'Jasa Tukang'];
  int get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get openOnly => _openOnly;
  bool get hasActiveFilters =>
      _selectedCategory != 0 || _searchQuery.isNotEmpty || _openOnly;

  List<LapakItem> get listings => categoryListings.where((item) {
    if (_openOnly && !item.isBuka) return false;
    if (_searchQuery.isEmpty) return true;
    final query = _searchQuery.toLowerCase();
    return [
      item.judul,
      item.pemilik,
      item.kategori,
      item.deskripsi,
      item.estimasiHarga,
      item.alamat,
      item.jarak,
    ].any((value) => value.toLowerCase().contains(query));
  }).toList();

  List<LapakItem> get categoryListings {
    if (_selectedCategory == 0) return _listings;
    final category = categories[_selectedCategory];
    return _listings.where((item) => item.kategori == category).toList();
  }

  int get openListingCount =>
      categoryListings.where((item) => item.isBuka).length;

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

    void setSearchQuery(String query) {
      final normalizedQuery = query.trim();
      if (normalizedQuery == _searchQuery) return;
      _searchQuery = normalizedQuery;
      notifyListeners();
    }

    void setOpenOnly(bool value) {
      if (value == _openOnly) return;
      _openOnly = value;
      notifyListeners();
    }

    void clearFilters() {
      if (!hasActiveFilters) return;
      _selectedCategory = 0;
      _searchQuery = '';
      _openOnly = false;
      notifyListeners();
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
