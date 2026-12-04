package com.fincouple.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

/**
 * Widget nativo Home Screen di FinCouple: mostra Safe-to-Spend di oggi/mese,
 * stato del pareggio di coppia e saldo cointestato, con apertura diretta
 * dell'inserimento rapido spesa tramite deep link `fincouple://quick-add`.
 */
class FinCoupleWidgetProvider : AppWidgetProvider() {

  override fun onUpdate(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetIds: IntArray,
  ) {
    for (id in appWidgetIds) {
      updateWidget(context, appWidgetManager, id)
    }
  }

  companion object {
    const val PREFS_NAME = "fincouple_widget_prefs"
    const val KEY_HAS_DATA = "has_data"
    const val KEY_SAFE_TODAY = "safeTodayText"
    const val KEY_SAFE_MONTH = "safeMonthText"
    const val KEY_SAFE_RATIO = "safeRatio"
    const val KEY_COUPLE_LABEL = "coupleStatusLabel"
    const val KEY_COUPLE_AMOUNT = "coupleStatusAmount"
    const val KEY_JOINT_LABEL = "jointLabel"
    const val KEY_JOINT_AMOUNT = "jointAmount"
    const val KEY_TITLE_TODAY = "titleToday"
    const val KEY_TITLE_MONTH = "titleMonth"
    const val KEY_QUICK_ADD_LABEL = "quickAddLabel"

    fun refreshAll(context: Context) {
      val manager = AppWidgetManager.getInstance(context)
      val ids = manager.getAppWidgetIds(
        ComponentName(context, FinCoupleWidgetProvider::class.java),
      )
      for (id in ids) {
        updateWidget(context, manager, id)
      }
    }

    private fun updateWidget(
      context: Context,
      manager: AppWidgetManager,
      appWidgetId: Int,
    ) {
      val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      val views = RemoteViews(context.packageName, R.layout.fincouple_widget)

      if (prefs.getBoolean(KEY_HAS_DATA, false)) {
        val ratio = prefs.getFloat(KEY_SAFE_RATIO, 1f).coerceIn(0f, 1f)
        views.setTextViewText(
          R.id.widget_today_label,
          prefs.getString(KEY_TITLE_TODAY, context.getString(R.string.widget_placeholder_today)),
        )
        views.setTextViewText(
          R.id.widget_today_amount,
          prefs.getString(KEY_SAFE_TODAY, "—"),
        )
        views.setTextViewText(
          R.id.widget_month_label,
          prefs.getString(KEY_TITLE_MONTH, context.getString(R.string.widget_placeholder_month)),
        )
        views.setTextViewText(
          R.id.widget_month_amount,
          prefs.getString(KEY_SAFE_MONTH, "—"),
        )
        views.setProgressBar(R.id.widget_progress, 100, (ratio * 100).toInt(), false)
        views.setTextViewText(
          R.id.widget_couple_label,
          prefs.getString(KEY_COUPLE_LABEL, ""),
        )
        views.setTextViewText(
          R.id.widget_couple_amount,
          prefs.getString(KEY_COUPLE_AMOUNT, ""),
        )
        views.setTextViewText(
          R.id.widget_joint_label,
          prefs.getString(KEY_JOINT_LABEL, ""),
        )
        views.setTextViewText(
          R.id.widget_joint_amount,
          prefs.getString(KEY_JOINT_AMOUNT, ""),
        )
        val quickLabel = prefs.getString(
          KEY_QUICK_ADD_LABEL,
          context.getString(R.string.widget_placeholder_quick_add),
        )
        views.setTextViewText(R.id.widget_quick_add, "+ $quickLabel")
      } else {
        views.setTextViewText(
          R.id.widget_today_label,
          context.getString(R.string.widget_placeholder_today),
        )
        views.setTextViewText(R.id.widget_today_amount, "—")
        views.setTextViewText(
          R.id.widget_month_label,
          context.getString(R.string.widget_placeholder_month),
        )
        views.setTextViewText(R.id.widget_month_amount, "—")
        views.setProgressBar(R.id.widget_progress, 100, 100, false)
        views.setTextViewText(
          R.id.widget_couple_label,
          context.getString(R.string.widget_placeholder_couple),
        )
        views.setTextViewText(R.id.widget_couple_amount, "")
        views.setTextViewText(R.id.widget_joint_label, "")
        views.setTextViewText(R.id.widget_joint_amount, "")
        views.setTextViewText(
          R.id.widget_quick_add,
          context.getString(R.string.widget_placeholder_quick_add),
        )
      }

      // Tap generale: apre la Home di FinCouple.
      val homeIntent = Intent(context, MainActivity::class.java).apply {
        action = Intent.ACTION_VIEW
        data = Uri.parse("fincouple://home")
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
      }
      val homePending = PendingIntent.getActivity(
        context,
        101,
        homeIntent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )
      views.setOnClickPendingIntent(R.id.widget_root, homePending)

      // Tap sul pill "+ Spesa": apre direttamente l'inserimento rapido.
      val quickIntent = Intent(context, MainActivity::class.java).apply {
        action = Intent.ACTION_VIEW
        data = Uri.parse("fincouple://quick-add")
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
      }
      val quickPending = PendingIntent.getActivity(
        context,
        102,
        quickIntent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )
      views.setOnClickPendingIntent(R.id.widget_quick_add, quickPending)

      manager.updateAppWidget(appWidgetId, views)
    }
  }
}
