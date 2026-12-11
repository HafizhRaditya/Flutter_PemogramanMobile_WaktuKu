// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

// Palet warna WaktuKu, sama persis dengan versi Kotlin. Semuanya diturunkan
// dari SATU warna dasar (seed): sage #4E7D6B, yang berkesan tenang dan cocok
// untuk belajar.
//
// Warna tidak dipilih satu per satu. Material 3 membuat beberapa palet dari
// seed, dan setiap palet punya "nada" 0 (hitam) sampai 100 (putih). Contoh di
// mode terang: primary memakai nada 40 dan onPrimary nada 100. Selisih nada
// yang besar membuat teks di atas warna tetap terbaca. Mode gelap memakai
// palet yang sama dengan nada dibalik.

const ColorScheme skemaTerang = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF186B53),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFA5F2D4),
  onPrimaryContainer: Color(0xFF002116),
  secondary: Color(0xFF4C6359),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFCEE8DB),
  onSecondaryContainer: Color(0xFF082018),
  tertiary: Color(0xFF3F6375),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFC3E8FD),
  onTertiaryContainer: Color(0xFF001E2B),
  error: Color(0xFFBA1B1B),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD4),
  onErrorContainer: Color(0xFF410001),
  surface: Color(0xFFF5FBF6),
  onSurface: Color(0xFF171D1A),
  onSurfaceVariant: Color(0xFF3F4944),
  outline: Color(0xFF707974),
  outlineVariant: Color(0xFFBFC9C3),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF2C322F),
  onInverseSurface: Color(0xFFECF2ED),
  inversePrimary: Color(0xFF89D5B8),
  surfaceDim: Color(0xFFD6DCD7),
  surfaceBright: Color(0xFFF5FBF6),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFEFF5F0),
  surfaceContainer: Color(0xFFE9EFEA),
  surfaceContainerHigh: Color(0xFFE4EAE5),
  surfaceContainerHighest: Color(0xFFDEE4DF),
);

const ColorScheme skemaGelap = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF89D5B8),
  onPrimary: Color(0xFF003828),
  primaryContainer: Color(0xFF00513C),
  onPrimaryContainer: Color(0xFFA5F2D4),
  secondary: Color(0xFFB3CCC0),
  onSecondary: Color(0xFF1E352C),
  secondaryContainer: Color(0xFF344C42),
  onSecondaryContainer: Color(0xFFCEE8DB),
  tertiary: Color(0xFFA7CCE1),
  onTertiary: Color(0xFF0B3445),
  tertiaryContainer: Color(0xFF264B5D),
  onTertiaryContainer: Color(0xFFC3E8FD),
  error: Color(0xFFFFB4A9),
  onError: Color(0xFF680003),
  errorContainer: Color(0xFF930006),
  onErrorContainer: Color(0xFFFFDAD4),
  surface: Color(0xFF0F1512),
  onSurface: Color(0xFFDEE4DF),
  onSurfaceVariant: Color(0xFFBFC9C3),
  outline: Color(0xFF89938D),
  outlineVariant: Color(0xFF3F4944),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFDEE4DF),
  onInverseSurface: Color(0xFF2C322F),
  inversePrimary: Color(0xFF186B53),
  surfaceDim: Color(0xFF0F1512),
  surfaceBright: Color(0xFF343B37),
  surfaceContainerLowest: Color(0xFF0A0F0D),
  surfaceContainerLow: Color(0xFF171D1A),
  surfaceContainer: Color(0xFF1B211E),
  surfaceContainerHigh: Color(0xFF252B28),
  surfaceContainerHighest: Color(0xFF303633),
);
