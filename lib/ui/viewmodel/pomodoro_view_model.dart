// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/pomodoro_repository.dart';
import '../../data/task_repository.dart';
import '../../model/task.dart';

enum PomodoroPhase {
  idle('Siap', menit: 0, detikDemo: 0),
  focus('Fokus', menit: 25, detikDemo: 5),
  shortBreak('Istirahat pendek', menit: 5, detikDemo: 1),
  longBreak('Istirahat panjang', menit: 15, detikDemo: 3);

  const PomodoroPhase(
    this.label, {
    required this.menit,
    required this.detikDemo,
  });

  final String label;
  final int menit;

  final int detikDemo;

  bool get istirahat => this == shortBreak || this == longBreak;
}

class TimerUiState {
  const TimerUiState({
    this.phase = PomodoroPhase.idle,
    this.isRunning = false,
    this.remainingSeconds = 0,
    this.totalSeconds = 0,
    this.completedFocusInCycle = 0,
    this.taskId = tanpaTugas,
    this.taskTitle = '',
  });

  static const int tanpaTugas = -1;

  final PomodoroPhase phase;
  final bool isRunning;
  final int remainingSeconds;
  final int totalSeconds;

  final int completedFocusInCycle;
  final int taskId;
  final String taskTitle;

  String get timeLabel {
    final menit = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final detik = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  double get progress {
    if (totalSeconds == 0) return 0;
    return ((totalSeconds - remainingSeconds) / totalSeconds).clamp(0.0, 1.0);
  }

  bool get sesiAktif => phase != PomodoroPhase.idle;

  bool get isPaused => sesiAktif && !isRunning;

  bool get belumAdaTugas => taskId == tanpaTugas;

  TimerUiState copyWith({
    PomodoroPhase? phase,
    bool? isRunning,
    int? remainingSeconds,
    int? totalSeconds,
    int? completedFocusInCycle,
    String? taskTitle,
  }) {
    return TimerUiState(
      phase: phase ?? this.phase,
      isRunning: isRunning ?? this.isRunning,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      completedFocusInCycle:
          completedFocusInCycle ?? this.completedFocusInCycle,
      taskId: taskId,
      taskTitle: taskTitle ?? this.taskTitle,
    );
  }
}

class PomodoroViewModel extends ChangeNotifier {
  PomodoroViewModel({
    required this._taskRepository,
    required this._pomodoroRepository,
    this._nowMillis = _jamSistem,
    this._durasiDetik = durasiNormal,
  });

  static const int sesiPerSiklus = 4;

  static const Duration _jedaTick = Duration(milliseconds: 250);

  static int _jamSistem() => DateTime.now().millisecondsSinceEpoch;

  static int durasiNormal(PomodoroPhase phase) => phase.menit * 60;

  static int durasiDemo(PomodoroPhase phase) => phase.detikDemo;

  final TaskRepository _taskRepository;
  final PomodoroRepository _pomodoroRepository;
  final int Function() _nowMillis;
  final int Function(PomodoroPhase) _durasiDetik;

  TimerUiState _uiState = const TimerUiState();

  TimerUiState get uiState => _uiState;

  int _targetEndMillis = 0;

  int _sessionStartMillis = 0;

  int _tugasDiminta = TimerUiState.tanpaTugas;

  Timer? _ticker;
  StreamSubscription<Task?>? _amatiTugas;

  void _ubahState(TimerUiState baru) {
    _uiState = baru;
    notifyListeners();
  }

  bool get tugasLainDiminta =>
      _uiState.sesiAktif &&
      _tugasDiminta != TimerUiState.tanpaTugas &&
      _tugasDiminta != _uiState.taskId;

  void pilihTugas(int taskId) {
    _tugasDiminta = taskId;
    _pasangTugasDiminta();
    notifyListeners();
  }

  void batalkanPermintaan() {
    _tugasDiminta = TimerUiState.tanpaTugas;
    notifyListeners();
  }

  void _pasangTugasDiminta() {
    final taskId = _tugasDiminta;
    if (taskId == TimerUiState.tanpaTugas || taskId == _uiState.taskId) return;
    if (_uiState.sesiAktif) return;

    _ubahState(TimerUiState(taskId: taskId));

    _amatiTugas?.cancel();
    _amatiTugas = _taskRepository
        .observeTask(taskId)
        .listen(
          (task) => task == null
              ? _kosongkan(taskId)
              : _ubahState(_uiState.copyWith(taskTitle: task.title)),
          onError: (Object error) => debugPrint('Gagal memuat tugas: $error'),
        );
  }

