package com.oeka.adhanclock

import java.time.LocalDate
import java.time.ZonedDateTime
import java.time.chrono.HijrahDate
import java.time.temporal.ChronoField

/**
 * Ramadan-Modus: erkennt Ramadan und Eid am Hijri-Kalender, berechnet Imsak/Iftar,
 * den laufenden Countdown, die Nächte des letzten Drittels und die nächsten Weckzeiten.
 * Enthält nur Logik und Inhalte – keine Oberfläche.
 */
object Ramadan {
    const val AUTO = 0
    const val ON = 1
    const val OFF = 2

    private const val TARAWIH_MINUTES = 90L
    private const val SEARCH_DAYS = 400

    /** Hijri-Datum nach Korrektur und Verschiebung des Ramadan-Beginns. */
    class Hijri(val year: Int, val month: Int, val day: Int, val length: Int)

    /** Laufender Countdown: bis Iftar oder bis zum Ende des Sahur (Imsak). */
    class Target(val iftar: Boolean, val from: ZonedDateTime, val to: ZonedDateTime)

    /** Hinweis im Impuls-Bereich (Tarawih, letzte zehn Nächte, Eid). */
    class Special(val head: T, val headArg: Int?, val item: DailyItem, val hideDay: Long?, val key: String) {
        fun title(l: Lang) = if (headArg == null) head[l] else head[l].format(headArg)
    }

    /** Schmuck auf der Startseite. */
    data class Decor(val moon: Boolean, val lanterns: Boolean, val stars: Boolean) {
        val any get() = moon || lanterns || stars
    }

    // ---------------------------------------------------------------- Kalender

    fun hijri(prefs: Prefs, date: LocalDate): Hijri? = try {
        val base = HijrahDate.from(date.plusDays(prefs.hijriOffset.toLong()))
        val y = base.get(ChronoField.YEAR_OF_ERA)
        // Die Verschiebung gilt nur rund um den Ramadan (Scha'ban bis Schawwal) des jeweiligen Jahres.
        val shift = if (base.get(ChronoField.MONTH_OF_YEAR) in 8..10) prefs.ramadanShift(y) else 0
        val h = if (shift == 0) base else HijrahDate.from(date.plusDays((prefs.hijriOffset - shift).toLong()))
        Hijri(h.get(ChronoField.YEAR_OF_ERA), h.get(ChronoField.MONTH_OF_YEAR), h.get(ChronoField.DAY_OF_MONTH), h.lengthOfMonth())
    } catch (_: Exception) {
        null
    }

    /** Korrektur für die Hijri-Anzeige der Startseite an diesem Tag (inkl. Verschiebung des Ramadan-Beginns). */
    fun displayOffset(prefs: Prefs, date: LocalDate): Int = try {
        val base = HijrahDate.from(date.plusDays(prefs.hijriOffset.toLong()))
        if (base.get(ChronoField.MONTH_OF_YEAR) in 8..10) prefs.hijriOffset - prefs.ramadanShift(base.get(ChronoField.YEAR_OF_ERA))
        else prefs.hijriOffset
    } catch (_: Exception) {
        prefs.hijriOffset
    }

    /** Hijri-Jahr, für das die Verschiebung eingestellt wird: das des laufenden bzw. nächsten Ramadan. */
    fun shiftYear(prefs: Prefs, today: LocalDate): Int {
        val h = try { HijrahDate.from(today.plusDays(prefs.hijriOffset.toLong())) } catch (_: Exception) { return 0 }
        val y = h.get(ChronoField.YEAR_OF_ERA)
        return if (h.get(ChronoField.MONTH_OF_YEAR) <= 10) y else y + 1
    }

    /** Ist an diesem Tag wirklich Ramadan (laut Kalender)? Dann das Hijri-Datum, sonst null. */
    fun day(prefs: Prefs, date: LocalDate): Hijri? = hijri(prefs, date)?.takeIf { it.month == 9 }

