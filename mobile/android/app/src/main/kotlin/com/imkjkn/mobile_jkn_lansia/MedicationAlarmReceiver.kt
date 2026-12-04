package com.imkjkn.mobile_jkn_lansia

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationManagerCompat

class MedicationAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val medId = intent.getStringExtra(MedicationAlarmHelper.EXTRA_MED_ID) ?: return
        val medName = intent.getStringExtra(MedicationAlarmHelper.EXTRA_MED_NAME) ?: "Obat Harian"
        val medDose = intent.getStringExtra(MedicationAlarmHelper.EXTRA_MED_DOSE) ?: "Sesuai anjuran dokter"
        val jadwalLabel = intent.getStringExtra(MedicationAlarmHelper.EXTRA_MED_SCHEDULE) ?: "Pagi"
        val hour = intent.getIntExtra(MedicationAlarmHelper.EXTRA_HOUR, 7)
        val minute = intent.getIntExtra(MedicationAlarmHelper.EXTRA_MINUTE, 0)

        val item = NativeMedSchedule(
            id = medId,
            namaObat = medName,
            dosis = medDose,
            jadwalLabel = jadwalLabel,
            hour = hour,
            minute = minute,
            sudahDiminum = false,
        )

        when (action) {
            MedicationAlarmHelper.ACTION_ALARM_FIRE -> {
                MedicationAlarmHelper.showMedicationNotification(context, item)
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                if (alarmManager != null) {
                    val nextDay = MedicationAlarmHelper.computeNextTriggerMillis(
                        hour = hour,
                        minute = minute,
                        alreadyTaken = true,
                    )
                    MedicationAlarmHelper.scheduleAlarmAt(context, alarmManager, item, nextDay)
                }
            }

            MedicationAlarmHelper.ACTION_MARK_TAKEN -> {
                NotificationManagerCompat.from(context)
                    .cancel(MedicationAlarmHelper.notificationIdFor(medId))
                val liveCallback = MedicationAlarmHelper.onMedicationTakenLive
                if (liveCallback != null) {
                    liveCallback.invoke(medId)
                } else {
                    MedicationAlarmHelper.recordPendingTakenId(context, medId)
                }
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                if (alarmManager != null) {
                    val tomorrowMillis = MedicationAlarmHelper.computeNextTriggerMillis(
                        hour = hour,
                        minute = minute,
                        alreadyTaken = true,
                    )
                    MedicationAlarmHelper.scheduleAlarmAt(context, alarmManager, item, tomorrowMillis)
                }
            }

            MedicationAlarmHelper.ACTION_SNOOZE_15M -> {
                NotificationManagerCompat.from(context)
                    .cancel(MedicationAlarmHelper.notificationIdFor(medId))
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                if (alarmManager != null) {
                    val snoozeAt = System.currentTimeMillis() + 15L * 60L * 1000L
                    MedicationAlarmHelper.scheduleAlarmAt(context, alarmManager, item, snoozeAt)
                }
            }
        }
    }
}