  void _kosongkan(int taskIdTerhapus) {
    _hentikanTicker();
    _amatiTugas?.cancel();
    _ubahState(const TimerUiState());

    if (_tugasDiminta == taskIdTerhapus) {
      _tugasDiminta = TimerUiState.tanpaTugas;
    }
    _pasangTugasDiminta();
  }

  void mulai() {
    if (_uiState.belumAdaTugas || _uiState.sesiAktif) return;
    _mulaiFase(PomodoroPhase.focus);
  }

  void jeda() {
    if (!_uiState.isRunning) return;

    _hentikanTicker();
    _ubahState(
      _uiState.copyWith(isRunning: false, remainingSeconds: _hitungSisaDetik()),
    );
  }

  void lanjut() {
    if (!_uiState.isPaused) return;

    _targetEndMillis = _nowMillis() + _uiState.remainingSeconds * 1000;
    _ubahState(_uiState.copyWith(isRunning: true));
    _jalankanTicker();
  }

  void hentikan() {
    if (!_uiState.sesiAktif) return;

    _hentikanTicker();

    if (_uiState.phase == PomodoroPhase.focus) {
      final menitBerjalan = (_nowMillis() - _sessionStartMillis) ~/ 60000;
      if (menitBerjalan > 0) {
        _catat(
          _pomodoroRepository.recordAbandonedSession(
            taskId: _uiState.taskId,
            startedAt: _sessionStartMillis,
            durationMinutes: menitBerjalan,
          ),
        );
      }
    }

    _ubahState(
      _uiState.copyWith(
        phase: PomodoroPhase.idle,
        isRunning: false,
        remainingSeconds: 0,
        totalSeconds: 0,
      ),
    );
    _pasangTugasDiminta();
  }

  @visibleForTesting
  void perbaruiDariJam() {
    if (!_uiState.isRunning) return;

    final sisa = _hitungSisaDetik();
    if (sisa <= 0) {
      _selesaikanFase();
    } else if (sisa != _uiState.remainingSeconds) {
      _ubahState(_uiState.copyWith(remainingSeconds: sisa));
    }
  }

  int _hitungSisaDetik() {
    final sisaMillis = _targetEndMillis - _nowMillis();
    return sisaMillis <= 0 ? 0 : (sisaMillis / 1000).ceil();
  }

  void _mulaiFase(PomodoroPhase phase) {
    final totalDetik = _durasiDetik(phase);
    final sekarang = _nowMillis();

    _targetEndMillis = sekarang + totalDetik * 1000;
    if (phase == PomodoroPhase.focus) _sessionStartMillis = sekarang;

    _ubahState(
      _uiState.copyWith(
        phase: phase,
        isRunning: true,
        remainingSeconds: totalDetik,
        totalSeconds: totalDetik,
      ),
    );
    _jalankanTicker();
  }

  void _selesaikanFase() {
    _hentikanTicker();

    switch (_uiState.phase) {
      case PomodoroPhase.focus:
        _catat(
          _pomodoroRepository.recordCompletedSession(
            taskId: _uiState.taskId,
            startedAt: _sessionStartMillis,
            durationMinutes: (_durasiDetik(PomodoroPhase.focus) / 60).ceil(),
          ),
        );
        final sesiSelesai = _uiState.completedFocusInCycle + 1;
        _uiState = _uiState.copyWith(completedFocusInCycle: sesiSelesai);
        _mulaiFase(
          sesiSelesai >= sesiPerSiklus
              ? PomodoroPhase.longBreak
              : PomodoroPhase.shortBreak,
        );

      case PomodoroPhase.shortBreak:
        _mulaiFase(PomodoroPhase.focus);

      case PomodoroPhase.longBreak:
        _uiState = _uiState.copyWith(completedFocusInCycle: 0);
        _mulaiFase(PomodoroPhase.focus);

      case PomodoroPhase.idle:
        break;
    }
  }

  void _catat(Future<void> penyimpanan) {
    unawaited(
      penyimpanan.catchError(
        (Object error) => debugPrint('Gagal mencatat sesi: $error'),
      ),
    );
  }

  void _jalankanTicker() {
    _hentikanTicker();
    _ticker = Timer.periodic(_jedaTick, (_) => perbaruiDariJam());
  }

  void _hentikanTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _hentikanTicker();
    _amatiTugas?.cancel();
    super.dispose();
  }
}
