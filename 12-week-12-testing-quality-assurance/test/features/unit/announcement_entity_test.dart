// ===========================================================================
// UNIT TEST — Announcement Entity & Domain Model
// Memverifikasi properti, kesetaraan, dan perilaku pure domain object
// ===========================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';

void main() {
  group('Announcement Entity — Unit Tests', () {
    final now = DateTime(2026, 11, 15, 10, 0, 0);

    test('Harus membuat objek Announcement dengan properti yang benar', () {
      final announcement = Announcement(
        id: 'ann-001',
        title: 'Jadwal UTS Semester Ganjil',
        body: 'Pelaksanaan UTS di Gedung TI lantai 2.',
        createdAt: now,
      );

      expect(announcement.id, 'ann-001');
      expect(announcement.title, 'Jadwal UTS Semester Ganjil');
      expect(announcement.body, 'Pelaksanaan UTS di Gedung TI lantai 2.');
      expect(announcement.createdAt, now);
    });

    test('Dua objek const Announcement dengan data sama memiliki nilai properti identik', () {
      final a1 = Announcement(
        id: 'x1',
        title: 'Judul Sama',
        body: 'Isi Sama',
        createdAt: now,
      );
      final a2 = Announcement(
        id: 'x1',
        title: 'Judul Sama',
        body: 'Isi Sama',
        createdAt: now,
      );

      expect(a1.id, equals(a2.id));
      expect(a1.title, equals(a2.title));
      expect(a1.body, equals(a2.body));
      expect(a1.createdAt, equals(a2.createdAt));
    });

    test('Dua objek Announcement dengan id berbeda tidak boleh equal', () {
      final a1 = Announcement(
        id: 'id-A',
        title: 'Judul',
        body: 'Isi',
        createdAt: now,
      );
      final a2 = Announcement(
        id: 'id-B',
        title: 'Judul',
        body: 'Isi',
        createdAt: now,
      );

      expect(a1, isNot(equals(a2)));
    });

    test(
      'Properti id tidak boleh berupa string kosong pada penggunaan normal',
      () {
        final announcement = Announcement(
          id: 'valid-id',
          title: 'Judul',
          body: 'Isi',
          createdAt: now,
        );

        expect(announcement.id.isNotEmpty, isTrue);
      },
    );

    test('Daftar Announcement harus dapat diurutkan berdasarkan createdAt descending', () {
      final older = Announcement(
        id: '1',
        title: 'Lama',
        body: 'Isi lama',
        createdAt: DateTime(2026, 10, 1),
      );
      final newer = Announcement(
        id: '2',
        title: 'Baru',
        body: 'Isi baru',
        createdAt: DateTime(2026, 11, 1),
      );

      final list = [older, newer];
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      expect(list.first.id, '2'); // Yang terbaru harus di depan
      expect(list.last.id, '1');
    });
  });
}
