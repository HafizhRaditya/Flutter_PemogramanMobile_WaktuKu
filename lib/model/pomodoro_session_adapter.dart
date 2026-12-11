// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

import 'package:hive/hive.dart';

import 'pomodoro_session.dart';

/// Cara Hive menyimpan dan membaca PomodoroSession. Aturannya sama dengan
/// TaskAdapter: typeId unik, dan urutan read sama dengan urutan write.
class PomodoroSessionAdapter extends TypeAdapter<PomodoroSession> {
  @override
  final int typeId = 2;

  @override
  PomodoroSession read(BinaryReader reader) {
    return PomodoroSession(
      taskId: reader.readInt(),
      startedAt: reader.readInt(),
      durationMinutes: reader.readInt(),
      isCompleted: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, PomodoroSession obj) {
    writer.writeInt(obj.taskId);
    writer.writeInt(obj.startedAt);
    writer.writeInt(obj.durationMinutes);
    writer.writeBool(obj.isCompleted);
  }
}
