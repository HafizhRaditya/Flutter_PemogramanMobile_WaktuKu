// PENANGGUNG JAWAB: Afkar Aufaa Farros (Navigasi & pemasangan aplikasi)

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/app_container.dart';
import 'data/waktuku_database.dart';
import 'ui/waktuku_app.dart';

/// Mode demo dinyalakan saat menjalankan aplikasi, bukan dengan mengubah kode:
///
///     flutter run --dart-define=MODE_DEMO=true
///
/// Jadi tidak mungkin lupa mengembalikannya ke durasi asli.
const bool modeDemo = bool.fromEnvironment('MODE_DEMO');

/// `async` karena Hive harus siap SEBELUM layar pertama tampil.
Future<void> main() async {
  // Wajib dipanggil sebelum memakai plugin (Hive butuh lokasi folder HP)
  // ketika main() berisi `await`.
  WidgetsFlutterBinding.ensureInitialized();

  // Menentukan folder penyimpanan Hive di HP secara otomatis.
  await Hive.initFlutter();
  final database = await WaktuKuDatabase.buka();

  runApp(
    WaktuKuApp(container: AppContainer.luring(database), modeDemo: modeDemo),
  );
}