    /** Festtag des Eid al-Fitr (1, 2, 3 …) oder null. */
    fun eidDay(prefs: Prefs, date: LocalDate): Int? =
        if (prefs.ramadanMode == OFF || !prefs.eidOn) null
        else hijri(prefs, date)?.takeIf { it.month == 10 && it.day <= prefs.eidDays }?.day

    /** Wird an diesem Tag gefastet (Ramadan-Modus aktiv)? */
    fun active(prefs: Prefs, date: LocalDate): Boolean = when (prefs.ramadanMode) {
        OFF -> false
        ON -> hijri(prefs, date)?.let { !(it.month == 10 && it.day == 1) } ?: true
        else -> day(prefs, date) != null
    }

    /** Beginn des nächsten Ramadan nach [today] oder null. */
    fun nextStart(prefs: Prefs, today: LocalDate): LocalDate? {
        for (d in 1..SEARCH_DAYS) {
            val date = today.plusDays(d.toLong())
            if (day(prefs, date)?.day == 1) return date
        }
        return null
    }

    // ---------------------------------------------------------------- Zeiten

    private fun times(prefs: Prefs, date: LocalDate, now: ZonedDateTime) = prefs.timesFor(date, now.zone)

    fun imsak(prefs: Prefs, date: LocalDate, now: ZonedDateTime): ZonedDateTime =
        times(prefs, date, now)[P.FAJR].minusMinutes(prefs.imsakMinutes.toLong())

    /** Der jetzt laufende Countdown oder null (kein Ramadan). */
    fun target(prefs: Prefs, now: ZonedDateTime): Target? {
        if (prefs.ramadanMode == OFF) return null
        val today = now.toLocalDate()
        val t = times(prefs, today, now)
        val imsak = imsak(prefs, today, now)
        val maghrib = t[P.MAGHRIB]
        return when {
            now.isBefore(imsak) ->
                if (active(prefs, today)) Target(false, times(prefs, today.minusDays(1), now)[P.MAGHRIB], imsak) else null
            now.isBefore(maghrib) ->
                if (active(prefs, today)) Target(true, imsak, maghrib) else null
            else -> {
                val tomorrow = today.plusDays(1)
                if (active(prefs, tomorrow)) Target(false, maghrib, imsak(prefs, tomorrow, now)) else null
            }
        }
    }

    /** true, solange Ramadan-Anzeigen (Schmuck, Restzeit) gelten: Fastentag, Nacht davor oder Eid. */
    fun season(prefs: Prefs, now: ZonedDateTime): Boolean {
        if (prefs.ramadanMode == OFF) return false
        val today = now.toLocalDate()
        return active(prefs, today) || eidDay(prefs, today) != null || target(prefs, now) != null
    }

    /** Kopfzeile: hervorgehobener Teil und Rest; null = keine Zeile. */
    fun header(prefs: Prefs, now: ZonedDateTime, l: Lang): Pair<String, String>? {
        if (!prefs.ramadanHeader || prefs.ramadanMode == OFF) return null
        val today = now.toLocalDate()
        val f = java.time.format.DateTimeFormatter.ofPattern("HH:mm")
        eidDay(prefs, today)?.let { n ->
            val h = hijri(prefs, today)!!
            return S.eidMubarak[l] to "  ·  " + S.eidDayN[l].format(n) + "  ·  " + S.hijriShort(h.day, h.month, h.year, l)
        }
        val tomorrow = today.plusDays(1)
        val night = !now.isBefore(times(prefs, today, now)[P.MAGHRIB])
        fun timesOf(d: LocalDate) = "  ·  " + S.imsak[l] + " " + imsak(prefs, d, now).format(f) + "  ·  " + S.iftar[l] + " " + times(prefs, d, now)[P.MAGHRIB].format(f)
        if (active(prefs, today)) {
            val h = day(prefs, today)
            val head = S.ramadan[l] + (if (h != null) "  ·  " + S.ramadanDayOf[l].format(h.day, h.length) else "")
            return head to when {
                !night -> timesOf(today)
                active(prefs, tomorrow) -> timesOf(tomorrow)
                else -> "  ·  " + S.tomorrowEid[l]
            }
        }
        if (active(prefs, tomorrow)) return S.ramadanTomorrow[l] to timesOf(tomorrow)
        return null
    }

