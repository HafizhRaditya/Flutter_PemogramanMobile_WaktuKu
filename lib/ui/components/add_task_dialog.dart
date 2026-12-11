// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

import '../../model/task.dart';

/// Dialog untuk menambah tugas baru.
///
/// Teks yang sedang DIKETIK disimpan di sini, bukan di ViewModel. Teks
/// setengah jadi baru menjadi "data" setelah tombol Simpan ditekan.
///
/// Di Kotlin dibutuhkan `rememberSaveable` supaya isian tidak hilang saat HP
/// diputar. Flutter tidak membutuhkannya: memutar layar hanya menggambar ulang
/// widget, sedangkan objek State di bawah tetap hidup.
class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key, required this.onConfirm});

  final void Function(String title, TaskPriority priority) onConfirm;

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _judul = TextEditingController();
  TaskPriority _prioritas = TaskPriority.medium;

  /// Tanpa penanda ini, pesan merah langsung muncul begitu dialog dibuka,
  /// padahal pengguna belum melakukan kesalahan apa pun.
  bool _sudahDisentuh = false;

  bool get _judulKosong => _judul.text.trim().isEmpty;

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  /// Tombol Simpan sengaja tidak dinonaktifkan. Pengguna yang menekannya tanpa
  /// mengisi judul mendapat penjelasan, bukan tombol mati tanpa alasan.
  void _simpan() {
    setState(() => _sudahDisentuh = true);
    if (_judulKosong) return;

    widget.onConfirm(_judul.text, _prioritas);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tugas baru'),
      // Supaya isi dialog bisa digulir saat keyboard muncul di layar pendek.
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          TextField(
            controller: _judul,
            onChanged: (_) => setState(() => _sudahDisentuh = true),
            onSubmitted: (_) => _simpan(),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'Judul tugas',
              hintText: 'Contoh: Kerjakan laporan PemMob',
              prefixIcon: const Icon(Icons.edit),
              // Petunjuk dan pesan error menempati baris yang sama, jadi
              // tinggi dialog tidak melompat saat error muncul.
              helperText: 'Wajib diisi',
              errorText: _sudahDisentuh && _judulKosong
                  ? 'Judul tugas tidak boleh kosong'
                  : null,
            ),
          ),
          Text('Prioritas', style: Theme.of(context).textTheme.labelLarge),
          Wrap(
            spacing: 8,
            children: [
              for (final pilihan in TaskPriority.values)
                ChoiceChip(
                  label: Text(pilihan.label),
                  selected: pilihan == _prioritas,
                  // Tanpa ikon centang supaya ketiga chip muat dalam satu
                  // baris dialog yang sempit.
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _prioritas = pilihan),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
