import 'package:flutter/material.dart';

/// Model data Tugas.
/// Field `status` ditambahkan untuk fitur Status Tugas
/// (Belum Dikerjakan / Sedang Dikerjakan / Selesai).
class Task {
  String mataKuliah;
  String judul;
  String deskripsi;
  String deadline;
  String status;

  Task({
    required this.mataKuliah,
    required this.judul,
    required this.deskripsi,
    required this.deadline,
    this.status = 'Belum Dikerjakan',
  });

  /// Daftar pilihan status yang valid.
  /// Dipakai di ChoiceChip pada Edit Page (dan nanti Detail Page).
  static const List<String> statusOptions = [
    'Belum Dikerjakan',
    'Sedang Dikerjakan',
    'Selesai',
  ];

  /// Warna badge berdasarkan status.
  /// Merah = Belum Dikerjakan, Orange = Sedang Dikerjakan, Hijau = Selesai.
  static Color statusColor(String status) {
    switch (status) {
      case 'Sedang Dikerjakan':
        return const Color(0xFFFF9800); // orange
      case 'Selesai':
        return const Color(0xFF43A047); // hijau
      default:
        return const Color(0xFFE53935); // merah (Belum Dikerjakan)
    }
  }

  /// Icon kecil pendukung badge status.
  static IconData statusIcon(String status) {
    switch (status) {
      case 'Sedang Dikerjakan':
        return Icons.autorenew_rounded;
      case 'Selesai':
        return Icons.check_circle_rounded;
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }
}
