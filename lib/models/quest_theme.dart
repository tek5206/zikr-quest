import 'package:flutter/material.dart';

/// Her zikre özel "quest" (görev) sahnesinin türü. Her biri aynı
/// zıplama/karakter motorunu kullanır, sadece zemin/arka plan görseli ve
/// iniş efekti değişir.
enum QuestType {
  /// Sallanan tahta köprüden geçmek.
  bridge,

  /// Derenin üzerindeki düz kayalardan geçmek.
  stones,

  /// Basılınca çatlayıp düşen kayalardan zıplamak.
  crumblingRocks,

  /// Nehirdeki zambak (nilüfer) yapraklarına zıplayarak ilerlemek.
  lilyPads,

  /// Yangından kaçarken bir kuleye tahtalara basa basa tırmanmak.
  towerEscape,

  /// Bulut kümelerinin üzerinde zıplayarak gökyüzünde ilerlemek.
  clouds,
}

class QuestThemeData {
  final QuestType type;
  final String title;
  final List<Color> skyTop;
  final List<Color> skyBottom;
  final Color platformColor;
  final Color platformAccent;
  final String completionMessage;

  /// true ise karakter yatayda değil, yukarı doğru ilerler (kule tırmanışı).
  final bool climbsVertically;

  const QuestThemeData({
    required this.type,
    required this.title,
    required this.skyTop,
    required this.skyBottom,
    required this.platformColor,
    required this.platformAccent,
    required this.completionMessage,
    this.climbsVertically = false,
  });
}

const Map<QuestType, QuestThemeData> questThemes = {
  QuestType.bridge: QuestThemeData(
    type: QuestType.bridge,
    title: 'Tahta Köprü',
    skyTop: [Color(0xFFFFD58A), Color(0xFFFFB463)],
    skyBottom: [Color(0xFFFF9F68), Color(0xFFE8714A)],
    platformColor: Color(0xFF8B5A2B),
    platformAccent: Color(0xFFC08552),
    completionMessage: 'Köprünün sonundaki ışığa ulaştın! ✨',
  ),
  QuestType.stones: QuestThemeData(
    type: QuestType.stones,
    title: 'Dere Kayaları',
    skyTop: [Color(0xFF9FD8C9), Color(0xFF6FC3B5)],
    skyBottom: [Color(0xFF3E8E7E), Color(0xFF145C45)],
    platformColor: Color(0xFF6B7A6E),
    platformAccent: Color(0xFF8FA893),
    completionMessage: 'Derenin karşısındaki yeşil vadiye ulaştın! 🌿',
  ),
  QuestType.crumblingRocks: QuestThemeData(
    type: QuestType.crumblingRocks,
    title: 'Çatlayan Kayalar',
    skyTop: [Color(0xFF6E8B7A), Color(0xFF42604E)],
    skyBottom: [Color(0xFF1B3A2F), Color(0xFF0E241D)],
    platformColor: Color(0xFF7A6855),
    platformAccent: Color(0xFFB08968),
    completionMessage: 'Sağlam zirveye ulaştın, tüm kayalar geride kaldı! ⛰️',
  ),
  QuestType.lilyPads: QuestThemeData(
    type: QuestType.lilyPads,
    title: 'Nilüfer Yaprakları',
    skyTop: [Color(0xFF7EC8E3), Color(0xFF4FA7D9)],
    skyBottom: [Color(0xFF01586E), Color(0xFF012A36)],
    platformColor: Color(0xFF2E7D4F),
    platformAccent: Color(0xFF6FBF73),
    completionMessage: 'Nehrin karşısındaki sakin kıyıya ulaştın! 🌊',
  ),
  QuestType.towerEscape: QuestThemeData(
    type: QuestType.towerEscape,
    title: 'Kule Kaçışı',
    skyTop: [Color(0xFF1B263B), Color(0xFF0D1B2A)],
    skyBottom: [Color(0xFF2A1A12), Color(0xFF140C08)],
    platformColor: Color(0xFF5B4636),
    platformAccent: Color(0xFF8B5A2B),
    completionMessage: 'Kulenin tepesine çıkıp kurtuldun! 🕊️',
    climbsVertically: true,
  ),
  QuestType.clouds: QuestThemeData(
    type: QuestType.clouds,
    title: 'Bulut Yolu',
    skyTop: [Color(0xFFBFE3FF), Color(0xFF8ECAE6)],
    skyBottom: [Color(0xFF4A90C2), Color(0xFF2C5F8A)],
    platformColor: Color(0xFFFFFFFF),
    platformAccent: Color(0xFFE8F4FF),
    completionMessage: 'Gökyüzünün en güzel manzarasına ulaştın! ☁️',
  ),
};

/// Her built-in zikir için hangi quest temasının kullanılacağını belirler.
QuestType questTypeFor(String dhikrId) {
  switch (dhikrId) {
    case 'elhamdulillah':
      return QuestType.bridge;
    case 'salavat':
      return QuestType.stones;
    case 'allahuekber':
      return QuestType.crumblingRocks;
    case 'lailaheillallah':
      return QuestType.lilyPads;
    case 'estagfirullah':
      return QuestType.towerEscape;
    case 'subhanallah':
      return QuestType.clouds;
    default:
      return QuestType.stones;
  }
}
