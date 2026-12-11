// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

/// Ikon dan teks di tengah layar, dipakai untuk keadaan kosong atau error.
///
/// Bisa digulir supaya isinya tidak terpotong saat HP dimiringkan atau ukuran
/// huruf HP diperbesar.
class PesanTengah extends StatelessWidget {
  const PesanTengah({
    super.key,
    required this.ikon,
    required this.pesan,
    this.judul,
    this.warnaIkon,
    this.aksi,
  });

  final IconData ikon;
  final String pesan;
  final String? judul;
  final Color? warnaIkon;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          spacing: 12,
          children: [
            Icon(ikon, color: warnaIkon ?? tema.colorScheme.outline),
            if (judul case final teks?)
              Text(
                teks,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            ?aksi,
          ],
        ),
      ),
    );
  }
}