    /** Laufende Ramadan-Nacht (Nummer des folgenden Fastentages) zwischen Maghrib und Imsak, sonst null. */
    fun night(prefs: Prefs, now: ZonedDateTime): Int? {
        val today = now.toLocalDate()
        return when {
            now.isBefore(imsak(prefs, today, now)) -> day(prefs, today)?.day
            !now.isBefore(times(prefs, today, now)[P.MAGHRIB]) -> day(prefs, today.plusDays(1))?.day
            else -> null
        }
    }

    fun decor(prefs: Prefs, now: ZonedDateTime): Decor? {
        if (prefs.ramadanMode == OFF) return null
        val today = now.toLocalDate()
        val eid = eidDay(prefs, today) != null
        if (eid && !prefs.decorEid) return null
        if (!season(prefs, now)) return null
        val lastTen = (night(prefs, now) ?: 0) >= 21
        val m = prefs.decorMode
        return Decor(m == 0 || m == 1, m == 0 || m == 2, prefs.decorStars && m != 3 && (lastTen || eid)).takeIf { it.any }
    }

    // ---------------------------------------------------------------- Tarawih, letzte zehn Nächte, Eid

    /** Beginn des Tarawih-Hinweises für den Abend [date] oder null. */
    private fun tarawihAt(prefs: Prefs, date: LocalDate, now: ZonedDateTime): ZonedDateTime? =
        if (active(prefs, date.plusDays(1))) times(prefs, date, now)[P.ISHA].plusMinutes(prefs.tarawihMinutes.toLong()) else null

    /** Hinweis, der jetzt anstelle des Tagesimpulses steht (Eid > Tarawih > letzte zehn Nächte). */
    fun special(prefs: Prefs, now: ZonedDateTime): Special? {
        if (prefs.ramadanMode == OFF) return null
        val today = now.toLocalDate()
        eidDay(prefs, today)?.let { return Special(S.eidMubarak, null, RamadanContent.eid, null, "eid") }
        if (prefs.tarawihOn) for (d in 0..1) {
            val date = today.minusDays(d.toLong())
            if (prefs.tarawihHidden == date.toEpochDay()) continue
            val at = tarawihAt(prefs, date, now) ?: continue
            if (!now.isBefore(at) && now.isBefore(at.plusMinutes(TARAWIH_MINUTES)))
                return Special(S.tarawihTime, null, RamadanContent.tarawih, date.toEpochDay(), "tarawih")
        }
        if (prefs.lastTenOn) {
            val n = night(prefs, now) ?: 0
            if (n >= 21 && (prefs.lastTenAll || n % 2 == 1))
                return Special(if (n % 2 == 1) S.nightQadr else S.nightLastTen, n, RamadanContent.laylatDua, null, "night$n")
        }
        return null
    }

    /** Ramadan-Impuls statt des normalen Tagesimpulses: Überschrift und Inhalt oder null. */
    fun impulse(prefs: Prefs, now: ZonedDateTime): Pair<T, DailyItem>? {
        if (!prefs.ramadanImpulses) return null
        val t = target(prefs, now) ?: return null
        // Zur Sahur-Zeit (die letzten 3 Stunden vor Imsak) der Hadith über den Segen des Sahur
        if (!t.iftar && now.isAfter(t.to.minusHours(3)) && prefs.allowed(RamadanContent.sahur.source))
            return S.hadithSahur to RamadanContent.sahur
        val day = (if (t.iftar) now.toLocalDate() else t.to.toLocalDate()).toEpochDay()
        val slot = day * 2 + (if (t.iftar) 1 else 0)
        if (prefs.impulsesMixed && Math.floorMod(day + slot, 2L) == 0L) return null
        val pool = RamadanContent.items.filter { prefs.allowed(it.source) }
        if (pool.isEmpty()) return null
        val item = pool[Math.floorMod(if (prefs.impulsesMixed) day else slot, pool.size.toLong()).toInt()]
        return (if (item.isQuran) S.quranRamadan else S.hadithRamadan) to item
    }

