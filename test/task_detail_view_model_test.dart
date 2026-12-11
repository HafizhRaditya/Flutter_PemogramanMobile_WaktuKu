// PENANGGUNG JAWAB: Bersama (pengujian, tidak dibahas saat presentasi)

import 'package:flutter_test/flutter_test.dart';
import 'package:waktuku_flutter/model/task.dart';
import 'package:waktuku_flutter/ui/viewmodel/task_detail_view_model.dart';

import 'palsu.dart';

void main() {
  late FakeTaskRepository repository;

  setUp(() {
    repository = FakeTaskRepository([
      buatTugas(title: 'Kerjakan laporan', dueAt: 1000, selesai: 2),
    ]);
  });

  Future<TaskDetailViewModel> bukaDetail([int id = 1]) async {
    final viewModel = TaskDetailViewModel(
      taskId: id,
      taskRepository: repository,
      pomodoroRepository: FakePomodoroRepository(),
    );
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  TaskDetailSuccess sukses(TaskDetailViewModel viewModel) =>
      viewModel.uiState as TaskDetailSuccess;

  test('dibuka: formulir berisi data tugas dan Simpan masih mati', () async {
    final state = sukses(await bukaDetail());

    expect(state.form.title, 'Kerjakan laporan');
    expect(state.form.estimatedPomodoros, 4);
    expect(state.bisaDisimpan, isFalse);
  });

  test('id tidak ada: tampilkan Error', () async {
    final viewModel = await bukaDetail(99);

    expect(viewModel.uiState, isA<TaskDetailError>());
  });

  test('judul berisi spasi saja tidak disimpan', () async {
    final viewModel = await bukaDetail()
      ..ubahJudul('   ');

    expect(sukses(viewModel).bisaDisimpan, isFalse);
    expect(await viewModel.simpan(), isFalse);
    expect(repository.disimpan, isEmpty);
  });

  test('ubah lalu simpan: tertulis, dan kolom lain tidak berubah', () async {
    final viewModel = await bukaDetail()
      ..ubahJudul(' Laporan bab 3 ')
      ..ubahCatatan('Bab MVVM')
      ..ubahPrioritas(TaskPriority.high)
      ..tambahTarget();
    expect(sukses(viewModel).bisaDisimpan, isTrue);

    expect(await viewModel.simpan(), isTrue);

    final tersimpan = repository.disimpan.single;
    expect(tersimpan.title, 'Laporan bab 3');
    expect(tersimpan.notes, 'Bab MVVM');
    expect(tersimpan.priority, TaskPriority.high);
    expect(tersimpan.estimatedPomodoros, 5);
    expect(tersimpan.dueAt, 1000);
    expect(tersimpan.completedPomodoros, 2);
  });

  test('tenggat bisa dihapus', () async {
    final viewModel = await bukaDetail()
      ..ubahTenggat(null);
    expect(sukses(viewModel).adaPerubahan, isTrue);

    await viewModel.simpan();
    expect(repository.disimpan.single.dueAt, isNull);
  });

  test('isian yang dikembalikan seperti semula bukan perubahan', () async {
    final viewModel = await bukaDetail()
      ..ubahJudul('Lain')
      ..ubahJudul('Kerjakan laporan');

    expect(sukses(viewModel).adaPerubahan, isFalse);
  });

  test('target sesi dibatasi 1 sampai 12', () async {
    final viewModel = await bukaDetail();

    for (var i = 0; i < 20; i++) {
      viewModel.kurangiTarget();
    }
    expect(sukses(viewModel).form.estimatedPomodoros, 1);

    for (var i = 0; i < 20; i++) {
      viewModel.tambahTarget();
    }
    expect(sukses(viewModel).form.estimatedPomodoros, 12);
  });

  test('hapus: tidak sempat menampilkan "Tugas tidak ditemukan"', () async {
    final viewModel = await bukaDetail();

    expect(await viewModel.hapus(), isTrue);
    await pumpEventQueue();

    expect(repository.dihapus, [1]);
    expect(viewModel.uiState, isA<TaskDetailLoading>());
  });
}
