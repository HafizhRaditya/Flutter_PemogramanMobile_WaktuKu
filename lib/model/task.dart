// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database SQLite)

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
  /// SQLite tidak mengenal enum, jadi yang disimpan adalah namanya ("high").
  /// Data yang rusak atau tidak dikenal jatuh ke nilai aman [medium], bukan
  /// membuat aplikasi error.
  static TaskPriority dariNama(String nama) {
    return values.asNameMap()[nama] ?? medium;
  }
}

/// Satu baris di tabel `tasks`.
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

  /// Penanda tugas yang belum pernah disimpan. Id aslinya dibuat SQLite.
  static const int idBaru = 0;

  final int id;
  final String title;
  final String notes;

  /// Tenggat sebagai epoch millis (angka), bukan teks, karena hanya angka yang
  /// bisa diurutkan dengan benar oleh SQL. Null berarti tanpa tenggat.
  final int? dueAt;

  final TaskPriority priority;
  final bool isDone;

  /// Target jumlah sesi Pomodoro.
  final int estimatedPomodoros;

  /// Sesi fokus yang sudah selesai penuh. Disimpan di sini, bukan dihitung
  /// dengan COUNT(*) setiap kali kartu digambar, karena kartu sering digambar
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

  /// Baris database -> objek Task. SQLite tidak punya tipe boolean, jadi
  /// `is_done` disimpan sebagai angka 0 atau 1.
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

  /// Objek Task -> baris database. Id tidak ikut ditulis: saat menambah, id
  /// dibuat SQLite; saat mengubah, id dipakai di WHERE.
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
