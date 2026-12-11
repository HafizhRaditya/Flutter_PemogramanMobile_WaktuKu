// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import 'pomodoro_dao.dart';
import 'pomodoro_repository.dart';
import 'task_dao.dart';
import 'task_repository.dart';
import 'waktuku_database.dart';

/// Dependency Injection manual: satu tempat untuk merakit objek.
///
/// Hanya kelas ini yang tahu bahwa TaskRepository butuh TaskDao, dan TaskDao
/// butuh WaktuKuDatabase. ViewModel cukup menerima repository yang sudah jadi.
class AppContainer {
  const AppContainer({
    required this.taskRepository,
    required this.pomodoroRepository,
  });

  /// Container untuk aplikasi sungguhan. Kedua DAO memakai SATU database yang
  /// sama, supaya perubahan dari salah satunya terlihat oleh yang lain.
  factory AppContainer.luring() {
    final database = WaktuKuDatabase();
    return AppContainer(
      taskRepository: OfflineTaskRepository(TaskDao(database)),
      pomodoroRepository: OfflinePomodoroRepository(PomodoroDao(database)),
    );
  }

  final TaskRepository taskRepository;
  final PomodoroRepository pomodoroRepository;
}
