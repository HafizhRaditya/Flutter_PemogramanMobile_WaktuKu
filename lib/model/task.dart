// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

enum TaskPriority {
  low('Rendah'),
  medium('Sedang'),
  high('Tinggi');

  const TaskPriority(this.label);

  final String label;

  static TaskPriority dariNama(String nama) {
    return values.asNameMap()[nama] ?? medium;
  }
}

class Task {
  const Task({
    this.id = idBaru,
    required this.title,
    this.notes = '',
    this.dueAt,
    this.priority = TaskPriority.medium,
    this.isDone = false,
    this.estimatedPomodoros = 1,
    this.completedPomodoros = 0,
    required this.createdAt,
  });

  static const int idBaru = 0;

  final int id;
  final String title;
  final String notes;

  final int? dueAt;

  final TaskPriority priority;
  final bool isDone;

  final int estimatedPomodoros;

  final int completedPomodoros;

  final int createdAt;

  double progresTerhadap(int target) {
    if (target <= 0) return 0;
    return (completedPomodoros / target).clamp(0.0, 1.0);
  }

  Task copyWith({
    String? title,
    String? notes,
    int? Function()? dueAt,
    TaskPriority? priority,
    bool? isDone,
    int? estimatedPomodoros,
    int? completedPomodoros,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueAt: dueAt != null ? dueAt() : this.dueAt,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      createdAt: createdAt,
    );
  }

  factory Task.fromMap(Map<String, Object?> map) {
    return Task(
      id: map['id'] as int,
      title: map['title'] as String,
      notes: map['notes'] as String,
      dueAt: map['due_at'] as int?,
      priority: TaskPriority.dariNama(map['priority'] as String),
      isDone: map['is_done'] == 1,
      estimatedPomodoros: map['estimated_pomodoros'] as int,
      completedPomodoros: map['completed_pomodoros'] as int,
      createdAt: map['created_at'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'notes': notes,
      'due_at': dueAt,
      'priority': priority.name,
      'is_done': isDone ? 1 : 0,
      'estimated_pomodoros': estimatedPomodoros,
      'completed_pomodoros': completedPomodoros,
      'created_at': createdAt,
    };
  }
}
