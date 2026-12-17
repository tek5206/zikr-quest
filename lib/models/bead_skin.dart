/// A decorative "skin" for the tasbih beads drawn on the counter screen's
/// [ProgressRing] — either the original colored glass beads ([classic]) or
/// a country flag / mosque photo "worn" on every bead.
enum BeadSkin {
  classic,
  // Mosques — ücretsiz, sembolik olarak kutsal kabul edilen üç mekân:
  // Mescid-i Haram, Mescid-i Nebevi ve Mescid-i Aksa (+ Kubbetü's-Sahra).
  // Bu dördü BİLEREK premium yapılmıyor — İslam'ın en kutsal mekânlarını
  // parayla satılan bir "kozmetik ürün" haline getirmek yanlış algılanır.
  masjidAlHaram,
  masjidAnNabawi,
  alAqsa,
  domeOfTheRock,
  // Mosques — premium (ücretli, "Destekle" satın alımıyla açılır). Bunlar
  // kutsallık bakımından yukarıdakilerden farklı: tarihi/mimari olarak
  // ikonik ama ibadetin kendisiyle özdeşleşmemiş yapılar, bu yüzden
  // kozmetik bir ürün olarak satılmaları dini açıdan sorun teşkil etmiyor.
  ayasofya,
  blueMosque,
  suleymaniye,
  sheikhZayed,
  hassanII,
  faisal,
  putra,
  badshahi,
  jamaMasjidDelhi,
  // Country flags — Filistin dışında hepsi premium (bkz. isPremium).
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
  // Yeni bayraklar — Filistin dışındakiler premium. Filistin, Mescid-i
  // Haram/Nebevi gibi bilerek ücretsiz bırakıldı.
  palestine,
  jordan,
  morocco,
  oman,
  tunisia,
}

extension BeadSkinX on BeadSkin {
  /// The asset to paint on each bead, or null for the original colored
  /// beads ([BeadSkin.classic]).
  String? get assetPath {
    switch (this) {
      case BeadSkin.classic:
        return null;
      case BeadSkin.masjidAlHaram:
        return 'assets/beads/masjid_al_haram.png';
      case BeadSkin.masjidAnNabawi:
        return 'assets/beads/masjid_an_nabawi.png';
      case BeadSkin.alAqsa:
        return 'assets/beads/al_aqsa.png';
      case BeadSkin.domeOfTheRock:
        return 'assets/beads/dome_of_the_rock.png';
      case BeadSkin.ayasofya:
        return 'assets/beads/ayasofya.png';
      case BeadSkin.blueMosque:
        return 'assets/beads/blue_mosque.png';
      case BeadSkin.suleymaniye:
        return 'assets/beads/suleymaniye.png';
      case BeadSkin.sheikhZayed:
        return 'assets/beads/sheikh_zayed.png';
      case BeadSkin.hassanII:
        return 'assets/beads/hassan_ii.png';
      case BeadSkin.faisal:
        return 'assets/beads/faisal.png';
      case BeadSkin.putra:
        return 'assets/beads/putra.png';
      case BeadSkin.badshahi:
        return 'assets/beads/badshahi.png';
      case BeadSkin.jamaMasjidDelhi:
        return 'assets/beads/jama_masjid_delhi.png';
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
      case BeadSkin.palestine:
        return 'assets/beads/palestine.png';
      case BeadSkin.jordan:
        return 'assets/beads/jordan.png';
      case BeadSkin.morocco:
        return 'assets/beads/morocco.png';
      case BeadSkin.oman:
        return 'assets/beads/oman.png';
      case BeadSkin.tunisia:
        return 'assets/beads/tunisia.png';
    }
  }

  /// l10n key for this skin's display name in the picker.
  String get labelKey {
    switch (this) {
      case BeadSkin.classic:
        return 'beadSkinClassic';
      case BeadSkin.masjidAlHaram:
        return 'beadSkinMasjidAlHaram';
      case BeadSkin.masjidAnNabawi:
        return 'beadSkinMasjidAnNabawi';
      case BeadSkin.alAqsa:
        return 'beadSkinAlAqsa';
      case BeadSkin.domeOfTheRock:
        return 'beadSkinDomeOfTheRock';
      case BeadSkin.ayasofya:
        return 'beadSkinAyasofya';
      case BeadSkin.blueMosque:
        return 'beadSkinBlueMosque';
      case BeadSkin.suleymaniye:
        return 'beadSkinSuleymaniye';
      case BeadSkin.sheikhZayed:
        return 'beadSkinSheikhZayed';
      case BeadSkin.hassanII:
        return 'beadSkinHassanII';
      case BeadSkin.faisal:
        return 'beadSkinFaisal';
      case BeadSkin.putra:
        return 'beadSkinPutra';
      case BeadSkin.badshahi:
        return 'beadSkinBadshahi';
      case BeadSkin.jamaMasjidDelhi:
        return 'beadSkinJamaMasjidDelhi';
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
      case BeadSkin.palestine:
        return 'beadSkinPalestine';
      case BeadSkin.jordan:
        return 'beadSkinJordan';
      case BeadSkin.morocco:
        return 'beadSkinMorocco';
      case BeadSkin.oman:
        return 'beadSkinOman';
      case BeadSkin.tunisia:
        return 'beadSkinTunisia';
    }
  }

  /// true ise bu tema "Destekle" satın alımıyla açılan premium bir temadır
  /// ([DhikrRepository.hasPremiumBeadSkins] false olduğu sürece seçilemez,
  /// pickerda kilitli gösterilir). Sadece Mescid-i Haram, Mescid-i Nebevi
  /// ve Filistin bayrağı bilerek ücretsiz bırakıldı; geri kalan HER şey
  /// (tüm bayraklar ve diğer cami temaları) premium.
  bool get isPremium {
    switch (this) {
      // Sadece Mescid-i Haram ve Mescid-i Nebevi ücretsiz kalır; Mescid-i
      // Aksa ve Kubbetü's-Sahra dahil geri kalan tüm cami/mescit temaları
      // "Destekle" satın alımıyla açılan premium temalardır.
      case BeadSkin.masjidAlHaram:
      case BeadSkin.masjidAnNabawi:
        return false;
      case BeadSkin.ayasofya:
      case BeadSkin.blueMosque:
      case BeadSkin.suleymaniye:
      case BeadSkin.alAqsa:
      case BeadSkin.domeOfTheRock:
      case BeadSkin.sheikhZayed:
      case BeadSkin.hassanII:
      case BeadSkin.faisal:
      case BeadSkin.putra:
      case BeadSkin.badshahi:
      case BeadSkin.jamaMasjidDelhi:
        return true;
      // Bayraklar — Filistin bilerek ücretsiz bırakıldı; geri kalan TÜM
      // bayraklar (eski + yeni) premium.
      case BeadSkin.algeria:
      case BeadSkin.bangladesh:
      case BeadSkin.egypt:
      case BeadSkin.india:
      case BeadSkin.indonesia:
      case BeadSkin.iran:
      case BeadSkin.pakistan:
      case BeadSkin.qatar:
      case BeadSkin.saudiArabia:
      case BeadSkin.spain:
      case BeadSkin.sudan:
      case BeadSkin.turkey:
      case BeadSkin.uae:
      case BeadSkin.jordan:
      case BeadSkin.morocco:
      case BeadSkin.oman:
      case BeadSkin.tunisia:
        return true;
      default:
        return false;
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
