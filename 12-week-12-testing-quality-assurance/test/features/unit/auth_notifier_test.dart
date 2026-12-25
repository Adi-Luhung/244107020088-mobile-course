// ===========================================================================
// UNIT TEST — AuthNotifier dengan FakeAuthRepository (Week 12 QA)
// Memverifikasi state awal, login sukses, kegagalan validasi, dan logout
// tanpa ketergantungan pada FlutterSecureStorage atau jaringan sungguhan
// ===========================================================================

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_notify/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.initialToken});

  String? initialToken;
  int loginCalls = 0;
  int logoutCalls = 0;

  @override
  Future<String?> getAccessToken() async => initialToken;

  @override
  Future<({Failure? failure, bool success})> login(
    String email,
    String password,
  ) async {
    loginCalls++;
    if (!email.contains('@') || password.length < 6) {
      return (
        success: false,
        failure: const NetworkFailure('Email atau kata sandi tidak valid'),
      );
    }
    initialToken = 'token-$email';
    return (success: true, failure: null);
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    initialToken = null;
  }
}

void main() {
  group('AuthNotifier — Unit Tests dengan FakeAuthRepository', () {
    test(
      'build() mengembalikan false jika belum ada token tersimpan',
      () async {
        // Arrange
        final fakeRepo = FakeAuthRepository(initialToken: null);
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        // Act
        final isLoggedIn = await container.read(authStateProvider.future);

        // Assert
        expect(isLoggedIn, isFalse);
      },
    );

    test('build() mengembalikan true jika token sudah tersimpan', () async {
      // Arrange
      final fakeRepo = FakeAuthRepository(initialToken: 'valid-token');
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      // Act
      final isLoggedIn = await container.read(authStateProvider.future);

      // Assert
      expect(isLoggedIn, isTrue);
    });

    test(
      'login() dengan kredensial valid mengubah state menjadi true',
      () async {
        // Arrange
        final fakeRepo = FakeAuthRepository(initialToken: null);
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        await container.read(authStateProvider.future);

        // Act
        await container
            .read(authStateProvider.notifier)
            .login('mahasiswa@polinema.ac.id', 'secret123');
        final isLoggedIn = await container.read(authStateProvider.future);

        // Assert
        expect(fakeRepo.loginCalls, 1);
        expect(isLoggedIn, isTrue);
      },
    );

    test(
      'login() dengan kredensial tidak valid menghasilkan AsyncError',
      () async {
        // Arrange
        final fakeRepo = FakeAuthRepository(initialToken: null);
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        await container.read(authStateProvider.future);

        // Act
        await container
            .read(authStateProvider.notifier)
            .login('bukan-email', '123');
        final state = container.read(authStateProvider);

        // Assert
        expect(fakeRepo.loginCalls, 1);
        expect(state.hasError, isTrue);
        expect(
          state.error.toString(),
          contains('Email atau kata sandi tidak valid'),
        );
      },
    );

    test('logout() menghapus token dan mengubah state menjadi false', () async {
      // Arrange
      final fakeRepo = FakeAuthRepository(initialToken: 'valid-token');
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      expect(await container.read(authStateProvider.future), isTrue);

      // Act
      await container.read(authStateProvider.notifier).logout();
      final isLoggedIn = await container.read(authStateProvider.future);

      // Assert
      expect(fakeRepo.logoutCalls, 1);
      expect(isLoggedIn, isFalse);
    });
  });
}
