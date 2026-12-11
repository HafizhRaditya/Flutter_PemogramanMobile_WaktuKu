// PENANGGUNG JAWAB: Bersama (pengujian, tidak dibahas saat presentasi)

import 'package:flutter_test/flutter_test.dart';
import 'package:waktuku_flutter/model/task.dart';
import 'package:waktuku_flutter/ui/viewmodel/task_view_model.dart';

import 'palsu.dart';

void main() {
  final laporan = buatTugas(id: 1, title: 'Kerjakan laporan');
  final kuis = buatTugas(id: 2, title: 'Belajar kuis', isDone: true);

  late FakeTaskRepository repository;
  late TaskViewModel viewModel;

  setUp(() {
    repository = FakeTaskRepository([laporan, kuis]);
    viewModel = TaskViewModel(repository, nowMillis: () => 123);
    addTearDown(viewModel.dispose);
  });

  HomeSuccess sukses() => viewModel.uiState as HomeSuccess;

  List<int> idTampil() => sukses().tasks.map((task) => task.id).toList();

  test('sebelum data tiba, kondisinya Loading', () {
    // Dibuat di sini, bukan di setUp, supaya data palsu belum sempat tiba.
    final viewModelBaru = TaskViewModel(repository);
    addTearDown(viewModelBaru.dispose);

    expect(viewModelBaru.uiState, isA<HomeLoading>());
  });

  test('database gagal dibaca, tampilkan Error', () async {
    repository.rusak = true;
    final viewModelRusak = TaskViewModel(repository);
    addTearDown(viewModelRusak.dispose);
    await pumpEventQueue();

    expect(viewModelRusak.uiState, isA<HomeError>());
  });

  test('filter menyaring daftar tanpa mengubah ringkasan', () async {
    await pumpEventQueue();
    expect(idTampil(), [1, 2]);

    viewModel.setFilter(TaskFilter.active);
    expect(idTampil(), [1]);

    viewModel.setFilter(TaskFilter.done);
    expect(idTampil(), [2]);
    expect(sukses().totalCount, 2);
    expect(sukses().doneCount, 1);
  });

  test('menambah tugas memangkas spasi dan menolak judul kosong', () async {
    await viewModel.addTask(title: '   ');
    expect(repository.disimpan, isEmpty);

    await viewModel.addTask(title: '  Baca buku ', priority: TaskPriority.high);
    final tersimpan = repository.disimpan.single;
    expect(tersimpan.title, 'Baca buku');
    expect(tersimpan.priority, TaskPriority.high);
    expect(tersimpan.createdAt, 123);
  });

  test('mencentang tugas langsung memperbarui ringkasan', () async {
    await pumpEventQueue();
    await viewModel.toggleTaskDone(laporan);
    await pumpEventQueue();

    expect(sukses().doneCount, 2);
  });

  group('Hapus dengan Urungkan', () {
    test('ditandai: hilang dari layar, masih ada di database', () async {
      await pumpEventQueue();
      viewModel.markForDeletion(laporan);

      expect(idTampil(), [2]);
      expect(sukses().totalCount, 1);
      expect(repository.dihapus, isEmpty);
    });

    test('diurungkan: muncul lagi dan tidak pernah dihapus', () async {
      await pumpEventQueue();
      viewModel
        ..markForDeletion(laporan)
        ..undoDeletion(laporan);

      expect(idTampil(), [1, 2]);
      expect(repository.dihapus, isEmpty);
    });

    test('dikonfirmasi: terhapus dan tidak pernah muncul sekejap', () async {
      await pumpEventQueue();
      viewModel.markForDeletion(laporan);

      var sempatMuncul = false;
      viewModel.addListener(() {
        if (idTampil().contains(laporan.id)) sempatMuncul = true;
      });
      await viewModel.deleteTask(laporan);
      await pumpEventQueue();

      expect(repository.dihapus, [1]);
      expect(idTampil(), [2]);
      expect(sempatMuncul, isFalse);
    });
  });
}
