# Laporan Praktikum Pemrograman Mobile
## #12 | Pengujian dan Jaminan Kualitas (Testing & Quality Assurance)

* **Nama Mahasiswa:** Adi Luhung
* **NIM:** 244107020088
* **Kelas:** TI-3D
* **Referensi Modul:** [Codelab Minggu 12 – Pengujian dan Jaminan Kualitas](https://jti-polinema.github.io/flutter-codelab/12-minggu-12-testing-quality-assurance/index.html)

---

## 1. Ringkasan Implementasi QA

Pada praktikum Minggu ke-12 ini, aplikasi **Campus Notify** dilengkapi dengan rangkaian pengujian otomatis yang mengikuti prinsip *Arrange–Act–Assert*, pengelompokan kasus menggunakan `group(...)`, pemisahan dependensi melalui *fake repository*, pengujian widget tanpa `Future.delayed` tetap, pengujian integrasi end-to-end, serta evaluasi cakupan kode (`coverage/lcov.info`):

* **Unit Testing:** Pengujian terisolasi untuk `Announcement`, `Failure` (*sealed class*), `CacheManager`, `GetAnnouncements`, `SearchAnnouncements` (sinkron & `executeInIsolate`), `AuthNotifier` (dengan `FakeAuthRepository`), serta use case AI Assistant (`AskAiAssistant`, `SummarizeAnnouncement`).
* **Repository / Data Layer Testing:** Pengujian `AnnouncementRepositoryImpl` dengan `CacheManager` terinjeksi (cache miss, cache hit, latensi, `forceRefresh: true`, dan struktur data mock).
* **Widget Testing:** Pengujian `AnnouncementsPage`, `AnnouncementCardItem`, dan `AiChatPage` untuk kondisi *loading* (menggunakan `Completer`, bukan `Future.delayed`), *error*, *empty state*, interaksi pencarian (*case-insensitive* & tombol *clear*), dan tombol aksi AppBar/FAB.
* **Integration Testing:** Penambahan `integration_test: sdk: flutter` pada `dev_dependencies` dan berkas `integration_test/app_test.dart` untuk alur utama pengguna terautentikasi (melihat daftar pengumuman → mencari → *empty state* → *clear* → membuka Asisten AI).

---

## 2. Skenario Pengujian

| Kategori | Skenario | Jenis Kasus | File Pengujian |
|----------|----------|-------------|----------------|
| **Unit** | Mengambil daftar pengumuman sukses & meneruskan `forceRefresh` | Sukses | `test/features/unit/get_announcements_usecase_test.dart`, `test/get_announcements_test.dart` |
| **Unit** | Repositori mengembalikan `LocalFailure` / `NetworkFailure` tanpa crash | Kegagalan | `test/features/unit/get_announcements_usecase_test.dart` |
| **Unit** | Daftar pengumuman kosong & entitas kosong/spasi | Kasus Tepi | `test/features/unit/get_announcements_usecase_test.dart`, `test/features/unit/announcement_entity_test.dart` |
| **Unit** | Pencarian *case-insensitive*, cocok di body, query kosong/spasi, tidak cocok, sinkron vs `executeInIsolate` | Sukses & Tepi | `test/features/unit/search_announcements_usecase_test.dart`, `test/search_announcements_test.dart` |
| **Unit** | Cache hit, TTL expiry, invalidasi manual, `clear()`, perhitungan `hitRate`, TTL kustom, nilai `0` | Sukses & Tepi | `test/features/unit/cache_manager_test.dart`, `test/features/performance/cache_optimization_test.dart` |
| **Unit** | Hierarki `Failure` (`LocalFailure`, `NetworkFailure`, `AiServiceFailure`) & *pattern matching* | Sukses | `test/features/unit/failures_test.dart` |
| **Unit** | `AuthNotifier` dengan `FakeAuthRepository`: belum login, sudah login, login sukses, kredensial tidak valid (`AsyncError`), logout | Sukses, Tepi & Kegagalan | `test/features/unit/auth_notifier_test.dart` |
| **Unit** | Use case `AskAiAssistant` & `SummarizeAnnouncement` | Sukses & Kegagalan | `test/features/ai_assistant/ask_ai_assistant_test.dart`, `test/features/ai_assistant/summarize_announcement_test.dart` |
| **Widget** | `AnnouncementsPage`: loading (`Completer`), error + tombol *Coba Lagi*, empty state, daftar pengumuman, search, case-insensitive, tidak cocok, tombol clear, AppBar & FAB | Sukses, Tepi & Kegagalan | `test/features/widget/announcements_page_widget_test.dart`, `test/announcements_search_page_test.dart` |
| **Widget** | `AnnouncementCardItem`: judul, body, ikon, tombol AI ber-key, `RepaintBoundary`, `Card`, style bold | Sukses | `test/features/widget/announcement_card_item_widget_test.dart` |
| **Widget** | `AiChatPage`: elemen utama, kirim pesan, *quick prompt chip*, simulasi input suara | Sukses | `test/features/ai_assistant/ai_chat_page_test.dart` |
| **Integrasi** | Alur utama pengguna terautentikasi: muat daftar → cari → *empty state* → *clear* → buka Asisten AI | End-to-End | `integration_test/app_test.dart` |

---

## 3. Struktur Direktori Pengujian

```text
12-week-12-testing-quality-assurance/
├── integration_test/
│   └── app_test.dart                                  # Integration test alur utama
├── coverage/
│   └── lcov.info                                      # Hasil flutter test --coverage
└── test/
    ├── announcements_search_page_test.dart
    ├── get_announcements_test.dart
    ├── search_announcements_test.dart
    └── features/
        ├── ai_assistant/
        │   ├── ai_chat_page_test.dart
        │   ├── ask_ai_assistant_test.dart
        │   └── summarize_announcement_test.dart
        ├── performance/
        │   └── cache_optimization_test.dart
        ├── unit/
        │   ├── announcement_entity_test.dart
        │   ├── announcement_repository_impl_test.dart
        │   ├── auth_notifier_test.dart
        │   ├── cache_manager_test.dart
        │   ├── failures_test.dart
        │   ├── get_announcements_usecase_test.dart
        │   └── search_announcements_usecase_test.dart
        └── widget/
            ├── announcement_card_item_widget_test.dart
            └── announcements_page_widget_test.dart
```

---

## 4. Hasil Pemeriksaan (Formatting, Analisis, Test, & Coverage)

### A. Pemformatan Kode (`dart format`)
```text
dart format --output=none --set-exit-if-changed lib test integration_test
Formatted 46 files (0 changed) in 0.34 seconds.
```

### B. Analisis Statis (`flutter analyze --no-pub`)
```text
Analyzing 12-week-12-testing-quality-assurance...
No issues found! (ran in 66.0s)
```

### C. Pengujian Otomatis (`flutter test --coverage --no-pub`)
```text
00:21 +109: All tests passed!
```
Seluruh **109 pengujian** unit dan widget lulus 100%.

### D. Perbaikan Bug Pengujian yang Ditemukan
Selama verifikasi, ditemukan dan diperbaiki beberapa masalah nyata pada kode pengujian warisan:
1. **`test/get_announcements_test.dart`:** `FakeAnnouncementRepository.fetchAnnouncements()` belum menyertakan parameter `{bool forceRefresh = false}` sesuai kontrak terbaru `AnnouncementRepository`.
2. **`test/features/performance/cache_optimization_test.dart`:** Asersi `expect(customCache.hitRate, 100.0)` gagal (`Actual: 50.0`) karena panggilan pertama tercatat sebagai 1 *miss* dan panggilan kedua sebagai 1 *hit* (rasio `1 / 2 = 50.0%`).
3. **`test/features/unit/announcement_entity_test.dart`:** `Announcement` belum meng-override operator `==`, sehingga pengujian disesuaikan untuk memeriksa kesamaan tiap properti.
4. **`test/features/unit/announcement_repository_impl_test.dart`:** Tipe `CacheManager<String, dynamic>` diperbaiki menjadi `CacheManager<String, List<Announcement>>` dan asersi `missCount` disesuaikan menjadi `1`.
5. **`test/features/widget/announcements_page_widget_test.dart`:** Pengujian status *loading* diubah dari `Future.delayed(const Duration(seconds: 10), ...)` menjadi `Completer<List<Announcement>>().future` agar bebas dari *pending timer* sesuai panduan codelab.

### E. Ringkasan Cakupan Kode (`coverage/lcov.info`)
* **Total cakupan baris:** **351 / 618 baris (56,8%)**

| File | Hit | Found | Cakupan |
|------|----:|------:|--------:|
| `lib/core/cache/cache_manager.dart` | 30 | 30 | **100,0%** |
| `lib/features/announcements/domain/entities/announcement.dart` | 1 | 1 | **100,0%** |
| `lib/features/announcements/domain/usecases/get_announcements.dart` | 3 | 3 | **100,0%** |
| `lib/features/announcements/domain/usecases/search_announcements.dart` | 16 | 16 | **100,0%** |
| `lib/features/ai_assistant/domain/usecases/ask_ai_assistant.dart` | 5 | 5 | **100,0%** |
| `lib/features/ai_assistant/domain/usecases/summarize_announcement.dart` | 8 | 8 | **100,0%** |
| `lib/features/ai_assistant/presentation/pages/ai_chat_page.dart` | 116 | 122 | **95,1%** |
| `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | 17 | 18 | **94,4%** |
| `lib/features/auth/presentation/providers/auth_providers.dart` | 15 | 18 | **83,3%** |
| `lib/features/announcements/presentation/pages/announcements_page.dart` | 60 | 76 | **78,9%** |
| `lib/core/failures.dart` | 3 | 4 | **75,0%** |
| `lib/features/announcements/presentation/widgets/announcement_card_item.dart` | 13 | 18 | **72,2%** |
| `lib/features/ai_assistant/presentation/providers/ai_assistant_providers.dart` | 28 | 41 | **68,3%** |
| `lib/features/announcements/presentation/providers/announcements_providers.dart` | 14 | 22 | **63,6%** |
| `lib/features/announcements/data/models/announcement_model.dart` | 7 | 14 | 50,0% |
| `lib/features/ai_assistant/data/repositories/ai_repository_impl.dart` | 3 | 8 | 37,5% |
| `lib/features/ai_assistant/data/datasources/ai_remote_data_source.dart` | 9 | 42 | 21,4% |
| `lib/features/ai_assistant/domain/entities/ai_summary.dart` | 1 | 9 | 11,1% |
| `lib/features/ai_assistant/domain/entities/chat_message.dart` | 1 | 9 | 11,1% |
| `lib/features/ai_assistant/data/models/chat_message_model.dart` | 1 | 18 | 5,6% |
| `lib/features/ai_assistant/data/models/ai_summary_model.dart` | 0 | 18 | 0,0% |
| `lib/features/ai_assistant/presentation/widgets/ai_summary_modal.dart` | 0 | 102 | 0,0% |
| `lib/features/auth/data/repositories/auth_repository_impl.dart` | 0 | 9 | 0,0% |
| `lib/features/auth/data/token_store.dart` | 0 | 7 | 0,0% |

---

## 5. Pengujian Integrasi & Temuan Belum Terselesaikan

### Cara Menjalankan Pengujian Integrasi
```bash
flutter test integration_test/app_test.dart -d <device_id>
```

### Temuan / Kendala yang Belum Terselesaikan
1. **Eksekusi `integration_test/app_test.dart` pada perangkat Android belum dilakukan:** Saat pemeriksaan menggunakan `flutter devices`, hanya tersedia target `windows`, `chrome`, dan `edge` (belum ada emulator atau perangkat Android yang aktif). Berkas pengujian integrasi sudah disiapkan dan lolos `dart format` serta `flutter analyze`.
2. **Cakupan modul sekunder masih dapat ditingkatkan:** `ai_summary_modal.dart` (0%), `ai_summary_model.dart` (0%), `auth_repository_impl.dart` (0%), dan `token_store.dart` (0%) belum memiliki pengujian terdedikasi karena fokus utama pengujian berada pada logika domain, caching, pencarian, autentikasi melalui `FakeAuthRepository`, dan halaman utama.

---

## 6. Refleksi Praktikum Minggu 12

* **Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?**
  *Jawaban:* Bug yang paling mudah terlewat adalah ketidaksesuaian kontrak antarmuka saat ada refactor (seperti `FakeAnnouncementRepository` yang kehilangan parameter `forceRefresh`), kesalahan logika perhitungan `hitRate` pada cache (yang benar-benar tertangkap oleh pengujian: 1 *miss* + 1 *hit* menghasilkan `50.0%`, bukan `100.0%`), kasus tepi pencarian dengan spasi kosong atau huruf besar/kecil campuran, serta *pending timer* pada widget test yang menggunakan `Future.delayed`.

* **Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?**
  *Jawaban:* Bagian yang mengakses sumber data eksternal atau *platform channel* wajib diganti dengan *fake*, yaitu `AnnouncementRepository` (diganti `FakeAnnouncementRepository`) dan `AuthRepository` (diganti `FakeAuthRepository` agar tidak bergantung pada `FlutterSecureStorage`). Dengan *fake*, pengujian dapat menentukan secara deterministik kapan mengembalikan data sukses, daftar kosong, `LocalFailure`, atau `NetworkFailure` tanpa koneksi internet, tanpa keterlambatan jaringan, dan tanpa risiko *flaky test*.

* **Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?**
  *Jawaban:* Pengujian widget (`announcements_page_widget_test.dart`, `announcement_card_item_widget_test.dart`, `ai_chat_page_test.dart`) berjalan cepat tanpa emulator dan sangat efektif untuk memverifikasi kondisi tampilan spesifik seperti *loading* (`Completer`), *error*, *empty state*, dan respons tombol secara terisolasi. Pengujian integrasi (`integration_test/app_test.dart`) berjalan lebih lambat tetapi memvalidasi keterpaduan seluruh lapisan aplikasi secara end-to-end — mulai dari inisialisasi `CampusNotifyCleanApp`, *state* autentikasi, pemuatan dan pencarian pengumuman, hingga navigasi ke halaman `AiChatPage`.
