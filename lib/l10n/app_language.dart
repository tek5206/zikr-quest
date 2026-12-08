import 'package:flutter/material.dart';

/// The six UI languages Zikr Quest supports.
///
/// The Arabic *script* of a dhikr/Name (the `arabic` field on [Dhikr] and
/// [DivineName]) never changes with the UI language — only the surrounding
/// interface text (and, where translated, the meaning/description) does.
enum AppLanguage {
  en('en', 'English', 'English'),
  tr('tr', 'Türkçe', 'Turkish'),
  ar('ar', 'العربية', 'Arabic'),
  es('es', 'Español', 'Spanish'),
  bn('bn', 'বাংলা', 'Bengali'),
  hi('hi', 'हिन्दी', 'Hindi');

  final String code;
  final String nativeName;
  final String englishName;

  const AppLanguage(this.code, this.nativeName, this.englishName);

  Locale get locale => Locale(code);

  bool get isRtl => this == AppLanguage.ar;

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
        (l) => l.code == code,
        orElse: () => AppLanguage.en,
      );
}
