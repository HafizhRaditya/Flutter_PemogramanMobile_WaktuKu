// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:flutter/material.dart';

import 'color.dart';

final ThemeData temaTerang = _buatTema(skemaTerang);
final ThemeData temaGelap = _buatTema(skemaGelap);

ThemeData _buatTema(ColorScheme skema) {
  return ThemeData(
    colorScheme: skema,
    textTheme: _tipografi,
    appBarTheme: AppBarTheme(
      backgroundColor: skema.surfaceContainer,
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

const TextTheme _tipografi = TextTheme(
  displayMedium: TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w300,
    fontFeatures: [FontFeature.tabularFigures()],
  ),
  titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
);
