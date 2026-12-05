import 'dart:convert';

import '../domain/models/resident_profile.dart';
import 'lapak_store.dart';

abstract interface class ProfileRepository {
  Future<ResidentProfile> loadProfile();

  Future<void> saveProfile(ResidentProfile profile);

  Future<NotificationPreferences> loadNotificationPreferences();

  Future<void> saveNotificationPreferences(NotificationPreferences preferences);
}

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository({required this.store});

  static const _profileKey = 'resident_profile_v1';
  static const _notificationPreferencesKey = 'notification_preferences_v1';

  final LapakStore store;

  @override
  Future<ResidentProfile> loadProfile() async {
    final storedJson = await store.read(_profileKey);
    if (storedJson == null) return const ResidentProfile();

    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored profile must be a JSON object.');
    }
    return ResidentProfile.fromJson(decoded);
  }

  @override
  Future<void> saveProfile(ResidentProfile profile) =>
      store.write(_profileKey, jsonEncode(profile.toJson()));

  @override
  Future<NotificationPreferences> loadNotificationPreferences() async {
    final storedJson = await store.read(_notificationPreferencesKey);
    if (storedJson == null) return const NotificationPreferences();

    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Stored notification preferences must be a JSON object.',
      );
    }
    return NotificationPreferences.fromJson(decoded);
  }

  @override
  Future<void> saveNotificationPreferences(
    NotificationPreferences preferences,
  ) => store.write(
    _notificationPreferencesKey,
    jsonEncode(preferences.toJson()),
  );
}
