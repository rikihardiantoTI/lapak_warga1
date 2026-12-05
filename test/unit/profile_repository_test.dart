import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/profile_repository.dart';
import 'package:lapak_warga/domain/models/resident_profile.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  test(
    'profile and notification preferences persist across repositories',
    () async {
      final store = InMemoryLapakStore();
      final repository = LocalProfileRepository(store: store);

      expect((await repository.loadProfile()).name, 'Budi Santoso');
      await repository.saveProfile(
        const ResidentProfile(
          name: 'Siti Aminah',
          phone: '081234567890',
          address: 'Jl. Melati No. 8',
        ),
      );
      await repository.saveNotificationPreferences(
        const NotificationPreferences(
          orderUpdates: false,
          messages: true,
          taskReminders: false,
          communityUpdates: true,
        ),
      );

      final restored = LocalProfileRepository(store: store);
      final profile = await restored.loadProfile();
      final preferences = await restored.loadNotificationPreferences();
      expect(profile.name, 'Siti Aminah');
      expect(profile.phone, '081234567890');
      expect(profile.address, 'Jl. Melati No. 8');
      expect(preferences.orderUpdates, isFalse);
      expect(preferences.taskReminders, isFalse);
      expect(preferences.messages, isTrue);
      expect(preferences.communityUpdates, isTrue);
    },
  );

  test('malformed stored profile is reported', () async {
    final store = InMemoryLapakStore();
    await store.write('resident_profile_v1', '[]');
    final repository = LocalProfileRepository(store: store);

    expect(repository.loadProfile(), throwsFormatException);
  });
}
