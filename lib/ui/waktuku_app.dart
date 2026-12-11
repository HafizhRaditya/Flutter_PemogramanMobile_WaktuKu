// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../data/app_container.dart';
import 'navigation/main_shell.dart';
import 'theme/theme.dart';
import 'viewmodel/pomodoro_view_model.dart';
import 'viewmodel/task_view_model.dart';

class WaktuKuApp extends StatelessWidget {
  const WaktuKuApp({super.key, required this.container, this.modeDemo = false});

  final AppContainer container;

  final bool modeDemo;

  @override
  Widget build(BuildContext context) {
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
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const MainShell(),
      ),
    );
  }
}
