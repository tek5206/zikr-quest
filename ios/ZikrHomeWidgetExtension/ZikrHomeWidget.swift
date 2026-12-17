//
//  ZikrHomeWidget.swift
//  ZikrHomeWidgetExtension
//
//  Ana ekran widget'ının iOS tarafı: bugünkü zikir sayısı + güncel seri.
//  Veriyi lib/data/dhikr_repository.dart (_syncHomeWidget) App Group
//  üzerinden paylaşılan UserDefaults'a yazıyor, bu dosya da onu okuyup
//  gösteriyor. Widget'a dokununca zikrquest://widget URL'i ile uygulama
//  açılıyor; lib/app.dart bunu yakalayıp son aktif zikrin sayaç ekranına
//  yönlendiriyor (Android ile birebir aynı akış).
//

import WidgetKit
import SwiftUI

// AppTheme.navy / AppTheme.gold (lib/theme/app_theme.dart) ile aynı renkler.
private let zikrNavy = Color(red: 8 / 255, green: 60 / 255, blue: 93 / 255)
private let zikrGold = Color(red: 1.0, green: 187 / 255, blue: 57 / 255)

struct ZikrWidgetEntry: TimelineEntry {
    let date: Date
    let todayCount: String
    let totalCount: String
    let streak: String
}

struct ZikrWidgetProvider: TimelineProvider {
    private let appGroupId = "group.com.enes.zikrquest.zikrQuest.widget"

    func placeholder(in context: Context) -> ZikrWidgetEntry {
        ZikrWidgetEntry(date: Date(), todayCount: "0", totalCount: "0", streak: "0")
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
        let total = defaults?.string(forKey: "total_count") ?? "0"
        let streak = defaults?.string(forKey: "current_streak") ?? "0"
        return ZikrWidgetEntry(date: Date(), todayCount: today, totalCount: total, streak: streak)
    }
}

struct ZikrHomeWidgetEntryView: View {
    var entry: ZikrWidgetProvider.Entry

    var body: some View {
        ZStack {
            // Sağ kenarda dekoratif, tıklanamayan tesbih ikonu — uygulama
            // içindeki camsı boncuk halkasıyla (progress_ring.dart) aynı
            // üslupta, altın tonlarda, kendi rengini taşıyan bir asset
            // (bu yüzden tint uygulanmıyor, .renderingMode(.original)).
            HStack {
                Spacer()
                Image("WidgetTasbih")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 60)
                    .padding(.trailing, 12)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("BUGÜN")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(zikrGold)
                Text(entry.todayCount)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white)
                Text("🔥 \(entry.streak) · Toplam: \(entry.totalCount)")
                    .font(.caption2)
                    .foregroundColor(zikrGold.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding()
        }
        // "homeWidget" query parametresi home_widget paketinin (bkz.
        // isWidgetUrl) bu URL'i bir widget dokunuşu olarak tanıyabilmesi
        // için ZORUNLUDUR; onsuz home_widget URL'i sessizce yok sayar.
        .widgetURL(URL(string: "zikrquest://widget?homeWidget=true"))
        // iOS 17+ widget'ları arka planını .containerBackground ile
        // bildirmek ZORUNDA — yoksa sistem kendi varsayılan (beyaz)
        // arka planını ekleyip içeriği içeri çekiyor, bu da kenarlarda/
        // köşelerde beyaz boşluk olarak görünüyor. iOS 16 hedefi için de
        // (deployment target 16.0) eski .background ile aynı rengi
        // uyguluyoruz.
        .modify {
            if #available(iOS 17.0, *) {
                $0.containerBackground(zikrNavy, for: .widget)
            } else {
                $0.background(zikrNavy)
            }
        }
    }
}

/// `if #available` bloğunu bir modifier zinciri içinde (doğrudan `body`
/// döndürmeden) kullanabilmek için küçük bir yardımcı — View'lara ek bir
/// `.modify { ... }` noktası ekler.
private extension View {
    @ViewBuilder
    func modify<Content: View>(@ViewBuilder _ transform: (Self) -> Content) -> Content {
        transform(self)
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
