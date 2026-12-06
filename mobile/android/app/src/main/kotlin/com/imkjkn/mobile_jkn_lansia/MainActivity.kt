package com.imkjkn.mobile_jkn_lansia

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "com.imkjkn.mobile_jkn_lansia/medication_alarm"
    private val soundChannelName = "com.imkjkn.mobile_jkn_lansia/elder_sound"
    private var alarmChannel: MethodChannel? = null
    private var soundChannel: MethodChannel? = null
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingLaunchTab: String? = null

    companion object {
        private const val REQ_POST_NOTIFICATIONS = 4012
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureLaunchTab(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureLaunchTab(intent)
        val tab = pendingLaunchTab
        if (tab == "obat") {
            pendingLaunchTab = null
            alarmChannel?.invokeMethod("onOpenMedicationTab", null)
        }
    }

    private fun captureLaunchTab(intent: Intent?) {
        val tab = intent?.getStringExtra(MedicationAlarmHelper.EXTRA_OPEN_TAB)
        if (!tab.isNullOrEmpty()) {
            pendingLaunchTab = tab
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MedicationAlarmHelper.ensureNotificationChannel(applicationContext)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        alarmChannel = channel

        val elderSoundChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, soundChannelName)
        soundChannel = elderSoundChannel
        elderSoundChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "playCue" -> {
                    val kind = call.argument<String>("kind") ?: "tap"
                    val strength = call.argument<String>("strength") ?: "lembut"
                    val playSound = call.argument<Boolean>("playSound") ?: true
                    if (playSound) {
                        ElderSoundPlayer.playCue(kind)
                    }
                    ElderSoundPlayer.vibrate(applicationContext, kind, strength)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MedicationAlarmHelper.onMedicationTakenLive = { medId ->
            runOnUiThread {
                alarmChannel?.invokeMethod("onMedicationMarkedTaken", medId)
            }
        }

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "hasNotificationPermission" -> {
                    result.success(MedicationAlarmHelper.hasNotificationPermission(applicationContext))
                }

                "requestNotificationPermission" -> {
                    if (MedicationAlarmHelper.hasNotificationPermission(applicationContext)) {
                        result.success(true)
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        pendingPermissionResult?.success(false)
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            REQ_POST_NOTIFICATIONS,
                        )
                    } else {
                        result.success(false)
                    }
                }

                "syncMedicationAlarms" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    val rawItems = call.argument<List<Map<String, Any?>>>("items") ?: emptyList()
                    val parsed = rawItems.mapNotNull { map ->
                        val id = map["id"] as? String ?: return@mapNotNull null
                        NativeMedSchedule(
                            id = id,
                            namaObat = map["namaObat"] as? String ?: "Obat Harian",
                            dosis = map["dosis"] as? String ?: "Sesuai aturan pakai",
                            jadwalLabel = map["jadwalLabel"] as? String ?: "Pagi",
                            hour = (map["hour"] as? Number)?.toInt() ?: 7,
                            minute = (map["minute"] as? Number)?.toInt() ?: 0,
                            sudahDiminum = map["sudahDiminum"] as? Boolean ?: false,
                        )
                    }
                    MedicationAlarmHelper.syncAlarms(applicationContext, parsed, enabled)
                    result.success(true)
                }

                "triggerTestAlarm" -> {
                    val item = NativeMedSchedule(
                        id = call.argument<String>("id") ?: "test-med-alarm",
                        namaObat = call.argument<String>("namaObat") ?: "Amlodipine (Tekanan Darah)",
                        dosis = call.argument<String>("dosis") ?: "1 Tablet (5 mg) sesudah makan",
                        jadwalLabel = call.argument<String>("jadwalLabel") ?: "Pagi",
                        hour = call.argument<Int>("hour") ?: 7,
                        minute = call.argument<Int>("minute") ?: 0,
                        sudahDiminum = false,
                    )
                    MedicationAlarmHelper.showMedicationNotification(
                        context = applicationContext,
                        item = item,
                        isTest = true,
                    )
                    result.success(MedicationAlarmHelper.hasNotificationPermission(applicationContext))
                }

                "consumePendingTakenIds" -> {
                    result.success(MedicationAlarmHelper.consumePendingTakenIds(applicationContext))
                }

                "consumeLaunchTarget" -> {
                    val target = pendingLaunchTab
                    pendingLaunchTab = null
                    result.success(target)
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_POST_NOTIFICATIONS) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }

    override fun onDestroy() {
        MedicationAlarmHelper.onMedicationTakenLive = null
        alarmChannel?.setMethodCallHandler(null)
        alarmChannel = null
        soundChannel?.setMethodCallHandler(null)
        soundChannel = null
        super.onDestroy()
    }
}
