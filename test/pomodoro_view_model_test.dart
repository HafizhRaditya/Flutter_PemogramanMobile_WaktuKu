// PENANGGUNG JAWAB: Bersama (pengujian, tidak dibahas saat presentasi)

import 'package:flutter_test/flutter_test.dart';
import 'package:waktuku_flutter/ui/viewmodel/pomodoro_view_model.dart';

import 'palsu.dart';

void main() {
  late int jamPalsu;
  late FakeTaskRepository taskRepository;
  late FakePomodoroRepository pomodoroRepository;

  setUp(() {
    jamPalsu = 1700000000000;
    taskRepository = FakeTaskRepository([
      buatTugas(),
      buatTugas(id: 2, title: 'Tugas lain'),
    ]);
    pomodoroRepository = FakePomodoroRepository();
  });

  PomodoroViewModel buatViewModel({bool demo = false}) {
    final vm = PomodoroViewModel(
      taskRepository: taskRepository,
      pomodoroRepository: pomodoroRepository,
      nowMillis: () => jamPalsu,
      durasiDetik: demo
          ? PomodoroViewModel.durasiDemo
          : PomodoroViewModel.durasiNormal,
    );
    addTearDown(vm.dispose);
    return vm;
  }

  Future<PomodoroViewModel> mulaiSesi({bool demo = false}) async {
    final vm = buatViewModel(demo: demo)..pilihTugas(1);
    await pumpEventQueue();
    vm.mulai();
    return vm;
  }

  void majukan(PomodoroViewModel vm, {int menit = 0, int detik = 0}) {
    jamPalsu += menit * 60000 + detik * 1000;
    vm.perbaruiDariJam();
  }

  group('Hitungan waktu', () {
    test('sisa waktu dihitung dari jam, bukan dari hitungan tick', () async {
      final vm = await mulaiSesi();
      expect(vm.uiState.timeLabel, '25:00');

      majukan(vm, menit: 10);
      expect(vm.uiState.timeLabel, '15:00');
      expect(vm.uiState.progress, closeTo(0.4, 0.001));
    });

    test('tetap akurat setelah aplikasi lama ditinggalkan', () async {
      final vm = await mulaiSesi();

      majukan(vm, menit: 24);
      expect(vm.uiState.remainingSeconds, 60);
      expect(vm.uiState.isRunning, isTrue);
    });

    test('lama jeda tidak memakan waktu sesi', () async {
      final vm = await mulaiSesi();
      majukan(vm, menit: 5);

      vm.jeda();
      expect(vm.uiState.isPaused, isTrue);

      majukan(vm, menit: 30);
      vm.lanjut();
      expect(vm.uiState.timeLabel, '20:00');
      expect(vm.uiState.isRunning, isTrue);
    });

    test('layar hanya digambar ulang saat angkanya berubah', () async {
      final vm = await mulaiSesi();
      var jumlahGambarUlang = 0;
      vm.addListener(() => jumlahGambarUlang++);

      vm.perbaruiDariJam();
      vm.perbaruiDariJam();
      expect(jumlahGambarUlang, 0);

      majukan(vm, detik: 1);
      expect(jumlahGambarUlang, 1);
    });
  });

  group('Pencatatan sesi', () {
    test('sesi selesai penuh dicatat, lalu istirahat pendek', () async {
      final mulai = jamPalsu;
      final vm = await mulaiSesi();
      majukan(vm, menit: 25);

      final sesi = pomodoroRepository.selesai.single;
      expect(sesi.taskId, 1);
      expect(sesi.startedAt, mulai);
      expect(sesi.durationMinutes, 25);
      expect(pomodoroRepository.dihentikan, isEmpty);
      expect(vm.uiState.phase, PomodoroPhase.shortBreak);
      expect(vm.uiState.completedFocusInCycle, 1);
    });

    test('sesi yang dihentikan dicatat terpisah', () async {
      final vm = await mulaiSesi();
      majukan(vm, menit: 7);
      vm.hentikan();

      expect(pomodoroRepository.selesai, isEmpty);
      expect(pomodoroRepository.dihentikan.single.durationMinutes, 7);
      expect(vm.uiState.phase, PomodoroPhase.idle);
      expect(vm.uiState.completedFocusInCycle, 0);
    });

    test('menghentikan istirahat tidak mencatat apa pun', () async {
      final vm = await mulaiSesi();
      majukan(vm, menit: 25);
      majukan(vm, menit: 2);
      vm.hentikan();

      expect(pomodoroRepository.selesai, hasLength(1));
      expect(pomodoroRepository.dihentikan, isEmpty);
    });
  });

  group('Siklus', () {
    test('empat sesi fokus diikuti istirahat panjang, lalu diulang', () async {
      final vm = await mulaiSesi();

      for (var i = 0; i < 3; i++) {
        majukan(vm, menit: 25);
        expect(vm.uiState.phase, PomodoroPhase.shortBreak);
        majukan(vm, menit: 5);
        expect(vm.uiState.phase, PomodoroPhase.focus);
      }

      majukan(vm, menit: 25);
      expect(vm.uiState.phase, PomodoroPhase.longBreak);
      expect(vm.uiState.completedFocusInCycle, 4);
      expect(pomodoroRepository.selesai, hasLength(4));

      majukan(vm, menit: 15);
      expect(vm.uiState.phase, PomodoroPhase.focus);
      expect(vm.uiState.completedFocusInCycle, 0);
    });

    test('mode demo memakai durasi 5, 1, dan 3 detik', () async {
      final vm = await mulaiSesi(demo: true);
      expect(vm.uiState.totalSeconds, 5);

      for (var i = 0; i < 3; i++) {
        majukan(vm, detik: 5);
        expect(vm.uiState.totalSeconds, 1);
        majukan(vm, detik: 1);
        expect(vm.uiState.totalSeconds, 5);
      }

      majukan(vm, detik: 5);
      expect(vm.uiState.phase, PomodoroPhase.longBreak);
      expect(vm.uiState.totalSeconds, 3);
      expect(pomodoroRepository.selesai.first.durationMinutes, 1);
    });
  });

  group('Memilih tugas', () {
    test('timer tidak bisa dimulai tanpa memilih tugas', () {
      final vm = buatViewModel()..mulai();

      expect(vm.uiState.belumAdaTugas, isTrue);
      expect(vm.uiState.sesiAktif, isFalse);
    });

    test('judul tugas dibaca dan mengikuti perubahannya', () async {
      final vm = buatViewModel()..pilihTugas(1);
      await pumpEventQueue();
      expect(vm.uiState.taskTitle, 'Belajar UTS');

      await taskRepository.saveTask(buatTugas(title: 'Belajar UAS'));
      await pumpEventQueue();
      expect(vm.uiState.taskTitle, 'Belajar UAS');
    });

    test('tugas tidak berganti saat sesi berjalan, tetapi diingat', () async {
      final vm = await mulaiSesi();

      vm.pilihTugas(2);
      await pumpEventQueue();
      expect(vm.uiState.taskId, 1);
      expect(vm.uiState.taskTitle, 'Belajar UTS');
      expect(vm.tugasLainDiminta, isTrue);

      vm.hentikan();
      await pumpEventQueue();
      expect(vm.uiState.taskId, 2);
      expect(vm.uiState.taskTitle, 'Tugas lain');
      expect(vm.tugasLainDiminta, isFalse);
    });

    test('membuka Fokus lewat tab membatalkan permintaan', () async {
      final vm = await mulaiSesi();
      vm.pilihTugas(2);

      vm.batalkanPermintaan();
      expect(vm.tugasLainDiminta, isFalse);

      vm.hentikan();
      expect(vm.uiState.taskId, 1);
    });

    test('berganti tugas memulai siklus dari awal', () async {
      final vm = await mulaiSesi();
      for (var i = 0; i < 2; i++) {
        majukan(vm, menit: 25);
        majukan(vm, menit: 5);
      }
      expect(vm.uiState.completedFocusInCycle, 2);
      vm.hentikan();

      vm.pilihTugas(2);
      expect(vm.uiState.completedFocusInCycle, 0);
    });

    test('timer dikosongkan bila tugasnya dihapus', () async {
      final vm = await mulaiSesi();
      majukan(vm, menit: 10);

      await taskRepository.deleteTask(1);
      await pumpEventQueue();
      expect(vm.uiState.belumAdaTugas, isTrue);
      expect(vm.uiState.sesiAktif, isFalse);

      majukan(vm, menit: 30);
      expect(pomodoroRepository.selesai, isEmpty);
    });

    test(
      'bila tugas yang berjalan dihapus, tugas berikutnya dipasang',
      () async {
        final vm = await mulaiSesi();
        vm.pilihTugas(2);

        await taskRepository.deleteTask(1);
        await pumpEventQueue();
        expect(vm.uiState.taskId, 2);
        expect(vm.uiState.taskTitle, 'Tugas lain');
        expect(vm.uiState.sesiAktif, isFalse);
      },
    );
  });
}
