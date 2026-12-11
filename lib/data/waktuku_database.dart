// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Pintu utama database SQLite. Perannya sama dengan kelas RoomDatabase di
/// versi Kotlin.
///
/// Ada dua hal yang di Room sudah otomatis, tetapi di sqflite harus ditulis
/// sendiri:
///   1. Menyalakan foreign key (lihat [_aturKoneksi]).
///   2. Memberi tahu layar saat data berubah (lihat [amati]).
class WaktuKuDatabase {
  /// Kedua parameter ini hanya diisi saat pengujian, supaya test memakai
  /// berkas database sementara di laptop.
  WaktuKuDatabase({this._factory, this._lokasi});

  static const String namaBerkas = 'waktuku.db';
  static const int versi = 1;

  final DatabaseFactory? _factory;
  final String? _lokasi;

  /// `late final` membuat database baru dibuka saat PERTAMA KALI dipakai, dan
  /// hanya sekali. Membuka koneksi itu mahal, jadi semua DAO memakai koneksi
  /// yang sama. Kalau gagal dibuka, kesalahannya sampai ke layar sebagai pesan
  /// error, bukan aplikasi yang gagal menyala.
  late final Future<Database> database = _buka();

  final StreamController<void> _perubahan = StreamController<void>.broadcast();

  Future<Database> _buka() async {
    final factory = _factory ?? databaseFactory;
    final lokasi =
        _lokasi ?? join(await factory.getDatabasesPath(), namaBerkas);
    return factory.openDatabase(
      lokasi,
      options: OpenDatabaseOptions(
        version: versi,
        onConfigure: _aturKoneksi,
        onCreate: _buatTabel,
      ),
    );
  }

  /// SQLite mematikan foreign key secara bawaan. Tanpa baris ini, ON DELETE
  /// CASCADE diabaikan diam-diam: tugas terhapus, tetapi riwayat sesinya
  /// tertinggal tanpa pemilik. Room menyalakannya otomatis, sqflite tidak.
  static Future<void> _aturKoneksi(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Strukturnya sama dengan database versi 2 di WaktuKu Kotlin.
  static Future<void> _buatTabel(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        notes TEXT NOT NULL,
        due_at INTEGER,
        priority TEXT NOT NULL,
        is_done INTEGER NOT NULL,
        estimated_pomodoros INTEGER NOT NULL,
        completed_pomodoros INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE pomodoro_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL,
        started_at INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        is_completed INTEGER NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');
    // Tanpa indeks, setiap menghapus tugas SQLite harus memeriksa seluruh
    // tabel sesi satu per satu.
    await db.execute('''
      CREATE INDEX index_pomodoro_sessions_task_id
      ON pomodoro_sessions (task_id)
    ''');
  }

  /// Dipanggil DAO setiap selesai mengubah data.
  void beriTahuPerubahan() => _perubahan.add(null);

  /// Menjalankan [query] sekarang, lalu mengulanginya setiap kali data berubah.
  ///
  /// Ini pengganti `Flow` milik Room. Berkat fungsi ini layar ter-update
  /// sendiri tanpa kode refresh.
  ///
  /// Isyarat pertama dan pendaftaran ke [_perubahan] dilakukan dalam satu
  /// langkah, jadi perubahan yang terjadi saat query pertama masih berjalan
  /// tidak terlewat. `asyncMap` menjalankan query satu per satu secara
  /// berurutan, jadi hasil lama tidak mungkin menimpa hasil baru.
  Stream<T> amati<T>(Future<T> Function() query) {
    return Stream<void>.multi((pengamat) {
      pengamat.add(null);
      final langganan = _perubahan.stream.listen(pengamat.add);
      pengamat.onCancel = langganan.cancel;
    }).asyncMap((_) => query());
  }

  Future<void> tutup() async {
    await _perubahan.close();
    await (await database).close();
  }
}
