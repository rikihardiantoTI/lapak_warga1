import 'package:flutter/foundation.dart';

import '../data/favorite_listings_repository.dart';

class FavoriteListingsViewModel extends ChangeNotifier {
  FavoriteListingsViewModel({required this.repository});

  final FavoriteListingsRepository repository;
  Set<String> _favoriteIds = const {};
  bool _isLoading = true;
  bool _isSaving = false;
  Object? _error;
  bool _isDisposed = false;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoading => _isLoading;
  Object? get error => _error;

  bool contains(String id) => _favoriteIds.contains(id);

  Future<void> load() async {
    if (_isDisposed) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favoriteIds = await repository.load();
    } on Exception catch (error) {
      if (!_isDisposed) _error = error;
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> toggle(String id) async {
    if (_isDisposed || _isSaving) return false;

    final nextIds = Set<String>.of(_favoriteIds);
    if (!nextIds.add(id)) nextIds.remove(id);

    _isSaving = true;
    _error = null;
    try {
      await repository.save(nextIds);
      if (_isDisposed) return false;
      _favoriteIds = nextIds;
      return true;
    } on Exception catch (error) {
      if (!_isDisposed) _error = error;
      return false;
    } finally {
      if (!_isDisposed) {
        _isSaving = false;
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
