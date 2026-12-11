// PENANGGUNG JAWAB: Afkar Aufaa Farros (Logika timer Pomodoro & navigasi)

import 'package:flutter/material.dart';

import 'data/app_container.dart';
import 'ui/waktuku_app.dart';

const bool modeDemo = bool.fromEnvironment('MODE_DEMO');

void main() {
  runApp(WaktuKuApp(container: AppContainer.luring(), modeDemo: modeDemo));
}
