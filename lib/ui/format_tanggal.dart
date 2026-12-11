// PENANGGUNG JAWAB: Hafizh Naufal Raditya (Tampilan / UI)

import 'package:intl/intl.dart';

// TENGGAT disimpan sebagai pukul 00.00 UTC, sama seperti DatePicker di versi
// Kotlin. Karena itu membacanya juga harus dengan UTC. Kalau dibaca dengan zona
// waktu HP, pengguna di zona negatif (misalnya Amerika) melihat tanggal sehari
// lebih awal.

/// Tanggal pilihan pengguna -> angka yang disimpan ke database.
///
/// `showDatePicker` mengembalikan tanggal dalam zona waktu HP, jadi hanya
/// tahun, bulan, dan harinya yang dipindahkan ke UTC.
int tenggatDariTanggal(DateTime tanggal) {
  return DateTime.utc(
    tanggal.year,
    tanggal.month,
    tanggal.day,
  ).millisecondsSinceEpoch;
}

/// Angka dari database -> tanggal untuk ditampilkan atau dipilih lagi.
DateTime tanggalDariTenggat(int millis) {
  return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
}

/// Contoh: "12 Mar 2026".
String formatTenggat(int millis) {
  return DateFormat('d MMM yyyy', 'id').format(tanggalDariTenggat(millis));
}

/// Contoh: "12 Mar, 14:30". Waktu sesi memakai zona waktu HP, karena ini jam
/// sungguhan saat sesi dimulai.
String formatWaktuSesi(int millis) {
  return DateFormat(
    'd MMM, HH:mm',
    'id',
  ).format(DateTime.fromMillisecondsSinceEpoch(millis));
}
