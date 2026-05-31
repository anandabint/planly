import 'package:flutter/material.dart';

/// Palet warna design system Planly.
abstract final class AppColors {
  /// Navy — warna brand utama (AppBar title, FAB, nilai penting).
  static const primary = Color(0xFF002451);

  /// Teal — aksen (tab aktif, checkbox checked, fokus input).
  static const secondary = Color(0xFF2EBD8E);

  /// Latar layar.
  static const background = Color(0xFFF5FAFF);

  /// Permukaan kartu/sheet.
  static const surface = Color(0xFFFFFFFF);

  /// Garis tipis pembatas kartu/field.
  static const border = Color(0xFFE4E9EE);

  /// Teks utama.
  static const textPrimary = Color(0xFF171C20);

  /// Teks sekunder / label.
  static const textSecondary = Color(0xFF43474F);

  /// Error / item mendesak.
  static const error = Color(0xFFBA1A1A);

  /// Peringatan / prioritas normal.
  static const warning = Color(0xFFF59E0B);
}
