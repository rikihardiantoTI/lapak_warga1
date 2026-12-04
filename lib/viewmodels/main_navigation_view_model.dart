import 'package:flutter/foundation.dart';

import '../models/lapak_model.dart';
import '../services/lapak_service.dart';

class MainNavigationViewModel extends ChangeNotifier {
  MainNavigationViewModel({required this.service});

  final LapakService service;
  List<LapakItem> _items = const [];
  int _selectedIndex = 0;
  bool _isLoading = true;
  bool _isSavingListing = false;
  Object? _loadError;
  Object? _saveError;
  bool _isDisposed = false;

  List<LapakItem> get items => _items;
  int get selectedIndex => _selectedIndex;
  bool get isLoading => _isLoading;
  bool get isSavingListing => _isSavingListing;
  Object? get loadError => _loadError;
  Object? get saveError => _saveError;

  Future<void> loadLapak() async {
    if (_isDisposed) return;

    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      _items = await service.loadLapak();
    } on Exception catch (error) {
      if (!_isDisposed) _loadError = error;
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> addLapak(LapakItem item) async {
    if (_isDisposed || _isSavingListing) return;

    _isSavingListing = true;
    _saveError = null;
    notifyListeners();

    try {
      final items = await service.addLapak(item);
      if (_isDisposed) return;
      _items = items;
      _selectedIndex = 0;
    } on Exception catch (error) {
      if (!_isDisposed) _saveError = error;
    } finally {
      if (!_isDisposed) {
        _isSavingListing = false;
        notifyListeners();
      }
    }
  }

  Future<void> updateLapak(LapakItem item) async {
    if (_isDisposed || _isSavingListing) return;

    _isSavingListing = true;
    _saveError = null;
    notifyListeners();

    try {
      _items = await service.updateLapak(item);
      if (_isDisposed) return;
    } on Exception catch (error) {
      if (!_isDisposed) _saveError = error;
    } finally {
      if (!_isDisposed) {
        _isSavingListing = false;
        notifyListeners();
      }
    }
  }

  Future<void> deleteLapak(String id) async {
    if (_isDisposed || _isSavingListing) return;

    _isSavingListing = true;
    _saveError = null;
    notifyListeners();

    try {
      _items = await service.deleteLapak(id);
      if (_isDisposed) return;
    } on Exception catch (error) {
      if (!_isDisposed) _saveError = error;
    } finally {
      if (!_isDisposed) {
        _isSavingListing = false;
        notifyListeners();
      }
    }
  }

  void selectTab(int index) {
    if (_isDisposed || index == _selectedIndex) return;
    _selectedIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
