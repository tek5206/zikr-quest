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
// Brand colors — matched to AppTheme.navy (now a deep forest green, not
// actually navy) / AppTheme.gold in lib/theme/app_theme.dart.
private let zikrNavy = Color(red: 12 / 255, green: 59 / 255, blue: 46 / 255)
private let zikrGold = Color(red: 1.0, green: 186 / 255, blue: 0 / 255)

struct ZikrWidgetEntry: TimelineEntry {
    let date: Date
    let todayCount: String
    let totalCount: String
    let streak: String
    let labelToday: String
    let labelTotal: String
}

struct ZikrWidgetProvider: TimelineProvider {
    private let appGroupId = "group.com.enes.zikrquest.zikrQuest.widget"

    func placeholder(in context: Context) -> ZikrWidgetEntry {
        ZikrWidgetEntry(date: Date(), todayCount: "0", totalCount: "0", streak: "0", labelToday: "BUGÜN", labelTotal: "Toplam")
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
        // Uygulamanın o anki dil tercihine göre Flutter tarafından (bkz.
        // dhikr_repository.dart _syncHomeWidget) hazır-çevrilmiş gönderilen
        // etiketler; burada sabit Türkçe metin yok, sadece etiketler henüz
        // hiç gönderilmemişse (ör. çok eski bir widget verisi) varsayılan.
        let labelToday = defaults?.string(forKey: "label_today") ?? "BUGÜN"
        let labelTotal = defaults?.string(forKey: "label_total") ?? "Toplam"
        return ZikrWidgetEntry(
            date: Date(),
            todayCount: today,
            totalCount: total,
            streak: streak,
            labelToday: labelToday,
            labelTotal: labelTotal
        )
    }
}

struct ZikrHomeWidgetEntryView: View {
    var entry: ZikrWidgetProvider.Entry

    var body: some View {
        // Apple'ın kendi Calendar widget'ı gibi: tek bir dikey metin sütunu
        // widget'ın TAM genişliğini kullanır (hiçbir satır bir ikonla
        // yarışmaz), dekoratif tesbih ikonu ise ayrı bir katman olarak
        // sadece sağ-üst köşeye iliştirilir — metnin genişlik bütçesini
        // asla daraltmaz. Önceki sürümlerdeki tüm kesilme/taşma sorunlarının
        // kök nedeni, ikonun metinle aynı satırda yer için yarışmasıydı.
        ZStack(alignment: .topTrailing) {
            Image("WidgetTasbih")
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 40)
                .padding(.top, 14)
                .padding(.trailing, 14)

            VStack(alignment: .leading, spacing: 6) {
                Text(entry.labelToday.uppercased())
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(zikrGold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(entry.todayCount)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 2)
                Text("🔥 \(entry.streak)  ·  \(entry.labelTotal): \(entry.totalCount)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(zikrGold.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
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