    // ---------------------------------------------------------------- Nächste Weckzeiten

    private inline fun nextActive(prefs: Prefs, after: ZonedDateTime, fromDay: Int, at: (LocalDate) -> ZonedDateTime?): ZonedDateTime? {
        if (prefs.ramadanMode == OFF) return null
        for (d in fromDay..SEARCH_DAYS) {
            val t = at(after.toLocalDate().plusDays(d.toLong())) ?: continue
            if (t.isAfter(after)) return t
        }
        return null
    }

    fun nextSahur(prefs: Prefs, after: ZonedDateTime): ZonedDateTime? = if (!prefs.sahurOn) null else
        nextActive(prefs, after, 0) { if (active(prefs, it)) imsak(prefs, it, after).minusMinutes(prefs.sahurMinutes.toLong()) else null }

    /** Eigener Iftar-Alarm – nur nötig, wenn der Gebetsruf zu Maghrib ausgeschaltet ist. */
    fun nextIftar(prefs: Prefs, after: ZonedDateTime): ZonedDateTime? = if (!prefs.iftarOn || prefs.adhanEnabled(P.MAGHRIB)) null else
        nextActive(prefs, after, 0) { if (active(prefs, it)) times(prefs, it, after)[P.MAGHRIB] else null }

    fun nextTarawih(prefs: Prefs, after: ZonedDateTime): ZonedDateTime? = if (!prefs.tarawihOn) null else
        nextActive(prefs, after, -1) { tarawihAt(prefs, it, after) }

    /** Restzeit in Worten: „in 36 Min.“ bzw. „in 1 Std. 34“ (auf die nächste Minute aufgerundet). */
    fun inText(now: ZonedDateTime, to: ZonedDateTime, l: Lang): String {
        val m = ((java.time.Duration.between(now, to).seconds.coerceAtLeast(0) + 59) / 60).toInt()
        return if (m < 60) S.inMin[l].format(m) else S.inHours[l].format(m / 60, m % 60)
    }
}

/** Koranstellen, Hadithe und Bittgebete für Ramadan und Eid. */
object RamadanContent {
    private val HADITH = T("Hadith", "Hadis", "Hadith")
    private fun h(ar: String, tr: String, m: T, src: String) = DailyItem(false, HADITH, ar, tr, m, src)
    private fun q(title: T, ar: String, tr: String, m: T, src: String) = DailyItem(true, title, ar, tr, m, src)
    private val BAQARA = T("Sure al-Baqara (2)", "Bakara Suresi (2)", "Surah al-Baqarah (2)")

    val sahur = h(
        "تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً",
        "Tasahharu fa-inna fis-sahuri barakah",
        T("Nehmt das Sahur ein, denn im Sahur liegt Segen.",
            "Sahur yemeği yiyin; çünkü sahurda bereket vardır.",
            "Take the suhoor meal, for in suhoor there is blessing."),
        "Bukhari 1923"
    )

    val tarawih = h(
        "مَنْ قَامَ رَمَضَانَ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ",
        "Man qama ramadana imanan wahtisaban ghufira lahu ma taqaddama min dhanbih",
        T("Wer im Ramadan aus Glauben und in Hoffnung auf Lohn betet, dem werden seine früheren Sünden vergeben.",
            "Kim inanarak ve sevabını Allah'tan umarak Ramazan gecelerini ibadetle geçirirse geçmiş günahları bağışlanır.",
            "Whoever stands in prayer during Ramadan out of faith and hoping for reward, his past sins are forgiven."),
        "Bukhari 37"
    )

