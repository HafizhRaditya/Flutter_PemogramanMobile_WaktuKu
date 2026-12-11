// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../data/app_container.dart';
import 'navigation/main_shell.dart';
import 'theme/theme.dart';
import 'viewmodel/pomodoro_view_model.dart';
import 'viewmodel/task_view_model.dart';

/// Widget paling atas: memasang ViewModel, tema, dan bahasa.
class WaktuKuApp extends StatelessWidget {
  const WaktuKuApp({super.key, required this.container, this.modeDemo = false});

  final AppContainer container;

  /// true -> fokus 5 detik, istirahat 1 dan 3 detik (untuk video/presentasi).
  final bool modeDemo;

  @override
  Widget build(BuildContext context) {
    // Provider dipasang DI ATAS MaterialApp supaya bisa dibaca semua layar,
    // termasuk layar Detail yang dibuka lewat Navigator. Karena itu juga hanya
    // ada SATU timer, dan timernya tetap berjalan saat pengguna pindah layar.
    return MultiProvider(
      providers: [
        Provider<AppContainer>.value(value: container),
        ChangeNotifierProvider(
          create: (_) => TaskViewModel(container.taskRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => PomodoroViewModel(
            taskRepository: container.taskRepository,
            pomodoroRepository: container.pomodoroRepository,
            durasiDetik: modeDemo
                ? PomodoroViewModel.durasiDemo
                : PomodoroViewModel.durasiNormal,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'WaktuKu',
        debugShowCheckedModeBanner: false,
        theme: temaTerang,
        darkTheme: temaGelap,
        // themeMode tidak diisi karena bawaannya sudah mengikuti HP.
        //
        // Bahasa Indonesia untuk pemilih tanggal dan nama bulan.
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const MainShell(),
      ),
    );
  }
}
