// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

import 'color.dart';

// Setelah tema dipasang, widget tidak menulis warna atau ukuran huruf sendiri.
// Mereka menyebut PERANNYA, misalnya `colorScheme.primary` atau
// `textTheme.titleMedium`. Mode gelap otomatis benar, dan mengganti tampilan
// cukup dilakukan di folder ini.

final ThemeData temaTerang = _buatTema(skemaTerang);
final ThemeData temaGelap = _buatTema(skemaGelap);

ThemeData _buatTema(ColorScheme skema) {
  return ThemeData(
    colorScheme: skema,
    textTheme: _tipografi,
    appBarTheme: AppBarTheme(
      backgroundColor: skema.surfaceContainer,
      // Warna bilah atas tetap sama saat daftar digulir.
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(
      // Mengambang di atas tombol "Tugas baru", jadi tidak saling menutupi.
      behavior: SnackBarBehavior.floating,
    ),
  );
}

// Hanya gaya yang berbeda dari bawaan Material 3 yang ditulis di sini. Ukuran
// lainnya (body, label) memang sudah sama dengan versi Kotlin.
const TextTheme _tipografi = TextTheme(
  // Khusus angka timer "24:59".
  displayMedium: TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w300,
    // Semua angka selebar sama, supaya teks timer tidak bergeser setiap detik
    // (angka 1 biasanya lebih sempit daripada angka 0).
    fontFeatures: [FontFeature.tabularFigures()],
  ),
  // Dipakai AppBar, jadi semua judul bilah atas ikut tebal.
  titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
);
