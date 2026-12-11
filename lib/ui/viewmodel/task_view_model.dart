// PENANGGUNG JAWAB: Biladi Amna (Logika Beranda & Detail / ViewModel)

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/task_repository.dart';
import '../../model/task.dart';

/// Pilihan penyaringan daftar tugas di Beranda.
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

/// Kondisi layar Beranda: Loading, Success, atau Error.
///
/// `sealed` (sama seperti sealed interface di Kotlin) berarti daftar
/// kemungkinannya tertutup. Saat layar memeriksanya dengan `switch`, compiler
/// memaksa ketiganya ditangani. Lupa satu, kode tidak bisa dijalankan.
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

  /// Daftar yang SUDAH disaring, siap digambar.
  final List<Task> tasks;
  final TaskFilter filter;

  /// Dihitung sebelum disaring, supaya ringkasan "3/10 selesai" tidak berubah
  /// saat filter diganti.
  final int totalCount;
  final int doneCount;
}

class HomeError extends HomeUiState {
  const HomeError(this.message);

  final String message;
}

/// State dan logika layar Beranda.
///
/// `ChangeNotifier` + `notifyListeners()` menggantikan `StateFlow` di Kotlin:
/// setiap kali state berubah, widget yang memakai `context.watch` digambar
/// ulang. Layar hanya membaca [uiState] dan memanggil fungsi di kelas ini.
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

  /// null berarti database belum pernah berhasil dibaca.
  List<Task>? _semuaTugas;
  TaskFilter _filter = TaskFilter.all;

  /// Tugas yang "menunggu dihapus": hilang dari layar, tetapi masih ada di
  /// database selama Snackbar "Urungkan" tampil. Dipakai Set karena pengguna
  /// bisa menghapus beberapa tugas berturut-turut.
  final Set<int> _menungguDihapus = {};

  HomeUiState _uiState = const HomeLoading();

  HomeUiState get uiState => _uiState;

  /// Menggabungkan data database, filter, dan tugas yang menunggu dihapus
  /// menjadi satu state. Perannya sama dengan `combine` di Kotlin, dan
  /// dipanggil setiap kali salah satu dari ketiganya berubah.
  void _susunState() {
    final semua = _semuaTugas;
    if (semua == null) return;

    // Disingkirkan paling awal, supaya daftar, ringkasan, dan tampilan kosong
    // sepakat bahwa tugas itu sudah tidak ada.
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

  /// Validasi ditaruh di sini, bukan di layar, supaya aturannya berlaku dari
  /// mana pun fungsi ini dipanggil.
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

  // MENGHAPUS DENGAN "URUNGKAN" dibagi tiga langkah:
  //   1. markForDeletion -> tugas disembunyikan dari layar
  //   2. undoDeletion    -> "Urungkan" ditekan, tugas muncul lagi
  //   3. deleteTask      -> Snackbar hilang, tugas BARU dihapus dari database
  //
  // Kenapa tidak langsung dihapus lalu dimasukkan ulang saat diurungkan?
  // Karena ON DELETE CASCADE ikut menghapus riwayat sesinya, dan riwayat itu
  // tidak kembali walaupun tugasnya dimasukkan ulang.

  void markForDeletion(Task task) {
    _menungguDihapus.add(task.id);
    _susunState();
  }

  void undoDeletion(Task task) {
    _menungguDihapus.remove(task.id);
    _susunState();
  }

  /// Penanda baru dilepas saat data terbaru dari database sudah tidak memuat
  /// tugas ini. Kalau dilepas lebih cepat, tugas sempat muncul lagi sekejap.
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
