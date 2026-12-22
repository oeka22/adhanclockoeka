package com.oeka.adhanclock

import android.Manifest
import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.provider.Settings
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.widget.CompoundButton
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.RadioButton
import android.widget.RadioGroup
import android.widget.ScrollView
import android.widget.Switch
import android.widget.TextView
import android.widget.Toast
import java.time.format.DateTimeFormatter

class SettingsActivity : Activity() {

    companion object {
        /** Unterseite: 0 = Übersicht, 1 Anzeige & Wanduhr, 2 Gebetszeiten, 3 Gebetsruf, 4 Adhkar, 5 Inhalte & Quellen, 6 System, 7 Ramadan. */
        const val EXTRA_PAGE = "page"
    }
    private val page by lazy { intent.getIntExtra(EXTRA_PAGE, 0) }


    private lateinit var prefs: Prefs
    private lateinit var col: LinearLayout
    private var scrollY = 0
    private lateinit var scroll: ScrollView

    private val reqAdhan = 11
    private val reqPrayerBase = 20
    private val reqAdhkarBase = 40
    /** Auswahl-Slots: -1 Standard-Gebetsruf, 0–5 je Gebet, ADHKAR_SLOT(+1) Morgen-/Abend-Adhkar. */
    private val ADHKAR_SLOT = 10
    /** Ton des Sahur-Weckers. */
    private val SAHUR_SLOT = 20
    private fun isAdhkar(slot: Int) = slot == ADHKAR_SLOT || slot == ADHKAR_SLOT + 1
    private val reqSahur = 50
    private val reqMicSahur = 17
    private val reqMicRecord = 15
    private val reqMicClap = 16
    private val reqLocation = 13

