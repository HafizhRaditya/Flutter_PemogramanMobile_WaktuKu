// PENANGGUNG JAWAB: Biladi Amna (Logika Beranda & Detail / ViewModel)

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/task_repository.dart';
import '../../model/task.dart';

enum TaskFilter {
  all('Semua'),
  active('Belum selesai'),
  done('Selesai');

  const TaskFilter(this.label);

  final String label;

  bool cocok(Task task) => switch (this) {
    TaskFilter.all => true,
    TaskFilter.active => !task.isDone,
    TaskFilter.done => task.isDone,
  };
}

sealed class HomeUiState {
  const HomeUiState();
}

class HomeLoading extends HomeUiState {
  const HomeLoading();
}

class HomeSuccess extends HomeUiState {
  const HomeSuccess({
    required this.tasks,
    required this.filter,
    required this.totalCount,
    required this.doneCount,
  });

  final List<Task> tasks;
  final TaskFilter filter;

  final int totalCount;
  final int doneCount;
}

class HomeError extends HomeUiState {
  const HomeError(this.message);

  final String message;
}

class TaskViewModel extends ChangeNotifier {
  TaskViewModel(this._taskRepository, {this._nowMillis = _jamSistem}) {
    _langganan = _taskRepository.observeTasks().listen(
      (tasks) {
        _semuaTugas = tasks;
        _susunState();
      },
      onError: (Object error) {
        debugPrint('Gagal memuat tugas: $error');
        _uiState = const HomeError(
          'Gagal memuat daftar tugas. Coba buka ulang aplikasi.',
        );
        notifyListeners();
      },
    );
  }

  static int _jamSistem() => DateTime.now().millisecondsSinceEpoch;

  final TaskRepository _taskRepository;
  final int Function() _nowMillis;
  late final StreamSubscription<List<Task>> _langganan;

  List<Task>? _semuaTugas;
  TaskFilter _filter = TaskFilter.all;

  final Set<int> _menungguDihapus = {};

  HomeUiState _uiState = const HomeLoading();

  HomeUiState get uiState => _uiState;

  void _susunState() {
    final semua = _semuaTugas;
    if (semua == null) return;

    final terlihat = semua
        .where((task) => !_menungguDihapus.contains(task.id))
        .toList();

    _uiState = HomeSuccess(
      tasks: terlihat.where(_filter.cocok).toList(),
      filter: _filter,
      totalCount: terlihat.length,
      doneCount: terlihat.where((task) => task.isDone).length,
    );
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    _susunState();
  }

  Future<void> addTask({
    required String title,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final judul = title.trim();
    if (judul.isEmpty) return;

    await _taskRepository.saveTask(
      Task(title: judul, priority: priority, createdAt: _nowMillis()),
    );
  }

  Future<void> toggleTaskDone(Task task) {
    return _taskRepository.setDone(task.id, isDone: !task.isDone);
  }

  void markForDeletion(Task task) {
    _menungguDihapus.add(task.id);
    _susunState();
  }

  void undoDeletion(Task task) {
    _menungguDihapus.remove(task.id);
    _susunState();
  }

  Future<void> deleteTask(Task task) async {
    await _taskRepository.deleteTask(task.id);
    _semuaTugas = _semuaTugas?.where((t) => t.id != task.id).toList();
    _menungguDihapus.remove(task.id);
    _susunState();
  }

  @override
  void dispose() {
    _langganan.cancel();
    super.dispose();
  }
}
