// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

import '../model/pomodoro_session.dart';
import 'waktuku_database.dart';

/// Kumpulan perintah untuk kotak `pomodoro_sessions`.
class PomodoroDao {
  const PomodoroDao(this._database);

  final WaktuKuDatabase _database;

  /// Riwayat sesi sebuah tugas, terbaru di atas.
  Stream<List<PomodoroSession>> observeSessionsForTask(int taskId) {
    return _database.amati(_database.sessions, () {
      return _database.sessions.values
          .where((sesi) => sesi.taskId == taskId)
          .toList()
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    });
  }

  /// Menyimpan satu sesi. Bila sesinya selesai penuh, progres tugas ikut naik.
  Future<void> insert(PomodoroSession session) async {
    final task = _database.tasks.get(session.taskId);
    // Pengganti foreign key: sesi untuk tugas yang tidak ada ditolak, supaya
    // tidak ada sesi tanpa pemilik.
    if (task == null) {
      throw StateError('Tugas ${session.taskId} tidak ditemukan');
    }

    // Hive tidak punya transaksi antar-kotak seperti SQL. Sesi disimpan dulu,
    // baru progres tugas dinaikkan. Keduanya hanya penulisan kecil, jadi
    // jaraknya sangat singkat.
    await _database.sessions.add(session);
    if (session.isCompleted) {
      await _database.tasks.put(
        task.id,
        task.copyWith(completedPomodoros: task.completedPomodoros + 1),
      );
    }
  }
}