    val laylatDua = h(
        "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي",
        "Allahumma innaka ʿafuwwun tuhibbul-ʿafwa faʿfu ʿanni",
        T("O Allah, Du bist vergebend und liebst die Vergebung, so vergib mir.",
            "Allah'ım, Sen affedicisin, affetmeyi seversin; beni affet.",
            "O Allah, You are forgiving and love forgiveness, so forgive me."),
        "Tirmidhi 3513"
    )

    val eid = h(
        "تَقَبَّلَ اللَّهُ مِنَّا وَمِنْكُمْ",
        "Taqabbalallahu minna wa minkum",
        T("Ein gesegnetes Fest! Möge Allah es von uns und von euch annehmen.",
            "Bayramınız mübarek olsun! Allah bizden ve sizden kabul etsin.",
            "A blessed Eid! May Allah accept it from us and from you."),
        ""
    )

    /** Bittgebete zum Fastenbrechen (wählbar). */
    val iftarDuas: List<DailyItem> = listOf(
        h(
            "ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ",
            "Dhahabaz-zama'u wabtallatil-ʿuruqu wa thabatal-ajru in sha'allah",
            T("Der Durst ist vergangen, die Adern sind befeuchtet und der Lohn steht fest, so Allah will.",
                "Susuzluk gitti, damarlar ıslandı ve inşallah sevap kesinleşti.",
                "The thirst has gone, the veins are moistened and the reward is certain, if Allah wills."),
            "Abu Dawud 2357"
        ),
        h(
            "اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ",
            "Allahumma laka sumtu wa ʿala rizqika aftartu",
            T("O Allah, für Dich habe ich gefastet, und mit Deiner Versorgung breche ich mein Fasten.",
                "Allah'ım, Senin rızan için oruç tuttum ve Senin rızkınla orucumu açtım.",
                "O Allah, for You I have fasted and with Your provision I break my fast."),
            "Abu Dawud 2358"
        ),
    )

