// ===========================================================================
// UNIT TEST — SearchAnnouncements Use Case (Komprehensif)
// Memverifikasi logika filter synchronous + asynchronous (isolate)
// ===========================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/usecases/search_announcements.dart';

void main() {
  group('SearchAnnouncements Use Case — Unit Tests', () {
    const searchUseCase = SearchAnnouncements();

    final dummyList = [
      Announcement(
        id: '1',
        title: 'Jadwal Ujian Tengah Semester Ganjil',
        body:
            'Pelaksanaan UTS akan diselenggarakan secara luring di Gedung TI.',
        createdAt: DateTime(2026, 10, 1),
      ),
      Announcement(
        id: '2',
        title: 'Pendaftaran Beasiswa Unggulan',
        body:
            'Batas akhir pengumpulan berkas administrasi beasiswa tanggal 30.',
        createdAt: DateTime(2026, 10, 5),
      ),
      Announcement(
        id: '3',
        title: 'Workshop Flutter & AI Coding',
        body: 'Belajar arsitektur Flutter bersama praktisi industri.',
        createdAt: DateTime(2026, 10, 10),
      ),
      Announcement(
        id: '4',
        title: 'Info Jadwal Kuliah Pengganti',
        body: 'Kuliah hari Senin diganti ke hari Rabu pukul 13.00 WIB.',
        createdAt: DateTime(2026, 10, 12),
      ),
    ];

    // ── Synchronous Tests ────────────────────────────────────────────────────

    test('Query kosong harus mengembalikan semua pengumuman', () {
      final result = searchUseCase(announcements: dummyList, query: '');
      expect(result.length, 4);
    });

    test('Query berisi spasi saja harus mengembalikan semua pengumuman', () {
      final result = searchUseCase(announcements: dummyList, query: '   ');
      expect(result.length, 4);
    });

    test('Pencarian harus case-insensitive — huruf kecil', () {
      final result = searchUseCase(announcements: dummyList, query: 'uts');
      expect(result.length, 1);
      expect(result.first.id, '1');
    });

    test('Pencarian harus case-insensitive — huruf besar', () {
      final result = searchUseCase(announcements: dummyList, query: 'BEASISWA');
      expect(result.length, 1);
      expect(result.first.id, '2');
    });

    test('Pencarian harus case-insensitive — huruf campuran', () {
      final result = searchUseCase(announcements: dummyList, query: 'fLuTtEr');
      expect(result.length, 1);
      expect(result.first.id, '3');
    });

    test('Pencarian di body/deskripsi harus berhasil', () {
      final result = searchUseCase(
        announcements: dummyList,
        query: 'Gedung TI',
      );
      expect(result.length, 1);
      expect(result.first.id, '1');
    });

    test('Pencarian yang tidak cocok harus mengembalikan list kosong', () {
      final result = searchUseCase(
        announcements: dummyList,
        query: 'tidak-ada-sama-sekali',
      );
      expect(result, isEmpty);
    });

    test('Query "jadwal" harus cocok dengan dua pengumuman yang berbeda', () {
      final result = searchUseCase(announcements: dummyList, query: 'jadwal');
      // id 1 (Jadwal Ujian) dan id 4 (Jadwal Kuliah Pengganti)
      expect(result.length, 2);
      final ids = result.map((a) => a.id).toSet();
      expect(ids.contains('1'), isTrue);
      expect(ids.contains('4'), isTrue);
    });

    test('Pencarian pada list kosong harus mengembalikan list kosong', () {
      final result = searchUseCase(announcements: [], query: 'uts');
      expect(result, isEmpty);
    });

    test('Query dengan satu karakter harus bekerja dengan benar', () {
      // 'a' muncul di hampir semua judul, pastikan tidak crash
      final result = searchUseCase(announcements: dummyList, query: 'a');
      expect(result, isNotEmpty);
    });

    // ── Asynchronous Isolate Tests ───────────────────────────────────────────

    test(
      'executeInIsolate — query kosong harus mengembalikan semua pengumuman',
      () async {
        final result = await searchUseCase.executeInIsolate(
          announcements: dummyList,
          query: '',
        );
        expect(result.length, 4);
      },
    );

    test(
      'executeInIsolate — pencarian "flutter" harus menemukan 1 hasil',
      () async {
        final result = await searchUseCase.executeInIsolate(
          announcements: dummyList,
          query: 'flutter',
        );
        expect(result.length, 1);
        expect(result.first.id, '3');
      },
    );

    test('executeInIsolate — pencarian yang tidak cocok harus mengembalikan list kosong', () async {
      final result = await searchUseCase.executeInIsolate(
        announcements: dummyList,
        query: 'xxxxxxx',
      );
      expect(result, isEmpty);
    });

    test(
      'executeInIsolate — hasil harus konsisten dengan pemanggilan sinkron',
      () async {
        const query = 'jadwal';
        final syncResult = searchUseCase(
          announcements: dummyList,
          query: query,
        );
        final asyncResult = await searchUseCase.executeInIsolate(
          announcements: dummyList,
          query: query,
        );

        expect(asyncResult.length, syncResult.length);
        final syncIds = syncResult.map((a) => a.id).toList()..sort();
        final asyncIds = asyncResult.map((a) => a.id).toList()..sort();
        expect(asyncIds, syncIds);
      },
    );
  });
}
