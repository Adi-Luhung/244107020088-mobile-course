// ===========================================================================
// WIDGET TEST — AnnouncementCardItem Widget
// Memverifikasi rendering kartu individual, RepaintBoundary, dan AI button
// ===========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/presentation/widgets/announcement_card_item.dart';

Widget buildCard(Announcement announcement) {
  return ProviderScope(
    child: MaterialApp(
      home: Scaffold(body: AnnouncementCardItem(announcement: announcement)),
    ),
  );
}

void main() {
  final testAnnouncement = Announcement(
    id: 'test-001',
    title: 'Info Jadwal Kuliah Pengganti',
    body: 'Kuliah hari Senin digantikan ke Lab A2 pukul 13.00 WIB.',
    createdAt: DateTime(2026, 11, 1),
  );

  group('AnnouncementCardItem Widget Tests', () {
    testWidgets('Harus merender judul pengumuman dengan benar', (tester) async {
      await tester.pumpWidget(buildCard(testAnnouncement));
      await tester.pumpAndSettle();

      expect(find.text('Info Jadwal Kuliah Pengganti'), findsOneWidget);
    });

    testWidgets('Harus merender body/deskripsi pengumuman dengan benar', (
      tester,
    ) async {
      await tester.pumpWidget(buildCard(testAnnouncement));
      await tester.pumpAndSettle();

      expect(
        find.text('Kuliah hari Senin digantikan ke Lab A2 pukul 13.00 WIB.'),
        findsOneWidget,
      );
    });

    testWidgets('Harus merender ikon kampanye (campaign) sebagai avatar', (
      tester,
    ) async {
      await tester.pumpWidget(buildCard(testAnnouncement));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.campaign), findsOneWidget);
    });

    testWidgets(
      'Harus merender tombol AI (auto_awesome) dengan key yang sesuai id',
      (tester) async {
        await tester.pumpWidget(buildCard(testAnnouncement));
        await tester.pumpAndSettle();

        expect(
          find.byKey(Key('summarize_ai_button_${testAnnouncement.id}')),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
      },
    );

    testWidgets(
      'Harus dibungkus dengan RepaintBoundary untuk optimasi rendering',
      (tester) async {
        await tester.pumpWidget(buildCard(testAnnouncement));
        await tester.pumpAndSettle();

        expect(find.byType(RepaintBoundary), findsAtLeastNWidgets(1));
      },
    );

    testWidgets('Harus merender Card widget sebagai container utama', (
      tester,
    ) async {
      await tester.pumpWidget(buildCard(testAnnouncement));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('Judul harus dirender dalam style bold', (tester) async {
      await tester.pumpWidget(buildCard(testAnnouncement));
      await tester.pumpAndSettle();

      final titleWidget = tester.widget<Text>(
        find.text('Info Jadwal Kuliah Pengganti'),
      );
      expect(titleWidget.style?.fontWeight, FontWeight.bold);
    });
  });
}