    val items: List<DailyItem> = listOf(
        q(BAQARA,
            "يَا أَيُّهَا الَّذِينَ آمَنُوا كُتِبَ عَلَيْكُمُ الصِّيَامُ كَمَا كُتِبَ عَلَى الَّذِينَ مِنْ قَبْلِكُمْ لَعَلَّكُمْ تَتَّقُونَ",
            "Ya ayyuhal-ladhina amanu kutiba ʿalaykumus-siyamu kama kutiba ʿalal-ladhina min qablikum laʿallakum tattaqun",
            T("O die ihr glaubt, das Fasten ist euch vorgeschrieben, wie es denen vor euch vorgeschrieben war, damit ihr gottesfürchtig werdet.",
                "Ey iman edenler! Allah'a karşı gelmekten sakınasınız diye oruç, sizden öncekilere farz kılındığı gibi size de farz kılındı.",
                "O you who believe, fasting is prescribed for you as it was prescribed for those before you, so that you may become mindful of God."),
            "Koran 2:183"),
        h("مَنْ صَامَ رَمَضَانَ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ",
            "Man sama ramadana imanan wahtisaban ghufira lahu ma taqaddama min dhanbih",
            T("Wer im Ramadan aus Glauben und in Hoffnung auf Lohn fastet, dem werden seine früheren Sünden vergeben.",
                "Kim inanarak ve sevabını Allah'tan umarak Ramazan orucunu tutarsa geçmiş günahları bağışlanır.",
                "Whoever fasts Ramadan out of faith and hoping for reward, his past sins are forgiven."),
            "Bukhari 38"),
        q(BAQARA,
            "شَهْرُ رَمَضَانَ الَّذِي أُنْزِلَ فِيهِ الْقُرْآنُ هُدًى لِلنَّاسِ وَبَيِّنَاتٍ مِنَ الْهُدَىٰ وَالْفُرْقَانِ",
            "Shahru ramadanal-ladhi unzila fihil-qur'anu hudan lin-nasi wa bayyinatin minal-huda wal-furqan",
            T("Der Monat Ramadan ist es, in dem der Koran herabgesandt wurde: als Rechtleitung für die Menschen und als klare Zeichen der Rechtleitung und der Unterscheidung.",
                "Ramazan ayı, insanlara yol gösterici, doğrunun ve doğruyu yanlıştan ayırmanın açık delilleri olarak Kur'an'ın indirildiği aydır.",
                "The month of Ramadan is that in which the Qur'an was sent down, as guidance for mankind and as clear signs of guidance and distinction."),
            "Koran 2:185"),
        h("لِلصَّائِمِ فَرْحَتَانِ يَفْرَحُهُمَا: إِذَا أَفْطَرَ فَرِحَ، وَإِذَا لَقِيَ رَبَّهُ فَرِحَ بِصَوْمِهِ",
            "Lis-sa'imi farhatani yafrahuhuma: idha aftara farih, wa idha laqiya rabbahu fariha bi-sawmih",
            T("Der Fastende hat zwei Freuden: Wenn er sein Fasten bricht, freut er sich, und wenn er seinem Herrn begegnet, freut er sich über sein Fasten.",
                "Oruçlunun iki sevinci vardır: iftar ettiğinde sevinir, Rabbine kavuştuğunda da orucuyla sevinir.",
                "The fasting person has two joys: when he breaks his fast he rejoices, and when he meets his Lord he rejoices in his fasting."),
            "Bukhari 1904"),
        q(BAQARA,
            "وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ",
            "Wa idha sa'alaka ʿibadi ʿanni fa-inni qarib, ujibu daʿwatad-daʿi idha daʿan",
            T("Und wenn dich Meine Diener nach Mir fragen: Ich bin nahe. Ich erhöre den Ruf des Bittenden, wenn er Mich anruft.",
                "Kullarım sana Beni sorarlarsa, bilsinler ki Ben çok yakınım. Bana dua edenin duasına karşılık veririm.",
                "And when My servants ask you about Me: I am near. I answer the call of the caller when he calls upon Me."),
            "Koran 2:186"),
        h("الصِّيَامُ جُنَّةٌ",
            "As-siyamu junnah",
            T("Das Fasten ist ein Schutzschild.", "Oruç bir kalkandır.", "Fasting is a shield."),
            "Bukhari 1894"),
        h("لَا يَزَالُ النَّاسُ بِخَيْرٍ مَا عَجَّلُوا الْفِطْرَ",
            "La yazalun-nasu bi-khayrin ma ʿajjalul-fitr",
            T("Den Menschen geht es gut, solange sie das Fastenbrechen nicht hinauszögern.",
                "İnsanlar iftarı geciktirmedikleri sürece hayır üzeredirler.",
                "People will remain in goodness as long as they hasten to break the fast."),
            "Bukhari 1957"),
        q(T("Sure al-Qadr (97)", "Kadir Suresi (97)", "Surah al-Qadr (97)"),
            "إِنَّا أَنْزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ ﴿١﴾ وَمَا أَدْرَاكَ مَا لَيْلَةُ الْقَدْرِ ﴿٢﴾ لَيْلَةُ الْقَدْرِ خَيْرٌ مِنْ أَلْفِ شَهْرٍ ﴿٣﴾",
            "Inna anzalnahu fi laylatil-qadr. Wa ma adraka ma laylatul-qadr. Laylatul-qadri khayrun min alfi shahr.",
            T("Wir haben ihn in der Nacht der Bestimmung herabgesandt. Und was lässt dich wissen, was die Nacht der Bestimmung ist? Die Nacht der Bestimmung ist besser als tausend Monate.",
                "Şüphesiz Biz onu Kadir gecesinde indirdik. Kadir gecesinin ne olduğunu sen nereden bileceksin? Kadir gecesi bin aydan hayırlıdır.",
                "We sent it down in the Night of Decree. And what can make you know what the Night of Decree is? The Night of Decree is better than a thousand months."),
            "Koran 97:1–3"),
        h("مَنْ لَمْ يَدَعْ قَوْلَ الزُّورِ وَالْعَمَلَ بِهِ فَلَيْسَ لِلَّهِ حَاجَةٌ فِي أَنْ يَدَعَ طَعَامَهُ وَشَرَابَهُ",
            "Man lam yadaʿ qawlaz-zuri wal-ʿamala bihi fa-laysa lillahi hajatun fi an yadaʿa taʿamahu wa sharabah",
            T("Wer falsche Rede und das Handeln danach nicht unterlässt, von dem braucht Allah nicht, dass er sein Essen und Trinken unterlässt.",
                "Kim yalan sözü ve onunla amel etmeyi bırakmazsa, Allah'ın onun yemesini içmesini bırakmasına ihtiyacı yoktur.",
                "Whoever does not give up false speech and acting upon it, Allah has no need of him giving up his food and drink."),
            "Bukhari 1903"),
        h("إِذَا جَاءَ رَمَضَانُ فُتِحَتْ أَبْوَابُ الْجَنَّةِ",
            "Idha ja'a ramadanu futihat abwabul-jannah",
            T("Wenn der Ramadan kommt, werden die Tore des Paradieses geöffnet.",
                "Ramazan geldiğinde cennetin kapıları açılır.",
                "When Ramadan comes, the gates of Paradise are opened."),
            "Bukhari 1898"),
        h("تَحَرَّوْا لَيْلَةَ الْقَدْرِ فِي الْوِتْرِ مِنَ الْعَشْرِ الْأَوَاخِرِ مِنْ رَمَضَانَ",
            "Taharraw laylatal-qadri fil-witri minal-ʿashril-awakhiri min ramadan",
            T("Sucht die Nacht der Bestimmung in den ungeraden der letzten zehn Nächte des Ramadan.",
                "Kadir gecesini Ramazan'ın son on gününün tek gecelerinde arayın.",
                "Seek the Night of Decree in the odd nights of the last ten of Ramadan."),
            "Bukhari 2017"),
        h("مَنْ قَامَ لَيْلَةَ الْقَدْرِ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ",
            "Man qama laylatal-qadri imanan wahtisaban ghufira lahu ma taqaddama min dhanbih",
            T("Wer die Nacht der Bestimmung aus Glauben und in Hoffnung auf Lohn im Gebet verbringt, dem werden seine früheren Sünden vergeben.",
                "Kim inanarak ve sevabını Allah'tan umarak Kadir gecesini ibadetle geçirirse geçmiş günahları bağışlanır.",
                "Whoever spends the Night of Decree in prayer out of faith and hoping for reward, his past sins are forgiven."),
            "Bukhari 1901"),
        h("مَنْ فَطَّرَ صَائِمًا كَانَ لَهُ مِثْلُ أَجْرِهِ، غَيْرَ أَنَّهُ لَا يَنْقُصُ مِنْ أَجْرِ الصَّائِمِ شَيْئًا",
            "Man fattara sa'iman kana lahu mithlu ajrih, ghayra annahu la yanqusu min ajris-sa'imi shay'a",
            T("Wer einem Fastenden das Fastenbrechen bereitet, erhält den gleichen Lohn wie er, ohne dass der Lohn des Fastenden dadurch geringer wird.",
                "Kim bir oruçluya iftar ettirirse, oruçlunun sevabından hiçbir şey eksilmeden onun kadar sevap kazanır.",
                "Whoever gives a fasting person food to break the fast earns the same reward as him, without reducing the reward of the fasting person."),
            "Tirmidhi 807"),
        sahur,
        tarawih,
    )
}
