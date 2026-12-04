package com.imkjkn.mobile_jkn_lansia

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

data class NativeMedSchedule(
    val id: String,
    val namaObat: String,
    val dosis: String,
    val jadwalLabel: String,
    val hour: Int,
    val minute: Int,
    val sudahDiminum: Boolean,
)

object MedicationAlarmHelper {
    const val CHANNEL_ID = "jkn_lansia_med_alarm_v1"
    const val PREFS_NAME = "jkn_lansia_native_alarms"
    const val KEY_SCHEDULES = "scheduled_items_json"
    const val KEY_ENABLED = "alarms_enabled"
    const val KEY_PENDING_TAKEN = "pending_taken_ids"

    const val ACTION_ALARM_FIRE = "com.imkjkn.mobile_jkn_lansia.ACTION_MED_ALARM_FIRE"
    const val ACTION_MARK_TAKEN = "com.imkjkn.mobile_jkn_lansia.ACTION_MED_MARK_TAKEN"
    const val ACTION_SNOOZE_15M = "com.imkjkn.mobile_jkn_lansia.ACTION_MED_SNOOZE_15M"

    const val EXTRA_MED_ID = "med_id"
    const val EXTRA_MED_NAME = "med_name"
    const val EXTRA_MED_DOSE = "med_dose"
    const val EXTRA_MED_SCHEDULE = "med_schedule"
    const val EXTRA_HOUR = "hour"
    const val EXTRA_MINUTE = "minute"
    const val EXTRA_OPEN_TAB = "open_tab"

    var onMedicationTakenLive: ((String) -> Unit)? = null

    fun notificationIdFor(medId: String): Int {
        return (medId.hashCode() and 0x7FFFFFFF) % 800000 + 1000
    }

