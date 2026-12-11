# WaktuKu (Flutter)

Aplikasi **luring** untuk mencatat tugas dan menjalankan sesi fokus Pomodoro. Setiap sesi fokus selalu melekat pada satu tugas, jadi pengguna tahu berapa banyak fokus yang sudah dicurahkan ke tugas itu.

Proyek ini adalah versi Flutter dari WaktuKu yang sebelumnya dibuat dengan Kotlin dan Jetpack Compose. Fitur, warna, dan struktur lapisannya dipertahankan.

## Fitur

| Layar | Isi |
|---|---|
| **Beranda** | Daftar tugas (prioritas, tenggat, progres sesi), tambah tugas, centang, hapus dengan **Urungkan**, filter Semua / Belum selesai / Selesai, ringkasan "1/3 selesai" |
| **Fokus** | Timer Pomodoro 25 / 5 / 15 menit dengan Mulai, Jeda, Lanjut, dan Hentikan. Setelah 4 sesi fokus ada istirahat panjang |
| **Detail Tugas** | Ubah judul, catatan, prioritas, tenggat, dan target sesi (1 sampai 12), riwayat sesi, hapus dengan konfirmasi |

Tema terang dan gelap mengikuti pengaturan HP. Semua data tersimpan di HP dengan **Hive**, tanpa internet.

## Pembagian tugas

Pembagiannya sama dengan WaktuKu versi Kotlin. Setiap file juga diberi label `// PENANGGUNG JAWAB: ...` di baris pertama, jadi begitu dibuka langsung terlihat milik siapa.

Analogi yang dipakai: **WaktuKu adalah sebuah restoran.**

```
Tamu mengetuk layar -> Bagian depan (Hafizh) -> Kepala dapur (Biladi) -> Gudang (Umar)
                                ^                                           |
                                +---- dapur teriak "ada perubahan!" <-------+
Penjaga pintu (Afkar) menyiapkan restoran dan mengantar tamu antar-ruangan.
```

### Hafizh Naufal Raditya (H1D024061) — Tampilan / UI = bagian depan restoran

Hanya **menampilkan** dan **menyampaikan pesanan ke dapur**. Tidak pernah memasak dan tidak pernah masuk gudang.

| File | Isi | Analogi |
|---|---|---|
| `lib/ui/theme/color.dart` | Warna mode terang & gelap dari satu warna dasar sage | Katalog cat |
| `lib/ui/theme/theme.dart` | Tema: warna, huruf, gaya AppBar & Snackbar | Buku aturan dekorasi |
| `lib/ui/screens/home_screen.dart` | Beranda: daftar tugas, filter, ringkasan, tambah, hapus + Urungkan | Ruang makan utama |
| `lib/ui/components/task_card.dart` | Kartu satu tugas | Kartu pesanan di meja (cuma "bel") |
| `lib/ui/components/add_task_dialog.dart` | Dialog Tugas baru (satu-satunya StatefulWidget di bagian ini) | Kertas formulir pesanan |
| `lib/ui/components/pesan_tengah.dart` | Pesan di tengah layar untuk kosong / error | Papan pengumuman |
| `lib/ui/screens/task_detail_screen.dart` | Detail: ubah isi tugas, tenggat, target, riwayat, hapus | Ruang ubah pesanan |
| `lib/ui/screens/timer_screen.dart` | Fokus: lingkaran timer, sisa waktu, tombol | Papan jam masak |
| `lib/ui/format_tanggal.dart` | Format "12 Mar 2026" dan "12 Mar, 14:30" | Juru tulis tanggal |

### Biladi Amna (H1D024074) — State & logika (ViewModel) = kepala dapur

Memutuskan semuanya: aturan, keadaan layar (Loading / Success / Error), lalu **teriak** `notifyListeners()` setiap ada perubahan.

| File | Isi | Analogi |
|---|---|---|
| `lib/ui/viewmodel/task_view_model.dart` | Daftar tugas, filter, tambah, centang, hapus 3 langkah (Urungkan) | Kepala dapur ruang makan |
| `lib/ui/viewmodel/task_detail_view_model.dart` | Isian form Detail, validasi judul, target 1-12, simpan, hapus | Kepala dapur ruang ubah pesanan |
| `lib/ui/viewmodel/pomodoro_view_model.dart` | Mesin timer: jam selesai (`_targetEndMillis`), jeda, siklus 4 sesi, pencatatan sesi | Wasit pemegang jam masak |
| `test/task_view_model_test.dart`, `test/task_detail_view_model_test.dart`, `test/pomodoro_view_model_test.dart` | Uji ketiga ViewModel tanpa layar dan tanpa database | Uji resep |
| `test/palsu.dart` | Repository palsu untuk test | Gudang mainan untuk latihan |

