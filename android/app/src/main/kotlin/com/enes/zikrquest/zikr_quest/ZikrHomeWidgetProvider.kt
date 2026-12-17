package com.enes.zikrquest.zikr_quest

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Ana ekran widget'ı: bugünkü toplam zikir sayısını ve güncel seriyi
 * gösterir. Veri, Flutter tarafından (bkz. lib/data/dhikr_repository.dart,
 * _syncAndroidWidget) her sayım/düzeltmede HomeWidget.saveWidgetData ile
 * SharedPreferences'a yazılıyor; bu sınıf sadece onu okuyup çiziyor.
 *
 * Widget'a dokunulunca uygulama "zikrquest://widget" URI'siyle açılır;
 * Flutter tarafı (lib/app.dart) bunu HomeWidget.initiallyLaunchedFromHomeWidget
 * / HomeWidget.widgetClicked ile yakalayıp en son sayılan zikrin sayaç
 * ekranına yönlendiriyor.
 *
 * Değerler her ihtimale karşı String olarak kaydedilip okunuyor (home_widget
 * paketinin resmi örnekleri de saveWidgetData<String> kullanıyor) — bu,
 * platform kanalının sayı tipini native tarafta nasıl kodladığına dair bir
 * varsayıma gerek bırakmıyor.
 */
class ZikrHomeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val todayCount = widgetData.getString("today_count", "0") ?: "0"
        val totalCount = widgetData.getString("total_count", "0") ?: "0"
        val streak = widgetData.getString("current_streak", "0") ?: "0"
        // Uygulamanın o anki dil tercihine göre Flutter tarafından (bkz.
        // dhikr_repository.dart _syncHomeWidget) hazır-çevrilmiş gönderilen
        // etiketler; burada sabit Türkçe metin yok, sadece varsayılan
        // (etiketler henüz hiç gönderilmemişse, ör. çok eski bir widget
        // verisi) olarak Türkçesi kullanılıyor.
        val labelToday = widgetData.getString("label_today", "BUGÜN") ?: "BUGÜN"
        val labelTotal = widgetData.getString("label_total", "Toplam") ?: "Toplam"

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.zikr_home_widget).apply {
                setTextViewText(R.id.widget_today_label, labelToday)
                setTextViewText(R.id.widget_today_count, todayCount)
                setTextViewText(R.id.widget_streak, "🔥 $streak")
                setTextViewText(R.id.widget_total_count, "$labelTotal: $totalCount")

                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("zikrquest://widget"),
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
