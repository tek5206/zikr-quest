import 'package:flutter/material.dart';

/// Basit, sakin bir yeşil/altın tema — v1 için yeterli, UI polish aşamasında
/// değiştirilecek (bkz. proje yol haritası, Faz 3).
class AppTheme {
  static const seed = Color(0xFF1B6B4F); // zümrüt yeşili

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
      );
}
