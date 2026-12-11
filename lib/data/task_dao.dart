// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

import 'dart:math';

import '../model/task.dart';
import 'waktuku_database.dart';

/// DAO (Data Access Object): kumpulan perintah untuk kotak `tasks`.
///
/// Polanya sama dengan versi Kotlin:
///   - fungsi MEMBACA mengembalikan `Stream`, jadi terus mengirim data baru;
///   - fungsi MENGUBAH mengembalikan `Future`.
class TaskDao {
  const TaskDao(this._database);

  final WaktuKuDatabase _database;

  /// Semua tugas, diurutkan:
  ///   1. yang belum selesai di atas
  ///   2. yang PUNYA tenggat lebih dulu
  ///   3. tenggat terdekat paling atas
  ///   4. tanpa tenggat: yang terbaru di atas
  ///
  /// Hive tidak punya ORDER BY seperti SQL, jadi pengurutan ditulis di Dart.
  Stream<List<Task>> observeAll() {
    return _database.amati(_database.tasks, () {
      return _database.tasks.values.toList()..sort(_urutan);
    });
  }

  /// Aturan urutan di atas. Hasil negatif = [a] di atas, positif = [b] di atas.
  static int _urutan(Task a, Task b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;

    final tenggatA = a.dueAt;
    final tenggatB = b.dueAt;
    if (tenggatA != null && tenggatB != null && tenggatA != tenggatB) {
      return tenggatA.compareTo(tenggatB);
    }
    if (tenggatA == null && tenggatB != null) return 1;
    if (tenggatA != null && tenggatB == null) return -1;

    return b.createdAt.compareTo(a.createdAt);
  }

  /// Memantau satu tugas. Mengirim null bila tugasnya tidak ada atau dihapus.
  Stream<Task?> observeById(int id) {
    return _database.amati(_database.tasks, () => _database.tasks.get(id));
  }

  /// Menambah tugas baru, atau menimpa tugas lama dengan id yang sama.
  /// Mengembalikan id-nya.
  Future<int> upsert(Task task) async {
    final kotak = _database.tasks;
    if (task.id != Task.idBaru) {
      await kotak.put(task.id, task);
      return task.id;
    }
    // Tugas baru diberi nomor: nomor terbesar yang ada ditambah satu. Nomor
    // itu dipakai sebagai kunci di kotak sekaligus disimpan sebagai id di
    // dalam objeknya, supaya layar tahu tugas mana yang diketuk.
    final id = kotak.keys.cast<int>().fold(0, max) + 1;
    await kotak.put(id, task.copyWith(id: id));
    return id;
  }

  /// Mengubah status centang tugas.
  Future<void> updateDoneStatus(int id, {required bool isDone}) async {
    final task = _database.tasks.get(id);
    if (task == null) return;
    await _database.tasks.put(id, task.copyWith(isDone: isDone));
  }

  /// Menghapus tugas BESERTA riwayat sesinya.
  ///
  /// Di SQL ini dikerjakan otomatis oleh ON DELETE CASCADE. Hive tidak punya
  /// aturan seperti itu, jadi sesinya dihapus sendiri lebih dulu. Tanpa
  /// langkah ini, sesi milik tugas yang sudah tidak ada tertinggal di kotak.
  Future<void> delete(int id) async {
    final sesi = _database.sessions;
    final kunciSesi = sesi.keys.where((kunci) => sesi.get(kunci)?.taskId == id);
    await sesi.deleteAll(kunciSesi.toList());
    await _database.tasks.delete(id);
  }
}
