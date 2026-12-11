// PENANGGUNG JAWAB: Biladi Amna (Logika Beranda & Detail / ViewModel)

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/pomodoro_repository.dart';
import '../../data/task_repository.dart';
import '../../model/pomodoro_session.dart';
import '../../model/task.dart';

class TaskDetailForm {
  const TaskDetailForm({
    required this.title,
    required this.notes,
    required this.priority,
    required this.dueAt,
    required this.estimatedPomodoros,
  });

  factory TaskDetailForm.dari(Task task) {
    return TaskDetailForm(
      title: task.title,
      notes: task.notes,
      priority: task.priority,
      dueAt: task.dueAt,
      estimatedPomodoros: task.estimatedPomodoros,
    );
  }

  static const int targetMin = 1;
  static const int targetMax = 12;

  final String title;
  final String notes;
  final TaskPriority priority;
  final int? dueAt;
  final int estimatedPomodoros;

  bool get judulValid => title.trim().isNotEmpty;

  bool samaDengan(TaskDetailForm lain) {
    return title == lain.title &&
        notes == lain.notes &&
        priority == lain.priority &&
        dueAt == lain.dueAt &&
        estimatedPomodoros == lain.estimatedPomodoros;
  }

  TaskDetailForm copyWith({
    String? title,
    String? notes,
    TaskPriority? priority,
    int? Function()? dueAt,
    int? estimatedPomodoros,
  }) {
    return TaskDetailForm(
      title: title ?? this.title,
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
      dueAt: dueAt != null ? dueAt() : this.dueAt,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
    );
  }
}

sealed class TaskDetailUiState {
  const TaskDetailUiState();
}

class TaskDetailLoading extends TaskDetailUiState {
  const TaskDetailLoading();
}

class TaskDetailSuccess extends TaskDetailUiState {
  const TaskDetailSuccess({
    required this.task,
    required this.form,
    required this.sessions,
  });

  final Task task;

  final TaskDetailForm form;

  final List<PomodoroSession> sessions;

  bool get adaPerubahan => !form.samaDengan(TaskDetailForm.dari(task));

  bool get bisaDisimpan => form.judulValid && adaPerubahan;
}

class TaskDetailError extends TaskDetailUiState {
  const TaskDetailError(this.message);

  final String message;
}

class TaskDetailViewModel extends ChangeNotifier {
  TaskDetailViewModel({
    required int taskId,
    required TaskRepository taskRepository,
    required PomodoroRepository pomodoroRepository,
  }) : _taskRepository = taskRepository {
    _langgananTugas = taskRepository.observeTask(taskId).listen((task) {
      _task = task;
      _tugasSudahDibaca = true;
      _susunState();
    }, onError: _tampilkanGagal);

    _langgananSesi = pomodoroRepository.observeSessionsForTask(taskId).listen((
      sessions,
    ) {
      _sessions = sessions;
      _susunState();
    }, onError: _tampilkanGagal);
  }

  final TaskRepository _taskRepository;
  late final StreamSubscription<Task?> _langgananTugas;
  late final StreamSubscription<List<PomodoroSession>> _langgananSesi;

  Task? _task;
  List<PomodoroSession>? _sessions;

  bool _tugasSudahDibaca = false;

  TaskDetailForm? _form;

  bool _sedangMenghapus = false;

  TaskDetailUiState _uiState = const TaskDetailLoading();

  TaskDetailUiState get uiState => _uiState;

  void _tampilkanGagal(Object error) {
    debugPrint('Gagal memuat detail tugas: $error');
    _uiState = const TaskDetailError('Gagal memuat tugas.');
    notifyListeners();
  }

  void _susunState() {
    final task = _task;
    final sessions = _sessions;
    if (!_tugasSudahDibaca || sessions == null) return;

    if (task != null) {
      _uiState = TaskDetailSuccess(
        task: task,
        form: _form ?? TaskDetailForm.dari(task),
        sessions: sessions,
      );
    } else if (_sedangMenghapus) {
      _uiState = const TaskDetailLoading();
    } else {
      _uiState = const TaskDetailError(
        'Tugas tidak ditemukan. Mungkin sudah dihapus.',
      );
    }
    notifyListeners();
  }

  void ubahJudul(String judul) =>
      _ubahForm((form) => form.copyWith(title: judul));

  void ubahCatatan(String catatan) =>
      _ubahForm((form) => form.copyWith(notes: catatan));

  void ubahPrioritas(TaskPriority prioritas) =>
      _ubahForm((form) => form.copyWith(priority: prioritas));

  void ubahTenggat(int? tenggat) =>
      _ubahForm((form) => form.copyWith(dueAt: () => tenggat));

  void tambahTarget() => _ubahTarget(1);

  void kurangiTarget() => _ubahTarget(-1);

  void _ubahTarget(int selisih) {
    _ubahForm(
      (form) => form.copyWith(
        estimatedPomodoros: (form.estimatedPomodoros + selisih).clamp(
          TaskDetailForm.targetMin,
          TaskDetailForm.targetMax,
        ),
      ),
    );
  }

  void _ubahForm(TaskDetailForm Function(TaskDetailForm) perubahan) {
    final state = _uiState;
    if (state is! TaskDetailSuccess) return;

    _form = perubahan(state.form);
    _susunState();
  }

  Future<bool> simpan() async {
    final state = _uiState;
    if (state is! TaskDetailSuccess || !state.form.judulValid) return false;

    final form = state.form;
    await _taskRepository.saveTask(
      state.task.copyWith(
        title: form.title.trim(),
        notes: form.notes.trim(),
        priority: form.priority,
        dueAt: () => form.dueAt,
        estimatedPomodoros: form.estimatedPomodoros,
      ),
    );
    return true;
  }

  Future<bool> hapus() async {
    final state = _uiState;
    if (state is! TaskDetailSuccess) return false;

    _sedangMenghapus = true;
    await _taskRepository.deleteTask(state.task.id);
    return true;
  }

  @override
  void dispose() {
    _langgananTugas.cancel();
    _langgananSesi.cancel();
    super.dispose();
  }
}
