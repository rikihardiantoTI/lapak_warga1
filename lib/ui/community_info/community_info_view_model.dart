import 'package:flutter/foundation.dart';

import '../../data/services/lapak_warga_service.dart';
import '../../domain/models/community_info.dart';

class CommunityInfoViewModel extends ChangeNotifier {
  CommunityInfoViewModel({required this.service});

  final LapakWargaService service;
  List<CommunityInfo> _items = const [];
  bool isLoading = true;
  bool isSaving = false;
  Object? error;
  bool _isDisposed = false;

  List<CommunityInfo> get items => _items;

  Future<void> load() async {
    if (_isDisposed) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _items = await service.loadInformationData();
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> add(CommunityInfo item) async {
    if (_isDisposed || isSaving) return false;
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      await service.addInformation(item);
      if (_isDisposed) return false;
      _items = List.unmodifiable([item, ..._items]);
      return true;
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
      return false;
    } finally {
      if (!_isDisposed) {
        isSaving = false;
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
