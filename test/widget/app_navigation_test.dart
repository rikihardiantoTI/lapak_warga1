import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/favorite_listings_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/data/order_history_repository.dart';
import 'package:lapak_warga/data/profile_repository.dart';
import 'package:lapak_warga/data/repositories/lapak_repository.dart';
import 'package:lapak_warga/domain/models/order_request.dart';
import 'package:lapak_warga/ui/shell/app_shell.dart';
import 'package:lapak_warga/services/lapak_service.dart';
import 'package:lapak_warga/viewmodels/main_navigation_view_model.dart';
import 'package:provider/provider.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  testWidgets('App renders marketplace and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakService: LapakService(
          repository: InMemoryLapakRepository(),
          responseDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lapak Warga'), findsOneWidget);
    expect(find.text('Belanja dekat, kenal tetangga.'), findsOneWidget);
    expect(find.text('Produk & jasa warga'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Kerja bakti lingkungan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lapak'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori lapak'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('listing-category-Jasa Tukang')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('navigation-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Status lapak'), findsOneWidget);
    expect(find.text('WARGA LOKAL'), findsOneWidget);
    expect(find.text('Info warga'), findsNothing);
  });

  testWidgets('Profile availability updates the owned lapak status', (
    WidgetTester tester,
  ) async {
    final repository = InMemoryLapakRepository();
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: repository,
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Semua lapak siap menerima pesanan'), findsOneWidget);
    expect(find.text('48'), findsNothing);
    expect(find.text('4.9'), findsNothing);
    expect(find.text('Blok C3 No. 12, RT 02 / RW 05'), findsNothing);

    await tester.tap(find.byKey(const Key('profile-availability-switch')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Switch>(find.byKey(const Key('profile-availability-switch')))
          .value,
      isFalse,
    );
    final ownedListing = (await repository.getAll()).singleWhere(
      (item) => item.pemilik == 'Budi Santoso',
    );
    expect(ownedListing.isBuka, isFalse);
    expect(find.text('Semua lapak sedang tutup'), findsOneWidget);
  });

  testWidgets('Resident can edit profile and home address', (
    WidgetTester tester,
  ) async {
    final store = InMemoryLapakStore();
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: store,
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('navigation-profile')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit-profile-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-name-input')),
      'Siti Aminah',
    );
    await tester.enterText(
      find.byKey(const Key('profile-phone-input')),
      '081234567890',
    );
    await tester.tap(find.byKey(const Key('save-profile-button')));
    await tester.pumpAndSettle();
    expect(find.text('Siti Aminah'), findsOneWidget);

    final addressMenu = find.byKey(const ValueKey('profile-menu-Alamat rumah'));
    await tester.scrollUntilVisible(
      addressMenu,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(addressMenu);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-address-input')),
      'Jl. Melati No. 8, RT 02/RW 05',
    );
    await tester.tap(find.byKey(const Key('save-profile-button')));
    await tester.pumpAndSettle();

    expect(find.text('Jl. Melati No. 8, RT 02/RW 05'), findsOneWidget);
  });

  testWidgets('Notification preferences can be changed and persisted', (
    WidgetTester tester,
  ) async {
    final store = InMemoryLapakStore();
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: store,
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('navigation-profile')));
    await tester.pumpAndSettle();

    final notificationMenu = find.byKey(
      const ValueKey('profile-menu-Pengaturan notifikasi'),
    );
    await tester.scrollUntilVisible(
      notificationMenu,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(notificationMenu);
    await tester.pumpAndSettle();

    final orderSwitch = find.byType(SwitchListTile).first;
    expect(tester.widget<SwitchListTile>(orderSwitch).value, isTrue);
    await tester.tap(orderSwitch);
    await tester.pumpAndSettle();

    final preferences = await LocalProfileRepository(store: store)
        .loadNotificationPreferences();
    expect(preferences.orderUpdates, isFalse);
    expect(
      find.textContaining('Notifikasi push belum tersedia'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Resident can create and cancel an order request from a listing',
    (WidgetTester tester) async {
      final store = InMemoryLapakStore();
      final orderRepository = LocalOrderHistoryRepository(store: store);
      await tester.pumpWidget(
        LapakWargaApp(
          lapakStore: store,
          lapakRepository: InMemoryLapakRepository(),
          serviceResponseDelay: Duration.zero,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lapak').last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('listing-category-Jasa Tukang')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bengkel Motor Mas Budi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create-order-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('order-buyer-phone')),
        '081234567890',
      );
      await tester.enterText(
        find.byKey(const Key('order-address')),
        'Jl. Melati No. 8',
      );
      await tester.tap(find.byKey(const Key('submit-order-button')));
      await tester.pumpAndSettle();
      expect(
        (await orderRepository.load()).single.listingTitle,
        'Bengkel Motor Mas Budi',
      );

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('navigation-profile')));
      await tester.pumpAndSettle();
      final historyMenu = find.byKey(
        const ValueKey('profile-menu-Riwayat pesanan'),
      );
      await tester.scrollUntilVisible(
        historyMenu,
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('profile-list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(historyMenu);
      await tester.pumpAndSettle();
      await tester.tap(historyMenu);
      await tester.pumpAndSettle();
      expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
      expect(find.text('Menunggu konfirmasi'), findsOneWidget);

      final request = (await orderRepository.load()).single;
      await tester.tap(find.byKey(ValueKey('cancel-order-${request.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Batalkan'));
      await tester.pumpAndSettle();
      expect(find.text('Dibatalkan'), findsOneWidget);
      expect(
        (await orderRepository.load()).single.status,
        OrderRequestStatus.cancelled,
      );
    },
  );

  testWidgets('Messages tab opens a local conversation with a seller', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-messages')));
    await tester.pumpAndSettle();

    expect(find.text('Obrolan Warga'), findsOneWidget);
    expect(
      find.textContaining('Obrolan hangat dimulai dari sini.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('conversation-search')), findsOneWidget);

    final serviceFilter = find.byKey(const ValueKey('chat-filter-Jasa Tukang'));
    await tester.ensureVisible(serviceFilter);
    await tester.pumpAndSettle();
    await tester.tap(serviceFilter);
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsNothing);

    final bengkelConversation = find.byKey(const ValueKey('conversation-1'));
    await tester.ensureVisible(bengkelConversation);
    await tester.pumpAndSettle();
    await tester.tap(bengkelConversation);
    await tester.pumpAndSettle();
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.byKey(const Key('chat-message-input')), findsOneWidget);
  });

  testWidgets('Offline seller has a neutral presence status in chat', (
    WidgetTester tester,
  ) async {
    final offlineListing = sampleLapakItems.first.copyWith(isBuka: false);
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(
          initialItems: [offlineListing],
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('navigation-messages')));
    await tester.pumpAndSettle();

    final presenceBadge = find.byKey(
      ValueKey('conversation-presence-${offlineListing.pemilik.toLowerCase()}'),
    );
    await tester.scrollUntilVisible(
      presenceBadge,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    final badgeDecoration =
        tester.widget<Container>(presenceBadge).decoration! as BoxDecoration;
    expect(badgeDecoration.color, const Color(0xFF5C7699));

    final conversation = find.byKey(
      ValueKey('conversation-${offlineListing.id}'),
    );
    await tester.ensureVisible(conversation);
    await tester.pumpAndSettle();
    await tester.tap(conversation);
    await tester.pumpAndSettle();
    expect(find.text('Offline · ${offlineListing.judul}'), findsOneWidget);
  });

  testWidgets('App wires an injected repository into the screen state', (
    WidgetTester tester,
  ) async {
    final injectedListing = sampleLapakItems.first.copyWith(
      id: 'injected-listing',
      judul: 'Lapak dari repository DI',
    );

    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(
          initialItems: [injectedListing],
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    final screenContext = tester.element(find.byType(AppShell));
    final viewModel = Provider.of<MainNavigationViewModel>(
      screenContext,
      listen: false,
    );
    await tester.pumpAndSettle();
    expect(viewModel.items.single.id, 'injected-listing');

    final listingTitle = find.text('Lapak dari repository DI');
    await tester.scrollUntilVisible(
      listingTitle,
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(listingTitle, findsWidgets);
  });

  testWidgets('Search and saved listings are reachable from the home page', (
    WidgetTester tester,
  ) async {
    final firstItem = sampleLapakItems.first;
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(initialItems: [firstItem]),
        favoriteListingsRepository: InMemoryFavoriteListingsRepository(
          initialIds: {firstItem.id},
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cari lapak'));
    await tester.pumpAndSettle();
    expect(find.text('Cari lapak warga'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Bengkel');
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lapak tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Lapak tersimpan'), findsOneWidget);
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    await tester.tap(find.text('Bengkel Motor Mas Budi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus dari favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Lapak dihapus dari favorit.'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada lapak tersimpan'), findsOneWidget);
  });

  testWidgets('Owner can manage, edit, and delete a locally stored listing', (
    WidgetTester tester,
  ) async {
    final ownedListing = sampleLapakItems.first.copyWith(id: 'owned-listing');
    final repository = InMemoryLapakRepository(initialItems: [ownedListing]);
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: repository,
        favoriteListingsRepository: InMemoryFavoriteListingsRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lapak saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lapak saya'));
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    final configureListing = find.byKey(
      const ValueKey('configure-listing-owned-listing'),
    );
    await tester.ensureVisible(configureListing);
    await tester.pumpAndSettle();
    await tester.tap(configureListing);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('listing-title')),
      'Bengkel Budi Baru',
    );
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final saveButton = find.text('Simpan perubahan');
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Budi Baru'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus lapak'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Anda belum memiliki lapak'), findsOneWidget);
  });

  testWidgets('Owner can change a listing availability setting', (
    WidgetTester tester,
  ) async {
    final ownedListing = sampleLapakItems.first.copyWith(id: 'status-listing');
    final repository = InMemoryLapakRepository(initialItems: [ownedListing]);
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: repository,
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lapak saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lapak saya'));
    await tester.pumpAndSettle();

    final statusSwitch = find.byKey(
      const ValueKey('listing-status-status-listing'),
    );
    await tester.ensureVisible(statusSwitch);
    await tester.pumpAndSettle();
    await tester.tap(statusSwitch);
    await tester.pumpAndSettle();

    expect((await repository.getById('status-listing'))!.isBuka, isFalse);
    expect(find.text('Lapak ditandai tutup sementara'), findsOneWidget);
  });

  testWidgets('Seller can complete a lapak task', (WidgetTester tester) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-tasks')));
    await tester.pumpAndSettle();
    expect(find.text('5 tugas belum selesai'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Konfirmasi pesanan nasi uduk'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-checkbox-task-1')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('tasks-list')),
      const Offset(0, 800),
    );
    await tester.pumpAndSettle();
    expect(find.text('4 tugas belum selesai'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Konfirmasi pesanan nasi uduk'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Konfirmasi pesanan nasi uduk'), findsOneWidget);
    expect(find.text('Info warga'), findsNothing);
  });

  testWidgets('Task category filters update tasks and show live progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-tasks')));
    await tester.pumpAndSettle();

    expect(find.text('0 / 5 selesai · 0%'), findsOneWidget);
    final lapakFilter = find.byKey(const ValueKey('task-filter-Lapak'));
    await tester.ensureVisible(lapakFilter);
    await tester.pumpAndSettle();
    await tester.tap(lapakFilter);
    await tester.pumpAndSettle();

    expect(find.text('Perbarui stok jajanan'), findsOneWidget);
    expect(find.text('Konfirmasi pesanan nasi uduk'), findsNothing);
  });

  testWidgets('Seller can create and delete a custom lapak task', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-tasks')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-title-input')),
      'Buat foto menu baru',
    );
    await tester.enterText(
      find.byKey(const Key('task-description-input')),
      'Foto produk untuk katalog lapak.',
    );
    await tester.tap(find.byKey(const Key('task-category-input')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Produk').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('6 tugas belum selesai'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Buat foto menu baru'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Buat foto menu baru'), findsOneWidget);

    final taskCard = find.ancestor(
      of: find.text('Buat foto menu baru'),
      matching: find.byType(Card),
    );
    final deleteTaskButton = find.descendant(
      of: taskCard,
      matching: find.byTooltip('Hapus tugas Buat foto menu baru'),
    );
    await tester.ensureVisible(deleteTaskButton);
    await tester.pumpAndSettle();
    await tester.tap(deleteTaskButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Buat foto menu baru'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('5 tugas belum selesai'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('5 tugas belum selesai'), findsOneWidget);
  });
}
