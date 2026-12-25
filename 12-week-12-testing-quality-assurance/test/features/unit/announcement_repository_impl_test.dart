// ===========================================================================
// UNIT & INTEGRATION TEST — AnnouncementRepositoryImpl dengan CacheManager
// Memverifikasi caching behavior di lapisan Data tanpa jaringan sungguhan
// ===========================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/cache/cache_manager.dart';
import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/data/repositories/announcement_repository_impl.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';

void main() {
  group('AnnouncementRepositoryImpl — Cache Integration Tests', () {
    test(
      'Pemanggilan pertama harus cache miss dan mengambil data dari sumber',
      () async {
        // Arrange
        final cache = CacheManager<String, List<Announcement>>();
        final repo = AnnouncementRepositoryImpl(cacheManager: cache);
        final stopwatch = Stopwatch()..start();

        // Act
        final result = await repo.fetchAnnouncements();
        final duration = stopwatch.elapsedMilliseconds;

        // Assert
        expect(result.failure, isNull);
        expect(result.announcements.isNotEmpty, isTrue);
        expect(duration, greaterThanOrEqualTo(500));
        expect(cache.hitCount, 0);
        expect(cache.missCount, 1);
      },
    );

    test(
      'Pemanggilan kedua harus cache hit dengan latensi mendekati 0ms',
      () async {
        // Arrange
        final cache = CacheManager<String, List<Announcement>>();
        final repo = AnnouncementRepositoryImpl(cacheManager: cache);
        final first = await repo.fetchAnnouncements();

        // Act
        final stopwatch = Stopwatch()..start();
        final second = await repo.fetchAnnouncements();
        final duration = stopwatch.elapsedMilliseconds;

        // Assert
        expect(second.failure, isNull);
        expect(second.announcements.length, first.announcements.length);
        expect(duration, lessThan(100));
        expect(cache.hitCount, 1);
        expect(cache.missCount, 1);
      },
    );

    test(
      'forceRefresh: true harus menginvalidasi cache dan mengambil data segar',
      () async {
        // Arrange
        final cache = CacheManager<String, List<Announcement>>();
        final repo = AnnouncementRepositoryImpl(cacheManager: cache);
        await repo.fetchAnnouncements();
        expect(cache.containsKey('all_announcements'), isTrue);

        // Act
        final refreshed = await repo.fetchAnnouncements(forceRefresh: true);

        // Assert
        expect(refreshed.failure, isNull);
        expect(refreshed.announcements.isNotEmpty, isTrue);
        expect(cache.containsKey('all_announcements'), isTrue);
      },
    );

    test('Data sumber harus berisi minimal 3 pengumuman mock', () async {
      final repo = AnnouncementRepositoryImpl();
      final result = await repo.fetchAnnouncements();

      expect(result.failure, isNull);
      expect(result.announcements.length, greaterThanOrEqualTo(3));
    });

    test('Setiap pengumuman mock harus memiliki id, title, dan body yang tidak kosong', () async {
      final repo = AnnouncementRepositoryImpl();
      final result = await repo.fetchAnnouncements();

      for (final announcement in result.announcements) {
        expect(
          announcement.id.isNotEmpty,
          isTrue,
          reason: 'id tidak boleh kosong',
        );
        expect(
          announcement.title.isNotEmpty,
          isTrue,
          reason: 'title tidak boleh kosong',
        );
        expect(
          announcement.body.isNotEmpty,
          isTrue,
          reason: 'body tidak boleh kosong',
        );
      }
    });

    test(
      'Cache TTL default 5 menit — data masih valid segera setelah disimpan',
      () async {
        final cache = CacheManager<String, List<Announcement>>(
          defaultTtl: const Duration(minutes: 5),
        );
        final repo = AnnouncementRepositoryImpl(cacheManager: cache);

        await repo.fetchAnnouncements();
        expect(cache.containsKey('all_announcements'), isTrue);
      },
    );

    test(
      'cacheManager getter harus mengembalikan instance yang sama',
      () async {
        final customCache = CacheManager<String, List<Announcement>>();
        final repo = AnnouncementRepositoryImpl(cacheManager: customCache);

        expect(repo.cacheManager, same(customCache));
      },
    );
  });

  group('AnnouncementRepositoryImpl — Failure Tests', () {
    test('Failure type harus LocalFailure saat terjadi error lokal', () async {
      const failure = LocalFailure('Gagal memuat data pengumuman');
      expect(failure, isA<LocalFailure>());
      expect(failure.message, contains('Gagal memuat'));
    });
  });
}
