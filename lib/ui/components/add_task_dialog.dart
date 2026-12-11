// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

import '../../model/task.dart';

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key, required this.onConfirm});

  final void Function(String title, TaskPriority priority) onConfirm;

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _judul = TextEditingController();
  TaskPriority _prioritas = TaskPriority.medium;

  bool _sudahDisentuh = false;

  bool get _judulKosong => _judul.text.trim().isEmpty;

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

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
