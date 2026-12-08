# WaktuKu (Flutter)

Aplikasi **luring** untuk mencatat tugas dan menjalankan sesi fokus Pomodoro. Setiap sesi fokus selalu melekat pada satu tugas, jadi pengguna tahu berapa banyak fokus yang sudah dicurahkan ke tugas itu.

Proyek ini adalah versi Flutter dari WaktuKu yang sebelumnya dibuat dengan Kotlin dan Jetpack Compose. Fitur, warna, dan struktur lapisannya dipertahankan.

## Fitur

| Layar | Isi |
|---|---|
| **Beranda** | Daftar tugas (prioritas, tenggat, progres sesi), tambah tugas, centang, hapus dengan **Urungkan**, filter Semua / Belum selesai / Selesai, ringkasan "1/3 selesai" |
| **Fokus** | Timer Pomodoro 25 / 5 / 15 menit dengan Mulai, Jeda, Lanjut, dan Hentikan. Setelah 4 sesi fokus ada istirahat panjang |
| **Detail Tugas** | Ubah judul, catatan, prioritas, tenggat, dan target sesi (1 sampai 12), riwayat sesi, hapus dengan konfirmasi |

Tema terang dan gelap mengikuti pengaturan HP. Semua data tersimpan di SQLite pada HP, tanpa internet.

## Arsitektur: MVVM

```
View (screens, components)  ->  ViewModel  ->  Repository  ->  DAO  ->  SQLite
        ^                                                                  |
        +------- Stream + notifyListeners(): perubahan data naik ----------+
```

Aksi pengguna turun lewat pemanggilan fungsi, sedangkan data naik lewat `Stream`. Layar tidak pernah mengakses database secara langsung.

## Struktur folder dan padanannya di Kotlin

| Flutter (`lib/`) | Kotlin | Isi |
|---|---|---|
| `main.dart` | `MainActivity.kt`, `WaktuKuApplication.kt` | Titik masuk dan mode demo |
| `model/task.dart` | `Task.kt`, `TaskConverters.kt` | Tugas, prioritas, dan konversi ke baris database |
| `model/pomodoro_session.dart` | `PomodoroSession.kt` | Satu sesi fokus |
| `data/waktuku_database.dart` | `WaktuKuDatabase.kt` | Membuka database, membuat tabel, dan `amati()` (pengganti `Flow`) |
| `data/task_dao.dart`, `pomodoro_dao.dart` | `TaskDao.kt`, `PomodoroDao.kt` | Perintah SQL |
| `data/task_repository.dart`, `pomodoro_repository.dart` | `TaskRepository.kt`, `PomodoroRepository.kt` | Interface dan implementasi luring |
| `data/app_container.dart` | `AppContainer.kt` | Dependency Injection manual |
| `ui/waktuku_app.dart` | `WaktuKuTheme` di `MainActivity.kt`, pembuatan ViewModel di `WaktuKuNavHost.kt` | Memasang ViewModel, tema, dan bahasa |
| `ui/navigation/main_shell.dart` | `WaktuKuApp.kt`, `WaktuKuNavHost.kt`, `WaktuKuBottomBar.kt`, `WaktuKuDestinations.kt` | Bilah bawah dan perpindahan layar |
| `ui/viewmodel/` | `ui/viewmodel/` | `TaskViewModel`, `PomodoroViewModel`, `TaskDetailViewModel` |
| `ui/screens/` | `ui/screens/` | Beranda, Fokus, Detail Tugas |
| `ui/components/` | `ui/components/` | `TaskCard`, `AddTaskDialog`, dan `PesanTengah` (tampilan kosong/error) |
| `ui/theme/` | `ui/theme/` | Palet sage dan tipografi |
| `ui/format_tanggal.dart` | fungsi format di `TaskCard.kt` dan `TaskDetailScreen.kt` | Format tenggat dan waktu sesi |

## Padanan konsep

| Kotlin / Compose | Dart / Flutter |
|---|---|
| `@Composable` | `StatelessWidget` / `StatefulWidget` |
| `StateFlow` + `collectAsStateWithLifecycle()` | `ChangeNotifier` + `context.watch()` (Provider) |
| `Flow` dari Room | `Stream` dari `WaktuKuDatabase.amati()` |
| `suspend fun` | `Future` + `async` / `await` |
| `sealed interface` + `when` | `sealed class` + `switch` |
| `data class` + `copy()` | class dengan properti `final` + `copyWith()` yang ditulis sendiri |
| `rememberSaveable` | `State` pada `StatefulWidget` (tetap hidup saat HP diputar) |
| `LazyColumn` + `key` | `ListView.separated` + `ValueKey` |
| Type-Safe Navigation (`TaskDetailRoute`) | parameter bertipe saat memanggil `Navigator.push` |
| `viewModelScope` (berhenti otomatis) | `dispose()` (ditulis sendiri) |
| Room (`@Entity`, `@Dao`) | sqflite (SQL, `fromMap` / `toMap`) |

