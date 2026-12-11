// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/task.dart';
import 'waktuku_database.dart';

class TaskDao {
  const TaskDao(this._database);

  final WaktuKuDatabase _database;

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

  Stream<Task?> observeById(int id) {
    return _database.amati(() async {
      final db = await _database.database;
      final baris = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
      return baris.isEmpty ? null : Task.fromMap(baris.first);
    });
  }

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

  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    _database.beriTahuPerubahan();
  }
}
