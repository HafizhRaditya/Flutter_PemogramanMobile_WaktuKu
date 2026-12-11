// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_container.dart';
import '../screens/home_screen.dart';
import '../screens/task_detail_screen.dart';
import '../screens/timer_screen.dart';
import '../viewmodel/pomodoro_view_model.dart';
import '../viewmodel/task_detail_view_model.dart';

/// Tab di bilah navigasi bawah. Urutannya harus sama dengan urutan layar di
/// IndexedStack pada MainShell.
enum TabUtama {
  beranda('Beranda', Icons.home_outlined, Icons.home),
  // Ikon jam menandakan TEMPAT (layar timer). Sengaja dibedakan dari ikon
  // segitiga di kartu tugas, yang menandakan AKSI memulai.
  fokus('Fokus', Icons.timer_outlined, Icons.timer);

  const TabUtama(this.label, this.ikon, this.ikonAktif);

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
}

/// Kerangka utama: bilah navigasi bawah dan layar Beranda atau Fokus di atasnya.
///
/// Semua perpindahan layar diputuskan di sini, jadi HomeScreen dan TimerScreen
/// tidak saling mengenal. Perannya sama dengan WaktuKuApp dan WaktuKuNavHost
/// di versi Kotlin.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  TabUtama _tab = TabUtama.beranda;

  void _bukaTab(TabUtama tab) {
    // Fokus yang dibuka lewat tab berarti tidak memilih tugas baru.
    if (tab == TabUtama.fokus) {
      context.read<PomodoroViewModel>().batalkanPermintaan();
    }
    setState(() => _tab = tab);
  }

  void _mulaiFokus(int taskId) {
    context.read<PomodoroViewModel>().pilihTugas(taskId);
    setState(() => _tab = TabUtama.fokus);
  }

  /// Layar Detail ditumpuk di atas kerangka ini, jadi bilah bawah otomatis
  /// tertutup.
  ///
  /// taskId dikirim lewat constructor. Salah tipe atau lupa mengirimnya
  /// langsung ketahuan oleh compiler, sama tujuannya dengan Type-Safe
  /// Navigation di versi Kotlin.
  void _bukaDetail(int taskId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        // ViewModel dibuat bersama layarnya, dan ChangeNotifierProvider
        // otomatis memanggil dispose() saat layar ditutup.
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
    // Tombol kembali HP di tab Fokus mengembalikan ke Beranda dulu. Aplikasi
    // baru keluar bila tombolnya ditekan di Beranda.
    return PopScope(
      canPop: _tab == TabUtama.beranda,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) _bukaTab(TabUtama.beranda);
      },
      child: Scaffold(
        // IndexedStack menyimpan kedua layar sekaligus dan menampilkan satu
        // saja, jadi posisi gulir Beranda tidak hilang saat pindah tab.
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