## Yang tidak bisa disalin begitu saja dari Kotlin

1. **Foreign key mati secara bawaan di SQLite.** Room menyalakannya otomatis, sedangkan di sqflite harus ditulis `PRAGMA foreign_keys = ON`. Tanpa itu, riwayat sesi tertinggal saat tugasnya dihapus.
2. **`@Upsert` tidak boleh diganti `ConflictAlgorithm.replace`.** REPLACE menghapus baris lama dulu. Akibatnya, mengubah judul tugas ikut menghapus seluruh riwayat sesinya lewat `ON DELETE CASCADE`. Karena itu `TaskDao.upsert` memilih antara `insert` dan `update`.
3. **Snackbar yang punya tombol aksi tidak hilang sendiri.** Di Flutter perlu `persist: false`. Di Compose masalahnya sama dan diatasi dengan `SnackbarDuration.Long`.
4. **sqflite tidak punya `Flow`.** `amati()` menjalankan ulang query setiap kali DAO mengubah data.

## Perbedaan dari versi Kotlin

| Bagian | Versi Flutter |
|---|---|
| Teks "sesi 5 dari 4" saat istirahat panjang | Diperbaiki: angkanya dibatasi sampai 4 |
| Tugas yang diminta saat sesi lain berjalan | Dicatat di `PomodoroViewModel` (di Kotlin diatur layar lewat `LaunchedEffect`), sehingga bisa diuji |
| Setelah menyimpan atau menghapus di Detail | Layar menunggu hasil `Future<bool>`, bukan mengamati state `selesai` |
| Pindah tab saat Snackbar masih tampil | Tugas dihapus setelah waktu Snackbar habis (di Kotlin langsung dihapus) |
| Mode demo | Lewat perintah `--dart-define`, bukan mengubah konstanta di kode |
| Migration 1 ke 2 | Tidak ada. Aplikasi ini baru dan langsung memakai struktur versi 2, jadi tidak ada data lama yang perlu dipindahkan |
| Query rekap statistik dan hapus semua yang selesai | Tidak dibawa, karena di versi Kotlin juga belum dipakai layar mana pun |
| Id aplikasi | `com.kelompok.waktuku_flutter`, jadi bisa dipasang bersama versi Kotlin. Datanya terpisah |

**Batasan yang masih sama dengan versi Kotlin:** timer tetap akurat saat layar mati atau saat membuka aplikasi lain, tetapi hilang bila aplikasinya ditutup paksa. Notifikasi, Statistik, dan Pengaturan belum ada.

## Menjalankan

```bash
flutter pub get
flutter run
```

Mode demo (fokus 5 detik, istirahat pendek 1 detik, istirahat panjang 3 detik):

```bash
flutter run --dart-define=MODE_DEMO=true
```

## Pengujian

```bash
flutter analyze
flutter test
```

Ada **53 test**:

| Berkas | Jumlah | Yang diuji |
|---|---|---|
| `database_test.dart` | 9 | SQLite sungguhan: urutan, pembaruan otomatis, CASCADE, riwayat tetap ada setelah tugas diubah, data tetap ada setelah database dibuka ulang |
| `pomodoro_view_model_test.dart` | 16 | Ketepatan timer dengan jam palsu, jeda, siklus 4 sesi, pencatatan sesi, ganti dan hapus tugas |
| `task_view_model_test.dart` | 8 | Loading / Error, filter, tambah, hapus, dan Urungkan |
| `task_detail_view_model_test.dart` | 8 | Validasi formulir, simpan, hapus, batas target sesi |
| `widget_test.dart` | 12 | Alur pengguna di ketiga layar, ditambah pemeriksaan tampilan di HP kecil dengan huruf besar dan saat HP dimiringkan |

Test database memakai SQLite bawaan sistem operasi (di Windows `winsqlite3.dll`, diatur di bagian `hooks` pada `pubspec.yaml`).

## Teknologi

Flutter 3.47, Dart 3.13, `provider`, `sqflite`, `path`, `intl`, dan `flutter_localizations`. Khusus pengujian: `sqflite_common_ffi`.
