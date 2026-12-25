// ===========================================================================
// UNIT TEST — Failures Domain Model
// Memverifikasi sealed class hierarchy, tipe, dan pesan error
// ===========================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/failures.dart';

void main() {
  group('Failure Sealed Class Hierarchy — Unit Tests', () {
    test('LocalFailure harus mewarisi Failure dengan pesan yang benar', () {
      const failure = LocalFailure('Database tidak tersedia');
      expect(failure, isA<Failure>());
      expect(failure, isA<LocalFailure>());
      expect(failure.message, 'Database tidak tersedia');
    });

    test('NetworkFailure harus mewarisi Failure dengan pesan yang benar', () {
      const failure = NetworkFailure('Koneksi internet terputus');
      expect(failure, isA<Failure>());
      expect(failure, isA<NetworkFailure>());
      expect(failure.message, 'Koneksi internet terputus');
    });

    test('AiServiceFailure harus mewarisi Failure dengan pesan yang benar', () {
      const failure = AiServiceFailure('Layanan AI tidak merespons');
      expect(failure, isA<Failure>());
      expect(failure, isA<AiServiceFailure>());
      expect(failure.message, 'Layanan AI tidak merespons');
    });

    test('LocalFailure dan NetworkFailure bukan tipe yang sama', () {
      const local = LocalFailure('Local');
      const network = NetworkFailure('Network');

      expect(local, isNot(isA<NetworkFailure>()));
      expect(network, isNot(isA<LocalFailure>()));
    });

    test('Pattern matching sealed class harus berjalan tanpa else branch', () {
      const Failure failure = LocalFailure('test');

      final label = switch (failure) {
        LocalFailure() => 'local',
        NetworkFailure() => 'network',
        AiServiceFailure() => 'ai',
      };

      expect(label, 'local');
    });

    test('Pesan failure harus dapat dibaca melalui base class reference', () {
      final List<Failure> failures = [
        const LocalFailure('error local'),
        const NetworkFailure('error network'),
        const AiServiceFailure('error ai'),
      ];

      final messages = failures.map((f) => f.message).toList();
      expect(messages, contains('error local'));
      expect(messages, contains('error network'));
      expect(messages, contains('error ai'));
    });
  });
}
