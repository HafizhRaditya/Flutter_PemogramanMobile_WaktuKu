// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/task.dart';
import 'waktuku_database.dart';

/// DAO (Data Access Object): kumpulan perintah SQL untuk tabel `tasks`.
///
/// Polanya sama dengan versi Kotlin:
///   - fungsi MEMBACA mengembalikan `Stream`, jadi terus mengirim data baru;
///   - fungsi MENGUBAH mengembalikan `Future`, lalu memanggil
///     `beriTahuPerubahan()` supaya semua Stream membaca ulang.
class TaskDao {
  const TaskDao(this._database);

  final WaktuKuDatabase _database;

  /// Semua tugas, diurutkan:
  ///   1. `is_done ASC`     -> yang belum selesai di atas
  ///   2. `due_at IS NULL`  -> yang PUNYA tenggat lebih dulu (0 sebelum 1)
  ///   3. `due_at ASC`      -> tenggat terdekat paling atas
  ///   4. `created_at DESC` -> tanpa tenggat: yang terbaru di atas
  ///
  /// `priority` tidak dipakai mengurutkan karena tersimpan sebagai teks,
  /// sehingga urutannya akan mengikuti abjad, bukan tingkat kepentingan.
  Stream<List<Task>> observeAll() {
    return _database.amati(() async {
      final db = await _database.database;
      final baris = await db.query(
        'tasks',
        orderBy: 'is_done ASC, due_at IS NULL, due_at ASC, created_at DESC',
      );
      return baris.map(Task.fromMap).toList();
    });
  }

  /// Memantau satu tugas. Mengirim null bila tugasnya tidak ada atau dihapus.
  Stream<Task?> observeById(int id) {
    return _database.amati(() async {
      final db = await _database.database;
      final baris = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
      return baris.isEmpty ? null : Task.fromMap(baris.first);
    });
  }

  /// Menambah tugas baru, atau mengubah tugas yang sudah ada. Mengembalikan id.
  ///
  /// JANGAN disederhanakan menjadi insert dengan `ConflictAlgorithm.replace`.
  /// REPLACE di SQLite berarti HAPUS baris lama lalu tambah baris baru, dan
  /// penghapusan itu memicu ON DELETE CASCADE: mengubah judul tugas akan
  /// menghapus seluruh riwayat sesinya.
  Future<int> upsert(Task task) async {
    final db = await _database.database;
    var id = task.id;
    if (id == Task.idBaru) {
      id = await db.insert('tasks', task.toMap());
    } else {
      await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [id]);
    }
    _database.beriTahuPerubahan();
    return id;
  }

  /// Mengubah status centang tanpa menulis ulang kolom lainnya.
  Future<void> updateDoneStatus(int id, {required bool isDone}) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {'is_done': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    _database.beriTahuPerubahan();
  }

  /// Menghapus tugas. Riwayat sesinya ikut terhapus oleh ON DELETE CASCADE.
  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    _database.beriTahuPerubahan();
  }
}
