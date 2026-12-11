// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/pesan_tengah.dart';
import '../viewmodel/pomodoro_view_model.dart';

/// Layar Fokus: hitung mundur Pomodoro untuk satu tugas.
///
/// Layar ini hanya menampilkan state dan meneruskan tombol. Seluruh hitungan
/// waktu ada di PomodoroViewModel, yang dibuat sekali untuk seluruh aplikasi,
/// jadi timer tidak hilang saat layar ini ditinggalkan.
class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PomodoroViewModel>();
    final uiState = viewModel.uiState;

    return Scaffold(
      appBar: AppBar(title: const Text('Fokus')),
      body: uiState.belumAdaTugas
          ? const PesanTengah(
              ikon: Icons.play_arrow,
              judul: 'Belum ada tugas yang dipilih',
              pesan:
                  'Buka Beranda, lalu tekan tombol putar pada tugas yang '
                  'ingin kamu kerjakan. Setiap sesi fokus di WaktuKu selalu '
                  'melekat pada satu tugas.',
            )
          // Bisa digulir supaya tidak terpotong saat HP dimiringkan.
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  spacing: 28,
                  children: [
                    _JudulTugas(
                      judul: uiState.taskTitle,
                      tugasLainDiminta: viewModel.tugasLainDiminta,
                    ),
                    _LingkaranTimer(uiState),
                    _PenandaSiklus(uiState.completedFocusInCycle),
                    _TombolTimer(uiState: uiState, viewModel: viewModel),
                  ],
                ),
              ),
            ),
    );
  }
}

class _JudulTugas extends StatelessWidget {
  const _JudulTugas({required this.judul, required this.tugasLainDiminta});

  final String judul;
  final bool tugasLainDiminta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      spacing: 4,
      children: [
        Text(
          'SEDANG DIKERJAKAN',
          style: tema.textTheme.labelSmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          judul,
          textAlign: TextAlign.center,
          style: tema.textTheme.titleLarge,
        ),
        if (tugasLainDiminta)
          Text(
            'Sesi tugas ini masih berjalan. Tekan Hentikan untuk beralih ke '
            'tugas yang kamu pilih.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.tertiary,
            ),
          ),
      ],
    );
  }
}

class _LingkaranTimer extends StatelessWidget {
  const _LingkaranTimer(this.uiState);

  final TimerUiState uiState;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // Warna membedakan fase sekilas pandang: fokus memakai warna utama,
    // istirahat memakai warna aksen.
    final warnaFase = uiState.phase.istirahat
        ? tema.colorScheme.tertiary
        : tema.colorScheme.primary;

    return SizedBox.square(
      dimension: 260,
      // Stack menumpuk teks di atas lingkaran, setara Box di Compose.
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: uiState.progress,
            strokeWidth: 14,
            strokeCap: StrokeCap.round,
            color: warnaFase,
            backgroundColor: tema.colorScheme.surfaceContainerHighest,
          ),
          Padding(
            padding: const EdgeInsets.all(32),
            // Teks mengecil bila tidak muat, misalnya saat huruf HP diperbesar.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Text(
                    uiState.phase.label,
                    style: tema.textTheme.labelLarge?.copyWith(
                      color: warnaFase,
                    ),
                  ),
                  Text(uiState.timeLabel, style: tema.textTheme.displayMedium),
                  Text(
                    // Saat istirahat panjang keempat sesi sudah selesai, jadi
                    // angkanya dibatasi supaya tidak tertulis "sesi 5 dari 4".
                    'sesi ${(uiState.completedFocusInCycle + 1).clamp(1, PomodoroViewModel.sesiPerSiklus)} '
                    'dari ${PomodoroViewModel.sesiPerSiklus}',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Titik-titik penanda sesi yang sudah selesai, beserta keterangannya.
class _PenandaSiklus extends StatelessWidget {
  const _PenandaSiklus(this.sesiSelesai);

  final int sesiSelesai;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      spacing: 12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            for (var i = 0; i < PomodoroViewModel.sesiPerSiklus; i++)
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < sesiSelesai
                      ? tema.colorScheme.primary
                      : tema.colorScheme.outlineVariant,
                ),
              ),
          ],
        ),
        Text(
          'Istirahat panjang setelah ${PomodoroViewModel.sesiPerSiklus} sesi fokus',
          textAlign: TextAlign.center,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Tombolnya menyesuaikan keadaan timer: belum mulai, berjalan, atau dijeda.
class _TombolTimer extends StatelessWidget {
  const _TombolTimer({required this.uiState, required this.viewModel});

  final TimerUiState uiState;
  final PomodoroViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (!uiState.sesiAktif) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: viewModel.mulai,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Mulai fokus'),
        ),
      );
    }

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: uiState.isRunning
              ? FilledButton(
                  onPressed: viewModel.jeda,
                  child: const Text('Jeda'),
                )
              : FilledButton.icon(
                  onPressed: viewModel.lanjut,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Lanjut'),
                ),
        ),
        Expanded(
          child: OutlinedButton(
            onPressed: viewModel.hentikan,
            child: const Text('Hentikan'),
          ),
        ),
      ],
    );
  }
}