    private val goldTint get() = ColorStateList(
        arrayOf(intArrayOf(android.R.attr.state_checked), intArrayOf()),
        intArrayOf(C.gold, C.faint)
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        prefs = Prefs(this)
        C.applyTo(this, prefs.theme)
        val root = FrameLayout(this)
        root.addView(PatternBackground(this), FrameLayout.LayoutParams(-1, -1))
        scroll = ScrollView(this).apply { isVerticalScrollBarEnabled = false; fitsSystemWindows = true }
        col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(20), dp(20), dp(48))
        }
        scroll.addView(col)
        root.addView(scroll, FrameLayout.LayoutParams(-1, -1))
        setContentView(root)
        render()
    }

    private var shownSkin = ""

    private var luxView: TextView? = null
    private val luxListener = object : android.hardware.SensorEventListener {
        override fun onSensorChanged(e: android.hardware.SensorEvent) {
            luxView?.text = S.sensorNow[prefs.lang].format(e.values[0].toInt())
        }
        override fun onAccuracyChanged(s: android.hardware.Sensor?, a: Int) {}
    }

    override fun onPause() {
        super.onPause()
        preview(null)
        getSystemService(android.hardware.SensorManager::class.java)?.unregisterListener(luxListener)
    }

    override fun onResume() {
        getSystemService(android.hardware.SensorManager::class.java)?.let { sm ->
            sm.getDefaultSensor(android.hardware.Sensor.TYPE_LIGHT)?.let { sm.registerListener(luxListener, it, android.hardware.SensorManager.SENSOR_DELAY_NORMAL) }
        }
        super.onResume()
        val act = prefs.activeSkin()
        if (shownSkin.isNotEmpty() && shownSkin != act) { shownSkin = act; recreate(); return }
        shownSkin = act
        render()
    }

    /** Baut die gesamte Seite neu auf (einfach und robust). */
    private fun render() {
        scrollY = scroll.scrollY
        col.removeAllViews()
        val l = prefs.lang

        val head = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
        head.addView(text("‹", 32f, C.gold, Fonts.light).apply {
            setPadding(dp(4), 0, dp(16), dp(4)); setOnClickListener { finish() }
        })
        head.addView(text(if (page in 1..7) S.pageTitles[page - 1][l] else S.settings[l], 22f, C.cream, Fonts.light))
        col.addView(head)

        when (page) {
            1 -> {
        // ---------------- Sprache & Anzeige
        section(S.language[l])
        col.addView(card().apply {
            addView(segmented(Lang.entries.map { it.label }, Lang.entries.indexOf(l)) { idx ->
                prefs.lang = Lang.entries[idx]
                Notifications.ensureChannels(this@SettingsActivity)
                render()
            })
            if (prefs.lang != Lang.AR) addView(switchRow(S.showArabic[prefs.lang], prefs.showArabic) { prefs.showArabic = it }, lp(top = dp(12)))
            addView(switchRow(S.showTranslit[prefs.lang], prefs.showTranslit) { prefs.showTranslit = it }, lp(top = dp(4)))
            addView(switchRow(S.keepScreenOn[prefs.lang], prefs.keepScreenOn) { prefs.keepScreenOn = it })
            addView(label(S.hadithSize[l]), lp(top = dp(12)))
            addView(segmented(S.hadithSizes.map { it[l] }, prefs.hadithSize) { prefs.hadithSize = it; render() }, lp(top = dp(6)))
            addView(label(S.buttonsMode[l]), lp(top = dp(12)))
            addView(segmented(S.buttonsModes.map { it[l] }, prefs.buttonsMode) { prefs.buttonsMode = it; render() }, lp(top = dp(6)))
            addView(text(S.buttonsInfo[l], 12f, C.muted, Fonts.light), lp(top = dp(4)))
        }, lp(top = dp(8)))

        // ---------------- Design
        section(S.design[l])
        col.addView(card(14).apply {
            fun nameOf(id: String) = Skins.byId(id)?.title?.get(l) ?: S.classicDesign[l]
            addView(label(S.currentDesign[l]))
            addView(text(if (prefs.dayNightOn) "☀ " + nameOf(prefs.daySkin) + "\n☾ " + nameOf(prefs.nightSkin) else nameOf(prefs.skin), 17f, C.cream, Fonts.bold), lp(top = dp(2)))
            addView(text(S.chooseDesign[l], 15f, C.onAccent, Fonts.medium, Gravity.CENTER).apply {
                background = roundRect(C.gold, dp(16).toFloat())
                setPadding(dp(12), dp(12), dp(12), dp(12))
                setOnClickListener { startActivity(Intent(this@SettingsActivity, DesignActivity::class.java)) }
            }, lp(top = dp(10)))
        }, lp(top = dp(8)))

        // ---------------- Nachtmodus
        section(S.nightSection[l])
        col.addView(card().apply {
            addView(text(S.nightInfo[l], 13f, C.muted, Fonts.light))
            val hasSensor = Dimmer.hasLightSensor(this@SettingsActivity)
            addView(segmented(S.nightModes.map { it[l] }, prefs.nightMode) { prefs.nightMode = it; render() }, lp(top = dp(12)))
            if (prefs.nightMode == 2 && !hasSensor) addView(text(S.noLightSensor[l], 13f, C.gold, Fonts.regular), lp(top = dp(8)))
            if (prefs.nightMode == 2 && hasSensor) {
                addView(text(S.sensorFound[l], 13f, C.teal, Fonts.regular), lp(top = dp(8)))
                luxView = text(S.sensorNow[l].format(0) + " …", 15f, C.cream, Fonts.medium)
                addView(luxView, lp(top = dp(4)))
                addView(stepper(S.nightLux[l], prefs.nightLux, 1, 100, 1) { prefs.nightLux = it }, lp(top = dp(6)))
                addView(text(S.nightLuxHint[l], 12f, C.muted, Fonts.light))
            }
            if (prefs.nightMode == 1 || (prefs.nightMode == 2 && !hasSensor)) {
                addView(stepper(S.nightFrom[l], prefs.nightFrom, 0, 23, 1) { prefs.nightFrom = it }, lp(top = dp(8)))
                addView(stepper(S.nightTo[l], prefs.nightTo, 0, 23, 1) { prefs.nightTo = it })
            }
            if (prefs.nightMode != 0) {
                addView(label(S.nightLevel[l]), lp(top = dp(10)))
                addView(segmented(S.nightLevels.map { it[l] }, prefs.nightLevel) { prefs.nightLevel = it; render() }, lp(top = dp(6)))
            }
        }, lp(top = dp(8)))

            }
            2 -> {
        // ---------------- Standort
        section(S.location[l])
        col.addView(card().apply {
            val coord = "%.4f°, %.4f°".format(prefs.lat, prefs.lng)
            addView(text(prefs.place.ifBlank { "—" }, 17f, C.cream, Fonts.regular))
            addView(text(coord, 13f, C.muted, Fonts.light))
            addView(switchRow(S.useGps[l], prefs.autoLocation) {
                prefs.autoLocation = it
                if (it) locateNow()
            }, lp(top = dp(8)))

            addView(label(S.searchCity[l]), lp(top = dp(12)))
            val row = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
            val input = edit(S.cityHint[l], InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_WORDS)
            row.addView(input, LinearLayout.LayoutParams(0, -2, 1f))
            val results = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.VERTICAL }
            row.addView(pill("🔍") { searchCity(input.text.toString(), results) }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(8) })
            addView(row, lp(top = dp(4)))
            addView(results)

            addView(label(S.manualCoords[l]), lp(top = dp(12)))
            val row2 = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
            val coords = edit("52.52, 13.405", InputType.TYPE_CLASS_TEXT)
            row2.addView(coords, LinearLayout.LayoutParams(0, -2, 1f))
            row2.addView(pill(S.save[l]) {
                val parts = coords.text.toString().split(",", ";", " ").mapNotNull { it.trim().toDoubleOrNull() }
                if (parts.size >= 2 && parts[0] in -90.0..90.0 && parts[1] in -180.0..180.0) {
                    setLocation(parts[0], parts[1], "", auto = false)
                }
            }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(8) })
            addView(row2, lp(top = dp(4)))
        }, lp(top = dp(8)))

        // ---------------- Quelle der Gebetszeiten: Berechnung oder Moschee-Kalender
        section(S.timeSource[l])
        col.addView(card().apply {
            addView(segmented(listOf(S.srcCalc[l], S.srcMosque[l]), if (prefs.useMosque) 1 else 0) { idx ->
                prefs.useMosque = idx == 1; changed()
            })
            if (prefs.useMosque) {
                addView(text(S.mosqueInfo[l], 13f, C.muted, Fonts.light), lp(top = dp(10)))
                val cal = MosqueCalendar.load(this@SettingsActivity)
                if (cal == null) addView(text(S.mosqueNone[l], 15f, C.gold, Fonts.medium), lp(top = dp(10)))
                else {
                    addView(text(S.mosqueCurrent[l].format(cal.name), 15f, C.gold, Fonts.medium), lp(top = dp(10)))
                    val d = java.time.Instant.ofEpochMilli(cal.fetchedAt).atZone(java.time.ZoneId.systemDefault()).toLocalDate()
                    addView(text(S.mosqueUpdated[l].format(d.format(DateTimeFormatter.ofPattern("dd.MM.yyyy"))) , 12f, C.muted, Fonts.light))
                    addView(text("↻ " + S.refresh[l], 13f, C.teal, Fonts.regular).apply {
                        setPadding(0, dp(6), 0, dp(4))
                        setOnClickListener { loadMosque(cal.url, cal.name) }
                    })
                }
                // Meine Moscheen (aufgenommen über die Suche) – ✕ entfernt
                val mine = MosqueCalendar.saved(this@SettingsActivity)
                if (mine.isNotEmpty()) addView(label(S.myMosques[l]), lp(top = dp(12)))
                for (p in mine) {
                    val sel = cal != null && cal.url == p.url
                    val r = LinearLayout(this@SettingsActivity).apply {
                        orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                        setPadding(dp(14), dp(6), dp(6), dp(6))
                        background = roundRect(if (sel) C.goldSoft else Color.TRANSPARENT, dp(14).toFloat(), if (sel) C.gold else C.cardStroke, dp(1))
                        setOnClickListener { loadMosque(p.url, p.name) }
                    }
                    r.addView(text((if (sel) "✓  " else "🕌  ") + p.name, 15f, if (sel) C.gold else C.cream, Fonts.regular), LinearLayout.LayoutParams(0, -2, 1f))
                    r.addView(text("✕", 18f, C.muted, Fonts.regular, Gravity.CENTER).apply {
                        setPadding(dp(12), dp(8), dp(12), dp(8))
                        setOnClickListener { MosqueCalendar.removeSaved(this@SettingsActivity, p.url); render() }
                    })
                    addView(r, lp(top = dp(8)))
                }
                // Suche auf Mawaqit: in der Nähe oder nach Name/Stadt
                addView(pill("📍  " + S.nearbyMosques[l], filled = true) {
                    if (!prefs.hasLocation) Toast.makeText(this@SettingsActivity, S.mosqueNeedLocation[l], Toast.LENGTH_LONG).show()
                    else {
                        Toast.makeText(this@SettingsActivity, S.downloading[l], Toast.LENGTH_SHORT).show()
                        MosqueCalendar.searchNearby(this@SettingsActivity, prefs.lat, prefs.lng, 8) { f -> MosquePick.show(this@SettingsActivity, f) { changed() } }
                    }
                }, lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(12)))
                addView(label(S.mosqueSearchWord[l]), lp(top = dp(12)))
                val srow = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
                val sinput = edit(S.cityHint[l], InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_WORDS)
                srow.addView(sinput, LinearLayout.LayoutParams(0, -2, 1f))
                srow.addView(pill("🔍") {
                    val w = sinput.text.toString().trim()
                    if (w.isNotEmpty()) MosqueCalendar.searchWord(this@SettingsActivity, w,
                        if (prefs.hasLocation) prefs.lat else null, if (prefs.hasLocation) prefs.lng else null, 10) { f -> MosquePick.show(this@SettingsActivity, f) { changed() } }
                }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(8) })
                addView(srow, lp(top = dp(4)))
                addView(label(S.suggestions[l]), lp(top = dp(14)))
                for (p in MosqueCalendar.presets) {
                    val sel = cal != null && cal.name == p.name
                    addView(LinearLayout(this@SettingsActivity).apply {
                        orientation = LinearLayout.VERTICAL
                        setPadding(dp(14), dp(10), dp(14), dp(10))
                        background = roundRect(if (sel) C.goldSoft else Color.TRANSPARENT, dp(14).toFloat(), if (sel) C.gold else C.cardStroke, dp(1))
                        addView(text((if (sel) "✓  " else "🕌  ") + p.name, 15f, if (sel) C.gold else C.cream, Fonts.regular))
                        p.note?.let { addView(text(it[l], 12f, C.muted, Fonts.light), lp(top = dp(2))) }
                        setOnClickListener { loadMosque(p.url, p.name) }
                    }, lp(top = dp(8)))
                }
                addView(label(S.mosqueOther[l]), lp(top = dp(14)))
                addView(text(S.mosqueLinkHint[l], 12f, C.muted, Fonts.light))
                val row = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
                val input = edit("https://mawaqit.net/…", InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_URI)
                row.addView(input, LinearLayout.LayoutParams(0, -2, 1f))
                row.addView(pill(S.ok[l]) {
                    val u = input.text.toString().trim().let { Regex("https://\\S+").find(it)?.value ?: it }
                    if (!MosqueCalendar.isMawaqitUrl(u)) Toast.makeText(this@SettingsActivity, S.mosqueOnlyMawaqit[l], Toast.LENGTH_LONG).show()
                    else loadMosque(u, null)
                }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(8) })
                addView(row, lp(top = dp(6)))
                addView(text(S.calcHiddenNote[l], 12f, C.faint, Fonts.italic), lp(top = dp(12)))
            }
        }, lp(top = dp(8)))

        // ---------------- Berechnung
        section(S.method[l])
        col.addView(card().apply {
            addView(radio(Method.entries.map { it.label }, Method.entries.indexOf(prefs.method)) {
                prefs.method = Method.entries[it]; changed()
            })
            addView(label(S.asrMadhhab[l]), lp(top = dp(14)))
            addView(radio(listOf(S.asrStandard[l], S.asrHanafi[l]), if (prefs.hanafiAsr) 1 else 0) {
                prefs.hanafiAsr = it == 1; changed()
            })
            addView(label(S.highLat[l]), lp(top = dp(14)))
            addView(radio(S.highLatNames.map { it[l] }, HighLatRule.entries.indexOf(prefs.highLat)) {
                prefs.highLat = HighLatRule.entries[it]; changed()
            })
            addView(label(S.offsets[l]), lp(top = dp(14)))
            for (i in P.ALL) {
                addView(stepper(S.prayerNames[i][l], prefs.offset(i), -30, 30, 1) {
                    prefs.setOffset(i, it); changed()
                })
            }
            addView(stepper(S.hijriOffset[l], prefs.hijriOffset, -2, 2, 1) { prefs.hijriOffset = it }, lp(top = dp(14)))
        }, lp(top = dp(8)))
            }
            3 -> {
        // ---------------- Gebetsruf: Standard-Ton, dann eine Karte je Gebet
        section(S.adhanSection[l])
        col.addView(card().apply {
            addView(text(S.audioHint[l] + " " + S.linkHint[l], 12f, C.muted, Fonts.light))
            addView(switchRow(S.adhanRandom[l], prefs.adhanRandom) { prefs.adhanRandom = it; render() }, lp(top = dp(10)))
            addView(text(S.adhanRandomInfo[l], 12f, C.muted, Fonts.light))
            if (!prefs.adhanRandom) {
                addView(text(S.defaultForAll[l], 15f, C.gold, Fonts.medium), lp(top = dp(12)))
                addView(soundRow(-1, prefs.adhanName ?: S.defaultSound[l]), lp(top = dp(4)))
            }
            addView(text(S.volumeInfo[l], 12f, C.muted, Fonts.light), lp(top = dp(10)))
        }, lp(top = dp(8)))
        for (i in P.SALAH) {
            col.addView(card().apply {
                addView(switchRow(S.prayerNames[i][l] + "   " + (if (prefs.showArabic) S.prayerArabic[i] else ""), prefs.adhanEnabled(i)) {
                    prefs.setAdhanEnabled(i, it); changed()
                })
                if (prefs.adhanEnabled(i)) {
                    if (!prefs.adhanRandom) addView(soundRow(i, prefs.prayerName(i) ?: S.useDefault[l]), lp(top = dp(2)))
                    addView(volumeSlider(prefs.volume(i)) { v -> prefs.setVolume(i, v) }, lp(top = dp(4)))
                }
            }, lp(top = dp(8)))
        }
        col.addView(card().apply {
            addView(stepper(S.reminderBefore[l], prefs.reminderMinutes, 0, 60, 5) {
                prefs.reminderMinutes = it; changed()
            }, lp(top = dp(0)))

            addView(switchRow(S.clapSetting[l], prefs.clapToStop) { on ->
                if (on && checkSelfPermission(Manifest.permission.RECORD_AUDIO) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), reqMicClap)
                } else prefs.clapToStop = on
            }, lp(top = dp(10)))
            addView(text(S.clapInfo[l], 12f, C.muted, Fonts.light))
        }, lp(top = dp(8)))

        // ---------------- Eigene Aufnahmen
        section(S.recordings[l])
        col.addView(card().apply {
            addView(text(S.recordingsInfo[l], 13f, C.muted, Fonts.light))
            val recs = Recordings.list(this@SettingsActivity)
            if (recs.isEmpty()) addView(text(S.noRecordings[l], 14f, C.cream, Fonts.light), lp(top = dp(10)))
            recs.forEach { r ->
                val row = LinearLayout(this@SettingsActivity).apply {
                    orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                    setPadding(0, dp(8), 0, dp(4))
                }
                row.addView(text("🎙  " + r.name, 15f, C.cream, Fonts.regular).apply { maxLines = 2 }, LinearLayout.LayoutParams(0, -2, 1f))
                row.addView(pill("▶") { preview(r.uri) }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
                row.addView(pill("■") { preview(null) }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
                row.addView(pill("🗑") {
                    AlertDialog.Builder(this@SettingsActivity, dialogStyle())
                        .setTitle(S.deleteRecording[l])
                        .setMessage(r.name)
                        .setNegativeButton(S.cancel[l], null)
                        .setPositiveButton(S.delete[l]) { _, _ ->
                            preview(null); Recordings.delete(this@SettingsActivity, r); render()
                        }.show()
                }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
                addView(row)
            }
            addView(pill("●  " + S.newRecording[l], filled = true) { recordDialog(null) },
                lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(12)))
        }, lp(top = dp(8)))

            }
            4 -> {
        // ---------------- Adhkar nach dem Gebetsruf
        section(S.adhkarAudioSection[l])
        col.addView(card().apply {
            // Adhkar-Audio nach Fajr/Maghrib
            addView(text(S.adhkarAudioInfo[l], 12f, C.muted, Fonts.light))
            addView(segmented(S.adhkarModes.map { it[l] }, prefs.adhkarMode) { prefs.adhkarMode = it; render() }, lp(top = dp(8)))
            addView(text(S.adhkarModeInfo[prefs.adhkarMode][l], 12f, C.teal, Fonts.light), lp(top = dp(4)))
            if (prefs.adhkarMode != 0) {
                if (prefs.adhkarMode == 1) {
                    addView(switchRow(S.adhkarRandom[l], prefs.adhkarRandom) { prefs.adhkarRandom = it; render() }, lp(top = dp(8)))
                    addView(text(S.adhkarRandomInfo[l], 12f, C.muted, Fonts.light))
                }
                addView(text(S.adhkarMorning[l], 15f, C.gold, Fonts.medium), lp(top = dp(8)))
                if (!(prefs.adhkarMode == 1 && prefs.adhkarRandom)) addView(soundRow(ADHKAR_SLOT, prefs.adhkarName(0) ?: S.adhkarNone[l]), lp(top = dp(4)))
                addView(volumeSlider(prefs.adhkarVolume(0)) { v -> prefs.setAdhkarVolume(0, v) }, lp(top = dp(4)))
                addView(text(S.adhkarEvening[l], 15f, C.gold, Fonts.medium), lp(top = dp(12)))
                if (!(prefs.adhkarMode == 1 && prefs.adhkarRandom)) addView(soundRow(ADHKAR_SLOT + 1, prefs.adhkarName(1) ?: S.adhkarNone[l]), lp(top = dp(4)))
                addView(volumeSlider(prefs.adhkarVolume(1)) { v -> prefs.setAdhkarVolume(1, v) }, lp(top = dp(4)))
                if (prefs.adhkarMode == 1) {
                    addView(switchRow(S.adhkarAfterStop[l], prefs.adhkarAfterStop) { prefs.adhkarAfterStop = it }, lp(top = dp(8)))
                    addView(text(S.adhkarAfterStopInfo[l], 12f, C.muted, Fonts.light))
                }
            }

        }, lp(top = dp(8)))

            }
            5 -> {
        // ---------------- Quellen
        section(S.sources[l])
        col.addView(card().apply {
            addView(text(S.sourcesInfo[l], 13f, C.muted, Fonts.light))
            fun switchFor(on: Boolean, change: (Boolean) -> Unit) = Switch(this@SettingsActivity).apply {
                isChecked = on
                thumbTintList = goldTint
                trackTintList = ColorStateList(
                    arrayOf(intArrayOf(android.R.attr.state_checked), intArrayOf()),
                    intArrayOf(alpha(C.gold, 128), alpha(C.faint, 96))
                )
                setOnCheckedChangeListener { _: CompoundButton, c: Boolean -> change(c) }
            }
            fun confirmDelete(title: String, onYes: () -> Unit) {
                AlertDialog.Builder(this@SettingsActivity, dialogStyle())
                    .setTitle(S.deleteSource[l]).setMessage(title + "\n\n" + S.deleteSourceInfo[l])
                    .setNegativeButton(S.cancel[l], null)
                    .setPositiveButton(S.delete[l]) { _, _ -> onYes() }.show()
            }
            for (src in Src.entries.filter { !prefs.sourceDeleted(it) }) {
                val row = LinearLayout(this@SettingsActivity).apply {
                    orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                    setPadding(0, dp(10), 0, dp(4))
                }
                val txt = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.VERTICAL }
                txt.addView(text(src.title[l], 15f, C.cream, Fonts.regular))
                txt.addView(text(src.info[l] + " · " + S.itemsCount[l].format(sourceCount(src)), 12f, C.muted, Fonts.light))
                row.addView(txt, LinearLayout.LayoutParams(0, -2, 1f))
                row.addView(switchFor(prefs.sourceEnabled(src)) { prefs.setSourceEnabled(src, it) })
                row.addView(text("🗑", 18f, C.muted, Fonts.regular, Gravity.CENTER).apply {
                    setPadding(dp(10), dp(6), dp(4), dp(6))
                    setOnClickListener { confirmDelete(src.title[l]) { prefs.setSourceDeleted(src, true); render() } }
                })
                addView(row)
            }
            for (cs in CustomSources.list(this@SettingsActivity)) {
                val row = LinearLayout(this@SettingsActivity).apply {
                    orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                    setPadding(0, dp(10), 0, dp(4))
                }
                val txt = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.VERTICAL }
                txt.addView(text("🔗 " + cs.name, 15f, C.cream, Fonts.regular))
                txt.addView(text(S.ownSource[l] + " · " + S.itemsCount[l].format(cs.count), 12f, C.muted, Fonts.light))
                txt.addView(text(cs.url, 11f, C.faint, Fonts.light).apply { maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.MIDDLE })
                txt.addView(text("↻ " + S.refresh[l], 12f, C.teal, Fonts.regular).apply {
                    setPadding(0, dp(4), dp(8), dp(4))
                    setOnClickListener {
                        Toast.makeText(this@SettingsActivity, S.downloading[l], Toast.LENGTH_SHORT).show()
                        CustomSources.refresh(this@SettingsActivity, cs.id) { n ->
                            Toast.makeText(this@SettingsActivity,
                                if (n > 0) S.sourceLoaded[l].format(n) else S.sourceFailed[l], Toast.LENGTH_SHORT).show()
                            render()
                        }
                    }
                })
                row.addView(txt, LinearLayout.LayoutParams(0, -2, 1f))
                row.addView(switchFor(cs.enabled) { CustomSources.setEnabled(this@SettingsActivity, cs.id, it) })
                row.addView(text("🗑", 18f, C.muted, Fonts.regular, Gravity.CENTER).apply {
                    setPadding(dp(10), dp(6), dp(4), dp(6))
                    setOnClickListener { confirmDelete(cs.name) { CustomSources.delete(this@SettingsActivity, cs.id); render() } }
                })
                addView(row)
            }
            addView(pill("＋  " + S.addSource[l], filled = true) { addSourceDialog() },
                lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(14)))
            val deleted = Src.entries.count { prefs.sourceDeleted(it) }
            if (deleted > 0) addView(pill("↺  " + S.restoreSources[l] + " ($deleted)") {
                Src.entries.forEach { prefs.setSourceDeleted(it, false) }; render()
            }, lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(8)))
        }, lp(top = dp(8)))

            }
            6 -> {
        section(S.permissions[l])
        col.addView(card().apply { Perms.panel(this@SettingsActivity, this) }, lp(top = dp(8)))

        col.addView(card().apply {
            addView(label(S.diagnosis[l]))
            prefs.lastAdhanEnd.split("|").takeIf { it.size == 3 }?.let { p ->
                val reason = S.endReasons[p[0].substringBefore(" ")]?.get(l) ?: p[0]
                val whenTxt = java.text.DateFormat.getDateTimeInstance(java.text.DateFormat.SHORT, java.text.DateFormat.SHORT).format(java.util.Date(p[2].toLongOrNull() ?: 0L))
                addView(text(S.lastAdhan[l].format(p[1].toIntOrNull() ?: 0, reason + if (p[0].contains(" ")) " " + p[0].substringAfter(" ") else "", whenTxt),
                    12f, C.muted, Fonts.light), lp(top = dp(10)))
            }
            addView(pill("✦  " + S.setupAgain[l]) {
                prefs.setupDone = false
                startActivity(Intent(this@SettingsActivity, SetupActivity::class.java))
            }, lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(10)))
        }, lp(top = dp(8)))
        // Nächster Gebetsruf
        val next = AlarmScheduler.reschedule(this)
        if (next != null) {
            val f = DateTimeFormatter.ofPattern("EEE HH:mm", java.util.Locale.forLanguageTag(l.id))
            col.addView(
                text(S.nextAdhan[l].format(S.prayerNames[next.prayer][l] + " · " + next.time.format(f)), 13f, C.muted, Fonts.light, Gravity.CENTER),
                lp(top = dp(20))
            )
        }
        col.addView(text("Adhan-Clock-oeka · " + (try { packageManager.getPackageInfo(packageName, 0).versionName } catch (_: Exception) { "" }), 11f, C.faint, Fonts.light, Gravity.CENTER), lp(top = dp(8)))

            }
            7 -> renderRamadan()
            else -> {
        // ---------------- Übersicht: sieben Themen
        val tiles = listOf(
            Triple(1, "◐", S.pageDisplay), Triple(2, "◷", S.pageTimes), Triple(3, "🔔", S.pageAdhan),
            Triple(4, "✦", S.pageAdhkar), Triple(7, "☾", S.pageRamadan), Triple(5, "❖", S.pageContent), Triple(6, "⚙", S.pageSystem),
        )
        for ((p, sym, title) in tiles) {
            col.addView(card(16).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                addView(text(sym, 24f, C.gold, Fonts.regular, Gravity.CENTER), LinearLayout.LayoutParams(dp(44), -2))
                val tx = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.VERTICAL }
                tx.addView(text(title[l], 17f, C.cream, Fonts.medium))
                tx.addView(text(S.pageHints[p - 1][l], 12f, C.muted, Fonts.light))
                addView(tx, LinearLayout.LayoutParams(0, -2, 1f).apply { leftMargin = dp(8) })
                addView(text("›", 26f, C.gold, Fonts.light))
                clickableRipple(dp(18).toFloat())
                setOnClickListener { startActivity(Intent(this@SettingsActivity, SettingsActivity::class.java).putExtra(EXTRA_PAGE, p)) }
            }, lp(top = dp(10)))
        }

            }
        }
        scroll.post { scroll.scrollTo(0, scrollY) }
    }

    // ---------------------------------------------------------------- Seite „Ramadan“

    /** Ramadan-Modus: auf breiten Bildschirmen drei Spalten, sonst untereinander. */
    private fun renderRamadan() {
        val l = prefs.lang
        val page = col
        val today = java.time.LocalDate.now()
        val columns = if (resources.configuration.screenWidthDp >= 1000) 3 else 1
        val cols = if (columns == 1) listOf(page) else {
            val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            page.addView(row)
            List(columns) { i ->
                LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
                    .also { row.addView(it, LinearLayout.LayoutParams(0, -2, 1f).apply { if (i > 0) marginStart = dp(16) }) }
            }
        }
        fun block(column: Int, title: String, fill: LinearLayout.() -> Unit) {
            col = cols[column.coerceAtMost(columns - 1)]
            section(title)
            col.addView(card().apply(fill), lp(top = dp(8)))
        }
        fun info(s: String) = text(s, 12f, C.muted, Fonts.light)

        block(0, S.ramadanSection[l]) {
            addView(segmented(S.ramadanModes.map { it[l] }, prefs.ramadanMode) { prefs.ramadanMode = it; changed() })
            val running = Ramadan.day(prefs, today)
            addView(text(when {
                prefs.ramadanMode == Ramadan.OFF -> S.ramadanOffInfo[l]
                prefs.ramadanMode == Ramadan.ON -> S.ramadanOnInfo[l]
                running != null -> S.ramadanRunning[l].format(running.day, running.length)
                else -> S.ramadanStarts[l].format(Ramadan.nextStart(prefs, today)?.let { S.gregorian(it, l) } ?: "–")
            }, 13f, C.teal, Fonts.regular), lp(top = dp(10)))
            if (prefs.ramadanMode != Ramadan.OFF) {
                val year = Ramadan.shiftYear(prefs, today)
                addView(stepper(S.ramadanShift[l], prefs.ramadanShift(year), -2, 2, 1) { prefs.setRamadanShift(year, it); changed() }, lp(top = dp(8)))
                addView(info(S.ramadanShiftInfo[l]))
            }
        }
        if (prefs.ramadanMode == Ramadan.OFF) { col = page; return }

        block(0, S.ramadanDisplay[l]) {
            addView(switchRow(S.ramadanHeader[l], prefs.ramadanHeader) { prefs.ramadanHeader = it })
            addView(label(S.ramadanCountdown[l]), lp(top = dp(8)))
            addView(segmented(S.ramadanCountdowns.map { it[l] }, prefs.ramadanCountdown) { prefs.ramadanCountdown = it; render() }, lp(top = dp(6)))
            addView(info(S.ramadanCountdownInfo[l]), lp(top = dp(6)))
            addView(switchRow(S.ramadanRest[l], prefs.ramadanRest) { prefs.ramadanRest = it }, lp(top = dp(6)))
            addView(stepper(S.imsakBefore[l], prefs.imsakMinutes, 0, 30, 1) { prefs.imsakMinutes = it; changed() })
            addView(info(S.imsakInfo[l]))
        }

        block(1, S.sahurAlarm[l]) {
            addView(switchRow(S.sahurAlarm[l], prefs.sahurOn) { prefs.sahurOn = it; changed() })
            if (prefs.sahurOn) {
                addView(stepper(S.sahurBefore[l], prefs.sahurMinutes, 10, 180, 5) { prefs.sahurMinutes = it; changed() })
                Ramadan.nextSahur(prefs, java.time.ZonedDateTime.now())?.let {
                    addView(info(S.nextAlarmAt[l].format(S.gregorian(it.toLocalDate(), l) + " · " + it.format(DateTimeFormatter.ofPattern("HH:mm")))))
                }
                addView(label(S.tone[l]), lp(top = dp(10)))
                addView(soundRow(SAHUR_SLOT, prefs.sahurName ?: S.defaultSound[l]), lp(top = dp(4)))
                addView(volumeSlider(prefs.sahurVolume) { prefs.sahurVolume = it }, lp(top = dp(4)))
                addView(switchRow(S.gradual[l], prefs.sahurGradual) { prefs.sahurGradual = it })
                addView(stepper(S.snoozeMin[l], prefs.sahurSnooze, 5, 30, 5) { prefs.sahurSnooze = it })
                addView(switchRow(S.clapStops[l], prefs.sahurClap) { on ->
                    if (on && checkSelfPermission(Manifest.permission.RECORD_AUDIO) != android.content.pm.PackageManager.PERMISSION_GRANTED)
                        requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), reqMicSahur)
                    else prefs.sahurClap = on
                })
                addView(pill("▶  " + S.testAlarm[l]) {
                    preview(null)
                    SahurService.ring(this@SettingsActivity, System.currentTimeMillis() + prefs.sahurMinutes * 60_000L, fromAlarm = false)
                }, lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(10)))
            }
        }

        block(0, S.iftar[l]) {
            addView(switchRow(S.iftarScreen[l], prefs.iftarOn) { prefs.iftarOn = it; changed() })
            if (prefs.iftarOn) {
                addView(label(S.dua[l]), lp(top = dp(8)))
                addView(segmented(S.iftarDuaNames.map { it[l] }, prefs.iftarDua) { prefs.iftarDua = it; render() }, lp(top = dp(6)))
                addView(stepper(S.staysVisible[l], prefs.iftarMinutes, 5, 60, 5) { prefs.iftarMinutes = it }, lp(top = dp(6)))
                addView(info(S.iftarAdhanInfo[l]))
                addView(pill(S.iftarPreview[l]) { startActivity(Intent(this@SettingsActivity, IftarActivity::class.java)) },
                    lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(10)))
            }
        }

        block(1, S.tarawih[l]) {
            addView(switchRow(S.tarawihHint[l], prefs.tarawihOn) { prefs.tarawihOn = it; changed() })
            if (prefs.tarawihOn) {
                addView(stepper(S.tarawihAfter[l], prefs.tarawihMinutes, 0, 90, 5) { prefs.tarawihMinutes = it; changed() })
                addView(switchRow(S.tarawihSound[l], prefs.tarawihSound) { prefs.tarawihSound = it; render() })
                if (prefs.tarawihSound) {
                    addView(volumeSlider(prefs.tarawihVolume) { prefs.tarawihVolume = it })
                    addView(pill("▶") { SahurService.tarawihTone(this@SettingsActivity) }, lp(LinearLayout.LayoutParams.WRAP_CONTENT, top = dp(4)))
                }
            }
        }

        block(2, S.lastTen[l]) {
            addView(switchRow(S.lastTenHint[l], prefs.lastTenOn) { prefs.lastTenOn = it; render() })
            if (prefs.lastTenOn) addView(segmented(S.lastTenModes.map { it[l] }, if (prefs.lastTenAll) 1 else 0) { prefs.lastTenAll = it == 1; render() }, lp(top = dp(6)))
        }

        block(2, S.dailyImpulses[l]) {
            addView(switchRow(S.ramadanImpulses[l], prefs.ramadanImpulses) { prefs.ramadanImpulses = it; render() })
            if (prefs.ramadanImpulses) addView(segmented(S.impulseModes.map { it[l] }, if (prefs.impulsesMixed) 1 else 0) { prefs.impulsesMixed = it == 1; render() }, lp(top = dp(6)))
        }

        block(2, S.decorTitle[l]) {
            val row = LinearLayout(this@SettingsActivity).apply {
                orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                clickableRipple(dp(12).toFloat())
                setOnClickListener { startActivity(Intent(this@SettingsActivity, DesignActivity::class.java).putExtra(DesignActivity.EXTRA_DECOR, true)) }
            }
            val tx = LinearLayout(this@SettingsActivity).apply { orientation = LinearLayout.VERTICAL }
            tx.addView(text(S.decorModesLong[prefs.decorMode][l], 15f, C.cream, Fonts.regular))
            tx.addView(info(S.designPage[l]))
            row.addView(tx, LinearLayout.LayoutParams(0, -2, 1f))
            row.addView(text(if (l == Lang.AR) "‹" else "›", 26f, C.gold, Fonts.light))
            addView(row)
        }

        block(2, S.eidSection[l]) {
            addView(switchRow(S.eidGreeting[l], prefs.eidOn) { prefs.eidOn = it; render() })
            if (prefs.eidOn) addView(stepper(S.eidDaysLabel[l], prefs.eidDays, 1, 4, 1) { prefs.eidDays = it })
        }
        col = page
    }

    private fun changed() {
        AlarmScheduler.reschedule(this)
        render()
    }

    private fun loadMosque(url: String, name: String?) {
        val l = prefs.lang
        Toast.makeText(this, S.downloading[l], Toast.LENGTH_SHORT).show()
        MosqueCalendar.fetch(this, url, name) { n ->
            if (n == null) Toast.makeText(this, S.mosqueFailed[l], Toast.LENGTH_LONG).show()
            else {
                prefs.useMosque = true
                Toast.makeText(this, S.mosqueLoaded[l].format(n), Toast.LENGTH_SHORT).show()
            }
            changed()
        }
    }

    private fun addSourceDialog() {
        val l = prefs.lang
        val name = edit(S.sourceName[l], InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_WORDS)
        val url = edit("https://…", InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_URI)
        val wrap = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL; setPadding(dp(20), dp(8), dp(20), 0)
            addView(text(S.sourceUrlHint[l], 12f, C.muted, Fonts.light))
            addView(name, lp(top = dp(10)))
            addView(url, lp(top = dp(8)))
        }
        AlertDialog.Builder(this, dialogStyle())
            .setTitle(S.addSource[l])
            .setView(ScrollView(this).apply { addView(wrap) })
            .setNegativeButton(S.cancel[l], null)
            .setPositiveButton(S.ok[l]) { _, _ ->
                val u = url.text.toString().trim()
                if (!u.startsWith("https://", true)) {
                    Toast.makeText(this, S.httpsOnly[l], Toast.LENGTH_LONG).show(); return@setPositiveButton
                }
                Toast.makeText(this, S.downloading[l], Toast.LENGTH_SHORT).show()
                CustomSources.add(this, name.text.toString().trim(), u) { n ->
                    Toast.makeText(this, if (n > 0) S.sourceLoaded[l].format(n) else S.sourceFailed[l], Toast.LENGTH_LONG).show()
                    render()
                }
            }.show()
    }

    /** Anzahl der Inhalte (Impulse + Adhkar), die eine Quelle verwenden. */
    private fun sourceCount(src: Src): Int {
        val all = DailyContent.quran.map { it.source } + DailyContent.hadith.map { it.source } + RamadanContent.items.map { it.source } +
            (Adhkar.atAdhan + P.SALAH.flatMap { Adhkar.afterSalah(it) }.distinct()).map { it.source }
        return all.count { src in Src.parse(it) }
    }

    /** Vorschau-Kachel für ein Design. */
    // ---------------------------------------------------------------- Bausteine

    private fun section(title: String) {
        col.addView(text(title.uppercase(), 12f, C.gold, Fonts.medium).apply { letterSpacing = 0.16f }, lp(top = dp(24)))
    }

    private fun label(s: String): TextView = text(s, 13f, C.muted, Fonts.medium)

    private fun edit(hint: String, type: Int): EditText = EditText(this).apply {
        this.hint = hint
        inputType = type
        setTextColor(C.cream)
        setHintTextColor(C.faint)
        textSize = 15f
        background = roundRect(alpha(C.cream, 18), dp(12).toFloat(), C.cardStroke, dp(1))
        setPadding(dp(12), dp(10), dp(12), dp(10))
        isSingleLine = true
    }

    private fun switchRow(label: String, value: Boolean, onChange: (Boolean) -> Unit): View {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
            setPadding(0, dp(6), 0, dp(6))
        }
        row.addView(text(label, 15f, C.cream, Fonts.light), LinearLayout.LayoutParams(0, -2, 1f))
        val sw = Switch(this).apply {
            isChecked = value
            thumbTintList = goldTint
            trackTintList = ColorStateList(
                arrayOf(intArrayOf(android.R.attr.state_checked), intArrayOf()),
                intArrayOf(alpha(C.gold, 128), alpha(C.faint, 96))
            )
            setOnCheckedChangeListener { _: CompoundButton, c: Boolean -> onChange(c) }
        }
        row.addView(sw)
        return row
    }

    private fun radio(options: List<String>, selected: Int, onSelect: (Int) -> Unit): RadioGroup {
        val g = RadioGroup(this)
        options.forEachIndexed { i, s ->
            val rb = RadioButton(this).apply {
                id = View.generateViewId()
                text = s
                setTextColor(C.cream)
                textSize = 15f
                buttonTintList = goldTint
                isChecked = i == selected
                setPadding(dp(6), dp(6), 0, dp(6))
                setOnClickListener { if (i != selected) onSelect(i) }
            }
            g.addView(rb)
        }
        return g
    }

    private fun segmented(options: List<String>, selected: Int, onSelect: (Int) -> Unit): View {
        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        options.forEachIndexed { i, s ->
            val sel = i == selected
            val v = text(s, 14f, if (sel) C.onAccent else C.cream, Fonts.medium, Gravity.CENTER).apply {
                background = roundRect(if (sel) C.gold else Color.TRANSPARENT, dp(16).toFloat(), if (sel) C.gold else C.cardStroke, dp(1))
                setPadding(dp(6), dp(10), dp(6), dp(10))
                setOnClickListener { if (!sel) onSelect(i) }
            }
            row.addView(v, LinearLayout.LayoutParams(0, -2, 1f).apply { if (i > 0) leftMargin = dp(8) })
        }
        return row
    }

    /** Lautstärke als Ziehbalken (0–100 %, in 5er-Schritten), Wert rechts daneben. */
    private fun volumeSlider(value: Int, onChange: (Int) -> Unit): View {
        val l = prefs.lang
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
            setPadding(0, dp(2), 0, dp(2))
        }
        row.addView(text("🔊", 16f, C.cream, Fonts.regular).apply { contentDescription = S.volume[l] })
        val valueView = text("$value %", 15f, C.gold, Fonts.medium, Gravity.END).apply { fontFeatureSettings = "tnum" }
        val bar = android.widget.SeekBar(this).apply {
            max = 20 // 5er-Schritte
            progress = (value / 5).coerceIn(0, 20)
            progressTintList = ColorStateList.valueOf(C.gold)
            thumbTintList = ColorStateList.valueOf(C.gold)
            progressBackgroundTintList = ColorStateList.valueOf(C.faint)
            contentDescription = S.volume[l]
            setOnSeekBarChangeListener(object : android.widget.SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(sb: android.widget.SeekBar, p: Int, fromUser: Boolean) {
                    valueView.text = "${p * 5} %"
                    if (fromUser) onChange(p * 5)
                }
                override fun onStartTrackingTouch(sb: android.widget.SeekBar) {}
                override fun onStopTrackingTouch(sb: android.widget.SeekBar) {}
            })
        }
        row.addView(bar, LinearLayout.LayoutParams(0, dp(40), 1f).apply { leftMargin = dp(6) })
        row.addView(valueView, LinearLayout.LayoutParams(dp(56), -2))
        return row
    }

    private fun stepper(label: String, value: Int, min: Int, max: Int, step: Int, onChange: (Int) -> Unit): View {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
            setPadding(0, dp(4), 0, dp(4))
        }
        row.addView(text(label, 15f, C.cream, Fonts.light), LinearLayout.LayoutParams(0, -2, 1f))
        var v = value
        val valueView = text(if (v > 0 && min < 0) "+$v" else "$v", 16f, C.gold, Fonts.medium, Gravity.CENTER).apply {
            fontFeatureSettings = "tnum"
        }
        fun btn(sym: String, delta: Int) = text(sym, 20f, C.gold, Fonts.light, Gravity.CENTER).apply {
            background = roundRect(Color.TRANSPARENT, dp(18).toFloat(), C.cardStroke, dp(1))
            setOnClickListener {
                val nv = (v + delta).coerceIn(min, max)
                if (nv != v) {
                    v = nv
                    valueView.text = if (v > 0 && min < 0) "+$v" else "$v"
                    onChange(v)
                }
            }
        }
        row.addView(btn("−", -step), LinearLayout.LayoutParams(dp(36), dp(36)))
        row.addView(valueView, LinearLayout.LayoutParams(dp(48), -2))
        row.addView(btn("+", step), LinearLayout.LayoutParams(dp(36), dp(36)))
        return row
    }

    /** Zeile für einen Gebetsruf: [slot] = -1 für Standard, sonst Gebetsindex. */
    private fun soundRow(slot: Int, name: String): View {
        val l = prefs.lang
        val box = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        box.addView(text("♪  $name", 14f, C.cream, Fonts.regular).apply { maxLines = 2 })
        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        row.addView(pill(S.choose[l], filled = true) { chooseSound(slot) })
        row.addView(pill("▶") {
            if (slot == SAHUR_SLOT) preview(prefs.sahurUri ?: android.media.RingtoneManager.getDefaultUri(android.media.RingtoneManager.TYPE_ALARM)?.toString())
            else if (isAdhkar(slot)) preview(prefs.adhkarUri(slot - ADHKAR_SLOT))
            else AdhanService.start(this, if (slot < 0) P.DHUHR else slot, false)
        }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
        row.addView(pill("■") { preview(null); if (slot != SAHUR_SLOT) AdhanService.stop(this) }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
        row.addView(pill("✕") {
            preview(null); if (slot != SAHUR_SLOT) AdhanService.stop(this)
            setSound(slot, null, null)
        }, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
        val hs = android.widget.HorizontalScrollView(this).apply { isHorizontalScrollBarEnabled = false; addView(row) }
        box.addView(hs, lp(top = dp(6)))
        return box
    }

    private fun setSound(slot: Int, uri: String?, name: String?) {
        if (slot < 0) { prefs.adhanUri = uri; prefs.adhanName = name }
        else if (slot == SAHUR_SLOT) prefs.setSahurSound(uri, name)
        else if (isAdhkar(slot)) prefs.setAdhkarSound(slot - ADHKAR_SLOT, uri, name)
        else prefs.setPrayerSound(slot, uri, name)
        render()
    }

    /** Auswahl-Dialog: eigene Aufnahmen, Vorschläge, Datei, Link oder neue Aufnahme. */
    private fun chooseSound(slot: Int) {
        val l = prefs.lang
        val wrap = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(20), dp(8), dp(20), dp(8)) }
        var dialog: android.app.Dialog? = null
        fun item(label: String, action: () -> Unit) {
            wrap.addView(text(label, 15f, C.cream, Fonts.regular).apply {
                setPadding(dp(4), dp(11), dp(4), dp(11))
                clickableRipple(dp(10).toFloat())
                setOnClickListener { dialog?.dismiss(); action() }
            })
        }
        fun head(t: String) = wrap.addView(text(t.uppercase(), 11f, C.gold, Fonts.medium).apply { letterSpacing = 0.12f }, lp(top = dp(12)))

        head(S.recordings[l])
        val recs = Recordings.list(this)
        if (recs.isEmpty()) wrap.addView(text(S.noRecordings[l], 13f, C.muted, Fonts.light), lp(top = dp(4)))
        recs.forEach { r -> item("🎙  " + r.name) { setSound(slot, r.uri, "🎙 " + r.name) } }
        item("●  " + S.newRecording[l]) { recordDialog(slot) }

        if (isAdhkar(slot)) {
            head(S.builtinAdhan[l])
            AdhanPresets.adhkarBuiltin[slot - ADHKAR_SLOT].forEach { b -> item("♪  " + b.title) { setSound(slot, b.uri(this), "♪ " + b.title) } }
        }
        if (!isAdhkar(slot)) {
            head(S.builtinAdhan[l])
            AdhanPresets.builtin.forEach { b -> item("♪  " + b.title) { setSound(slot, b.uri(this), "♪ " + b.title) } }
            head(S.presets[l])
            AdhanPresets.list.forEach { pr -> item("♪  " + pr.title) { startDownload(slot, pr.url, pr.title) } }
        }

        head(S.more[l])
        item("📁  " + S.fileFromPhone[l]) { pickAudio(when { slot < 0 -> reqAdhan; slot == SAHUR_SLOT -> reqSahur; slot >= ADHKAR_SLOT -> reqAdhkarBase + slot - ADHKAR_SLOT; else -> reqPrayerBase + slot }) }
        item("🔗  " + S.enterLink[l]) { askLink(slot) }
        if (!isAdhkar(slot)) item("⏰  " + S.defaultSound[l]) { setSound(slot, null, null) }
        else item("✕  " + S.adhkarNone[l]) { setSound(slot, null, null) }

        dialog = AlertDialog.Builder(this, dialogStyle())
            .setTitle(S.choose[l])
            .setView(ScrollView(this).apply { addView(wrap) })
            .setNegativeButton(S.cancel[l], null)
            .create()
        dialog.show()
    }

    private fun dialogStyle() = if (C.light) android.R.style.Theme_Material_Light_Dialog_Alert else android.R.style.Theme_Material_Dialog_Alert

    private var pendingRecordSlot: Int? = null

    /** Aufnahme-Dialog (max. 3 Minuten). [assignSlot] = Gebet, dem die Aufnahme direkt zugewiesen wird (oder null). */
    private fun recordDialog(assignSlot: Int?) {
        val l = prefs.lang
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
            pendingRecordSlot = assignSlot ?: Int.MIN_VALUE
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), reqMicRecord)
            return
        }
        val file = Recordings.newFile(this)
        var recorder: android.media.MediaRecorder? = null
        var startAt = 0L
        var recorded = false
        val handler = android.os.Handler(android.os.Looper.getMainLooper())

        val timer = text("0:00 / 3:00", 34f, C.cream, Fonts.light, Gravity.CENTER).apply { fontFeatureSettings = "tnum" }
        val status = text(S.recordHint[l], 13f, C.muted, Fonts.light, Gravity.CENTER)
        val name = edit(S.recordingName[l], InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_SENTENCES).apply { visibility = View.GONE }
        val btn = pill("●  " + S.startRecording[l], filled = true) {}
        val wrap = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL; setPadding(dp(20), dp(12), dp(20), dp(4))
            addView(timer); addView(status, lp(top = dp(4)))
            addView(btn, LinearLayout.LayoutParams(-2, -2).apply { gravity = Gravity.CENTER_HORIZONTAL; topMargin = dp(14) })
            addView(name, lp(top = dp(14)))
        }
        lateinit var dialog: AlertDialog
        val tick = object : Runnable {
            override fun run() {
                val ms = System.currentTimeMillis() - startAt
                val sec = (ms / 1000).toInt().coerceAtMost(Recordings.MAX_MS / 1000)
                timer.text = "%d:%02d / 3:00".format(sec / 60, sec % 60)
                if (recorder != null) handler.postDelayed(this, 250)
            }
        }
        fun stopRec() {
            val r = recorder ?: return
            recorder = null
            handler.removeCallbacks(tick)
            try { r.stop(); recorded = true } catch (_: Exception) { recorded = false; file.delete() }
            r.release()
            btn.text = "●  " + S.recordAgain[l]
            status.text = if (recorded) S.recordDone[l] else S.recordFailed[l]
            name.visibility = if (recorded) View.VISIBLE else View.GONE
            dialog.getButton(AlertDialog.BUTTON_POSITIVE)?.isEnabled = recorded
        }
        btn.setOnClickListener {
            if (recorder != null) { stopRec(); return@setOnClickListener }
            try {
                file.delete()
                val r = Recordings.recorder(this, file)
                r.setOnInfoListener { _, what, _ ->
                    if (what == android.media.MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED) stopRec()
                }
                r.start()
                recorder = r
                recorded = false
                startAt = System.currentTimeMillis()
                btn.text = "■  " + S.stopRecording[l]
                status.text = S.recording[l]
                name.visibility = View.GONE
                dialog.getButton(AlertDialog.BUTTON_POSITIVE)?.isEnabled = false
                handler.post(tick)
            } catch (e: Exception) {
                status.text = S.recordFailed[l]
            }
        }
        dialog = AlertDialog.Builder(this, dialogStyle())
            .setTitle(S.newRecording[l])
            .setView(wrap)
            .setNegativeButton(S.cancel[l]) { _, _ -> }
            .setPositiveButton(S.save[l]) { _, _ ->
                val rec = Recordings.add(this, file, name.text.toString().trim())
                if (assignSlot != null) setSound(assignSlot, rec.uri, "🎙 " + rec.name) else render()
            }
            .create()
        dialog.setOnDismissListener {
            if (recorder != null) { try { recorder?.stop() } catch (_: Exception) {}; recorder?.release(); recorder = null; file.delete() }
            handler.removeCallbacksAndMessages(null)
            if (Recordings.list(this).none { it.file == file }) file.delete()
        }
        dialog.show()
        dialog.getButton(AlertDialog.BUTTON_POSITIVE)?.isEnabled = false
    }

    private var previewPlayer: android.media.MediaPlayer? = null

    private fun preview(uri: String?) {
        previewPlayer?.release(); previewPlayer = null
        if (uri == null) return
        try {
            previewPlayer = android.media.MediaPlayer().apply {
                setDataSource(this@SettingsActivity, Uri.parse(uri))
                setOnCompletionListener { it.release(); if (previewPlayer === it) previewPlayer = null }
                prepare(); start()
            }
        } catch (_: Exception) {}
    }


    /** Dialog für einen direkten Audio-Link. */
    private fun askLink(slot: Int) {
        val l = prefs.lang
        val input = edit("https://…/adhan.mp3", InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_URI)
        val wrap = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(8), dp(20), 0)
        }
        val dialog: AlertDialog
        wrap.addView(text(S.linkHint[l], 12f, C.muted, Fonts.light), lp(top = dp(2)))
        wrap.addView(input, lp(top = dp(8)))
        dialog = AlertDialog.Builder(this, dialogStyle())
            .setTitle(S.enterLink[l])
            .setView(ScrollView(this).apply { addView(wrap) })
            .setNegativeButton(S.cancel[l], null)
            .setPositiveButton(S.ok[l]) { _, _ ->
                val url = input.text.toString().trim()
                when {
                    url.isBlank() -> {}
                    AudioDownloader.isYouTube(url) ->
                        Toast.makeText(this, S.youtubeNotSupported[l], Toast.LENGTH_LONG).show()
                    !url.startsWith("https://", ignoreCase = true) ->
                        Toast.makeText(this, S.httpsOnly[l], Toast.LENGTH_LONG).show()
                    else -> startDownload(slot, url, AudioDownloader.nameFrom(url))
                }
            }
            .create()
        dialog.show()
    }

    private fun startDownload(slot: Int, url: String, name: String) {
        val l = prefs.lang
        Toast.makeText(this, S.downloading[l], Toast.LENGTH_SHORT).show()
        AudioDownloader.download(this, url, when { slot < 0 -> "default"; slot == SAHUR_SLOT -> "sahur"; slot >= ADHKAR_SLOT -> "adhkar_" + (slot - ADHKAR_SLOT); else -> slot.toString() }) { file ->
            if (file == null) {
                Toast.makeText(this, S.downloadFailed[l], Toast.LENGTH_LONG).show()
            } else {
                Toast.makeText(this, S.downloadOk[l], Toast.LENGTH_SHORT).show()
                setSound(slot, file, name)
            }
        }
    }

    // ---------------------------------------------------------------- Aktionen

    private fun pickAudio(req: Int) {
        val i = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "audio/*"
        }
        try { startActivityForResult(i, req) } catch (_: Exception) {}
    }

    @Deprecated("Framework-API ohne AndroidX")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) return
        try {
            contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        } catch (_: Exception) {}
        val name = displayName(uri)
        when (requestCode) {
            reqAdhan -> setSound(-1, uri.toString(), name)
            in reqPrayerBase..reqPrayerBase + 5 -> setSound(requestCode - reqPrayerBase, uri.toString(), name)
            reqSahur -> setSound(SAHUR_SLOT, uri.toString(), name)
            reqAdhkarBase, reqAdhkarBase + 1 -> setSound(ADHKAR_SLOT + requestCode - reqAdhkarBase, uri.toString(), name)
        }
    }

    private fun displayName(uri: Uri): String = try {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
            if (c.moveToFirst()) c.getString(0) else null
        } ?: uri.lastPathSegment ?: "Audio"
    } catch (_: Exception) {
        uri.lastPathSegment ?: "Audio"
    }

    private fun locateNow() {
        val l = prefs.lang
        if (!LocationHelper.hasPermission(this)) {
            requestPermissions(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION), reqLocation)
            return
        }
        Toast.makeText(this, S.locating[l], Toast.LENGTH_SHORT).show()
        LocationHelper.locate(this) { loc ->
            if (loc == null) {
                Toast.makeText(this, S.locationFailed[l], Toast.LENGTH_LONG).show()
            } else {
                setLocation(loc.latitude, loc.longitude, "", auto = true)
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        val micOk = checkSelfPermission(Manifest.permission.RECORD_AUDIO) == android.content.pm.PackageManager.PERMISSION_GRANTED
        when {
            requestCode == reqLocation && LocationHelper.hasPermission(this) -> locateNow()
            requestCode == reqMicRecord && micOk -> {
                val slot = pendingRecordSlot
                pendingRecordSlot = null
                recordDialog(if (slot == null || slot == Int.MIN_VALUE) null else slot)
            }
            requestCode == reqMicSahur -> { prefs.sahurClap = micOk; render() }
            requestCode == reqMicClap -> { prefs.clapToStop = micOk; render() }
            else -> render()
        }
    }

    private fun searchCity(q: String, results: LinearLayout) {
        val l = prefs.lang
        if (q.isBlank()) return
        results.removeAllViews()
        results.addView(text("…", 14f, C.muted, Fonts.light), lp(top = dp(6)))
        LocationHelper.search(this, q.trim()) { list ->
            results.removeAllViews()
            if (list.isEmpty()) {
                results.addView(text(S.locationFailed[l], 14f, C.muted, Fonts.light), lp(top = dp(6)))
            }
            list.filter { it.hasLatitude() && it.hasLongitude() }.forEach { a ->
                val name = LocationHelper.label(a)
                results.addView(text("›  $name", 15f, C.cream, Fonts.regular).apply {
                    setPadding(dp(8), dp(10), dp(8), dp(10))
                    clickableRipple(dp(10).toFloat())
                    setOnClickListener { setLocation(a.latitude, a.longitude, name, auto = false) }
                })
            }
        }
    }

    private fun setLocation(lat: Double, lng: Double, name: String, auto: Boolean) {
        val l = prefs.lang
        prefs.lat = lat
        prefs.lng = lng
        prefs.place = name
        prefs.autoLocation = auto
        changed()
        if (name.isBlank()) {
            LocationHelper.placeName(this, lat, lng) { n ->
                if (n != null) {
                    prefs.place = n
                    render()
                }
                Toast.makeText(this, S.locationSet[l].format(n ?: "%.3f, %.3f".format(lat, lng)), Toast.LENGTH_SHORT).show()
            }
        } else {
            Toast.makeText(this, S.locationSet[l].format(name), Toast.LENGTH_SHORT).show()
        }
    }
}
