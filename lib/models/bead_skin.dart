/// A decorative "skin" for the tasbih beads drawn on the counter screen's
/// [ProgressRing] — either the original colored glass beads ([classic]) or
/// a country flag / mosque photo "worn" on every bead.
enum BeadSkin {
  classic,
  // Mosques
  ayasofya,
  blueMosque,
  suleymaniye,
  // Country flags
  algeria,
  bangladesh,
  egypt,
  india,
  indonesia,
  iran,
  pakistan,
  qatar,
  saudiArabia,
  spain,
  sudan,
  turkey,
  uae,
}

extension BeadSkinX on BeadSkin {
  /// The asset to paint on each bead, or null for the original colored
  /// beads ([BeadSkin.classic]).
  String? get assetPath {
    switch (this) {
      case BeadSkin.classic:
        return null;
      case BeadSkin.ayasofya:
        return 'assets/beads/ayasofya.png';
      case BeadSkin.blueMosque:
        return 'assets/beads/blue_mosque.png';
      case BeadSkin.suleymaniye:
        return 'assets/beads/suleymaniye.png';
      case BeadSkin.algeria:
        return 'assets/beads/algeria.png';
      case BeadSkin.bangladesh:
        return 'assets/beads/bangladesh.png';
      case BeadSkin.egypt:
        return 'assets/beads/egypt.png';
      case BeadSkin.india:
        return 'assets/beads/india.png';
      case BeadSkin.indonesia:
        return 'assets/beads/indonesia.png';
      case BeadSkin.iran:
        return 'assets/beads/iran.png';
      case BeadSkin.pakistan:
        return 'assets/beads/pakistan.png';
      case BeadSkin.qatar:
        return 'assets/beads/qatar.png';
      case BeadSkin.saudiArabia:
        return 'assets/beads/saudi_arabia.png';
      case BeadSkin.spain:
        return 'assets/beads/spain.png';
      case BeadSkin.sudan:
        return 'assets/beads/sudan.png';
      case BeadSkin.turkey:
        return 'assets/beads/turkey.png';
      case BeadSkin.uae:
        return 'assets/beads/uae.png';
    }
  }

  /// l10n key for this skin's display name in the picker.
  String get labelKey {
    switch (this) {
      case BeadSkin.classic:
        return 'beadSkinClassic';
      case BeadSkin.ayasofya:
        return 'beadSkinAyasofya';
      case BeadSkin.blueMosque:
        return 'beadSkinBlueMosque';
      case BeadSkin.suleymaniye:
        return 'beadSkinSuleymaniye';
      case BeadSkin.algeria:
        return 'beadSkinAlgeria';
      case BeadSkin.bangladesh:
        return 'beadSkinBangladesh';
      case BeadSkin.egypt:
        return 'beadSkinEgypt';
      case BeadSkin.india:
        return 'beadSkinIndia';
      case BeadSkin.indonesia:
        return 'beadSkinIndonesia';
      case BeadSkin.iran:
        return 'beadSkinIran';
      case BeadSkin.pakistan:
        return 'beadSkinPakistan';
      case BeadSkin.qatar:
        return 'beadSkinQatar';
      case BeadSkin.saudiArabia:
        return 'beadSkinSaudiArabia';
      case BeadSkin.spain:
        return 'beadSkinSpain';
      case BeadSkin.sudan:
        return 'beadSkinSudan';
      case BeadSkin.turkey:
        return 'beadSkinTurkey';
      case BeadSkin.uae:
        return 'beadSkinUae';
    }
  }

  /// Stable string persisted to storage — independent of declaration order,
  /// so reordering this enum later never breaks a saved choice.
  String get code => name;
}

/// Resolves a stored [BeadSkinX.code] back to a [BeadSkin], falling back to
/// [BeadSkin.classic] for anything missing or no longer recognized.
BeadSkin beadSkinFromCode(String? code) {
  if (code == null) return BeadSkin.classic;
  for (final skin in BeadSkin.values) {
    if (skin.code == code) return skin;
  }
  return BeadSkin.classic;
}
