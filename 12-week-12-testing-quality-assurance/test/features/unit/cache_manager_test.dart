// ===========================================================================
// UNIT TEST — CacheManager (Komprehensif - Week 12 QA Edition)
// Mencakup semua skenario TTL, hit/miss, invalidation, dan clear
// ===========================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/cache/cache_manager.dart';

void main() {
  group('CacheManager<String, String> — Unit Tests', () {
    late CacheManager<String, String> cache;

    setUp(() {
      cache = CacheManager<String, String>(
        defaultTtl: const Duration(milliseconds: 200),
      );
    });

    test('Cache kosong awal — semua get harus miss', () {
      expect(cache.get('key1'), isNull);
      expect(cache.missCount, 1);
      expect(cache.hitCount, 0);
    });

    test('Cache hit — set kemudian get berhasil dalam TTL', () {
      cache.set('key1', 'value1');
      final result = cache.get('key1');
      expect(result, 'value1');
      expect(cache.hitCount, 1);
      expect(cache.missCount, 0);
    });

    test('Cache miss — data kedaluwarsa setelah TTL', () async {
      cache.set('temp', 'data');
      expect(cache.get('temp'), 'data');

      await Future.delayed(const Duration(milliseconds: 250));
      expect(cache.get('temp'), isNull);
      expect(cache.missCount, 1);
    });

    test('Invalidate manual — data terhapus langsung', () {
      cache.set('item', 'data');
      expect(cache.containsKey('item'), isTrue);

      cache.invalidate('item');
      expect(cache.containsKey('item'), isFalse);
      expect(cache.get('item'), isNull);
    });

    test('Clear — semua entri terhapus dan statistik direset', () {
      cache.set('a', '1');
      cache.set('b', '2');
      cache.get('a');
      cache.get('c'); // miss

      cache.clear();

      expect(cache.get('a'), isNull);
      expect(cache.get('b'), isNull);
      expect(cache.hitCount, 0);
      expect(cache.missCount, 2); // 2 miss dari get setelah clear
    });

    test('Hit rate — 2 hit 1 miss → ~66.67%', () {
      cache.set('a', '1');
      cache.set('b', '2');
      cache.get('a'); // hit
      cache.get('b'); // hit
      cache.get('c'); // miss

      expect(cache.hitCount, 2);
      expect(cache.missCount, 1);
      expect(cache.totalRequests, 3);
      expect(cache.hitRate, closeTo(66.66, 0.1));
    });

    test('Hit rate — 100% saat tidak ada miss', () {
      cache.set('x', 'data');
      cache.get('x');
      expect(cache.hitRate, 100.0);
    });

    test('Hit rate — 0% saat tidak ada hit sama sekali', () {
      cache.get('nonexistent');
      expect(cache.hitRate, 0.0);
    });

    test('Hit rate — 0.0 saat belum ada request', () {
      expect(cache.hitRate, 0.0);
    });

    test('containsKey — false untuk kunci yang tidak ada', () {
      expect(cache.containsKey('ghost'), isFalse);
    });

    test('containsKey — false setelah data kedaluwarsa', () async {
      cache.set('expire_me', 'gone');
      expect(cache.containsKey('expire_me'), isTrue);

      await Future.delayed(const Duration(milliseconds: 250));
      expect(cache.containsKey('expire_me'), isFalse);
    });

    test('TTL kustom per-entri — override default TTL', () async {
      // Simpan dengan TTL sangat pendek (50ms)
      cache.set('short', 'live_short', ttl: const Duration(milliseconds: 50));
      // Simpan dengan TTL standar (200ms)
      cache.set('long', 'live_long');

      await Future.delayed(const Duration(milliseconds: 100));

      expect(cache.get('short'), isNull); // sudah expired
      expect(cache.get('long'), 'live_long'); // masih valid
    });

    test(
      'Overwrite — set ulang kunci yang sama memperbarui nilai dan TTL',
      () async {
        cache.set('key', 'value_old');
        cache.set('key', 'value_new');

        expect(cache.get('key'), 'value_new');
      },
    );
  });

  group('CacheManager<String, int> — Multi-type test', () {
    test('Harus menyimpan dan membaca nilai integer dengan benar', () {
      final cache = CacheManager<String, int>();
      cache.set('count', 42);
      expect(cache.get('count'), 42);
    });

    test('Harus menyimpan nilai 0 dan tidak dianggap null/miss', () {
      final cache = CacheManager<String, int>();
      cache.set('zero', 0);
      expect(cache.get('zero'), 0);
      expect(cache.hitCount, 1);
    });
  });
}
