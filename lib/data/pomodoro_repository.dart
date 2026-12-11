// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/pomodoro_session.dart';
import 'pomodoro_dao.dart';

/// Pintu data sesi Pomodoro bagi ViewModel.
///
/// Waktu mulai diterima sebagai parameter, bukan diambil dari jam HP di dalam
/// sini. Repository yang memanggil jam sendiri tidak bisa diuji, karena
/// hasilnya berbeda setiap kali dijalankan.
abstract interface class PomodoroRepository {
  /// Riwayat sesi sebuah tugas, terbaru di atas.
  Stream<List<PomodoroSession>> observeSessionsForTask(int taskId);

  /// Mencatat sesi yang selesai penuh, sekaligus menaikkan progres tugas.
  Future<void> recordCompletedSession({
    required int taskId,
    required int startedAt,
    required int durationMinutes,
  });

  /// Mencatat sesi yang dihentikan di tengah jalan. Progres tugas tidak naik.
  Future<void> recordAbandonedSession({
    required int taskId,
    required int startedAt,
    required int durationMinutes,
  });
}

class OfflinePomodoroRepository implements PomodoroRepository {
  const OfflinePomodoroRepository(this._pomodoroDao);

  final PomodoroDao _pomodoroDao;

  @override
  Stream<List<PomodoroSession>> observeSessionsForTask(int taskId) {
    return _pomodoroDao.observeSessionsForTask(taskId);
  }

  @override
  Future<void> recordCompletedSession({
    required int taskId,
    required int startedAt,
    required int durationMinutes,
  }) {
    return _pomodoroDao.insert(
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
  }) {
    return _pomodoroDao.insert(
      PomodoroSession(
        taskId: taskId,
        startedAt: startedAt,
        durationMinutes: durationMinutes,
        isCompleted: false,
      ),
    );
  }
}
