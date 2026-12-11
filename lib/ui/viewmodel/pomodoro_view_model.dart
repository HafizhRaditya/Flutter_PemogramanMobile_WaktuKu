// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/pomodoro_repository.dart';
import '../../data/task_repository.dart';
import '../../model/task.dart';

// ATURAN PALING PENTING: JANGAN MENGHITUNG TICK.
//
// Cara yang SALAH: mengurangi sisa waktu satu detik setiap detik. Android
// boleh menidurkan aplikasi saat layar mati. Selama tertidur hitungannya ikut
// berhenti, sehingga saat dibuka lagi angkanya tertinggal jauh.
//
// Cara yang dipakai: simpan KAPAN sesi harus berakhir (_targetEndMillis), lalu
// sisa waktu selalu dihitung ulang sebagai target dikurangi jam sekarang. Jam
// HP tidak ikut tertidur, jadi hasilnya tetap benar.
//
// Timer.periodic tetap ada, tetapi tugasnya hanya menyegarkan layar.

/// Tahapan siklus Pomodoro.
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

  /// Durasi singkat untuk merekam video atau presentasi.
  final int detikDemo;

  bool get istirahat => this == shortBreak || this == longBreak;
}

/// Potret lengkap kondisi layar Fokus. Dijadikan satu objek supaya tidak
/// muncul keadaan janggal, misalnya "sedang berjalan" padahal sisanya nol.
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

  /// Penanda "tidak ada tugas yang dipilih".
  static const int tanpaTugas = -1;

  final PomodoroPhase phase;
  final bool isRunning;
  final int remainingSeconds;
  final int totalSeconds;

  /// Sesi fokus yang sudah selesai dalam siklus ini, 0 sampai 4.
  final int completedFocusInCycle;
  final int taskId;
  final String taskTitle;

  /// Sisa waktu sebagai teks "MM:SS".
  String get timeLabel {
    final menit = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final detik = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  /// Bagian waktu yang SUDAH berlalu, 0.0 sampai 1.0, untuk lingkaran progres.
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

/// Mesin timer Pomodoro. Dibuat SEKALI untuk seluruh aplikasi (lihat
/// WaktuKuApp), jadi timer tetap berjalan walaupun pengguna pindah layar.
class PomodoroViewModel extends ChangeNotifier {
  /// `nowMillis` adalah sumber waktu dari luar. Dengan begitu test bisa
  /// "memajukan jam" 25 menit tanpa menunggu sungguhan.
  PomodoroViewModel({
    required this._taskRepository,
    required this._pomodoroRepository,
    this._nowMillis = _jamSistem,
    this._durasiDetik = durasiNormal,
  });

  /// Jumlah sesi fokus sebelum istirahat panjang.
  static const int sesiPerSiklus = 4;

  /// Seberapa sering layar disegarkan, BUKAN seberapa sering waktu dihitung.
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

  /// Kapan sesi berjalan harus berakhir. Inti dari seluruh logika timer.
  int _targetEndMillis = 0;

  /// Kapan sesi fokus dimulai, untuk dicatat ke database.
  int _sessionStartMillis = 0;

  /// Tugas terakhir yang diminta pengguna lewat tombol putar.
  int _tugasDiminta = TimerUiState.tanpaTugas;

  Timer? _ticker;
  StreamSubscription<Task?>? _amatiTugas;

  void _ubahState(TimerUiState baru) {
    _uiState = baru;
    notifyListeners();
  }

  /// true bila pengguna memilih tugas lain padahal sesi tugas sebelumnya
  /// masih berjalan. Layar memakainya untuk menampilkan pemberitahuan.
  bool get tugasLainDiminta =>
      _uiState.sesiAktif &&
      _tugasDiminta != TimerUiState.tanpaTugas &&
      _tugasDiminta != _uiState.taskId;

  /// Dipanggil saat tombol putar sebuah tugas ditekan.
  ///
  /// Tugas tidak langsung diganti bila sesi sedang aktif. Kalau diganti, sesi
  /// yang sedang berjalan tercatat atas nama tugas yang salah. Permintaannya
  /// disimpan dulu, lalu dipasang setelah pengguna menekan Hentikan.
  void pilihTugas(int taskId) {
    _tugasDiminta = taskId;
    _pasangTugasDiminta();
    notifyListeners();
  }

  /// Dipanggil saat layar Fokus dibuka lewat tab, yaitu tanpa memilih tugas.
  void batalkanPermintaan() {
    _tugasDiminta = TimerUiState.tanpaTugas;
    notifyListeners();
  }

  void _pasangTugasDiminta() {
    final taskId = _tugasDiminta;
    if (taskId == TimerUiState.tanpaTugas || taskId == _uiState.taskId) return;
    if (_uiState.sesiAktif) return;

    // State dibuat baru, bukan disalin, supaya hitungan "sesi ke berapa" milik
    // tugas sebelumnya tidak terbawa.
    _ubahState(TimerUiState(taskId: taskId));

    // Tugasnya terus DIAMATI, bukan dibaca sekali, karena bisa berubah selama
    // timer berjalan: judulnya diedit, atau tugasnya dihapus. Kalau dihapus,
    // timer harus dikosongkan, sebab database menolak sesi untuk tugas yang
    // sudah tidak ada (foreign key).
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
    // Bila tadi ada tugas lain yang sedang menunggu, sekarang gilirannya.
    _pasangTugasDiminta();
  }

  void mulai() {
    if (_uiState.belumAdaTugas || _uiState.sesiAktif) return;
    _mulaiFase(PomodoroPhase.focus);
  }

  /// Yang disimpan saat jeda adalah SISA WAKTU. Saat dilanjutkan, target
  /// dihitung ulang dari jam saat itu, jadi lamanya jeda tidak memakan waktu
  /// sesi.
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

  /// Menghentikan sesi sebelum waktunya habis. Sesi fokusnya tetap dicatat
  /// sebagai "dihentikan", tetapi tidak menambah progres tugas.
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

  /// Menghitung ulang sisa waktu dari jam HP. Fungsi inilah yang membuat timer
  /// tetap akurat. Dibuka untuk test supaya bisa dipanggil langsung setelah
  /// jam palsu dimajukan.
  @visibleForTesting
  void perbaruiDariJam() {
    if (!_uiState.isRunning) return;

    final sisa = _hitungSisaDetik();
    if (sisa <= 0) {
      _selesaikanFase();
    } else if (sisa != _uiState.remainingSeconds) {
      // Ticker berjalan 4 kali per detik. Layar cukup digambar ulang saat
      // angkanya benar-benar berubah.
      _ubahState(_uiState.copyWith(remainingSeconds: sisa));
    }
  }

  /// Dibulatkan ke atas (`ceil`) supaya detik terakhir tetap terlihat.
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

  /// Siklusnya: 4 sesi fokus diselingi istirahat pendek. Setelah sesi keempat
  /// istirahatnya panjang, lalu hitungan kembali ke nol.
  void _selesaikanFase() {
    _hentikanTicker();

    switch (_uiState.phase) {
      case PomodoroPhase.focus:
        _catat(
          _pomodoroRepository.recordCompletedSession(
            taskId: _uiState.taskId,
            startedAt: _sessionStartMillis,
            // Detik ke menit, dibulatkan ke atas: 25 pada mode normal dan 1
            // pada mode demo (5 detik).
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

  /// Penyimpanan berjalan di belakang layar tanpa ditunggu. Kegagalannya
  /// dicatat, misalnya bila tugasnya terhapus tepat saat sesi berakhir.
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

  /// Timer dan langganan Stream di Dart tidak berhenti sendiri, jadi harus
  /// dimatikan di sini. Di Kotlin bagian ini diurus otomatis viewModelScope.
  @override
  void dispose() {
    _hentikanTicker();
    _amatiTugas?.cancel();
    super.dispose();
  }
}
