// ===========================================================================
// UNIT TEST — GetAnnouncements Use Case (Komprehensif)
// Menggunakan FakeRepository untuk isolasi murni tanpa IO/Network
// ===========================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_notify/features/announcements/domain/usecases/get_announcements.dart';

// ── Fake Repository ──────────────────────────────────────────────────────────
class FakeAnnouncementRepository implements AnnouncementRepository {
  FakeAnnouncementRepository({
    this.shouldFail = false,
    this.isEmpty = false,
    this.announcements,
    this.failureType = 'local',
  });

  final bool shouldFail;
  final bool isEmpty;
  final List<Announcement>? announcements;
  final String failureType;
  int callCount = 0;
  bool lastForceRefresh = false;

  @override
  Future<({List<Announcement> announcements, Failure? failure})>
  fetchAnnouncements({bool forceRefresh = false}) async {
    callCount++;
    lastForceRefresh = forceRefresh;

    if (shouldFail) {
      final failure = failureType == 'network'
          ? const NetworkFailure('Koneksi jaringan terputus')
          : const LocalFailure('Database error (simulasi)');
      return (announcements: <Announcement>[], failure: failure);
    }

    if (isEmpty) {
      return (announcements: <Announcement>[], failure: null);
    }

    final data =
        announcements ??
        [
          Announcement(
            id: '1',
            title: 'Jadwal UTS Semester Ganjil',
            body: 'UTS dilaksanakan luring di Gedung TI.',
            createdAt: DateTime(2026, 10, 10),
          ),
          Announcement(
            id: '2',
            title: 'Info Beasiswa Unggulan',
            body: 'Pendaftaran beasiswa dibuka sampai tanggal 30.',
            createdAt: DateTime(2026, 10, 15),
          ),
        ];

    return (announcements: data, failure: null);
  }
}

// ── Test Suite ───────────────────────────────────────────────────────────────
void main() {
  group('GetAnnouncements Use Case — Unit Tests Komprehensif', () {
    test(
      'Harus mengembalikan daftar pengumuman sukses dari repositori',
      () async {
        final repo = FakeAnnouncementRepository();
        final useCase = GetAnnouncements(repo);

        final result = await useCase.call();

        expect(result.failure, isNull);
        expect(result.announcements.length, 2);
        expect(result.announcements.first.id, '1');
        expect(result.announcements[1].title, 'Info Beasiswa Unggulan');
      },
    );

    test(
      'Harus meneruskan LocalFailure dari repositori tanpa melempar exception',
      () async {
        final repo = FakeAnnouncementRepository(shouldFail: true);
        final useCase = GetAnnouncements(repo);

        final result = await useCase.call();

        expect(result.announcements, isEmpty);
        expect(result.failure, isA<LocalFailure>());
        expect(result.failure?.message, 'Database error (simulasi)');
      },
    );

    test('Harus meneruskan NetworkFailure dari repositori tanpa melempar exception', () async {
      final repo = FakeAnnouncementRepository(
        shouldFail: true,
        failureType: 'network',
      );
      final useCase = GetAnnouncements(repo);

      final result = await useCase.call();

      expect(result.failure, isA<NetworkFailure>());
      expect(result.failure?.message, 'Koneksi jaringan terputus');
    });

    test(
      'Harus menangani skenario daftar kosong (zero items) dengan benar',
      () async {
        final repo = FakeAnnouncementRepository(isEmpty: true);
        final useCase = GetAnnouncements(repo);

        final result = await useCase.call();

        expect(result.failure, isNull);
        expect(result.announcements, isEmpty);
      },
    );

    test('Harus meneruskan parameter forceRefresh ke repositori', () async {
      final repo = FakeAnnouncementRepository();
      final useCase = GetAnnouncements(repo);

      await useCase.call(forceRefresh: true);

      expect(repo.lastForceRefresh, isTrue);
      expect(repo.callCount, 1);
    });

    test(
      'forceRefresh default harus bernilai false saat tidak di-set',
      () async {
        final repo = FakeAnnouncementRepository();
        final useCase = GetAnnouncements(repo);

        await useCase.call();

        expect(repo.lastForceRefresh, isFalse);
      },
    );

    test('Use case harus dapat dipanggil berulang kali tanpa error', () async {
      final repo = FakeAnnouncementRepository();
      final useCase = GetAnnouncements(repo);

      final result1 = await useCase.call();
      final result2 = await useCase.call();
      final result3 = await useCase.call();

      expect(result1.failure, isNull);
      expect(result2.failure, isNull);
      expect(result3.failure, isNull);
      expect(repo.callCount, 3);
    });

    test('Repositori kustom dengan satu item harus melewati use case tanpa modifikasi', () async {
      final customAnnouncement = [
        Announcement(
          id: 'custom-99',
          title: 'Pengumuman Khusus',
          body: 'Konten khusus',
          createdAt: DateTime(2026, 11, 1),
        ),
      ];
      final repo = FakeAnnouncementRepository(
        announcements: customAnnouncement,
      );
      final useCase = GetAnnouncements(repo);

      final result = await useCase.call();

      expect(result.announcements.length, 1);
      expect(result.announcements.first.id, 'custom-99');
      expect(result.announcements.first.title, 'Pengumuman Khusus');
    });
  });
}
