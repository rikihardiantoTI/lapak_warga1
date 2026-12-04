import 'dart:convert';

import '../../domain/models/community_request.dart';
import '../lapak_store.dart';

abstract interface class CommunityRequestRepository {
  Future<List<CommunityRequest>> getAll();

  Future<void> saveAll(List<CommunityRequest> requests);
}

class LocalCommunityRequestRepository implements CommunityRequestRepository {
  LocalCommunityRequestRepository({required this.store});

  static const _storageKey = 'community_requests_v1';

  final LapakStore store;

  @override
  Future<List<CommunityRequest>> getAll() async {
    final storedJson = await store.read(_storageKey);
    if (storedJson == null) return const [];

    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! List<Object?>) {
      throw const FormatException('Stored community requests must be a list.');
    }

    return List.unmodifiable(
      decoded.map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException(
            'Each community request must be a JSON object.',
          );
        }
        return CommunityRequest.fromJson(entry);
      }),
    );
  }

  @override
  Future<void> saveAll(List<CommunityRequest> requests) => store.write(
    _storageKey,
    jsonEncode(requests.map((request) => request.toJson()).toList()),
  );
}

class InMemoryCommunityRequestRepository implements CommunityRequestRepository {
  InMemoryCommunityRequestRepository({
    List<CommunityRequest> initialRequests = const [],
  }) : _requests = List.of(initialRequests);

  final List<CommunityRequest> _requests;

  @override
  Future<List<CommunityRequest>> getAll() async => List.unmodifiable(_requests);

  @override
  Future<void> saveAll(List<CommunityRequest> requests) async {
    _requests
      ..clear()
      ..addAll(requests);
  }
}
