package com.fincouple.app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity è richiesta da local_auth (BiometricPrompt) e
// supporta ActivityResultContracts per il picker SAF degli estratti conto.
class MainActivity : FlutterFragmentActivity() {
  private var widgetChannel: MethodChannel? = null
  private var pendingWidgetAction: String? = null
  private var pendingFileResult: MethodChannel.Result? = null

  private val openStatementLauncher = registerForActivityResult(
    ActivityResultContracts.OpenDocument(),
  ) { uri: Uri? ->
    val result = pendingFileResult
    pendingFileResult = null
    if (result == null) return@registerForActivityResult
    if (uri == null) {
      result.success(null)
      return@registerForActivityResult
    }
    try {
      val name = queryFileName(uri) ?: "statement.csv"
      val bytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
      if (bytes == null || bytes.isEmpty()) {
        result.success(null)
      } else {
        result.success(mapOf("name" to name, "bytes" to bytes))
      }
    } catch (e: Exception) {
      result.error("FILE_READ_ERROR", e.message, null)
    }
  }

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    captureWidgetIntent(intent)
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
    captureWidgetIntent(intent)
  }

  private fun captureWidgetIntent(intent: Intent?) {
    val uri = intent?.data ?: return
    if (uri.scheme == "fincouple" && uri.host == "quick-add") {
      if (widgetChannel != null) {
        widgetChannel?.invokeMethod("onWidgetAction", "quick_add")
      } else {
        pendingWidgetAction = "quick_add"
      }
    }
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    val messenger = flutterEngine.dartExecutor.binaryMessenger

    // 1. Protezione schermata app switcher (FLAG_SECURE).
    MethodChannel(messenger, "com.fincouple.app/privacy")
      .setMethodCallHandler { call, result ->
        if (call.method == "setEnabled") {
          val enabled = call.arguments as? Boolean ?: false
          runOnUiThread {
            if (enabled) {
              window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
              window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
              setRecentsScreenshotEnabled(!enabled)
            }
            result.success(null)
          }
        } else {
          result.notImplemented()
        }
      }

    // 2. Ponte verso il widget nativo Home Screen (AppWidget).
    val wChannel = MethodChannel(messenger, "com.fincouple.app/widget")
    widgetChannel = wChannel
    wChannel.setMethodCallHandler { call, result ->
      val prefs = getSharedPreferences(FinCoupleWidgetProvider.PREFS_NAME, MODE_PRIVATE)
      when (call.method) {
        "updateSnapshot" -> {
          @Suppress("UNCHECKED_CAST")
          val data = call.arguments as? Map<String, Any?>
          if (data == null) {
            result.error("INVALID_ARGS", "Snapshot map required", null)
            return@setMethodCallHandler
          }
          val ratio = (data["safeRatio"] as? Number)?.toFloat() ?: 1f
          prefs.edit()
            .putBoolean(FinCoupleWidgetProvider.KEY_HAS_DATA, true)
            .putString(FinCoupleWidgetProvider.KEY_SAFE_TODAY, data["safeTodayText"] as? String ?: "—")
            .putString(FinCoupleWidgetProvider.KEY_SAFE_MONTH, data["safeMonthText"] as? String ?: "—")
            .putFloat(FinCoupleWidgetProvider.KEY_SAFE_RATIO, ratio)
            .putString(FinCoupleWidgetProvider.KEY_COUPLE_LABEL, data["coupleStatusLabel"] as? String ?: "")
            .putString(FinCoupleWidgetProvider.KEY_COUPLE_AMOUNT, data["coupleStatusAmount"] as? String ?: "")
            .putString(FinCoupleWidgetProvider.KEY_JOINT_LABEL, data["jointLabel"] as? String ?: "")
            .putString(FinCoupleWidgetProvider.KEY_JOINT_AMOUNT, data["jointAmount"] as? String ?: "")
            .putString(FinCoupleWidgetProvider.KEY_TITLE_TODAY, data["titleToday"] as? String ?: "")
            .putString(FinCoupleWidgetProvider.KEY_TITLE_MONTH, data["titleMonth"] as? String ?: "")
            .putString(FinCoupleWidgetProvider.KEY_QUICK_ADD_LABEL, data["quickAddLabel"] as? String ?: "")
            .apply()
          FinCoupleWidgetProvider.refreshAll(this)
          result.success(null)
        }
        "clearSnapshot" -> {
          prefs.edit().clear().apply()
          FinCoupleWidgetProvider.refreshAll(this)
          result.success(null)
        }
        "consumeInitialAction" -> {
          val action = pendingWidgetAction
          pendingWidgetAction = null
          result.success(action)
        }
        else -> result.notImplemented()
      }
    }

    // 3. Picker SAF nativo per file CSV / Excel (.xlsx) senza permessi storage.
    MethodChannel(messenger, "com.fincouple.app/file_picker")
      .setMethodCallHandler { call, result ->
        if (call.method == "pickStatementFile") {
          if (pendingFileResult != null) {
            result.error("ALREADY_ACTIVE", "File picker already open", null)
            return@setMethodCallHandler
          }
          pendingFileResult = result
          openStatementLauncher.launch(
            arrayOf(
              "text/csv",
              "text/comma-separated-values",
              "text/plain",
              "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
              "application/vnd.ms-excel",
              "application/octet-stream",
              "*/*",
            ),
          )
        } else {
          result.notImplemented()
        }
      }
  }

  private fun queryFileName(uri: Uri): String? {
    contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
      ?.use { cursor ->
        if (cursor.moveToFirst()) {
          val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
          if (idx >= 0) return cursor.getString(idx)
        }
      }
    return uri.lastPathSegment
  }
}
