// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

/// Satu sesi fokus, disimpan di kotak Hive bernama `pomodoro_sessions`.
///
/// Setiap sesi selalu milik satu tugas lewat [taskId]. Hive tidak punya
/// foreign key seperti SQL, jadi aturan ini dijaga di PomodoroDao: sesi untuk
/// tugas yang tidak ada ditolak, dan sesi ikut terhapus saat tugasnya dihapus.
class PomodoroSession {
  const PomodoroSession({
    required this.taskId,
    required this.startedAt,
    required this.durationMinutes,
    required this.isCompleted,
  });

  final int taskId;

  /// Kapan sesi dimulai, dalam epoch millis.
  final int startedAt;

  /// Lama sesi disimpan per sesi supaya riwayat tetap benar walaupun durasi
  /// bawaan suatu saat diubah.
  final int durationMinutes;

  /// true hanya bila sesi berjalan sampai habis. Sesi yang dihentikan di
  /// tengah jalan tetap dicatat, tetapi tidak menambah progres tugas.
  final bool isCompleted;
}
