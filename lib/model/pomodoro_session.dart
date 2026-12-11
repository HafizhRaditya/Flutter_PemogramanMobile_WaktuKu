// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

class PomodoroSession {
  const PomodoroSession({
    this.id = 0,
    required this.taskId,
    required this.startedAt,
    required this.durationMinutes,
    required this.isCompleted,
  });

  final int id;
  final int taskId;

  final int startedAt;

  final int durationMinutes;

  final bool isCompleted;

  factory PomodoroSession.fromMap(Map<String, Object?> map) {
    return PomodoroSession(
      id: map['id'] as int,
      taskId: map['task_id'] as int,
      startedAt: map['started_at'] as int,
      durationMinutes: map['duration_minutes'] as int,
      isCompleted: map['is_completed'] == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'task_id': taskId,
      'started_at': startedAt,
      'duration_minutes': durationMinutes,
      'is_completed': isCompleted ? 1 : 0,
    };
  }
}
