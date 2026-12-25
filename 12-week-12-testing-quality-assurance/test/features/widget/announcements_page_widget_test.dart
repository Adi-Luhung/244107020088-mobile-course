// ===========================================================================
// WIDGET TEST — AnnouncementsPage (Komprehensif)
// Memverifikasi rendering UI, interaksi user, state management, dan error handling
// ===========================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/presentation/pages/announcements_page.dart';
import 'package:campus_notify/features/announcements/presentation/providers/announcements_providers.dart';

// ── Helper: Build widget dengan override ─────────────────────────────────────
Widget buildTestApp({required List<dynamic> overrides}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: const MaterialApp(home: AnnouncementsPage()),
  );
}

final _sampleAnnouncements = [
  Announcement(
    id: '1',
    title: 'Pengumuman KRS Semester Ganjil',
    body: 'Pengisian KRS dibuka mulai tanggal 1 sampai 10 September.',
    createdAt: DateTime(2026, 9, 1),
  ),
  Announcement(
    id: '2',
    title: 'Beasiswa Prestasi Akademik',
    body: 'Pendaftaran beasiswa untuk mahasiswa berprestasi.',
    createdAt: DateTime(2026, 9, 5),
  ),
  Announcement(
    id: '3',
    title: 'Workshop Flutter Lanjutan',
    body: 'Workshop belajar Flutter bersama praktisi industri.',
    createdAt: DateTime(2026, 9, 10),
  ),
];

// ── Test Suite ───────────────────────────────────────────────────────────────
void main() {
  group('AnnouncementsPage Widget Tests — Rendering', () {
    testWidgets('Harus menampilkan AppBar dengan judul "Pengumuman Akademik"', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengumuman Akademik'), findsOneWidget);
    });

    testWidgets('Harus menampilkan semua judul pengumuman dari mock data', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengumuman KRS Semester Ganjil'), findsOneWidget);
      expect(find.text('Beasiswa Prestasi Akademik'), findsOneWidget);
      expect(find.text('Workshop Flutter Lanjutan'), findsOneWidget);
    });

    testWidgets(
      'Harus menampilkan TextField search bar dengan key "search_text_field"',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            overrides: [
              announcementsStateProvider.overrideWith(
                (_) => Future.value(_sampleAnnouncements),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('search_text_field')), findsOneWidget);
      },
    );

    testWidgets('Harus menampilkan FAB Tanya AI dengan key "ai_chat_fab"', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ai_chat_fab')), findsOneWidget);
      expect(find.text('Tanya AI'), findsOneWidget);
    });

    testWidgets(
      'Harus menampilkan CircularProgressIndicator saat data loading',
      (tester) async {
        final completer = Completer<List<Announcement>>();
        await tester.pumpWidget(
          buildTestApp(
            overrides: [
              announcementsStateProvider.overrideWith((_) => completer.future),
            ],
          ),
        );
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'Harus menampilkan pesan error dan tombol Coba Lagi saat terjadi kesalahan',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            overrides: [
              announcementsStateProvider.overrideWith(
                (_) => Future.error(Exception('Koneksi gagal')),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.error_outline), findsOneWidget);
        expect(find.text('Coba Lagi'), findsOneWidget);
      },
    );

    testWidgets(
      'Harus menampilkan empty state "Belum ada catatan pengumuman" saat data kosong',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            overrides: [
              announcementsStateProvider.overrideWith((_) => Future.value([])),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('empty_state_container')), findsOneWidget);
        expect(find.text('Belum ada catatan pengumuman.'), findsOneWidget);
        expect(find.byIcon(Icons.inbox), findsOneWidget);
      },
    );
  });

  group('AnnouncementsPage Widget Tests — Search Interaction', () {
    testWidgets('Mengetik query harus memfilter daftar pengumuman', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const Key('search_text_field'));
      await tester.enterText(searchField, 'krs');
      await tester.pumpAndSettle();

      expect(find.text('Pengumuman KRS Semester Ganjil'), findsOneWidget);
      expect(find.text('Beasiswa Prestasi Akademik'), findsNothing);
      expect(find.text('Workshop Flutter Lanjutan'), findsNothing);
    });

    testWidgets('Pencarian case-insensitive harus berhasil di UI', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const Key('search_text_field'));
      await tester.enterText(searchField, 'BEASISWA');
      await tester.pumpAndSettle();

      expect(find.text('Beasiswa Prestasi Akademik'), findsOneWidget);
      expect(find.text('Pengumuman KRS Semester Ganjil'), findsNothing);
    });

    testWidgets(
      'Pencarian tidak cocok harus menampilkan empty state dengan pesan pencarian',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            overrides: [
              announcementsStateProvider.overrideWith(
                (_) => Future.value(_sampleAnnouncements),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        final searchField = find.byKey(const Key('search_text_field'));
        await tester.enterText(searchField, 'zzz-tidak-ada');
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('empty_state_container')), findsOneWidget);
        expect(
          find.text('Tidak ditemukan pengumuman untuk "zzz-tidak-ada"'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.search_off), findsOneWidget);
      },
    );

    testWidgets(
      'Tombol clear harus mengosongkan query dan menampilkan semua pengumuman kembali',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            overrides: [
              announcementsStateProvider.overrideWith(
                (_) => Future.value(_sampleAnnouncements),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        final searchField = find.byKey(const Key('search_text_field'));
        await tester.enterText(searchField, 'beasiswa');
        await tester.pumpAndSettle();

        expect(find.text('Beasiswa Prestasi Akademik'), findsOneWidget);
        expect(find.text('Pengumuman KRS Semester Ganjil'), findsNothing);

        final clearButton = find.byKey(const Key('clear_search_button'));
        expect(clearButton, findsOneWidget);
        await tester.tap(clearButton);
        await tester.pumpAndSettle();

        expect(find.text('Pengumuman KRS Semester Ganjil'), findsOneWidget);
        expect(find.text('Beasiswa Prestasi Akademik'), findsOneWidget);
        expect(find.text('Workshop Flutter Lanjutan'), findsOneWidget);
      },
    );

    testWidgets('Tombol clear tidak muncul saat search bar kosong', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('clear_search_button')), findsNothing);
    });
  });

  group('AnnouncementsPage Widget Tests — AppBar Actions', () {
    testWidgets('Tombol AI Assistant di AppBar harus ada', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('ai_assistant_appbar_button')),
        findsOneWidget,
      );
    });

    testWidgets('Tombol Refresh di AppBar harus ada', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            announcementsStateProvider.overrideWith(
              (_) => Future.value(_sampleAnnouncements),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });
  });
}
