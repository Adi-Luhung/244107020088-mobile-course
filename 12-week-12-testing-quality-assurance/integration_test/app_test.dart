// ===========================================================================
// INTEGRATION TEST — Alur Utama Campus Notify (Week 12 QA)
// Menggunakan IntegrationTestWidgetsFlutterBinding dan FakeAuthRepository
// Jalankan pada perangkat/emulator:
//   flutter test integration_test/app_test.dart -d <device_id>
// ===========================================================================

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_notify/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_notify/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class _FakeAuthenticatedRepository implements AuthRepository {
  String? _token = 'fake-integration-token';

  @override
  Future<String?> getAccessToken() async => _token;

  @override
  Future<({Failure? failure, bool success})> login(
    String email,
    String password,
  ) async {
    if (!email.contains('@') || password.length < 6) {
      return (
        success: false,
        failure: const NetworkFailure('Email atau kata sandi tidak valid'),
      );
    }
    _token = 'fake-integration-token';
    return (success: true, failure: null);
  }

  @override
  Future<void> logout() async {
    _token = null;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Campus Notify — Integration Tests', () {
    testWidgets(
      'Pengguna terautentikasi dapat melihat, mencari, mengosongkan pencarian, dan membuka Asisten AI',
      (tester) async {
        // Arrange: jalankan aplikasi utama dengan repositori autentikasi tiruan
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(
                _FakeAuthenticatedRepository(),
              ),
            ],
            child: const CampusNotifyCleanApp(),
          ),
        );

        // Tunggu pemuatan awal autentikasi & data pengumuman
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Assert: halaman utama pengumuman tampil
        expect(find.text('Pengumuman Akademik'), findsOneWidget);
        expect(
          find.text('Jadwal Ujian Tengah Semester Ganjil'),
          findsOneWidget,
        );

        // Act: ketik kata kunci pencarian
        final searchField = find.byKey(const Key('search_text_field'));
        expect(searchField, findsOneWidget);
        await tester.enterText(searchField, 'beasiswa');
        await tester.pumpAndSettle();

        // Assert: hanya pengumuman beasiswa yang muncul
        expect(find.text('Pendaftaran Beasiswa Unggulan'), findsOneWidget);
        expect(find.text('Jadwal Ujian Tengah Semester Ganjil'), findsNothing);

        // Act: uji kasus tepi pencarian tidak cocok
        await tester.enterText(searchField, 'tidak-ada-pengumuman-xyz');
        await tester.pumpAndSettle();

        // Assert: empty state informatif muncul
        expect(find.byKey(const Key('empty_state_container')), findsOneWidget);
        expect(
          find.text(
            'Tidak ditemukan pengumuman untuk "tidak-ada-pengumuman-xyz"',
          ),
          findsOneWidget,
        );

        // Act: tekan tombol clear pencarian
        await tester.tap(find.byKey(const Key('clear_search_button')));
        await tester.pumpAndSettle();

        // Assert: daftar awal kembali tampil
        expect(
          find.text('Jadwal Ujian Tengah Semester Ganjil'),
          findsOneWidget,
        );

        // Act: navigasi ke halaman Asisten AI melalui FAB
        await tester.tap(find.byKey(const Key('ai_chat_fab')));
        await tester.pumpAndSettle();

        // Assert: halaman chat AI terbuka
        expect(find.text('Asisten AI Kampus'), findsOneWidget);
        expect(find.byKey(const Key('chat_input_field')), findsOneWidget);
      },
    );
  });
}
