import 'dart:async';

import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Dokunma ve hedef tamamlama anlarındaki titreşimleri tek yerden yönetir.
///
/// Tekil dokunuşlarda sistemin hafif haptic geri bildirimi ([HapticFeedback])
/// kullanılıyor — bu zaten Taptic Engine/Android haptics için en doğal ve en
/// az pil tüketen yol. Hedefe ulaşıldığında ise cihaz destekliyorsa
/// `vibration` paketiyle daha belirgin, çift vuruşlu özel bir desen
/// çalınıyor; desteklemiyorsa sistemin ağır haptic geri bildirimine
/// düşülüyor.
class HapticService {
  HapticService._();
  static final HapticService instance = HapticService._();

  bool? _hasVibrator;

  Future<void> tap() => HapticFeedback.lightImpact();

  Future<void> complete() async {
    _hasVibrator ??= await Vibration.hasVibrator() ?? false;
    if (_hasVibrator == true) {
      // Kısa - durak - uzun: hedefin tamamlandığını hissettiren çift vuruş.
      unawaited(Vibration.vibrate(pattern: const [0, 60, 80, 140]));
    } else {
      await HapticFeedback.heavyImpact();
    }
  }
}
