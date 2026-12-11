// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_container.dart';
import '../screens/home_screen.dart';
import '../screens/task_detail_screen.dart';
import '../screens/timer_screen.dart';
import '../viewmodel/pomodoro_view_model.dart';
import '../viewmodel/task_detail_view_model.dart';

enum TabUtama {
  beranda('Beranda', Icons.home_outlined, Icons.home),
  fokus('Fokus', Icons.timer_outlined, Icons.timer);

  const TabUtama(this.label, this.ikon, this.ikonAktif);

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  TabUtama _tab = TabUtama.beranda;

  void _bukaTab(TabUtama tab) {
    if (tab == TabUtama.fokus) {
      context.read<PomodoroViewModel>().batalkanPermintaan();
    }
    setState(() => _tab = tab);
  }

  void _mulaiFokus(int taskId) {
    context.read<PomodoroViewModel>().pilihTugas(taskId);
    setState(() => _tab = TabUtama.fokus);
  }

  void _bukaDetail(int taskId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (context) {
            final container = context.read<AppContainer>();
            return TaskDetailViewModel(
              taskId: taskId,
              taskRepository: container.taskRepository,
              pomodoroRepository: container.pomodoroRepository,
            );
          },
          child: const TaskDetailScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == TabUtama.beranda,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) _bukaTab(TabUtama.beranda);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab.index,
          children: [
            HomeScreen(onTaskClick: _bukaDetail, onStartFocus: _mulaiFokus),
            const TimerScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab.index,
          onDestinationSelected: (index) => _bukaTab(TabUtama.values[index]),
          destinations: [
            for (final tab in TabUtama.values)
              NavigationDestination(
                icon: Icon(tab.ikon),
                selectedIcon: Icon(tab.ikonAktif),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
