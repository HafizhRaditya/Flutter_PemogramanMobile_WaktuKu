// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

import 'package:hive/hive.dart';

import '../model/pomodoro_session.dart';
import '../model/pomodoro_session_adapter.dart';
import '../model/task.dart';
import '../model/task_adapter.dart';

/// Pintu utama penyimpanan Hive: mendaftarkan adapter dan membuka kotak.
///
/// Hive menyimpan data di "kotak" (box), mirip map: setiap isi punya kunci
/// (key) dan nilai. WaktuKu memakai dua kotak, `tasks` dan `pomodoro_sessions`.
class WaktuKuDatabase {
  WaktuKuDatabase._(this.tasks, this.sessions);

  static const String kotakTugas = 'tasks';
  static const String kotakSesi = 'pomodoro_sessions';

  /// Kunci = id tugas, nilai = Task.
  final Box<Task> tasks;

  /// Kunci = nomor urut sesi, nilai = PomodoroSession.
  final Box<PomodoroSession> sessions;

  /// Dipanggil SEKALI di main(), setelah `Hive.initFlutter()`.
  ///
  /// Adapter wajib didaftarkan SEBELUM kotak dibuka. Kalau tidak, Hive tidak
  /// tahu cara membaca Task dan aplikasi error saat dibuka.
  static Future<WaktuKuDatabase> buka() async {
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskAdapter());
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(PomodoroSessionAdapter());
    }
    return WaktuKuDatabase._(
      await Hive.openBox<Task>(kotakTugas),
      await Hive.openBox<PomodoroSession>(kotakSesi),
    );
  }

  /// Menjalankan [baca] sekarang, lalu mengulanginya setiap kali isi [kotak]
  /// berubah. Ini pengganti `Flow` milik Room.
  ///
  /// `box.watch()` adalah Stream bawaan Hive yang mengirim kabar setiap kali
  /// ada data ditambah, diubah, atau dihapus. Berkat itu layar ter-update
  /// sendiri tanpa kode refresh.
  Stream<T> amati<T>(Box<Object?> kotak, T Function() baca) {
    return Stream<T>.multi((pengamat) {
      pengamat.add(baca());
      final langganan = kotak.watch().listen((_) => pengamat.add(baca()));
      pengamat.onCancel = langganan.cancel;
    });
  }

  Future<void> tutup() async {
    await tasks.close();
    await sessions.close();
  }
}
