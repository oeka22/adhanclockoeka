package com.oeka.adhanclock

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import java.time.ZoneId
import java.time.ZonedDateTime

/** Plant jeweils den nächsten Gebetsruf und (optional) die nächste Vorab-Erinnerung. */
object AlarmScheduler {
    const val ACTION_ADHAN = "com.oeka.adhanclock.action.ADHAN"
    const val ACTION_REMINDER = "com.oeka.adhanclock.action.REMINDER"
    const val EXTRA_PRAYER = "prayer"
    const val EXTRA_TIME = "time"

    private const val RC_ADHAN = 101
    private const val RC_REMINDER = 102

    // Ramadan-Modus: Sahur-Wecker (auch nach dem Schlummern), Tarawih-Hinweis, Iftar ohne Gebetsruf
    const val ACTION_SAHUR = "com.oeka.adhanclock.action.SAHUR"
    const val ACTION_TARAWIH = "com.oeka.adhanclock.action.TARAWIH"
    const val ACTION_IFTAR = "com.oeka.adhanclock.action.IFTAR"
    const val EXTRA_SNOOZED = "snoozed"
    private const val RC_SAHUR = 103
    private const val RC_TARAWIH = 104
    private const val RC_IFTAR = 105
    private const val RC_SNOOZE = 106
    /** So weit zurück wird ein fälliger, noch nicht ausgelöster Ramadan-Alarm nachgeholt. */
    private const val GRACE_MS = 20_000L

    fun canScheduleExact(ctx: Context): Boolean {
        if (Build.VERSION.SDK_INT < 31) return true
        val am = ctx.getSystemService(AlarmManager::class.java)
        return am.canScheduleExactAlarms()
    }

    /**
     * Plant neu. [after] = Zeitpunkt, nach dem gesucht wird (Standard: jetzt).
     * Gibt das nächste geplante Adhan-Ereignis zurück (oder null).
     */
    fun reschedule(ctx: Context, after: ZonedDateTime = ZonedDateTime.now(ZoneId.systemDefault())): PrayerEvent? {
        val prefs = Prefs(ctx)
        val am = ctx.getSystemService(AlarmManager::class.java)
        val events = Schedule.events(prefs, after, 3)

        val nextAdhan = events.firstOrNull { it.time.isAfter(after) && prefs.adhanEnabled(it.prayer) }
        val adhanPi = pending(ctx, ACTION_ADHAN, RC_ADHAN, nextAdhan)
        if (nextAdhan != null) set(am, ctx, nextAdhan.time.toInstant().toEpochMilli(), adhanPi)
        else am.cancel(adhanPi)

        val minutes = prefs.reminderMinutes
        val nextReminder = if (minutes > 0) events.firstOrNull {
            prefs.adhanEnabled(it.prayer) && it.time.minusMinutes(minutes.toLong()).isAfter(after)
        } else null
        val remPi = pending(ctx, ACTION_REMINDER, RC_REMINDER, nextReminder)
        if (nextReminder != null) {
            set(am, ctx, nextReminder.time.minusMinutes(minutes.toLong()).toInstant().toEpochMilli(), remPi)
        } else am.cancel(remPi)

        scheduleRamadan(ctx, prefs, am)
        return nextAdhan
    }

    /**
     * Ramadan-Alarme planen. Gesucht wird unabhängig vom Gebetsruf ab „jetzt“: Fällt ein anderer Alarm auf
     * dieselbe Minute (z. B. die Vorab-Erinnerung), geht der Sahur-Wecker dadurch nicht verloren;
     * der zuletzt ausgelöste Zeitpunkt verhindert doppeltes Klingeln.
     */
    private fun scheduleRamadan(ctx: Context, prefs: Prefs, am: AlarmManager) {
        val zone = ZoneId.systemDefault()
        fun plan(action: String, rc: Int, next: (ZonedDateTime) -> ZonedDateTime?) {
            val now = System.currentTimeMillis()
            // liegt der letzte Zeitpunkt in der Zukunft, wurde die Uhr zurückgestellt: dann nicht beachten
            val from = maxOf(now - GRACE_MS, prefs.lastFired(action).takeIf { it <= now + GRACE_MS } ?: 0L)
            val at = next(java.time.Instant.ofEpochMilli(from).atZone(zone))?.toInstant()?.toEpochMilli()
            val i = Intent(ctx, AlarmReceiver::class.java).setAction(action)
            if (at != null) i.putExtra(EXTRA_TIME, at)
            val pi = PendingIntent.getBroadcast(ctx, rc, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            if (at != null) set(am, ctx, at, pi) else am.cancel(pi)
        }
        plan(ACTION_SAHUR, RC_SAHUR) { Ramadan.nextSahur(prefs, it) }
        plan(ACTION_TARAWIH, RC_TARAWIH) { Ramadan.nextTarawih(prefs, it) }
        plan(ACTION_IFTAR, RC_IFTAR) { Ramadan.nextIftar(prefs, it) }
    }

    /** Sahur-Wecker nach dem Schlummern erneut klingeln lassen. */
    fun scheduleSnooze(ctx: Context, at: Long, imsak: Long) {
        val i = Intent(ctx, AlarmReceiver::class.java).setAction(ACTION_SAHUR)
            .putExtra(EXTRA_TIME, at).putExtra(EXTRA_SNOOZED, true).putExtra(SahurService.EXTRA_IMSAK, imsak)
        val pi = PendingIntent.getBroadcast(ctx, RC_SNOOZE, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        set(ctx.getSystemService(AlarmManager::class.java), ctx, at, pi)
    }

    private fun pending(ctx: Context, action: String, rc: Int, ev: PrayerEvent?): PendingIntent {
        val i = Intent(ctx, AlarmReceiver::class.java).setAction(action)
        if (ev != null) {
            i.putExtra(EXTRA_PRAYER, ev.prayer)
            i.putExtra(EXTRA_TIME, ev.time.toInstant().toEpochMilli())
        }
        return PendingIntent.getBroadcast(
            ctx, rc, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun set(am: AlarmManager, ctx: Context, at: Long, pi: PendingIntent) {
        try {
            if (canScheduleExact(ctx)) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            }
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
        }
    }
}
