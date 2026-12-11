// PENANGGUNG JAWAB: Bersama (pengujian, tidak dibahas saat presentasi)

import 'dart:async';

import 'package:waktuku_flutter/data/pomodoro_repository.dart';
import 'package:waktuku_flutter/data/task_repository.dart';
import 'package:waktuku_flutter/model/pomodoro_session.dart';
import 'package:waktuku_flutter/model/task.dart';

// Versi palsu dari repository: datanya cukup di memori, tanpa database. Ini
// bisa dibuat karena kedua repository berupa interface.

Task buatTugas({
  int id = 1,
  String title = 'Belajar UTS',
  String notes = '',
  int? dueAt,
  TaskPriority priority = TaskPriority.medium,
  bool isDone = false,
  int target = 4,
  int selesai = 0,
}) {
  return Task(
    id: id,
    title: title,
    notes: notes,
    dueAt: dueAt,
    priority: priority,
    isDone: isDone,
    estimatedPomodoros: target,
    completedPomodoros: selesai,
    createdAt: id,
  );
}

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository([List<Task> awal = const []]) : tasks = [...awal];

  List<Task> tasks;

  /// Bila true, membaca data selalu gagal, meniru database yang rusak.
  bool rusak = false;

  final List<Task> disimpan = [];
  final List<int> dihapus = [];

  final StreamController<void> _perubahan = StreamController.broadcast();

  Stream<T> _amati<T>(T Function() baca) {
    return Stream<void>.multi((pengamat) {
      pengamat.add(null);
      final langganan = _perubahan.stream.listen(pengamat.add);
      pengamat.onCancel = langganan.cancel;
    }).map((_) => rusak ? throw StateError('disk rusak') : baca());
  }

  @override
  Stream<List<Task>> observeTasks() => _amati(() => [...tasks]);

  @override
  Stream<Task?> observeTask(int id) {
    return _amati(() => tasks.where((task) => task.id == id).firstOrNull);
  }

  @override
  Future<int> saveTask(Task task) async {
    disimpan.add(task);
    if (task.id == Task.idBaru) {
      final idTerbesar = tasks.fold(0, (a, t) => t.id > a ? t.id : a);
      tasks.add(
        Task(
          id: idTerbesar + 1,
          title: task.title,
          priority: task.priority,
          createdAt: task.createdAt,
        ),
      );
    } else {
      tasks = [for (final t in tasks) t.id == task.id ? task : t];
    }
    _perubahan.add(null);
    return task.id;
  }

  @override
  Future<void> setDone(int id, {required bool isDone}) async {
    tasks = [
      for (final t in tasks) t.id == id ? t.copyWith(isDone: isDone) : t,
    ];
    _perubahan.add(null);
  }

  @override
  Future<void> deleteTask(int id) async {
    dihapus.add(id);
    tasks = tasks.where((task) => task.id != id).toList();
    _perubahan.add(null);
  }
}

class FakePomodoroRepository implements PomodoroRepository {
  FakePomodoroRepository([this.riwayat = const []]);

  final List<PomodoroSession> riwayat;
  final List<PomodoroSession> selesai = [];
  final List<PomodoroSession> dihentikan = [];

  @override
  Stream<List<PomodoroSession>> observeSessionsForTask(int taskId) {
    return Stream.value(riwayat);
  }

  @override
  Future<void> recordCompletedSession({
    required int taskId,
    required int startedAt,
    required int durationMinutes,
  }) async {
    selesai.add(
      PomodoroSession(
        taskId: taskId,
        startedAt: startedAt,
        durationMinutes: durationMinutes,
        isCompleted: true,
      ),
    );
  }

  @override
  Future<void> recordAbandonedSession({
    required int taskId,
    required int startedAt,
    required int durationMinutes,
  }) async {
    dihentikan.add(
      PomodoroSession(
        taskId: taskId,
        startedAt: startedAt,
        durationMinutes: durationMinutes,
        isCompleted: false,
      ),
    );
  }
}
