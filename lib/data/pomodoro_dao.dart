// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/pomodoro_session.dart';
import 'waktuku_database.dart';

/// Kumpulan perintah SQL untuk tabel `pomodoro_sessions`.
class PomodoroDao {
  const PomodoroDao(this._database);

  final WaktuKuDatabase _database;

  /// Riwayat sesi sebuah tugas, terbaru di atas.
  Stream<List<PomodoroSession>> observeSessionsForTask(int taskId) {
    return _database.amati(() async {
      final db = await _database.database;
      final baris = await db.query(
        'pomodoro_sessions',
        where: 'task_id = ?',
        whereArgs: [taskId],
        orderBy: 'started_at DESC',
      );
      return baris.map(PomodoroSession.fromMap).toList();
    });
  }

  /// Menyimpan satu sesi. Bila sesinya selesai penuh, progres tugas ikut naik.
  ///
  /// `transaction` memastikan kedua perintah berhasil bersama atau batal
  /// bersama. Tanpa itu, aplikasi yang mati tepat di antara keduanya
  /// meninggalkan data timpang: sesi tercatat, tetapi progres tidak bertambah.
  Future<void> insert(PomodoroSession session) async {
    final db = await _database.database;
    await db.transaction((transaksi) async {
      await transaksi.insert('pomodoro_sessions', session.toMap());
      if (session.isCompleted) {
        await transaksi.rawUpdate(
          'UPDATE tasks SET completed_pomodoros = completed_pomodoros + 1 '
          'WHERE id = ?',
          [session.taskId],
        );
      }
    });
    _database.beriTahuPerubahan();
  }
}