    fun hasNotificationPermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return NotificationManagerCompat.from(context).areNotificationsEnabled()
        }
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.POST_NOTIFICATIONS,
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun ensureNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return

        val alarmSound: Uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        val audioAttrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        val channel = NotificationChannel(
            CHANNEL_ID,
            "Alarm Pengingat Obat",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Pengingat jadwal minum obat harian untuk lansia"
            enableVibration(true)
            vibrationPattern = longArrayOf(0L, 400L, 250L, 400L, 250L, 600L)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            setSound(alarmSound, audioAttrs)
        }
        manager.createNotificationChannel(channel)
    }

    fun computeNextTriggerMillis(hour: Int, minute: Int, alreadyTaken: Boolean): Long {
        val now = System.currentTimeMillis()
        val cal = Calendar.getInstance().apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY, hour.coerceIn(0, 23))
            set(Calendar.MINUTE, minute.coerceIn(0, 59))
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (alreadyTaken || cal.timeInMillis <= now) {
            cal.add(Calendar.DAY_OF_YEAR, 1)
        }
        return cal.timeInMillis
    }

    fun syncAlarms(
        context: Context,
        items: List<NativeMedSchedule>,
        enabled: Boolean,
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val prevJson = prefs.getString(KEY_SCHEDULES, "[]") ?: "[]"
        val prevIds = parseIdsFromJson(prevJson)

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        if (alarmManager != null) {
            for (oldId in prevIds) {
                cancelAlarmForId(context, alarmManager, oldId)
            }
        }

        val jsonArr = JSONArray()
        for (item in items) {
            jsonArr.put(
                JSONObject().apply {
                    put("id", item.id)
                    put("namaObat", item.namaObat)
                    put("dosis", item.dosis)
                    put("jadwalLabel", item.jadwalLabel)
                    put("hour", item.hour)
                    put("minute", item.minute)
                    put("sudahDiminum", item.sudahDiminum)
                },
            )
        }

        prefs.edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putString(KEY_SCHEDULES, jsonArr.toString())
            .apply()

        if (!enabled || alarmManager == null) return

        for (item in items) {
            val triggerAt = computeNextTriggerMillis(item.hour, item.minute, item.sudahDiminum)
            scheduleAlarmAt(
                context = context,
                alarmManager = alarmManager,
                item = item,
                triggerAtMillis = triggerAt,
            )
        }
    }

    fun rescheduleFromPrefs(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean(KEY_ENABLED, true)
        if (!enabled) return
        val raw = prefs.getString(KEY_SCHEDULES, "[]") ?: "[]"
        val items = parseSchedulesFromJson(raw)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        for (item in items) {
            val triggerAt = computeNextTriggerMillis(item.hour, item.minute, item.sudahDiminum)
            scheduleAlarmAt(context, alarmManager, item, triggerAt)
        }
    }

    fun scheduleAlarmAt(
        context: Context,
        alarmManager: AlarmManager,
        item: NativeMedSchedule,
        triggerAtMillis: Long,
    ) {
        val intent = Intent(context, MedicationAlarmReceiver::class.java).apply {
            action = ACTION_ALARM_FIRE
            putExtra(EXTRA_MED_ID, item.id)
            putExtra(EXTRA_MED_NAME, item.namaObat)
            putExtra(EXTRA_MED_DOSE, item.dosis)
            putExtra(EXTRA_MED_SCHEDULE, item.jadwalLabel)
            putExtra(EXTRA_HOUR, item.hour)
            putExtra(EXTRA_MINUTE, item.minute)
        }
        val pi = PendingIntent.getBroadcast(
            context,
            notificationIdFor(item.id),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()
        try {
            if (canExact && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            } else {
                alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            }
        } catch (_: SecurityException) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            } else {
                alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            }
        }
    }

    fun showMedicationNotification(
        context: Context,
        item: NativeMedSchedule,
        isTest: Boolean = false,
    ) {
        ensureNotificationChannel(context)
        if (!hasNotificationPermission(context)) return

        val notifId = notificationIdFor(item.id)

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(EXTRA_OPEN_TAB, "obat")
        }
        val openPending = PendingIntent.getActivity(
            context,
            notifId + 1,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val takenIntent = Intent(context, MedicationAlarmReceiver::class.java).apply {
            action = ACTION_MARK_TAKEN
            putExtra(EXTRA_MED_ID, item.id)
            putExtra(EXTRA_MED_NAME, item.namaObat)
            putExtra(EXTRA_MED_DOSE, item.dosis)
            putExtra(EXTRA_MED_SCHEDULE, item.jadwalLabel)
            putExtra(EXTRA_HOUR, item.hour)
            putExtra(EXTRA_MINUTE, item.minute)
        }
        val takenPending = PendingIntent.getBroadcast(
            context,
            notifId + 2,
            takenIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val snoozeIntent = Intent(context, MedicationAlarmReceiver::class.java).apply {
            action = ACTION_SNOOZE_15M
            putExtra(EXTRA_MED_ID, item.id)
            putExtra(EXTRA_MED_NAME, item.namaObat)
            putExtra(EXTRA_MED_DOSE, item.dosis)
            putExtra(EXTRA_MED_SCHEDULE, item.jadwalLabel)
            putExtra(EXTRA_HOUR, item.hour)
            putExtra(EXTRA_MINUTE, item.minute)
        }
        val snoozePending = PendingIntent.getBroadcast(
            context,
            notifId + 3,
            snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val alarmSound: Uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)

        val prefix = if (isTest) "Contoh Alarm Obat" else "Waktunya Minum Obat"
        val title = "$prefix (${item.jadwalLabel})"
        val body = "${item.namaObat} — ${item.dosis}"

        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(
                NotificationCompat.BigTextStyle()
                    .bigText("$body\n\nKetuk 'Sudah Diminum' jika obat sudah diminum."),
            )
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setSound(alarmSound)
            .setVibrate(longArrayOf(0L, 400L, 250L, 400L, 250L, 600L))
            .setAutoCancel(true)
            .setContentIntent(openPending)
            .addAction(0, "Sudah Diminum", takenPending)
            .addAction(0, "Tunda 15 Menit", snoozePending)

        try {
            NotificationManagerCompat.from(context).notify(notifId, builder.build())
        } catch (_: SecurityException) {
            // Permission revoked concurrently; fail gracefully.
        }
    }

    fun recordPendingTakenId(context: Context, medId: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val existing = prefs.getStringSet(KEY_PENDING_TAKEN, emptySet())?.toMutableSet()
            ?: mutableSetOf()
        existing.add(medId)
        prefs.edit().putStringSet(KEY_PENDING_TAKEN, existing).apply()
    }

    fun consumePendingTakenIds(context: Context): List<String> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val existing = prefs.getStringSet(KEY_PENDING_TAKEN, emptySet())?.toList()
            ?: emptyList()
        if (existing.isNotEmpty()) {
            prefs.edit().remove(KEY_PENDING_TAKEN).apply()
        }
        return existing
    }

    private fun cancelAlarmForId(context: Context, alarmManager: AlarmManager, medId: String) {
        val intent = Intent(context, MedicationAlarmReceiver::class.java).apply {
            action = ACTION_ALARM_FIRE
        }
        val pi = PendingIntent.getBroadcast(
            context,
            notificationIdFor(medId),
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pi != null) {
            alarmManager.cancel(pi)
            pi.cancel()
        }
    }

    private fun parseIdsFromJson(raw: String): List<String> {
        return try {
            val arr = JSONArray(raw)
            List(arr.length()) { idx -> arr.getJSONObject(idx).optString("id", "") }
                .filter { it.isNotEmpty() }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun parseSchedulesFromJson(raw: String): List<NativeMedSchedule> {
        return try {
            val arr = JSONArray(raw)
            val result = mutableListOf<NativeMedSchedule>()
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                val id = obj.optString("id", "")
                if (id.isEmpty()) continue
                result.add(
                    NativeMedSchedule(
                        id = id,
                        namaObat = obj.optString("namaObat", "Obat Harian"),
                        dosis = obj.optString("dosis", "1 tablet"),
                        jadwalLabel = obj.optString("jadwalLabel", "Pagi"),
                        hour = obj.optInt("hour", 7),
                        minute = obj.optInt("minute", 0),
                        sudahDiminum = obj.optBoolean("sudahDiminum", false),
                    ),
                )
            }
            result
        } catch (_: Exception) {
            emptyList()
        }
    }
}
