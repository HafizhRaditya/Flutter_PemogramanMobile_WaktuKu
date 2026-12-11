// PENANGGUNG JAWAB: Biladi Amna (Logika Beranda & Detail / ViewModel)

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/pomodoro_repository.dart';
import '../../data/task_repository.dart';
import '../../model/pomodoro_session.dart';
import '../../model/task.dart';

/// Isian formulir yang sedang diedit.
///
/// Sengaja dipisah dari [Task]: Task adalah data yang SUDAH tersimpan,
/// sedangkan form adalah data yang BELUM disimpan. Dengan membandingkan
/// keduanya, kita tahu apakah pengguna sudah mengubah sesuatu.
class TaskDetailForm {
  const TaskDetailForm({
    required this.title,
    required this.notes,
    required this.priority,
    required this.dueAt,
    required this.estimatedPomodoros,
  });

  /// Isian awal formulir dari tugas yang tersimpan.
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

  /// Judul yang isinya hanya spasi dianggap kosong.
  bool get judulValid => title.trim().isNotEmpty;

  /// Di Kotlin `data class` otomatis bisa dibandingkan isinya. Di Dart dua
  /// objek berbeda dianggap tidak sama, jadi perbandingannya ditulis sendiri.
  bool samaDengan(TaskDetailForm lain) {
    return title == lain.title &&
        notes == lain.notes &&
        priority == lain.priority &&
        dueAt == lain.dueAt &&
        estimatedPomodoros == lain.estimatedPomodoros;
  }

  /// `dueAt` berupa fungsi dengan alasan yang sama seperti Task.copyWith:
  /// null berarti "hapus tenggat".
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

/// Kondisi layar Detail Tugas. Polanya sama dengan HomeUiState.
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

  /// Tugas sebagaimana tersimpan di database.
  final Task task;

  /// Isian formulir saat ini, mungkin sudah diubah pengguna.
  final TaskDetailForm form;

  /// Riwayat sesi, terbaru di atas.
  final List<PomodoroSession> sessions;

  bool get adaPerubahan => !form.samaDengan(TaskDetailForm.dari(task));

  bool get bisaDisimpan => form.judulValid && adaPerubahan;
}

class TaskDetailError extends TaskDetailUiState {
  const TaskDetailError(this.message);

  final String message;
}

/// State dan logika layar Detail Tugas.
///
/// Isian formulir disimpan di sini, bukan di layar, karena punya aturan:
/// judul wajib diisi, target sesi 1 sampai 12, dan tombol Simpan hanya aktif
/// bila ada perubahan. Dengan begitu aturannya bisa diuji tanpa tampilan.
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

  /// Membedakan "belum dibaca" dengan "sudah dibaca, tetapi tidak ada", karena
  /// pada kedua keadaan itu [_task] sama-sama null.
  bool _tugasSudahDibaca = false;

  /// null berarti pengguna belum mengubah apa pun, jadi formulir cukup
  /// menampilkan isi tugas dari database.
  TaskDetailForm? _form;

  /// Begitu baris terhapus, database mengirim null. Tanpa penanda ini layar
  /// sempat menampilkan "Tugas tidak ditemukan" sebelum ditutup.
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

  // MENGUBAH ISIAN: ambil isian saat ini, buat salinan dengan satu bagian
  // diganti, lalu susun ulang state.

  void ubahJudul(String judul) =>
      _ubahForm((form) => form.copyWith(title: judul));

  void ubahCatatan(String catatan) =>
      _ubahForm((form) => form.copyWith(notes: catatan));

  void ubahPrioritas(TaskPriority prioritas) =>
      _ubahForm((form) => form.copyWith(priority: prioritas));

  /// [tenggat] dalam epoch millis, atau null untuk menghapus tenggat.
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

  /// Menyimpan perubahan. Mengembalikan true bila benar-benar tersimpan, dan
  /// layar baru ditutup setelah itu.
  Future<bool> simpan() async {
    final state = _uiState;
    // Diperiksa lagi walaupun tombolnya sudah dinonaktifkan: aturan bisnis
    // tidak boleh bergantung pada tampilan.
    if (state is! TaskDetailSuccess || !state.form.judulValid) return false;

    final form = state.form;
    // copyWith mempertahankan kolom yang tidak ada di formulir, misalnya
    // isDone, completedPomodoros, dan createdAt.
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

  /// Menghapus tugas beserta riwayat sesinya. Mengembalikan true bila berhasil.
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
