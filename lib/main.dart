// PENANGGUNG JAWAB: Afkar Aufaa Farros (Navigasi & pemasangan aplikasi)

import 'package:flutter/material.dart';

import 'data/app_container.dart';
import 'ui/waktuku_app.dart';

/// Mode demo dinyalakan saat menjalankan aplikasi, bukan dengan mengubah kode:
///
///     flutter run --dart-define=MODE_DEMO=true
///
/// Jadi tidak mungkin lupa mengembalikannya ke durasi asli.
const bool modeDemo = bool.fromEnvironment('MODE_DEMO');

void main() {
  runApp(WaktuKuApp(container: AppContainer.luring(), modeDemo: modeDemo));
}
