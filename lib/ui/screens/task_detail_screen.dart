// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/pomodoro_session.dart';
import '../../model/task.dart';
import '../components/pesan_tengah.dart';
import '../format_tanggal.dart';
import '../viewmodel/task_detail_view_model.dart';

/// Layar Detail Tugas: mengubah isi tugas dan melihat riwayat sesinya.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key});

  /// "Kembali sampai layar pertama", bukan `pop()` biasa. Kalau panah kembali
  /// ditekan tepat saat penyimpanan selesai, fungsi ini terpanggil dua kali,
  /// dan `pop()` kedua akan menutup layar utama sehingga layar jadi kosong.
  static void _kembali(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  /// Menghapus dari layar ini tidak bisa diurungkan, jadi dikonfirmasi dulu.
  Future<void> _tanyaHapus(BuildContext context) async {
    final viewModel = context.read<TaskDetailViewModel>();
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus tugas ini?'),
        content: const Text(
          'Tugas beserta seluruh riwayat sesinya akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    // `yakin` bernilai null bila dialog ditutup dengan mengetuk area luar.
    if (yakin != true) return;

    final berhasil = await viewModel.hapus();
    // Setelah `await`, layar mungkin sudah ditutup. `mounted` memastikan
    // context-nya masih boleh dipakai.
    if (berhasil && context.mounted) _kembali(context);
  }

  Future<void> _simpan(BuildContext context) async {
    final berhasil = await context.read<TaskDetailViewModel>().simpan();
    if (berhasil && context.mounted) _kembali(context);
  }

  @override
  Widget build(BuildContext context) {
    final uiState = context.watch<TaskDetailViewModel>().uiState;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        leading: BackButton(onPressed: () => _kembali(context)),
        actions: [
          if (uiState is TaskDetailSuccess)
            IconButton(
              onPressed: () => _tanyaHapus(context),
              icon: const Icon(Icons.delete),
              tooltip: 'Hapus tugas',
            ),
        ],
      ),
      body: switch (uiState) {
        TaskDetailLoading() => const Center(child: CircularProgressIndicator()),
        TaskDetailError(:final message) => PesanTengah(
          ikon: Icons.warning,
          warnaIkon: Theme.of(context).colorScheme.error,
          pesan: message,
          aksi: TextButton(
            onPressed: () => _kembali(context),
            child: const Text('Kembali ke Beranda'),
          ),
        ),
        TaskDetailSuccess() => _FormDetail(
          state: uiState,
          onSave: () => _simpan(context),
        ),
      },
    );
  }
}

class _FormDetail extends StatelessWidget {
  const _FormDetail({required this.state, required this.onSave});

  final TaskDetailSuccess state;
  final VoidCallback onSave;

