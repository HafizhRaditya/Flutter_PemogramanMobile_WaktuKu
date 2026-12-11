// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/task.dart';
import '../components/add_task_dialog.dart';
import '../components/pesan_tengah.dart';
import '../components/task_card.dart';
import '../viewmodel/task_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onTaskClick,
    required this.onStartFocus,
  });

  final ValueChanged<int> onTaskClick;
  final ValueChanged<int> onStartFocus;

  void _tampilkanDialogTambah(BuildContext context) {
    final viewModel = context.read<TaskViewModel>();
    showDialog<void>(
      context: context,
      builder: (_) => AddTaskDialog(
        onConfirm: (title, priority) =>
            viewModel.addTask(title: title, priority: priority),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiState = context.watch<TaskViewModel>().uiState;

    return ScaffoldMessenger(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('WaktuKu'),
          actions: [
            if (uiState is HomeSuccess)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${uiState.doneCount}/${uiState.totalCount} selesai',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _tampilkanDialogTambah(context),
          icon: const Icon(Icons.add),
          label: const Text('Tugas baru'),
        ),
        body: switch (uiState) {
          HomeLoading() => const Center(child: CircularProgressIndicator()),
          HomeError(:final message) => PesanTengah(
            ikon: Icons.warning,
            warnaIkon: Theme.of(context).colorScheme.error,
            pesan: message,
          ),
          HomeSuccess() => _IsiBeranda(
            uiState: uiState,
            onTaskClick: onTaskClick,
            onStartFocus: onStartFocus,
          ),
        },
      ),
    );
  }
}

class _IsiBeranda extends StatelessWidget {
  const _IsiBeranda({
    required this.uiState,
    required this.onTaskClick,
    required this.onStartFocus,
  });

  final HomeSuccess uiState;
  final ValueChanged<int> onTaskClick;
  final ValueChanged<int> onStartFocus;

  Future<void> _hapus(BuildContext context, Task task) async {
    final viewModel = context.read<TaskViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    viewModel.markForDeletion(task);

    final snackBar = messenger.showSnackBar(
      SnackBar(
        content: Text('"${task.title}" dihapus'),
        duration: const Duration(seconds: 10),
        persist: false,
        action: SnackBarAction(label: 'Urungkan', onPressed: () {}),
      ),
    );

    final penyebab = await snackBar.closed;
    if (penyebab == SnackBarClosedReason.action) {
      viewModel.undoDeletion(task);
    } else {
      await viewModel.deleteTask(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TaskViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Wrap(
            spacing: 8,
            children: [
              for (final filter in TaskFilter.values)
                FilterChip(
                  label: Text(filter.label),
                  selected: filter == uiState.filter,
                  onSelected: (_) => viewModel.setFilter(filter),
                ),
            ],
          ),
        ),
        Expanded(
          child: uiState.tasks.isEmpty
              ? PesanTengah(
                  ikon: Icons.check_circle,
                  pesan: _pesanKosong(uiState),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: uiState.tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final task = uiState.tasks[index];
                    return TaskCard(
                      key: ValueKey(task.id),
                      task: task,
                      onToggleDone: () => viewModel.toggleTaskDone(task),
                      onDelete: () => _hapus(context, task),
                      onClick: () => onTaskClick(task.id),
                      onStartFocus: () => onStartFocus(task.id),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _pesanKosong(HomeSuccess state) {
    if (state.totalCount == 0) {
      return 'Belum ada tugas.\nTekan "Tugas baru" untuk memulai.';
    }
    return switch (state.filter) {
      TaskFilter.done => 'Belum ada tugas yang diselesaikan.',
      TaskFilter.all ||
      TaskFilter.active => 'Semua tugas sudah selesai. Kerja bagus!',
    };
  }
}
