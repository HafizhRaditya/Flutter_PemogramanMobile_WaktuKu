// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/task.dart';
import 'task_dao.dart';

abstract interface class TaskRepository {
  Stream<List<Task>> observeTasks();

  Stream<Task?> observeTask(int id);

  Future<int> saveTask(Task task);

  Future<void> setDone(int id, {required bool isDone});

  Future<void> deleteTask(int id);
}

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