### Muhammad Abu Umar (H1D024084) — Model & database Hive = gudang

Menyimpan dan mengambil data di HP. Dapur tidak tahu isi gudang, hanya bicara lewat pintu Repository.

| File | Isi | Analogi |
|---|---|---|
| `lib/model/task.dart` | Bentuk data tugas + enum prioritas | Bentuk barang "tugas" |
| `lib/model/pomodoro_session.dart` | Bentuk data satu sesi fokus | Bentuk barang "sesi" |
| `lib/model/task_adapter.dart`, `pomodoro_session_adapter.dart` | TypeAdapter: cara Hive menulis & membaca objek | Cara mengemas barang ke kotak |
| `lib/data/waktuku_database.dart` | Daftarkan adapter, buka kotak Hive, `amati()` dengan `box.watch()` | Gudang dan CCTV-nya |
| `lib/data/task_dao.dart` | Baca, urutkan, tambah, ubah, hapus tugas (sesinya ikut terhapus) | Rak tugas |
| `lib/data/pomodoro_dao.dart` | Simpan sesi, naikkan progres, tolak sesi tanpa tugas | Rak sesi |
| `lib/data/task_repository.dart`, `pomodoro_repository.dart` | Interface + implementasi luring | Pintu gudang |
| `lib/data/app_container.dart` | Merakit database, DAO, dan repository | Petugas yang menyusun gudang |
| `test/database_test.dart` | Uji Hive sungguhan | Cek stok gudang |

### Afkar Aufaa Farros (H1D024085) — Navigasi & pemasangan aplikasi = penjaga pintu & manajer

Membuka restoran, memasang semua bagian, dan mengantar tamu ke ruangan yang benar.

| File | Isi | Analogi |
|---|---|---|
| `lib/main.dart` | Titik masuk: siapkan Hive, rakit container, jalankan aplikasi, mode demo | Membuka pintu restoran pagi hari |
| `lib/ui/waktuku_app.dart` | `MultiProvider` (memasang ViewModel), tema, bahasa Indonesia | Menempatkan kepala dapur & memasang dekorasi |
| `lib/ui/navigation/main_shell.dart` | Bilah bawah Beranda/Fokus, `IndexedStack`, buka Detail, tombol kembali | Penjaga pintu antar-ruangan |

### Bersama

| File | Isi |
|---|---|
| `test/widget_test.dart` | Menguji alur semua layar seperti pengguna sungguhan |

## Arsitektur: MVVM

```
View (screens, components)  ->  ViewModel  ->  Repository  ->  DAO  ->  Hive  
        ^                                                                  |
        +------- Stream + notifyListeners(): perubahan data naik ----------+
```

Aksi pengguna turun lewat pemanggilan fungsi, sedangkan data naik lewat `Stream`. Layar tidak pernah mengakses database secara langsung.

## Struktur folder dan padanannya di Kotlin

| Flutter (`lib/`) | Kotlin | Isi |
|---|---|---|
| `main.dart` | `MainActivity.kt`, `WaktuKuApplication.kt` | Titik masuk dan mode demo |
| `model/task.dart` | `Task.kt` | Tugas dan prioritas |
| `model/pomodoro_session.dart` | `PomodoroSession.kt` | Satu sesi fokus |
| `model/task_adapter.dart`, `pomodoro_session_adapter.dart` | `TaskConverters.kt` | TypeAdapter: cara Hive menyimpan dan membaca objek |
| `data/waktuku_database.dart` | `WaktuKuDatabase.kt` | Mendaftarkan adapter, membuka kotak Hive, dan `amati()` (pengganti `Flow`) |
| `data/task_dao.dart`, `pomodoro_dao.dart` | `TaskDao.kt`, `PomodoroDao.kt` | Perintah baca/tulis ke kotak Hive |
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
| `Flow` dari Room | `Stream` dari `WaktuKuDatabase.amati()` (memakai `box.watch()`) |
| `suspend fun` | `Future` + `async` / `await` |
| `sealed interface` + `when` | `sealed class` + `switch` |
| `data class` + `copy()` | class dengan properti `final` + `copyWith()` yang ditulis sendiri |
| `rememberSaveable` | `State` pada `StatefulWidget` (tetap hidup saat HP diputar) |
| `LazyColumn` + `key` | `ListView.separated` + `ValueKey` |
| Type-Safe Navigation (`TaskDetailRoute`) | parameter bertipe saat memanggil `Navigator.push` |
| `viewModelScope` (berhenti otomatis) | `dispose()` (ditulis sendiri) |
| Room (`@Entity`, `@Dao`, tabel SQL) | Hive (kotak / box, `TypeAdapter`) |
| `@TypeConverter` | `TypeAdapter` (`read` dan `write`) |

