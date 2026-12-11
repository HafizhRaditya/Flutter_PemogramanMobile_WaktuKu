// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:intl/intl.dart';

int tenggatDariTanggal(DateTime tanggal) {
  return DateTime.utc(
    tanggal.year,
    tanggal.month,
    tanggal.day,
  ).millisecondsSinceEpoch;
}

DateTime tanggalDariTenggat(int millis) {
  return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
}

String formatTenggat(int millis) {
  return DateFormat('d MMM yyyy', 'id').format(tanggalDariTenggat(millis));
}

String formatWaktuSesi(int millis) {
  return DateFormat(
    'd MMM, HH:mm',
    'id',
  ).format(DateTime.fromMillisecondsSinceEpoch(millis));
}
