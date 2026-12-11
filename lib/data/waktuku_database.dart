// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class WaktuKuDatabase {
  WaktuKuDatabase({this._factory, this._lokasi});

  static const String namaBerkas = 'waktuku.db';
  static const int versi = 1;

  final DatabaseFactory? _factory;
  final String? _lokasi;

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

  static Future<void> _aturKoneksi(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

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
    await db.execute('''
      CREATE INDEX index_pomodoro_sessions_task_id
      ON pomodoro_sessions (task_id)
    ''');
  }

  void beriTahuPerubahan() => _perubahan.add(null);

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
