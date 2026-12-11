// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

import 'package:hive/hive.dart';

import 'task.dart';

/// TypeAdapter memberi tahu Hive cara menyimpan (write) dan membaca (read)
/// objek Task dalam bentuk biner. Polanya sama dengan ObatAdapter di CPMK03.
///
/// Aturan penting:
/// 1. typeId harus unik untuk setiap class (0 sampai 223).
/// 2. Urutan read HARUS sama persis dengan urutan write.
/// 3. Urutan ini tidak boleh diubah setelah aplikasi dipakai, karena data lama
///    akan terbaca salah.
class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 1;

  @override
  Task read(BinaryReader reader) {
    return Task(
      id: reader.readInt(),
      title: reader.readString(),
      notes: reader.readString(),
      // Tenggat boleh kosong. Hive bisa menyimpan null lewat `write`/`read`
      // umum, sedangkan `readInt` hanya untuk angka yang pasti ada.
      dueAt: reader.read() as int?,
      // Enum disimpan sebagai namanya ("high"), lalu diubah kembali.
      priority: TaskPriority.dariNama(reader.readString()),
      isDone: reader.readBool(),
      estimatedPomodoros: reader.readInt(),
      completedPomodoros: reader.readInt(),
      createdAt: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.notes);
    writer.write(obj.dueAt);
    writer.writeString(obj.priority.name);
    writer.writeBool(obj.isDone);
    writer.writeInt(obj.estimatedPomodoros);
    writer.writeInt(obj.completedPomodoros);
    writer.writeInt(obj.createdAt);
  }
}
