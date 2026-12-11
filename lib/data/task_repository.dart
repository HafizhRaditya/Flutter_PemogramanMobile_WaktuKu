// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/task.dart';
import 'task_dao.dart';

/// Satu-satunya pintu data tugas bagi ViewModel.
///
/// Dibuat `abstract interface class` (setara `interface` di Kotlin) supaya:
///   1. ViewModel tidak perlu tahu datanya dari SQLite, file, atau internet;
///   2. saat pengujian bisa diganti versi palsu tanpa database.
abstract interface class TaskRepository {
  Stream<List<Task>> observeTasks();

  Stream<Task?> observeTask(int id);

  /// Menyimpan tugas baru maupun hasil edit. Mengembalikan id-nya.
  Future<int> saveTask(Task task);

  Future<void> setDone(int id, {required bool isDone});

  Future<void> deleteTask(int id);
}

/// Implementasi luring: semua data tersimpan di SQLite pada HP.
///
/// Isinya hanya meneruskan ke DAO, dan itu wajar. Gunanya menjaga batas antar
/// lapisan, bukan menambah logika.
class OfflineTaskRepository implements TaskRepository {
  const OfflineTaskRepository(this._taskDao);

  final TaskDao _taskDao;

  @override
  Stream<List<Task>> observeTasks() => _taskDao.observeAll();

  @override
  Stream<Task?> observeTask(int id) => _taskDao.observeById(id);

  @override
  Future<int> saveTask(Task task) => _taskDao.upsert(task);

  @override
  Future<void> setDone(int id, {required bool isDone}) {
    return _taskDao.updateDoneStatus(id, isDone: isDone);
  }

  @override
  Future<void> deleteTask(int id) => _taskDao.delete(id);
}