  Future<void> _pilihTanggal(BuildContext context) async {
    final viewModel = context.read<TaskDetailViewModel>();
    final dueAt = state.form.dueAt;

    final tanggal = await showDatePicker(
      context: context,
      initialDate: dueAt == null ? DateTime.now() : tanggalDariTenggat(dueAt),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      confirmText: 'Pilih',
      cancelText: 'Batal',
    );
    if (tanggal != null) viewModel.ubahTenggat(tenggatDariTanggal(tanggal));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TaskDetailViewModel>();
    final tema = Theme.of(context);
    final form = state.form;
    final dueAt = form.dueAt;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            // initialValue hanya dibaca saat kolom pertama kali dibuat. Setelah
            // itu teksnya dipegang kolom ini, dan setiap perubahan dikirim ke
            // ViewModel lewat onChanged.
            TextFormField(
              initialValue: form.title,
              onChanged: viewModel.ubahJudul,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Judul tugas',
                errorText: form.judulValid
                    ? null
                    : 'Judul tugas tidak boleh kosong',
              ),
            ),
            TextFormField(
              initialValue: form.notes,
              onChanged: viewModel.ubahCatatan,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: null,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Catatan',
                hintText: 'Opsional',
                alignLabelWithHint: true,
              ),
            ),
            _Bagian(
              judul: 'Prioritas',
              child: Wrap(
                spacing: 8,
                children: [
                  for (final prioritas in TaskPriority.values)
                    ChoiceChip(
                      label: Text(prioritas.label),
                      selected: prioritas == form.priority,
                      onSelected: (_) => viewModel.ubahPrioritas(prioritas),
                    ),
                ],
              ),
            ),
            _Bagian(
              judul: 'Tenggat',
              child: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _pilihTanggal(context),
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      dueAt == null ? 'Pilih tanggal' : formatTenggat(dueAt),
                    ),
                  ),
                  if (dueAt != null)
                    TextButton(
                      onPressed: () => viewModel.ubahTenggat(null),
                      child: const Text('Hapus tenggat'),
                    ),
                ],
              ),
            ),
            _Bagian(
              judul: 'Target sesi Pomodoro',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    spacing: 16,
                    children: [
                      // onPressed: null menonaktifkan tombol, jadi terlihat
                      // bahwa angkanya sudah di batas.
                      IconButton.filledTonal(
                        onPressed:
                            form.estimatedPomodoros > TaskDetailForm.targetMin
                            ? viewModel.kurangiTarget
                            : null,
                        icon: const Icon(Icons.remove),
                        tooltip: 'Kurangi target',
                      ),
                      Text(
                        '${form.estimatedPomodoros} sesi',
                        style: tema.textTheme.titleMedium,
                      ),
                      IconButton.filledTonal(
                        onPressed:
                            form.estimatedPomodoros < TaskDetailForm.targetMax
                            ? viewModel.tambahTarget
                            : null,
                        icon: const Icon(Icons.add),
                        tooltip: 'Tambah target',
                      ),
                    ],
                  ),
                  LinearProgressIndicator(
                    value: state.task.progresTerhadap(form.estimatedPomodoros),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  Text(
                    '${state.task.completedPomodoros} dari '
                    '${form.estimatedPomodoros} sesi selesai',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _Bagian(judul: 'Riwayat sesi', child: _RiwayatSesi(state.sessions)),
            FilledButton(
              // Hanya aktif bila judul sah DAN ada yang diubah.
              onPressed: state.bisaDisimpan ? onSave : null,
              child: const Text('Simpan perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul kecil dengan isi di bawahnya, supaya jaraknya seragam.
class _Bagian extends StatelessWidget {
  const _Bagian({required this.judul, required this.child});

  final String judul;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(judul, style: Theme.of(context).textTheme.labelLarge),
        child,
      ],
    );
  }
}

/// Memakai Column biasa, bukan ListView, karena sudah berada di dalam halaman
/// yang bisa digulir. Jumlahnya dibatasi supaya tetap ringan.
class _RiwayatSesi extends StatelessWidget {
  const _RiwayatSesi(this.sessions);

  static const int _maksimal = 10;

  final List<PomodoroSession> sessions;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warnaRedup = tema.colorScheme.onSurfaceVariant;

    if (sessions.isEmpty) {
      return Text(
        'Belum ada sesi fokus untuk tugas ini.',
        style: tema.textTheme.bodyMedium?.copyWith(color: warnaRedup),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final (index, sesi) in sessions.take(_maksimal).indexed) ...[
          if (index > 0) const Divider(height: 1),
          // Waktu di kiri, hasil di kanan. Bila tidak muat (huruf HP
          // diperbesar), Wrap menurunkan hasilnya ke baris berikutnya.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(
                  formatWaktuSesi(sesi.startedAt),
                  style: tema.textTheme.bodyMedium,
                ),
                Text(
                  '${sesi.durationMinutes} menit · '
                  '${sesi.isCompleted ? 'selesai' : 'dihentikan'}',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: sesi.isCompleted
                        ? tema.colorScheme.primary
                        : warnaRedup,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (sessions.length > _maksimal)
          Text(
            'dan ${sessions.length - _maksimal} sesi sebelumnya',
            style: tema.textTheme.bodySmall?.copyWith(color: warnaRedup),
          ),
      ],
    );
  }
}
