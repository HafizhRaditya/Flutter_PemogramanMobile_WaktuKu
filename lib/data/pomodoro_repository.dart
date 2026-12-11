// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

import '../model/pomodoro_session.dart';
import 'pomodoro_dao.dart';

abstract interface class PomodoroRepository {
  Stream<List<PomodoroSession>> observeSessionsForTask(int taskId);

  Future<void> recordCompletedSession({
    required int taskId,
    required int startedAt,
    required int durationMinutes,
  });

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
