// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

import '../../model/task.dart';
import '../format_tanggal.dart';

/// Kartu untuk satu tugas.
///
/// Widget ini tidak menyimpan apa pun dan tidak mengenal ViewModel. Ia hanya
/// menerima data, lalu melaporkan kejadian lewat callback (state hoisting).
///
/// Ada tiga area sentuh utama:
///   - kotak centang -> menandai tugas selesai
///   - badan kartu   -> membuka layar Detail Tugas
///   - tombol putar  -> membuka layar Fokus untuk tugas ini
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleDone,
    required this.onDelete,
    required this.onClick,
    required this.onStartFocus,
  });

  final Task task;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;
  final VoidCallback onClick;
  final VoidCallback onStartFocus;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final dueAt = task.dueAt;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: warna.surfaceContainerLow,
      // Memotong efek riak (ripple) supaya mengikuti sudut kartu.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onClick,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Checkbox(
                value: task.isDone,
                // Nilai dari Checkbox tidak dipakai. ViewModel yang menentukan
                // status berikutnya, jadi sumber kebenarannya tetap satu.
                onChanged: (_) => onToggleDone(),
              ),
              // Expanded membuat kolom teks memakai seluruh sisa ruang,
              // sehingga tombol-tombol tetap menempel di kanan.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleMedium?.copyWith(
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (task.notes.isNotEmpty)
                        Text(
                          task.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
                        ),
                      // Wrap, bukan Row: kalau tempatnya kurang, tenggat turun
                      // ke baris berikutnya dan tidak terpotong.
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _PriorityBadge(task.priority),
                          if (dueAt != null)
                            Text(
                              formatTenggat(dueAt),
                              style: tema.textTheme.labelSmall?.copyWith(
                                color: warna.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      _ProgresSesi(task),
                    ],
                  ),
                ),
              ),
              // Tugas yang sudah selesai tidak perlu tombol mulai fokus.
              if (!task.isDone)
                IconButton.filledTonal(
                  onPressed: onStartFocus,
                  icon: const Icon(Icons.play_arrow),
                  // Tooltip juga dibacakan oleh pembaca layar (aksesibilitas).
                  tooltip: 'Mulai sesi fokus untuk ${task.title}',
                ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete),
                tooltip: 'Hapus tugas ${task.title}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bar kecil beserta teks "2/4 sesi".
class _ProgresSesi extends StatelessWidget {
  const _ProgresSesi(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Row(
      spacing: 8,
      children: [
        SizedBox(
          width: 80,
          child: LinearProgressIndicator(
            value: task.progresTerhadap(task.estimatedPomodoros),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        // Angka pastinya tetap ditulis, karena itulah pertanyaan yang dijawab
        // WaktuKu: berapa banyak fokus yang sudah dicurahkan ke tugas ini.
        Flexible(
          child: Text(
            '${task.completedPomodoros}/${task.estimatedPomodoros} sesi',
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Lencana prioritas.
///
/// Warnanya memakai PASANGAN peran tema (xxxContainer dan onXxxContainer) yang
/// kontrasnya sudah dijamin di mode terang maupun gelap. Teksnya tetap ditulis
/// supaya terbaca juga oleh pengguna buta warna.
class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge(this.priority);

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final (latar, teks) = switch (priority) {
      TaskPriority.high => (warna.errorContainer, warna.onErrorContainer),
      TaskPriority.medium => (
        warna.tertiaryContainer,
        warna.onTertiaryContainer,
      ),
      TaskPriority.low => (
        warna.secondaryContainer,
        warna.onSecondaryContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        priority.label,
        style: tema.textTheme.labelSmall?.copyWith(color: teks),
      ),
    );
  }
}
