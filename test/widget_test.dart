// PENANGGUNG JAWAB: Bersama (pengujian, tidak dibahas saat presentasi)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waktuku_flutter/data/app_container.dart';
import 'package:waktuku_flutter/model/pomodoro_session.dart';
import 'package:waktuku_flutter/ui/format_tanggal.dart';
import 'package:waktuku_flutter/ui/waktuku_app.dart';

import 'palsu.dart';

// Test ini meniru pengguna: mengetuk tombol, mengetik, lalu memeriksa apa yang
// tampil di layar. Datanya memakai repository palsu.
void main() {
  late FakeTaskRepository repository;

  Future<void> bukaAplikasi(
    WidgetTester tester, {
    List<PomodoroSession> riwayat = const [],
  }) async {
    await tester.pumpWidget(
      WaktuKuApp(
        container: AppContainer(
          taskRepository: repository,
          pomodoroRepository: FakePomodoroRepository(riwayat),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ketuk(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder kolom(String label) => find.widgetWithText(TextField, label);

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  setUp(() {
    repository = FakeTaskRepository([
      buatTugas(title: 'Belajar UTS', selesai: 2),
    ]);
  });

  testWidgets('menambah tugas dengan validasi judul', (tester) async {
    repository = FakeTaskRepository();
    await bukaAplikasi(tester);
    expect(find.textContaining('Belum ada tugas.'), findsOneWidget);
    expect(find.text('0/0 selesai'), findsOneWidget);

    await ketuk(tester, find.text('Tugas baru'));
    expect(find.text('Judul tugas tidak boleh kosong'), findsNothing);
    await ketuk(tester, find.text('Simpan'));
    expect(find.text('Judul tugas tidak boleh kosong'), findsOneWidget);

    await tester.enterText(kolom('Judul tugas'), 'Baca materi');
    await tester.pumpAndSettle();
    expect(find.text('Judul tugas tidak boleh kosong'), findsNothing);
    await ketuk(tester, find.text('Tinggi'));
    await ketuk(tester, find.text('Simpan'));

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Baca materi'), findsOneWidget);
    expect(find.text('Tinggi'), findsOneWidget);
    expect(find.text('0/1 sesi'), findsOneWidget);
    expect(find.text('0/1 selesai'), findsOneWidget);
  });

  testWidgets('mencentang dan menyaring tugas', (tester) async {
    await bukaAplikasi(tester);
    expect(find.text('2/4 sesi'), findsOneWidget);

    await ketuk(tester, find.byType(Checkbox));
    expect(find.text('1/1 selesai'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsNothing);

    await ketuk(tester, find.text('Belum selesai'));
    expect(
      find.text('Semua tugas sudah selesai. Kerja bagus!'),
      findsOneWidget,
    );

    await ketuk(tester, find.text('Selesai'));
    expect(find.text('Belajar UTS'), findsOneWidget);
  });

  testWidgets('hapus lalu Urungkan mengembalikan tugas', (tester) async {
    await bukaAplikasi(tester);

    await ketuk(tester, find.byTooltip('Hapus tugas Belajar UTS'));
    expect(find.text('Belajar UTS'), findsNothing);
    expect(find.text('"Belajar UTS" dihapus'), findsOneWidget);

    await ketuk(tester, find.text('Urungkan'));
    expect(find.text('Belajar UTS'), findsOneWidget);
    expect(repository.dihapus, isEmpty);
  });

  testWidgets('tanpa Urungkan, tugas terhapus setelah Snackbar hilang', (
    tester,
  ) async {
    repository.tasks.add(buatTugas(id: 2, title: 'Tugas dua'));
    await bukaAplikasi(tester);

    await ketuk(tester, find.byTooltip('Hapus tugas Belajar UTS'));
    await ketuk(tester, find.byTooltip('Hapus tugas Tugas dua'));
    expect(repository.dihapus, isEmpty);

    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(repository.dihapus, [1]);

    // Snackbar kedua mengantre, lalu tugasnya juga benar-benar dihapus.
    // Penghapusan tetap selesai walaupun pengguna sudah pindah tab.
    await ketuk(tester, tab('Fokus'));
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(repository.dihapus, [1, 2]);
  });

  testWidgets('Snackbar tidak menutupi tombol Tugas baru', (tester) async {
    await bukaAplikasi(tester);
    await ketuk(tester, find.byTooltip('Hapus tugas Belajar UTS'));

    final snackBar = tester.getRect(find.text('"Belajar UTS" dihapus'));
    final tombol = tester.getRect(find.byType(FloatingActionButton));
    expect(snackBar.bottom, lessThanOrEqualTo(tombol.top));
  });

  testWidgets('mengubah tugas di layar Detail', (tester) async {
    await bukaAplikasi(
      tester,
      riwayat: const [
        PomodoroSession(
          taskId: 1,
          startedAt: 1772100000000,
          durationMinutes: 12,
          isCompleted: false,
        ),
      ],
    );

    await ketuk(tester, find.text('Belajar UTS'));
    expect(find.text('Detail Tugas'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('2 dari 4 sesi selesai'), findsOneWidget);
    expect(find.text('12 menit · dihentikan'), findsOneWidget);

    final simpan = find.widgetWithText(FilledButton, 'Simpan perubahan');
    expect(tester.widget<FilledButton>(simpan).enabled, isFalse);

    await tester.enterText(kolom('Judul tugas'), '');
    await tester.pump();
    expect(find.text('Judul tugas tidak boleh kosong'), findsOneWidget);
    expect(tester.widget<FilledButton>(simpan).enabled, isFalse);

    await tester.enterText(kolom('Judul tugas'), 'Belajar UAS');
    await tester.pump();
    await ketuk(tester, find.byTooltip('Tambah target'));
    await ketuk(tester, simpan);

    expect(find.text('Detail Tugas'), findsNothing);
    expect(find.text('Belajar UAS'), findsOneWidget);
    expect(find.text('2/5 sesi'), findsOneWidget);
  });

  testWidgets('memilih lalu menghapus tenggat', (tester) async {
    repository.tasks = [
      buatTugas(dueAt: tenggatDariTanggal(DateTime(2026, 3, 12))),
    ];
    await bukaAplikasi(tester);
    expect(find.text('12 Mar 2026'), findsOneWidget);

    await ketuk(tester, find.text('Belajar UTS'));
    await ketuk(tester, find.text('12 Mar 2026'));
    await ketuk(tester, find.text('20'));
    await ketuk(tester, find.text('Pilih'));
    expect(find.text('20 Mar 2026'), findsOneWidget);

    await ketuk(tester, find.text('Hapus tenggat'));
    expect(find.text('Pilih tanggal'), findsOneWidget);
  });

  testWidgets('menghapus dari layar Detail perlu konfirmasi', (tester) async {
    await bukaAplikasi(tester);
    await ketuk(tester, find.text('Belajar UTS'));

    await ketuk(tester, find.byTooltip('Hapus tugas'));
    await ketuk(tester, find.text('Batal'));
    expect(repository.dihapus, isEmpty);

    await ketuk(tester, find.byTooltip('Hapus tugas'));
    await ketuk(tester, find.widgetWithText(TextButton, 'Hapus'));
    expect(repository.dihapus, [1]);
    expect(find.text('Detail Tugas'), findsNothing);
    expect(find.textContaining('Belum ada tugas.'), findsOneWidget);
  });

  testWidgets('menjalankan timer dan kembali ke Beranda', (tester) async {
    await bukaAplikasi(tester);
    await ketuk(tester, tab('Fokus'));
    expect(find.text('Belum ada tugas yang dipilih'), findsOneWidget);

    await ketuk(tester, tab('Beranda'));
    await ketuk(tester, find.byTooltip('Mulai sesi fokus untuk Belajar UTS'));
    expect(find.text('SEDANG DIKERJAKAN'), findsOneWidget);
    expect(find.text('sesi 1 dari 4'), findsOneWidget);

    await ketuk(tester, find.text('Mulai fokus'));
    expect(find.text('25:00'), findsOneWidget);
    await ketuk(tester, find.text('Jeda'));
    expect(find.text('Lanjut'), findsOneWidget);

    // Tombol kembali HP: dari Fokus ke Beranda, aplikasi tidak keluar.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('WaktuKu'), findsOneWidget);

    // Sesi yang dijeda masih ada saat kembali ke tab Fokus.
    await ketuk(tester, tab('Fokus'));
    expect(find.text('Lanjut'), findsOneWidget);
    await ketuk(tester, find.text('Hentikan'));
    expect(find.text('Mulai fokus'), findsOneWidget);
  });

  testWidgets('database gagal dibaca menampilkan pesan', (tester) async {
    repository.rusak = true;
    await bukaAplikasi(tester);

    expect(
      find.text('Gagal memuat daftar tugas. Coba buka ulang aplikasi.'),
      findsOneWidget,
    );
  });

  // Flutter menggagalkan test secara otomatis bila ada isi yang meluber keluar
  // layar (overflow), jadi cukup membuka semua layarnya.
  for (final (nama, ukuran, skala) in [
    ('HP kecil dengan huruf besar', const Size(320, 568), 1.6),
    ('HP dimiringkan', const Size(740, 360), 1.0),
  ]) {
    testWidgets('tidak ada tampilan yang terpotong: $nama', (tester) async {
      tester.view.physicalSize = ukuran;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = skala;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      repository.tasks = [
        buatTugas(
          title: 'Judul tugas yang sangat panjang sekali untuk diuji',
          notes: 'Catatan yang juga cukup panjang untuk satu baris kartu',
          dueAt: tenggatDariTanggal(DateTime(2026, 12, 30)),
        ),
      ];
      await bukaAplikasi(
        tester,
        riwayat: const [
          PomodoroSession(
            taskId: 1,
            startedAt: 1772100000000,
            durationMinutes: 25,
            isCompleted: true,
          ),
        ],
      );

      await ketuk(tester, find.text('Tugas baru'));
      await ketuk(tester, find.text('Batal'));

      await ketuk(tester, find.byType(InkWell).first);
      await tester.pumpAndSettle();
      if (find.text('Detail Tugas').evaluate().isEmpty) {
        await ketuk(tester, find.textContaining('Judul tugas yang sangat'));
      }
      expect(find.text('Detail Tugas'), findsOneWidget);
      await tester.ensureVisible(find.text('Simpan perubahan'));
      await tester.pumpAndSettle();
      await ketuk(tester, find.byType(BackButton));

      await ketuk(tester, tab('Fokus'));
      await ketuk(tester, tab('Beranda'));
      await ketuk(tester, find.byIcon(Icons.play_arrow).first);
      await ketuk(tester, find.text('Mulai fokus'));
      await ketuk(tester, find.text('Jeda'));
      await ketuk(tester, find.text('Hentikan'));
    });
  }
}
