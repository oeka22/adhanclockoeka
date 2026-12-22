package com.oeka.adhanclock

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import java.time.Instant
import java.time.ZoneId

/** Empfängt die geplanten Alarme. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val prayer = intent.getIntExtra(AlarmScheduler.EXTRA_PRAYER, -1)
        val time = intent.getLongExtra(AlarmScheduler.EXTRA_TIME, 0L)
        val now = System.currentTimeMillis()

        when (intent.action) {
            AlarmScheduler.ACTION_ADHAN -> {
                // Nur abspielen, wenn der Alarm nicht stark verspätet ist (z. B. nach langem Tiefschlaf).
                if (prayer >= 0 && now - time < 10 * 60_000L) {
                    AdhanService.start(context, prayer, fromAlarm = true)
                }
            }
            AlarmScheduler.ACTION_REMINDER -> {
                if (prayer >= 0) Notifications.showReminder(context, prayer)
            }
            AlarmScheduler.ACTION_SAHUR, AlarmScheduler.ACTION_TARAWIH, AlarmScheduler.ACTION_IFTAR -> {
                onRamadanAlarm(context, intent, time, now)
                // Den Gebetsruf dabei nicht weiterschieben: ganz normal ab jetzt planen.
                AlarmScheduler.reschedule(context)
                return
            }
        }
        // Nächsten Alarm planen – strikt nach dem gerade ausgelösten Zeitpunkt.
        val after = Instant.ofEpochMilli(maxOf(now, time) + 1000).atZone(ZoneId.systemDefault())
        AlarmScheduler.reschedule(context, after)
    }

    private fun onRamadanAlarm(context: Context, intent: Intent, time: Long, now: Long) {
        val action = intent.action ?: return
        val prefs = Prefs(context)
        val snoozed = intent.getBooleanExtra(AlarmScheduler.EXTRA_SNOOZED, false)
        if (!snoozed) prefs.setLastFired(action, time)
        if (now - time > 10 * 60_000L) return // stark verspätet (z. B. Gerät war aus)
        when (action) {
            AlarmScheduler.ACTION_SAHUR -> {
                val imsak = if (snoozed) intent.getLongExtra(SahurService.EXTRA_IMSAK, 0L)
                else time + prefs.sahurMinutes * 60_000L
                if (now < imsak) SahurService.ring(context, imsak, fromAlarm = true)
            }
            AlarmScheduler.ACTION_TARAWIH -> {
                Notifications.showTarawih(context)
                if (prefs.tarawihSound) SahurService.tarawihTone(context)
            }
            AlarmScheduler.ACTION_IFTAR -> Notifications.showIftar(context)
        }
    }
}

/** Plant nach Neustart, Update, Zeit-/Zeitzonenänderung neu. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        AlarmScheduler.reschedule(context)
    }
}
