// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

/// Tingkat prioritas tugas.
///
/// `label` disimpan di enum supaya teks Bahasa Indonesia tidak ditulis
/// berulang-ulang di lapisan UI.
enum TaskPriority {
  low('Rendah'),
  medium('Sedang'),
  high('Tinggi');

  const TaskPriority(this.label);

  final String label;

  /// Mengubah teks dari database kembali menjadi enum.
  ///
  /// Yang disimpan ke Hive adalah namanya ("high"). Data yang rusak atau tidak
  /// dikenal jatuh ke nilai aman [medium], bukan membuat aplikasi error.
  static TaskPriority dariNama(String nama) {
    return values.asNameMap()[nama] ?? medium;
  }
}

/// Satu tugas, disimpan di kotak (box) Hive bernama `tasks`.
///
/// Semua properti `final`. Untuk mengubah data dibuat salinan baru lewat
/// [copyWith], sehingga tidak ada bagian lain yang diam-diam ikut mengubah
/// objek yang sedang ditampilkan layar.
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

  /// Penanda tugas yang belum pernah disimpan. Nomor aslinya diberikan Hive.
  static const int idBaru = 0;

  /// Sama dengan kunci (key) tugas ini di kotak Hive.
  final int id;
  final String title;
  final String notes;

  /// Tenggat sebagai epoch millis (angka), bukan teks, karena angka mudah
  /// dibandingkan saat mengurutkan. Null berarti tanpa tenggat.
  final int? dueAt;

  final TaskPriority priority;
  final bool isDone;

  /// Target jumlah sesi Pomodoro.
  final int estimatedPomodoros;

  /// Sesi fokus yang sudah selesai penuh. Disimpan di sini, bukan dihitung
  /// dari kotak sesi setiap kali kartu digambar, karena kartu sering digambar
  /// ulang saat daftar digulir.
  final int completedPomodoros;

  /// Waktu pembuatan, dipakai sebagai urutan cadangan bila tanpa tenggat.
  final int createdAt;

  /// Bagian target yang sudah tercapai, 0.0 sampai 1.0. Dibatasi `clamp`
  /// supaya bar tidak kebablasan saat sesi melebihi target (misalnya 5 dari 4).
  double progresTerhadap(int target) {
    if (target <= 0) return 0;
    return (completedPomodoros / target).clamp(0.0, 1.0);
  }

  /// Tenggat dibungkus fungsi (`dueAt: () => null`) karena nilai null punya
  /// arti sendiri: "hapus tenggat". Kalau parameternya `int?` biasa, "tidak
  /// diubah" dan "dihapus" sama-sama null dan tidak bisa dibedakan.
  Task copyWith({
    int? id,
    String? title,
    String? notes,
    int? Function()? dueAt,
    TaskPriority? priority,
    bool? isDone,
    int? estimatedPomodoros,
    int? completedPomodoros,
  }) {
    return Task(
      id: id ?? this.id,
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
}
