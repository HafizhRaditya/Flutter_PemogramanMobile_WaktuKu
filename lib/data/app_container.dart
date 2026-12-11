// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import 'pomodoro_dao.dart';
import 'pomodoro_repository.dart';
import 'task_dao.dart';
import 'task_repository.dart';
import 'waktuku_database.dart';

class AppContainer {
  const AppContainer({
    required this.taskRepository,
    required this.pomodoroRepository,
  });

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