## Database: Room (Kotlin) ke Hive (Flutter)

Hive menyimpan data di **kotak** (box), mirip map: setiap isi punya kunci dan nilai. Tidak ada tabel dan tidak ada SQL. Polanya sama dengan CPMK03: TypeAdapter ditulis sendiri, `Hive.initFlutter()` dan `openBox` dipanggil di `main()`.

| Kebutuhan | Room (Kotlin) | Hive (Flutter) |
|---|---|---|
| Tempat data | Tabel `tasks` dan `pomodoro_sessions` | Kotak `tasks` dan `pomodoro_sessions` |
| Menyimpan objek | Anotasi `@Entity` | `TaskAdapter` dan `PomodoroSessionAdapter` (urutan `read` = urutan `write`) |
| Layar ter-update sendiri | `Flow` | `box.watch()` di dalam `amati()` |
| Urutan daftar | `ORDER BY` di SQL | Fungsi `_urutan` di `TaskDao` |
| Tugas dihapus, sesinya ikut terhapus | `ON DELETE CASCADE` | `TaskDao.delete()` menghapus sesinya lebih dulu |
| Sesi harus punya tugas | Foreign key | `PomodoroDao.insert()` menolak sesi bila tugasnya tidak ada |
| Id tugas baru | `autoGenerate` | Nomor terbesar + 1, dipakai sebagai kunci kotak |
| Simpan sesi + naikkan progres | `@Transaction` | Dua penulisan berurutan (Hive tidak punya transaksi antar-kotak) |

Karena ViewModel hanya mengenal Repository (interface), penggantian database ini tidak mengubah satu baris pun di layar maupun ViewModel.

**Hal lain yang perlu diperhatikan:** Snackbar yang punya tombol aksi tidak hilang sendiri di Flutter, jadi `persist: false` wajib ditulis. Tanpa itu, tugas yang dihapus hanya tersembunyi dan tidak pernah benar-benar terhapus.

## Perbedaan dari versi Kotlin

| Bagian | Versi Flutter |
|---|---|
| Teks "sesi 5 dari 4" saat istirahat panjang | Diperbaiki: angkanya dibatasi sampai 4 |
| Tugas yang diminta saat sesi lain berjalan | Dicatat di `PomodoroViewModel` (di Kotlin diatur layar lewat `LaunchedEffect`), sehingga bisa diuji |
| Setelah menyimpan atau menghapus di Detail | Layar menunggu hasil `Future<bool>`, bukan mengamati state `selesai` |
| Pindah tab saat Snackbar masih tampil | Tugas dihapus setelah waktu Snackbar habis (di Kotlin langsung dihapus) |
| Mode demo | Lewat perintah `--dart-define`, bukan mengubah konstanta di kode |
| Database | Hive, bukan Room. Migration 1 ke 2 tidak diperlukan karena aplikasi ini baru |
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

Ada **54 test**:

| Berkas | Jumlah | Yang diuji |
|---|---|---|
| `database_test.dart` | 10 | Hive sungguhan di folder sementara: semua isi tersimpan, urutan, pembaruan otomatis, hapus berantai, sesi tanpa tugas ditolak, data tetap ada setelah kotak dibuka ulang |
| `pomodoro_view_model_test.dart` | 16 | Ketepatan timer dengan jam palsu, jeda, siklus 4 sesi, pencatatan sesi, ganti dan hapus tugas |
| `task_view_model_test.dart` | 8 | Loading / Error, filter, tambah, hapus, dan Urungkan |
| `task_detail_view_model_test.dart` | 8 | Validasi formulir, simpan, hapus, batas target sesi |
| `widget_test.dart` | 12 | Alur pengguna di ketiga layar, ditambah pemeriksaan tampilan di HP kecil dengan huruf besar dan saat HP dimiringkan |

## Teknologi

Flutter 3.47, Dart 3.13, `provider`, `hive`, `hive_flutter`, `intl`, dan `flutter_localizations`.
