//
//  ZikrHomeWidget.swift
//  ZikrHomeWidgetExtension
//
//  REFERENCE DOSYASI — henüz Xcode projesine bağlı değil.
//
//  Bu dosya, "Ana Ekran widget'ı" özelliğinin iOS tarafı için hazırlanmış
//  başlangıç koduydu. Xcode projesi (.pbxproj) bu ortamda (macOS/Xcode
//  olmadan) script'lenemediği için, önce Mac'inizde Xcode'da şu adımları
//  yapmanız gerekiyor:
//
//  1. `open ios/Runner.xcworkspace` ile projeyi Xcode'da açın.
//  2. File > New > Target... > Widget Extension seçin.
//     - Product Name: ZikrHomeWidgetExtension
//     - "Include Configuration Intent" kutusunu İŞARETLEMEYİN (basit,
//       statik bir widget istiyoruz).
//     - "Activate" sorulursa iptal edebilirsiniz (ana scheme'i
//       değiştirmesine gerek yok).
//  3. Hem Runner hem de yeni ZikrHomeWidgetExtension hedefinde:
//     Signing & Capabilities > + Capability > App Groups > ekleyin:
//       group.com.enes.zikrquest.zikrQuest.widget
//     (Bu, lib/data/dhikr_repository.dart içindeki _iosAppGroupId ile
//     BİREBİR AYNI olmalı.)
//  4. Xcode'un oluşturduğu varsayılan .swift dosyasının içeriğini bu
//     dosyadaki kodla DEĞİŞTİRİN (ya da bu dosyayı yeni hedefin klasörüne
//     kopyalayıp varsayılanı silin).
//  5. ios/Podfile'a widget extension hedefi için bir target bloğu eklemeniz
//     gerekebilir (home_widget'ın native Swift yardımcılarına erişmek
//     isterseniz), örnek:
//       target 'ZikrHomeWidgetExtension' do
//         use_frameworks!
//         use_modular_headers!
//         pod 'home_widget', :path => '.symlinks/plugins/home_widget/ios'
//       end
//     Aşağıdaki kod home_widget'ın Swift tarafını import ETMİYOR (sade
//     UserDefaults okuması yapıyor), bu yüzden bu adım şart değil — ama
//     ileride home_widget'ın kendi yardımcı sınıflarını kullanmak
//     isterseniz gerekebilir.
//  6. `cd ios && pod install` çalıştırıp tekrar `flutter run` deneyin.
//
//  Flutter tarafı (App Group kimliği, veri yazma, widget güncelleme ve
//  dokununca uygulamayı açma) zaten hazır: bkz.
//  lib/data/dhikr_repository.dart (_syncHomeWidget) ve lib/app.dart
//  (HomeWidget.widgetClicked dinleyicisi).
//

import WidgetKit
import SwiftUI

// AppTheme.navy / AppTheme.gold (lib/theme/app_theme.dart) ile aynı renkler.
private let zikrNavy = Color(red: 8 / 255, green: 60 / 255, blue: 93 / 255)
private let zikrGold = Color(red: 1.0, green: 187 / 255, blue: 57 / 255)

struct ZikrWidgetEntry: TimelineEntry {
    let date: Date
    let todayCount: String
    let streak: String
}

struct ZikrWidgetProvider: TimelineProvider {
    private let appGroupId = "group.com.enes.zikrquest.zikrQuest.widget"

    func placeholder(in context: Context) -> ZikrWidgetEntry {
        ZikrWidgetEntry(date: Date(), todayCount: "0", streak: "0")
    }

    func getSnapshot(in context: Context, completion: @escaping (ZikrWidgetEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ZikrWidgetEntry>) -> Void) {
        let entry = currentEntry()
        // Uygulama kapalıyken de "bugün" sıfırlanması gibi değişiklikleri
        // yakalamak için periyodik olarak kendini yeniler; uygulama açıkken
        // yapılan sayımlar zaten HomeWidget.updateWidget ile anında tetikler.
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func currentEntry() -> ZikrWidgetEntry {
        let defaults = UserDefaults(suiteName: appGroupId)
        let today = defaults?.string(forKey: "today_count") ?? "0"
        let streak = defaults?.string(forKey: "current_streak") ?? "0"
        return ZikrWidgetEntry(date: Date(), todayCount: today, streak: streak)
    }
}

struct ZikrHomeWidgetEntryView: View {
    var entry: ZikrWidgetProvider.Entry

    var body: some View {
        ZStack {
            zikrNavy
            VStack(alignment: .leading, spacing: 4) {
                Text("BUGÜN")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(zikrGold)
                Text(entry.todayCount)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                Text("🔥 \(entry.streak)")
                    .font(.subheadline)
                    .foregroundColor(zikrGold.opacity(0.85))
            }
            .padding()
        }
        // Widget'ın herhangi bir yerine dokunulduğunda bu URI ile uygulama
        // açılır; lib/app.dart'taki HomeWidget.widgetClicked /
        // initiallyLaunchedFromHomeWidget bunu yakalayıp son aktif zikrin
        // sayaç ekranına yönlendiriyor (Android ile birebir aynı akış).
        .widgetURL(URL(string: "zikrquest://widget"))
    }
}

struct ZikrHomeWidget: Widget {
    let kind: String = "ZikrHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ZikrWidgetProvider()) { entry in
            ZikrHomeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Zikr Quest")
        .description("Bugünkü zikir sayınız ve seriniz.")
        .supportedFamilies([.systemSmall])
    }
}

@main
struct ZikrHomeWidgetBundle: WidgetBundle {
    var body: some Widget {
        ZikrHomeWidget()
    }
}
