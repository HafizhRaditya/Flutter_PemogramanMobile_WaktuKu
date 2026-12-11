// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

/// Satu sesi fokus, satu baris di tabel `pomodoro_sessions`.
///
/// Setiap sesi selalu milik satu tugas. Aturan itu dijaga database lewat
/// foreign key (lihat WaktuKuDatabase), bukan sekadar kesepakatan di kode.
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

  /// Kapan sesi dimulai, dalam epoch millis.
  final int startedAt;

  /// Lama sesi disimpan per sesi supaya riwayat tetap benar walaupun durasi
  /// bawaan suatu saat diubah.
  final int durationMinutes;

  /// true hanya bila sesi berjalan sampai habis. Sesi yang dihentikan di
  /// tengah jalan tetap dicatat, tetapi tidak menambah progres tugas.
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
