// PENANGGUNG JAWAB: Muhammad Abu Umar (Model & database Hive)

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:waktuku_flutter/data/pomodoro_dao.dart';
import 'package:waktuku_flutter/data/pomodoro_repository.dart';
import 'package:waktuku_flutter/data/task_dao.dart';
import 'package:waktuku_flutter/data/waktuku_database.dart';
import 'package:waktuku_flutter/model/task.dart';

// Test ini memakai Hive SUNGGUHAN, disimpan di folder sementara di laptop.
// Yang diperiksa: urutan, pembaruan otomatis, hapus berantai, dan data yang
// tetap ada setelah aplikasi ditutup.
void main() {
  late Directory folder;
  late WaktuKuDatabase database;
  late TaskDao taskDao;
  late PomodoroDao pomodoroDao;
  late OfflinePomodoroRepository pomodoroRepository;

  Future<void> buka() async {
    database = await WaktuKuDatabase.buka();
    taskDao = TaskDao(database);
    pomodoroDao = PomodoroDao(database);
    pomodoroRepository = OfflinePomodoroRepository(pomodoroDao);
  }

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('waktuku_test');
    Hive.init(folder.path);
    await buka();
  });

  tearDown(() async {
    await Hive.close();
    folder.deleteSync(recursive: true);
  });

  Task tugas(String title, {int? dueAt, bool isDone = false, int dibuat = 0}) {
    return Task(title: title, dueAt: dueAt, isDone: isDone, createdAt: dibuat);
  }

  Future<void> catatSesi(int taskId, {required bool selesai}) {
    final catat = selesai
        ? pomodoroRepository.recordCompletedSession
        : pomodoroRepository.recordAbandonedSession;
    return catat(taskId: taskId, startedAt: 1, durationMinutes: 25);
  }

  test('semua isi tugas tersimpan dan terbaca kembali', () async {
    final id = await taskDao.upsert(
      const Task(
        title: 'Laporan',
        notes: 'Bab 3',
        dueAt: 1772236800000,
        priority: TaskPriority.high,
        estimatedPomodoros: 4,
        createdAt: 99,
      ),
    );

    final task = (await taskDao.observeById(id).first)!;
    expect(task.id, id);
    expect(task.title, 'Laporan');
    expect(task.notes, 'Bab 3');
    expect(task.dueAt, 1772236800000);
    expect(task.priority, TaskPriority.high);
    expect(task.isDone, isFalse);
    expect(task.estimatedPomodoros, 4);
    expect(task.completedPomodoros, 0);
    expect(task.createdAt, 99);
  });

  test('tugas baru mendapat id berbeda, dan tenggat boleh kosong', () async {
    final a = await taskDao.upsert(tugas('A'));
    final b = await taskDao.upsert(tugas('B'));

    expect(a, isNot(b));
    expect(a, isNot(Task.idBaru));
    expect((await taskDao.observeById(b).first)!.dueAt, isNull);
  });

  test('urutan: belum selesai, lalu tenggat terdekat, lalu terbaru', () async {
    await taskDao.upsert(tugas('selesai', dueAt: 1, isDone: true));
    await taskDao.upsert(tugas('tanpa tenggat, lama', dibuat: 1));
    await taskDao.upsert(tugas('tanpa tenggat, baru', dibuat: 2));
    await taskDao.upsert(tugas('tenggat jauh', dueAt: 200));
    await taskDao.upsert(tugas('tenggat dekat', dueAt: 100));

    final daftar = await taskDao.observeAll().first;
    expect(daftar.map((task) => task.title), [
      'tenggat dekat',
      'tenggat jauh',
      'tanpa tenggat, baru',
      'tanpa tenggat, lama',
      'selesai',
    ]);
  });

  test('daftar mengirim data baru setiap kali isi kotak berubah', () async {
    final hasil = <int>[];
    final langganan = taskDao.observeAll().listen((t) => hasil.add(t.length));
    addTearDown(langganan.cancel);

    final id = await taskDao.upsert(tugas('A'));
    await taskDao.upsert(tugas('B'));
    await taskDao.delete(id);
    await pumpEventQueue();

    expect(hasil.first, 0);
    expect(hasil.last, 1);
  });

  test('sesi selesai menaikkan progres, sesi dihentikan tidak', () async {
    final id = await taskDao.upsert(tugas('A'));
    await catatSesi(id, selesai: true);
    await catatSesi(id, selesai: false);

    final task = await taskDao.observeById(id).first;
    final sesi = await pomodoroDao.observeSessionsForTask(id).first;
    expect(task!.completedPomodoros, 1);
    expect(sesi.where((s) => s.isCompleted), hasLength(1));
    expect(sesi, hasLength(2));
  });

  test('mengubah tugas tidak menghapus riwayat sesinya', () async {
    final id = await taskDao.upsert(tugas('Judul lama'));
    await catatSesi(id, selesai: true);

    final task = (await taskDao.observeById(id).first)!;
    expect(await taskDao.upsert(task.copyWith(title: 'Judul baru')), id);
    await taskDao.updateDoneStatus(id, isDone: true);

    final hasil = (await taskDao.observeById(id).first)!;
    expect(hasil.title, 'Judul baru');
    expect(hasil.isDone, isTrue);
    expect(hasil.completedPomodoros, 1);
    expect(await pomodoroDao.observeSessionsForTask(id).first, hasLength(1));
  });

  test('menghapus tugas ikut menghapus riwayat sesinya saja', () async {
    final id = await taskDao.upsert(tugas('A'));
    final idLain = await taskDao.upsert(tugas('B'));
    await catatSesi(id, selesai: true);
    await catatSesi(idLain, selesai: true);

    await taskDao.delete(id);

    expect(await taskDao.observeById(id).first, isNull);
    expect(await pomodoroDao.observeSessionsForTask(id).first, isEmpty);
    expect(
      await pomodoroDao.observeSessionsForTask(idLain).first,
      hasLength(1),
    );
  });

  test('sesi untuk tugas yang tidak ada ditolak', () async {
    await expectLater(
      catatSesi(404, selesai: true),
      throwsA(isA<StateError>()),
    );
    expect(database.sessions.isEmpty, isTrue);
  });

  test('data tetap ada setelah aplikasi ditutup dan dibuka lagi', () async {
    final id = await taskDao.upsert(tugas('Tetap ada'));
    await catatSesi(id, selesai: true);
    await database.tutup();

    await buka();

    final task = (await taskDao.observeAll().first).single;
    expect(task.title, 'Tetap ada');
    expect(task.completedPomodoros, 1);
    expect(await pomodoroDao.observeSessionsForTask(id).first, hasLength(1));
  });

  test('prioritas yang tidak dikenal dibaca sebagai Sedang', () {
    expect(TaskPriority.dariNama('high'), TaskPriority.high);
    expect(TaskPriority.dariNama('rusak'), TaskPriority.medium);
  });
}
