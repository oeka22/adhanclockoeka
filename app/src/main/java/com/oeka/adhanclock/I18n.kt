package com.oeka.adhanclock

import java.time.chrono.HijrahDate
import java.time.temporal.ChronoField

enum class Lang(val id: String, val label: String) {
    DE("de", "Deutsch"), TR("tr", "Türkçe"), EN("en", "English"), AR("ar", "العربية");

    companion object {
        fun byId(id: String?): Lang = entries.firstOrNull { it.id == id } ?: DE
    }
}

/** Ein Text in vier Sprachen; Arabisch kommt aus [Arabic.map] (Schlüssel = englischer Text). */
class T(val de: String, val tr: String, val en: String) {
    operator fun get(l: Lang): String = when (l) {
        Lang.DE -> de
        Lang.TR -> tr
        Lang.EN -> en
        Lang.AR -> Arabic.map[en] ?: en
    }
}

/** Oberflächentexte. */
object S {
    val prayerNames = arrayOf(
        T("Fajr", "İmsak", "Fajr"),
        T("Sonnenaufgang", "Güneş", "Sunrise"),
        T("Dhuhr", "Öğle", "Dhuhr"),
        T("Asr", "İkindi", "Asr"),
        T("Maghrib", "Akşam", "Maghrib"),
        T("Isha", "Yatsı", "Isha"),
    )
    val prayerArabic = arrayOf("الفجر", "الشروق", "الظهر", "العصر", "المغرب", "العشاء")

    val nextPrayer = T("Nächstes Gebet", "Sıradaki vakit", "Next prayer")
    val remaining = T("verbleibend", "kaldı", "remaining")
    val morningImpulse = T("Impuls am Morgen", "Sabah tefekkürü", "Morning reflection")
    val eveningImpulse = T("Impuls am Abend", "Akşam tefekkürü", "Evening reflection")
    val quran = T("Koran", "Kur'an", "Qur'an")
    val hadith = T("Hadith", "Hadis", "Hadith")
    val openAdhkar = T("Adhkar & Sunnah zum Gebet", "Namaz zikirleri ve sünnetler", "Adhkar & Sunnah for this prayer")
    val settings = T("Einstellungen", "Ayarlar", "Settings")
    val noLocation = T(
        "Kein Standort gesetzt – tippe hier, um ihn festzulegen.",
        "Konum ayarlanmadı – ayarlamak için dokun.",
        "No location set – tap here to set it."
    )
    val timeFor = T("Zeit für %s", "%s vakti", "Time for %s")
    val adhanPlaying = T("Gebetsruf läuft", "Ezan okunuyor", "Adhan playing")
    val stop = T("Stopp", "Durdur", "Stop")
    val tapForAdhkar = T(
        "Tippen für Adhkar und Sunnah-Gebete",
        "Zikirler ve sünnetler için dokun",
        "Tap for adhkar and sunnah prayers"
    )
    val reminderIn = T("%s in %d Minuten", "%s vaktine %d dakika", "%s in %d minutes")
    val adhanOn = T("Gebetsruf an", "Ezan açık", "Adhan on")
    val adhanOff = T("Gebetsruf aus", "Ezan kapalı", "Adhan off")

    // Adhkar-Bildschirm
    val atAdhan = T("Beim Gebetsruf", "Ezan okunurken", "During the adhan")
    val sunnahPrayers = T("Sunnah-Gebete", "Sünnet namazları", "Sunnah prayers")
    val afterSalah = T("Nach dem Gebet", "Namazdan sonra", "After the prayer")
    val tapToCount = T(
        "Bei jeder Wiederholung einmal auf die Karte tippen.",
        "Her tekrarda karta bir kez dokun.",
        "Tap the card once per repetition."
    )
    val reset = T("Zurücksetzen", "Sıfırla", "Reset")
    val source = T("Quelle", "Kaynak", "Source")

    // Einstellungen
    val language = T("Sprache", "Dil", "Language")
    val showTranslit = T("Umschrift anzeigen", "Okunuşu göster", "Show transliteration")
    val showArabic = T("Arabische Schrift anzeigen", "Arapça yazıyı göster", "Show Arabic script")
    val nowLabel = T("Jetzt", "Şimdi", "Now")
    val atLabel = T("%s um", "%s vakti", "%s at")
    val location = T("Standort", "Konum", "Location")
    val useGps = T("Aktuellen Standort verwenden", "Mevcut konumu kullan", "Use current location")
    val searchCity = T("Stadt suchen", "Şehir ara", "Search city")
    val cityHint = T("z. B. Köln", "örn. Köln", "e.g. Cologne")
    val manualCoords = T("Koordinaten (Breite, Länge)", "Koordinatlar (enlem, boylam)", "Coordinates (lat, lng)")
    val save = T("Übernehmen", "Uygula", "Apply")
    val method = T("Berechnungsmethode", "Hesaplama yöntemi", "Calculation method")
    val asrMadhhab = T("Asr-Berechnung", "İkindi hesabı", "Asr calculation")
    val asrStandard = T("Standard (Shafi'i, Maliki, Hanbali)", "Standart (Şafii, Maliki, Hanbeli)", "Standard (Shafi'i, Maliki, Hanbali)")
    val asrHanafi = T("Hanafi", "Hanefi (Asr-ı sani)", "Hanafi")
    val highLat = T("Regel für hohe Breiten", "Yüksek enlem kuralı", "High-latitude rule")
    val highLatNames = arrayOf(
        T("Winkelbasiert (empfohlen)", "Açıya dayalı (önerilen)", "Angle-based (recommended)"),
        T("Nachtmitte", "Gecenin ortası", "Middle of the night"),
        T("Ein Siebtel der Nacht", "Gecenin yedide biri", "One seventh of the night"),
        T("Keine", "Yok", "None"),
    )
    val offsets = T("Korrektur in Minuten", "Dakika düzeltmesi", "Adjustment in minutes")
    val adhanSection = T("Gebetsruf", "Ezan", "Adhan")
    val adhanFor = T("Gebetsruf bei", "Ezan okunacak vakitler", "Adhan for")
    val adhanSound = T("Gebetsruf-Audiodatei", "Ezan ses dosyası", "Adhan audio file")
    val fajrSound = T("Eigene Datei für Fajr", "İmsak için ayrı dosya", "Separate file for Fajr")
    val chooseFile = T("Datei wählen", "Dosya seç", "Choose file")
    val defaultSound = T("Standard-Weckton des Geräts", "Cihazın varsayılan alarm sesi", "Device default alarm sound")
    val sameAsOthers = T("Wie bei den anderen Gebeten", "Diğer vakitlerle aynı", "Same as other prayers")
    val test = T("Testen", "Dene", "Test")
    val reminderBefore = T("Vorab-Erinnerung (Minuten, 0 = aus)", "Önceden hatırlatma (dakika, 0 = kapalı)", "Reminder before (minutes, 0 = off)")
    val display = T("Anzeige", "Görünüm", "Display")
    val keepScreenOn = T("Bildschirm anlassen (Wanduhr-Modus)", "Ekranı açık tut (duvar saati)", "Keep screen on (wall clock mode)")
    val hijriOffset = T("Hijri-Datum Korrektur (Tage)", "Hicri tarih düzeltmesi (gün)", "Hijri date adjustment (days)")
    val permissions = T("Berechtigungen", "İzinler", "Permissions")
    val exactAlarmInfo = T(
        "Für pünktliche Gebetsrufe die Berechtigung „Wecker & Erinnerungen“ erlauben.",
        "Ezanın tam vaktinde okunması için „Alarmlar ve hatırlatıcılar“ iznini verin.",
        "Allow “Alarms & reminders” so the adhan plays exactly on time."
    )
    val openSettings = T("Erlauben", "İzin ver", "Allow")
    val batteryInfo = T(
        "Tipp: Akku-Optimierung für Adhan-Clock-oeka deaktivieren, damit der Gebetsruf zuverlässig kommt.",
        "İpucu: Ezanın güvenilir okunması için Adhan-Clock-oeka uygulamasında pil optimizasyonunu kapatın.",
        "Tip: disable battery optimisation for Adhan-Clock-oeka so the adhan is reliable."
    )
    val locating = T("Standort wird ermittelt …", "Konum belirleniyor …", "Locating …")
    val locationFailed = T("Standort nicht gefunden.", "Konum bulunamadı.", "Location not found.")
    val locationSet = T("Standort gesetzt: %s", "Konum ayarlandı: %s", "Location set: %s")
    val nextAdhan = T("Nächster Gebetsruf: %s", "Sıradaki ezan: %s", "Next adhan: %s")
    val audioHint = T(
        "Wähle eine MP3-Datei eines Gebetsrufs von deinem Gerät. Ohne Datei wird der Standard-Weckton verwendet.",
        "Cihazınızdan bir ezan MP3 dosyası seçin. Dosya seçilmezse varsayılan alarm sesi çalar.",
        "Pick an adhan MP3 from your device. Without a file the default alarm sound is used."
    )

    // Neu: Designs, Quellen, Audio-Links
    val design = T("Design", "Tasarım", "Design")
    val designPage = T("Designs", "Tasarımlar", "Designs")
    val designIntro = T(
        "Tippe auf eine Vorschau, um das Design zu übernehmen. Alle Funktionen bleiben in jedem Design gleich.",
        "Tasarımı uygulamak için bir önizlemeye dokunun. Tüm işlevler her tasarımda aynı kalır.",
        "Tap a preview to apply the design. All functions stay the same in every design."
    )
    val chooseDesign = T("Alle Designs ansehen ›", "Tüm tasarımları gör ›", "Browse all designs ›")
    val currentDesign = T("Aktuelles Design", "Geçerli tasarım", "Current design")
    val classicDesign = T("Klassisch", "Klasik", "Classic")
    val classicDesc = T(
        "Das bisherige Design mit Ring – mit 5 Farben und 4 Stilen.",
        "Halkalı önceki tasarım – 5 renk ve 4 stil ile.",
        "The original ring design – with 5 colours and 4 styles."
    )
    val newDesigns = T("Neue Designs", "Yeni tasarımlar", "New designs")
    val active = T("aktiv", "etkin", "active")
    val colors = T("Farben", "Renkler", "Colours")
    val sources = T("Quellen", "Kaynaklar", "Sources")
    val sourcesInfo = T(
        "Deaktivierte Quellen werden nicht mehr für Tagesimpulse und Adhkar verwendet. Ein Inhalt bleibt sichtbar, solange mindestens eine seiner Quellen aktiv ist.",
        "Kapatılan kaynaklar artık günlük tefekkür ve zikirler için kullanılmaz. Bir içerik, kaynaklarından en az biri açık olduğu sürece gösterilir.",
        "Disabled sources are no longer used for daily reflections and adhkar. An item stays visible as long as at least one of its sources is enabled."
    )
    val itemsCount = T("%d Inhalte", "%d içerik", "%d items")
    val allSourcesOff = T(
        "Alle Quellen für den Tagesimpuls sind deaktiviert.",
        "Günlük tefekkür için tüm kaynaklar kapalı.",
        "All sources for the daily reflection are disabled."
    )
    val defaultForAll = T("Standard für alle Gebete", "Tüm vakitler için varsayılan", "Default for all prayers")
    val perPrayer = T("Individuell je Gebet", "Vakte göre ayrı", "Individual per prayer")
    val useDefault = T("wie Standard", "varsayılan gibi", "same as default")
    val file = T("Datei", "Dosya", "File")
    val link = T("Link", "Bağlantı", "Link")
    val enterLink = T("Audio-Link eingeben", "Ses bağlantısı girin", "Enter audio link")
    val linkHint = T(
        "Direkter https-Link zu einer Audiodatei (z. B. …/adhan.mp3). Die Datei wird einmal heruntergeladen und offline abgespielt.",
        "Bir ses dosyasına doğrudan https bağlantısı (örn. …/ezan.mp3). Dosya bir kez indirilir ve çevrimdışı çalınır.",
        "Direct https link to an audio file (e.g. …/adhan.mp3). The file is downloaded once and played offline."
    )
    val downloading = T("Wird heruntergeladen …", "İndiriliyor …", "Downloading …")
    val downloadOk = T("Gebetsruf gespeichert", "Ezan kaydedildi", "Adhan saved")
    val downloadFailed = T(
        "Download fehlgeschlagen. Ist es ein direkter Link zu einer Audiodatei?",
        "İndirme başarısız. Bağlantı doğrudan bir ses dosyasına mı?",
        "Download failed. Is it a direct link to an audio file?"
    )
    val youtubeNotSupported = T(
        "YouTube-Links werden nicht unterstützt: YouTube erlaubt nicht, nur den Ton aus Videos abzuspielen. Bitte einen direkten Link zu einer MP3-Datei verwenden.",
        "YouTube bağlantıları desteklenmez: YouTube, videolardan yalnızca sesin çalınmasına izin vermez. Lütfen doğrudan bir MP3 bağlantısı kullanın.",
        "YouTube links are not supported: YouTube does not allow playing only the audio of videos. Please use a direct link to an MP3 file."
    )
    val httpsOnly = T("Bitte einen https-Link verwenden.", "Lütfen https bağlantısı kullanın.", "Please use an https link.")
    val cancel = T("Abbrechen", "İptal", "Cancel")
    val ok = T("OK", "Tamam", "OK")

    // Neu: Qibla, Anleitung, Anzeige, Vorschläge
    val qibla = T("Qibla-Kompass", "Kıble pusulası", "Qibla compass")
    val adhkarShort = T("Adhkar", "Zikirler", "Adhkar")
    val qiblaShort = T("Qibla", "Kıble", "Qibla")
    val qiblaInfo = T("Qibla: %d° · %,d km bis Mekka", "Kıble: %d° · Mekke'ye %,d km", "Qibla: %d° · %,d km to Makkah")
    val compassHint = T(
        "Handy flach halten und drehen, bis die Kaaba oben am Pfeil steht.",
        "Telefonu düz tut ve Kâbe oku üstteki işarete gelene kadar dön.",
        "Hold the phone flat and turn until the Kaaba points to the top marker."
    )
    val calibrate = T(
        "Kompass ungenau: Handy einige Male in Form einer liegenden 8 bewegen und von Metall/Magneten fernhalten.",
        "Pusula hassas değil: telefonu birkaç kez yatay 8 çizerek hareket ettir, metal ve mıknatıslardan uzak tut.",
        "Compass inaccurate: move the phone in a figure-8 a few times and keep it away from metal/magnets."
    )
    val noCompassData = T(
        "Der Kompass-Sensor liefert keine Daten. Bitte das Handy neu starten oder prüfen, ob eine Hülle mit Magnet stört.",
        "Pusula sensörü veri vermiyor. Telefonu yeniden başlat veya mıknatıslı kılıfın etkisini kontrol et.",
        "The compass sensor delivers no data. Restart the phone or check whether a magnetic case interferes."
    )
    val facingQibla = T("Richtung Qibla", "Kıble yönündesin", "Facing the qibla")
    val turnRight = T("%d° nach rechts drehen", "%d° sağa dön", "Turn %d° right")
    val turnLeft = T("%d° nach links drehen", "%d° sola dön", "Turn %d° left")
    val noCompass = T("Dieses Gerät hat keinen Kompass-Sensor.", "Bu cihazda pusula sensörü yok.", "This device has no compass sensor.")
    val guide = T("Gebetsanleitung", "Namaz rehberi", "Prayer guide")
    val guideShort = T("Anleitung", "Rehber", "Guide")
    val structure = T("Aufbau des %s-Gebets", "%s namazının yapısı", "Structure of the %s prayer")
    val rakat = T("Rakʿa", "rekât", "rak'ah")
    val wuduTitle = T("Gebetswaschung (Wudu)", "Abdest", "Ablution (wudu)")
    val salahTitle = T("So wird gebetet – Schritt für Schritt", "Namaz nasıl kılınır – adım adım", "How to pray – step by step")

    val ringBig = T("Großer Wert im Kreis", "Halkadaki büyük değer", "Large value in the ring")
    val ringOptions = arrayOf(
        T("Countdown bis zum Gebet", "Vakte kalan süre", "Countdown to prayer"),
        T("Uhrzeit des Gebets", "Vaktin saati", "Time of the prayer"),
        T("Aktuelle Uhrzeit", "Şu anki saat", "Current time"),
    )
    /** Design-Seite: was steht groß in der Mitte (gilt für alle Designs). */
    val leftLabel = T("Noch", "Kalan", "Left")
    val centerBig = T("Groß in der Mitte", "Ortada büyük", "Large in the middle")
    val centerOptions = arrayOf(
        T("Restzeit", "Kalan süre", "Time left"),
        T("Gebetszeit", "Vakit saati", "Prayer time"),
        T("Uhrzeit", "Saat", "Clock"),
    )
    val centerInfo = T(
        "Die Werte tauschen nur den Platz – die Schriftgröße bleibt an ihrer Position (Mitte groß, Seiten klein).",
        "Değerler yalnızca yer değiştirir – yazı boyutu konumunda kalır (ortası büyük, yanlar küçük).",
        "The values only swap places – the font size stays with its position (middle large, sides small)."
    )
    val headerClock = T("Uhrzeit oben anzeigen", "Saati üstte göster", "Show clock at the top")
    val showSeconds = T("Sekunden anzeigen", "Saniyeleri göster", "Show seconds")
    val clockSize = T("Größe der Uhrzeit oben", "Üstteki saatin boyutu", "Size of the top clock")
    val sizes = arrayOf(T("Klein", "Küçük", "Small"), T("Mittel", "Orta", "Medium"), T("Groß", "Büyük", "Large"))
    val at = T("um %s", "saat %s", "at %s")

    val presets = T("Vorschläge (Wikimedia Commons)", "Öneriler (Wikimedia Commons)", "Suggestions (Wikimedia Commons)")
    val presetInfo = T(
        "Frei lizenzierte Aufnahmen. Tippen lädt die Datei herunter. Lizenz und Urheber: Dateiseite auf commons.wikimedia.org.",
        "Serbest lisanslı kayıtlar. Dokununca dosya indirilir. Lisans ve sahibi: commons.wikimedia.org dosya sayfası.",
        "Freely licensed recordings. Tap to download. Licence and author: file page on commons.wikimedia.org."
    )
    val orOwnLink = T("Oder eigener Link:", "Veya kendi bağlantın:", "Or your own link:")

    // Neu: Stil, Adhan-Bildschirm, Aufnahmen, Quellen
    val styleLabel = T("Stil", "Stil", "Style")
    val choose = T("Auswählen", "Seç", "Choose")
    val more = T("Weitere", "Diğer", "More")
    val fileFromPhone = T("Datei vom Handy …", "Telefondan dosya …", "File from phone …")
    val clapHint = T("3× klatschen zum Stoppen", "Durdurmak için 3 kez alkışla", "Clap 3× to stop")
    val clapSetting = T("Gebetsruf durch 3× Klatschen stoppen", "Ezanı 3 kez alkışlayarak durdur", "Stop the adhan by clapping 3×")
    val clapInfo = T(
        "Funktioniert, solange der Gebetsruf läuft und die App (Glocke oder Startseite) sichtbar ist. Das Mikrofon hört nur in dieser Zeit zu; nichts wird gespeichert. Bei sehr lautem Gebetsruf direkt neben dem Gerät kann die Erkennung unzuverlässig sein.",
        "Ezan çalarken ve uygulama (zil veya ana ekran) görünürken çalışır. Mikrofon yalnızca bu sırada dinler; hiçbir şey kaydedilmez. Ezan cihazın hemen yanında çok yüksek sesle çalıyorsa algılama güvenilir olmayabilir.",
        "Works while the adhan is playing and the app (bell or home screen) is visible. The microphone only listens during that time; nothing is stored. With a very loud adhan right next to the device detection may be unreliable."
    )
    val adhkarPlaying = T("Adhkar läuft", "Ezkâr okunuyor", "Adhkar playing")
    val builtinAdhan = T("In der App enthalten", "Uygulamada mevcut", "Included in the app")
    val adhkarAudioSection = T("Adhkar nach dem Gebetsruf (Morgen & Abend)", "Ezandan sonra ezkâr (sabah ve akşam)", "Adhkar after the adhan (morning & evening)")
    val adhkarAudioInfo = T(
        "Nach dem Gebetsruf zu Fajr (Morgen-Adhkar) und Maghrib (Abend-Adhkar) wird direkt im Anschluss ein Adhkar-Audio abgespielt – als MP3-Datei, Link oder eigene Aufnahme, genau wie beim Gebetsruf. Stoppen geht wie beim Gebetsruf (Stopp-Knopf, Benachrichtigung, 3× Klatschen).",
        "Sabah (Fecir) ve akşam (Mağrib) ezanından hemen sonra bir ezkâr sesi çalınır – ezandaki gibi MP3 dosyası, bağlantı veya kendi kaydın. Durdurma ezandaki gibidir (durdur düğmesi, bildirim, 3 kez alkış).",
        "Right after the adhan at Fajr (morning adhkar) and Maghrib (evening adhkar) an adhkar audio is played – as MP3 file, link or own recording, just like the adhan. Stop it like the adhan (stop button, notification, clap 3×)."
    )
    val adhkarAudioOn = T("Adhkar nach dem Gebetsruf abspielen", "Ezandan sonra ezkârı çal", "Play adhkar after the adhan")
    val adhkarModes = listOf(T("Aus", "Kapalı", "Off"), T("Automatisch", "Otomatik", "Automatic"), T("Auswahl", "Seçim", "Choose"))
    val adhkarModeInfo = listOf(
        T("Keine Adhkar-Wiedergabe nach dem Gebetsruf.", "Ezandan sonra ezkâr çalınmaz.", "No adhkar playback after the adhan."),
        T("Das gewählte Adhkar startet direkt nach dem Gebetsruf.", "Seçilen ezkâr ezandan hemen sonra başlar.", "The chosen adhkar starts right after the adhan."),
        T("Nach dem Gebetsruf erscheint 30 Sekunden lang ein Fenster mit allen passenden Adhkar – eins antippen zum Starten. Es wird nichts automatisch abgespielt.",
          "Ezandan sonra 30 saniye boyunca uygun tüm ezkârların listesi görünür – başlatmak için birine dokun. Otomatik çalma olmaz.",
          "After the adhan a window with all matching adhkar is shown for 30 seconds – tap one to start. Nothing plays automatically.")
    )
    val adhkarPickTitle = T("Adhkar abspielen?", "Ezkâr çalınsın mı?", "Play adhkar?")
    val adhkarPickMorning = T("Morgen-Adhkar", "Sabah ezkârı", "Morning adhkar")
    val adhkarPickEvening = T("Abend-Adhkar", "Akşam ezkârı", "Evening adhkar")
    val closesIn = T("Schließt in %d s", "%d sn içinde kapanır", "Closes in %d s")
    val close = T("Schließen", "Kapat", "Close")
    val adhkarCustom = T("Eigene Auswahl", "Kendi seçimin", "Own choice")
    val adhkarMorning = T("Morgen-Adhkar (nach Fajr)", "Sabah ezkârı (Fecir sonrası)", "Morning adhkar (after Fajr)")
    val adhkarEvening = T("Abend-Adhkar (nach Maghrib)", "Akşam ezkârı (Mağrib sonrası)", "Evening adhkar (after Maghrib)")
    val adhkarNone = T("kein Audio gewählt", "ses seçilmedi", "no audio chosen")
    val adhkarAfterStop = T("Adhkar auch abspielen, wenn der Gebetsruf gestoppt wird", "Ezan durdurulsa da ezkârı çal", "Play adhkar even if the adhan is stopped")
    val adhkarAfterStopInfo = T(
        "An: Wer den Gebetsruf stoppt, hört direkt danach das Adhkar. Aus: Stopp beendet Gebetsruf und Adhkar zusammen.",
        "Açık: Ezanı durduran hemen ardından ezkârı duyar. Kapalı: Durdur, ezanı ve ezkârı birlikte bitirir.",
        "On: stopping the adhan starts the adhkar right away. Off: stop ends adhan and adhkar together."
    )
    // Einstellungen: Übersicht und Unterseiten
    val pageDisplay = T("Anzeige & Wanduhr", "Görünüm ve duvar saati", "Display & wall clock")
    val pageTimes = T("Gebetszeiten", "Namaz vakitleri", "Prayer times")
    val pageAdhan = T("Gebetsruf", "Ezan", "Adhan")
    val pageAdhkar = T("Adhkar", "Ezkâr", "Adhkar")
    val pageContent = T("Inhalte & Quellen", "İçerik ve kaynaklar", "Content & sources")
    val pageSystem = T("System", "Sistem", "System")
    val pageRamadan = T("Ramadan", "Ramazan", "Ramadan")
    val pageTitles = listOf(pageDisplay, pageTimes, pageAdhan, pageAdhkar, pageContent, pageSystem, pageRamadan)
    val pageHints = listOf(
        T("Sprache, Arabisch, Umschrift, Hadith-Schrift, Knöpfe, Design, Nachtmodus", "Dil, Arapça, okunuş, hadis yazısı, düğmeler, tasarım, gece modu", "Language, Arabic, transliteration, hadith font, buttons, design, night mode"),
        T("Standort, Moschee-Kalender, Berechnung, Korrekturen", "Konum, cami takvimi, hesaplama, düzeltmeler", "Location, mosque calendar, calculation, corrections"),
        T("Ton und Lautstärke je Gebet, Erinnerung, Klatschen, Aufnahmen", "Vakit başına ses ve seviye, hatırlatma, alkış, kayıtlar", "Sound and volume per prayer, reminder, clapping, recordings"),
        T("Morgen- und Abend-Adhkar nach dem Gebetsruf", "Ezandan sonra sabah ve akşam ezkârı", "Morning and evening adhkar after the adhan"),
        T("Hadith- und Koran-Quellen, eigene Quellen", "Hadis ve Kur'an kaynakları, kendi kaynaklar", "Hadith and Quran sources, own sources"),
        T("Berechtigungen, Akku, Diagnose, Einrichtung, Version", "İzinler, pil, teşhis, kurulum, sürüm", "Permissions, battery, diagnosis, setup, version"),
        T("Countdown, Sahur-Wecker, Iftar, Tarawih, Schmuck, Eid", "Geri sayım, sahur alarmı, iftar, teravih, süsleme, bayram", "Countdown, suhoor alarm, iftar, Tarawih, decoration, Eid"),
    )
    val hadithSize = T("Schriftgröße Hadith/Sure", "Hadis/sure yazı boyutu", "Hadith/surah font size")
    val hadithSizes = listOf(T("Sehr klein", "Çok küçük", "Very small"), T("Klein", "Küçük", "Small"), T("Mittel", "Orta", "Medium"), T("Normal", "Normal", "Normal"), T("Groß", "Büyük", "Large"))
    val buttonsMode = T("Knöpfe auf der Startseite", "Ana ekrandaki düğmeler", "Buttons on the home screen")
    val buttonsModes = listOf(T("Immer sichtbar", "Hep görünür", "Always visible"), T("Bei Berührung", "Dokununca", "On touch"))
    val buttonsInfo = T(
        "„Bei Berührung“: Adhkar, Qibla, Anleitung und Einstellungen sind ausgeblendet; ein Tippen auf den Bildschirm zeigt sie 10 Sekunden lang.",
        "„Dokununca“: Ezkâr, Kıble, Rehber ve Ayarlar gizlidir; ekrana dokunmak onları 10 saniye gösterir.",
        "“On touch”: Adhkar, Qibla, Guide and Settings are hidden; tapping the screen shows them for 10 seconds."
    )
    val diagnosis = T("Diagnose & Einrichtung", "Teşhis ve kurulum", "Diagnosis & setup")
    val setupAgain = T("Einrichtungs-Assistent erneut starten", "Kurulum sihirbazını yeniden başlat", "Run the setup assistant again")
    val stopAdhkar = T("Adhkar stoppen", "Ezkârı durdur", "Stop adhkar")
    val nowPlaying = T("Läuft", "Çalıyor", "Playing")
    val remainingFmt = T("noch %s", "kalan %s", "%s left")
    val minimize = T("Ausblenden", "Gizle", "Hide")
    // Tag/Nacht-Design
    val dayNight = T("Tag/Nacht-Wechsel", "Gündüz/gece değişimi", "Day/night switch")
    val dayNightInfo = T(
        "Automatisch wechseln: ab Fajr das Tag-Design, ab Maghrib das Nacht-Design. Ist der Wechsel aus, gilt das unten gewählte Design.",
        "Otomatik değişim: Fecirden itibaren gündüz tasarımı, Mağribden itibaren gece tasarımı. Kapalıysa aşağıda seçilen tasarım geçerlidir.",
        "Switch automatically: from Fajr the day design, from Maghrib the night design. When off, the design chosen below applies."
    )
    val dayDesign = T("Tag-Design", "Gündüz tasarımı", "Day design")
    val nightDesign = T("Nacht-Design", "Gece tasarımı", "Night design")
    // Einrichtungs-Assistent
    val setupTitle = T("Willkommen", "Hoş geldiniz", "Welcome")
    val setupSteps = listOf(T("Sprache", "Dil", "Language"), T("Standort", "Konum", "Location"), T("Gebetsruf", "Ezan", "Adhan"), T("Freigaben", "İzinler", "Permissions"), T("Design", "Tasarım", "Design"))
    val setupLocInfo = T("Für genaue Gebetszeiten wird dein Standort benötigt. Alternativ kannst du den Kalender deiner Moschee verwenden.",
        "Doğru vakitler için konumun gerekir. Alternatif olarak camiinin takvimini kullanabilirsin.",
        "Accurate times need your location. Alternatively you can use your mosque's calendar.")
    val setupLocate = T("Standort automatisch ermitteln", "Konumu otomatik bul", "Detect location automatically")
    val setupMosque = T("Moschee-Kalender / Stadt wählen …", "Cami takvimi / şehir seç …", "Choose mosque calendar / city …")
    val setupAdhanInfo = T("Wähle den Gebetsruf und die Lautstärke für alle Gebete. Später kannst du beides je Gebet ändern.",
        "Tüm vakitler için ezanı ve ses seviyesini seç. Sonra her vakit için ayrı değiştirebilirsin.",
        "Choose the adhan and volume for all prayers. You can change both per prayer later.")
    val setupDesignInfo = T("Wähle das Aussehen. Du kannst es jederzeit unter Einstellungen › Anzeige & Wanduhr ändern.",
        "Görünümü seç. İstediğin zaman Ayarlar › Görünüm ve duvar saati altında değiştirebilirsin.",
        "Choose the look. You can change it any time under Settings › Display & wall clock.")
    val next = T("Weiter", "İleri", "Next")
    val back = T("Zurück", "Geri", "Back")
    val skip = T("Überspringen", "Atla", "Skip")
    val finish = T("Fertig", "Bitti", "Done")
    // Berechtigungen
    val allow = T("Erlauben", "İzin ver", "Allow")
    val permNotif = T("Benachrichtigungen", "Bildirimler", "Notifications")
    val permNotifInfo = T("Für Gebetsruf, Erinnerung und den Stopp-Knopf in der Benachrichtigung.", "Ezan, hatırlatma ve bildirimdeki durdur düğmesi için.", "For the adhan, reminders and the stop button in the notification.")
    val permExact = T("Exakte Wecker", "Tam zamanlı alarmlar", "Exact alarms")
    val permFull = T("Vollbild beim Gebetsruf", "Ezanda tam ekran", "Full screen at adhan")
    val permLocation = T("Standort", "Konum", "Location")
    val permLocationInfo = T("Für die automatische Berechnung der Gebetszeiten, die Qibla und Moscheen in der Nähe.", "Vakitlerin otomatik hesaplanması, kıble ve yakındaki camiler için.", "For automatic prayer times, the qibla and nearby mosques.")
    val permMic = T("Mikrofon", "Mikrofon", "Microphone")
    val permMicInfo = T("Für „3× Klatschen zum Stoppen“ und eigene Aufnahmen. Es wird nur während des Gebetsrufs bzw. der Aufnahme zugehört, nichts wird gespeichert.", "„3 kez alkışla durdur“ ve kendi kayıtların için. Yalnızca ezan veya kayıt sırasında dinlenir, hiçbir şey saklanmaz.", "For “clap 3× to stop” and own recordings. It only listens during the adhan or a recording; nothing is stored.")
    val permBattery = T("Akku-Optimierung aus", "Pil optimizasyonu kapalı", "Battery optimisation off")
    val setupPermsInfo = T("Damit der Gebetsruf zuverlässig kommt, braucht die App diese Freigaben. Du kannst sie auch später unter Einstellungen › System erteilen.", "Ezanın güvenilir çalması için uygulamanın bu izinlere ihtiyacı var. Bunları daha sonra Ayarlar › Sistem altında da verebilirsin.", "For a reliable adhan the app needs these permissions. You can also grant them later under Settings › System.")
    // Mawaqit-Suche
    val nearbyMosques = T("Moscheen in der Nähe suchen (Mawaqit)", "Yakındaki camileri ara (Mawaqit)", "Find nearby mosques (Mawaqit)")
    val mosqueSearchWord = T("Moschee nach Name oder Stadt suchen", "Camiyi ada veya şehre göre ara", "Search mosque by name or city")
    val mosquePickTitle = T("Moscheen in die Kalender-Liste aufnehmen", "Camileri takvim listesine ekle", "Add mosques to the calendar list")
    val mosqueAdd = T("Aufnehmen", "Ekle", "Add")
    val mosqueNoneFound = T("Keine Moschee auf Mawaqit gefunden.", "Mawaqit'te cami bulunamadı.", "No mosque found on Mawaqit.")
    val mosqueSearchFailed = T("Mawaqit ist gerade nicht erreichbar. Bitte später noch einmal versuchen.", "Mawaqit'e şu an ulaşılamıyor. Lütfen daha sonra tekrar dene.", "Mawaqit can't be reached right now. Please try again later.")
    val mosqueNeedLocation = T("Bitte zuerst den Standort ermitteln.", "Lütfen önce konumu belirle.", "Please determine the location first.")
    val myMosques = T("Meine Moscheen", "Camilerim", "My mosques")
    val suggestions = T("Vorschläge", "Öneriler", "Suggestions")
    val adhanRandom = T("Zufälliger Gebetsruf", "Rastgele ezan", "Random adhan")
    val adhanRandomInfo = T("Bei jedem Gebet wird einer der eingebauten Gebetsrufe zufällig gewählt (nie zweimal hintereinander derselbe). Die Lautstärke je Gebet gilt weiter.",
        "Her vakitte yerleşik ezanlardan biri rastgele seçilir (art arda aynısı gelmez). Vakit başına ses seviyesi geçerli kalır.",
        "For every prayer one of the built-in adhans is chosen at random (never the same twice in a row). The volume per prayer still applies.")
    val adhkarRandom = T("Zufälliges Adhkar", "Rastgele ezkâr", "Random adhkar")
    val adhkarRandomInfo = T("Morgens und abends wird eines der eingebauten Adhkar zufällig gewählt.",
        "Sabah ve akşam yerleşik ezkârlardan biri rastgele seçilir.",
        "In the morning and evening one of the built-in adhkar is chosen at random.")
    val stopAdhan = T("Gebetsruf stoppen", "Ezanı durdur", "Stop adhan")
    // Nachtmodus
    val nightSection = T("Nachtmodus (Bildschirm dimmen)", "Gece modu (ekranı karart)", "Night mode (dim the screen)")
    val nightInfo = T(
        "Für die Wanduhr, die dauerhaft an ist: Nachts wird die Startseite stark abgedunkelt, damit sie im dunklen Raum kein unnötiges Licht macht. Die Anzeige bleibt lesbar und an. „Nach Uhrzeit“ dimmt im eingestellten Zeitraum. „Helligkeitssensor“ dimmt automatisch, sobald es im Raum dunkel ist (nur wenn das Gerät einen Lichtsensor hat). Beim Gebetsruf wird die Glocke immer in normaler Helligkeit gezeigt.",
        "Sürekli açık duvar saati için: Gece ana ekran belirgin şekilde karartılır, karanlık odada gereksiz ışık yapmaz. Ekran okunabilir ve açık kalır. „Saate göre“ ayarlanan zaman aralığında karartır. „Işık sensörü“ oda karardığında otomatik karartır (cihazda ışık sensörü varsa). Ezan sırasında zil her zaman normal parlaklıkta gösterilir.",
        "For the wall clock that is always on: at night the home screen is dimmed strongly so it does not light up a dark room. The display stays on and readable. “By time” dims within the set period. “Light sensor” dims automatically as soon as the room is dark (only if the device has a light sensor). During the adhan the bell is always shown at normal brightness."
    )
    val nightModes = listOf(T("Aus", "Kapalı", "Off"), T("Nach Uhrzeit", "Saate göre", "By time"), T("Lichtsensor", "Işık sensörü", "Light sensor"))
    val nightFrom = T("Dimmen ab (Uhr)", "Karartma başlangıcı (saat)", "Dim from (hour)")
    val nightTo = T("Dimmen bis (Uhr)", "Karartma bitişi (saat)", "Dim until (hour)")
    val nightLevel = T("Helligkeit nachts", "Gece parlaklığı", "Brightness at night")
    val nightLevels = listOf(T("Sehr dunkel", "Çok karanlık", "Very dark"), T("Dunkel", "Karanlık", "Dark"), T("Gedämpft", "Kısık", "Dimmed"))
    val noLightSensor = T("Dieses Gerät hat keinen Lichtsensor – es wird nach Uhrzeit gedimmt.", "Bu cihazda ışık sensörü yok – saate göre karartılır.", "This device has no light sensor – dimming by time instead.")
    val sensorFound = T("Lichtsensor gefunden ✓", "Işık sensörü bulundu ✓", "Light sensor found ✓")
    val nightLux = T("Dimmen unter (Lux)", "Şunun altında karart (lüks)", "Dim below (lux)")
    val nightLuxHint = T(
        "Tipp: Mach das Licht im Raum aus und schau, welcher Wert angezeigt wird. Stell die Grenze etwas darüber ein. Typisch: dunkler Raum 0–5 Lux, Lampe an 30–200 Lux.",
        "İpucu: Odadaki ışığı kapat ve hangi değerin gösterildiğine bak. Sınırı bunun biraz üstüne ayarla. Tipik: karanlık oda 0–5 lüks, lamba açık 30–200 lüks.",
        "Tip: switch off the room light and see which value is shown. Set the limit a little above it. Typical: dark room 0–5 lux, lamp on 30–200 lux."
    )
    val lastAdhan = T("Letzter Gebetsruf: nach %d s beendet – %s (%s)", "Son ezan: %d sn sonra bitti – %s (%s)", "Last adhan: ended after %d s – %s (%s)")
    val endReasons = mapOf(
        "end" to T("bis zum Ende abgespielt", "sonuna kadar çalındı", "played to the end"),
        "button" to T("Stopp-Knopf", "Durdur düğmesi", "stop button"),
        "clap" to T("durch Klatschen gestoppt", "alkışla durduruldu", "stopped by clapping"),
        "notification" to T("über die Benachrichtigung gestoppt", "bildirimden durduruldu", "stopped via notification"),
        "max" to T("Höchstdauer 7 Min. erreicht", "azami süre 7 dk doldu", "maximum 7 min reached"),
        "tone" to T("Standard-Weckton nach 30 s beendet", "varsayılan alarm sesi 30 sn sonra bitti", "default alarm tone ended after 30 s"),
        "error" to T("Fehler beim Abspielen der Audiodatei", "ses dosyası çalma hatası", "error playing the audio file"),
    )
    val sensorNow = T("Lichtsensor jetzt: %d Lux", "Işık sensörü şu an: %d lüks", "Light sensor now: %d lux")
    val fullScreenInfo = T(
        "Vollbild beim Gebetsruf erlauben (zeigt die Glocke auch bei gesperrtem Bildschirm).",
        "Ezan sırasında tam ekrana izin ver (kilitli ekranda da zili gösterir).",
        "Allow full screen for the adhan (shows the bell even on the lock screen)."
    )
    val recordings = T("Eigene Aufnahmen", "Kendi kayıtlarım", "My recordings")
    val recordingsInfo = T(
        "Nimm einen Gebetsruf über das Mikrofon auf (max. 3 Minuten). Aufnahmen erscheinen bei „Auswählen“ in der Liste der Gebetsrufe.",
        "Mikrofonla bir ezan kaydet (en fazla 3 dakika). Kayıtlar „Seç“ listesinde görünür.",
        "Record an adhan with the microphone (max. 3 minutes). Recordings appear in the list under “Choose”."
    )
    val noRecordings = T("Noch keine Aufnahmen.", "Henüz kayıt yok.", "No recordings yet.")
    val newRecording = T("Neue Aufnahme", "Yeni kayıt", "New recording")
    val startRecording = T("Aufnahme starten", "Kaydı başlat", "Start recording")
    val stopRecording = T("Aufnahme beenden", "Kaydı durdur", "Stop recording")
    val recordAgain = T("Neu aufnehmen", "Yeniden kaydet", "Record again")
    val recordHint = T("Halte das Handy nah an die Tonquelle.", "Telefonu ses kaynağına yakın tut.", "Hold the phone close to the sound source.")
    val recording = T("Aufnahme läuft …", "Kaydediliyor …", "Recording …")
    val recordDone = T("Fertig. Gib der Aufnahme einen Namen und speichere sie.", "Bitti. Kayda bir ad ver ve kaydet.", "Done. Give the recording a name and save it.")
    val recordFailed = T("Aufnahme fehlgeschlagen.", "Kayıt başarısız.", "Recording failed.")
    val recordingName = T("Name, z. B. Adhan Papa", "Ad, örn. Babamın ezanı", "Name, e.g. Dad's adhan")
    val deleteRecording = T("Aufnahme löschen?", "Kayıt silinsin mi?", "Delete recording?")
    val delete = T("Löschen", "Sil", "Delete")
    val restoreSources = T("Gelöschte Quellen wiederherstellen", "Silinen kaynakları geri yükle", "Restore deleted sources")
    val deleteSource = T("Quelle löschen?", "Kaynak silinsin mi?", "Delete source?")
    val deleteSourceInfo = T(
        "Ihre Inhalte werden nicht mehr verwendet.",
        "İçerikleri artık kullanılmayacak.",
        "Its content will no longer be used."
    )
    val addSource = T("Quelle per URL hinzufügen", "URL ile kaynak ekle", "Add source by URL")
    val sourceName = T("Name der Quelle", "Kaynağın adı", "Name of the source")
    val sourceUrlHint = T(
        "https-Adresse einer Text- oder JSON-Datei mit Hadithen/Versen. Am besten eine Datei im Beispiel-Format (siehe quellen/beispiel.json im Projekt). Normale Webseiten werden in Absätze zerlegt – das Ergebnis ist dann weniger sauber.",
        "Hadis/ayet içeren bir metin veya JSON dosyasının https adresi. En iyisi örnek formattaki bir dosya (projede quellen/beispiel.json). Normal web sayfaları paragraflara ayrılır – sonuç daha az düzenli olur.",
        "https address of a text or JSON file with hadiths/verses. Best is a file in the example format (see quellen/beispiel.json in the project). Normal web pages are split into paragraphs – the result is less clean."
    )
    val sourceLoaded = T("%d Inhalte geladen", "%d içerik yüklendi", "%d items loaded")
    val sourceFailed = T("Keine Inhalte gefunden.", "İçerik bulunamadı.", "No content found.")
    val refresh = T("Aktualisieren", "Yenile", "Refresh")
    val ownSource = T("Eigene Quelle", "Kendi kaynağın", "Own source")

    // Erklärung im Adhkar-Bildschirm
    val helpTitle = T("Was ist das? – Erklärung", "Bu nedir? – Açıklama", "What is this? – Explanation")
    val helpWhat = T(
        "Adhkar (Einzahl: Dhikr) sind kurze Gedenkworte und Bittgebete, die der Prophet ﷺ rund um das Gebet gesprochen hat. Die Sunnah ist seine Praxis – also das, was er selbst regelmäßig getan hat. Nichts davon ist Pflicht, aber es bringt viel Lohn und hilft, ruhig und bewusst zu beten. Diese Seite ist in drei Teile gegliedert:",
        "Zikirler, Peygamber ﷺ'in namaz etrafında söylediği kısa anma sözleri ve dualardır. Sünnet onun uygulamasıdır – yani düzenli olarak kendisinin yaptığı şeyler. Bunların hiçbiri farz değildir, ama çok sevaplıdır ve namazı huzurla ve bilinçli kılmaya yardım eder. Bu sayfa üç bölümden oluşur:",
        "Adhkar (singular: dhikr) are short words of remembrance and supplications the Prophet ﷺ said around the prayer. The Sunnah is his practice – what he himself did regularly. None of it is obligatory, but it brings great reward and helps to pray calmly and consciously. This page has three parts:"
    )
    val helpAdhan = T(
        "Was man sagt, während der Muezzin ruft und direkt danach – bevor das Gebet beginnt.",
        "Müezzin ezan okurken ve hemen ardından – namaz başlamadan önce söylenenler.",
        "What to say while the muezzin calls and right afterwards – before the prayer begins."
    )
    val helpSunnah = T(
        "Freiwillige Gebete, die man zusätzlich vor oder nach dem Pflichtgebet (Fard) betet. „Muʾakkada“ heißt: der Prophet ﷺ hat sie fast nie ausgelassen. Wie man sie betet, steht in der Anleitung.",
        "Farz namazdan önce veya sonra ayrıca kılınan nafile namazlar. „Müekked“: Peygamber ﷺ'in neredeyse hiç terk etmediği sünnetler. Nasıl kılınacağı rehberde anlatılır.",
        "Voluntary prayers performed in addition to the obligatory (fard) prayer, before or after it. “Mu'akkadah” means the Prophet ﷺ almost never left them. How to pray them is in the guide."
    )
    val helpAfter = T(
        "Nach dem Friedensgruß (Salam) sitzen bleiben und die Adhkar der Reihe nach sprechen – von oben nach unten.",
        "Selam verdikten sonra oturmaya devam et ve zikirleri sırayla, yukarıdan aşağıya oku.",
        "After the closing salam remain seated and recite the adhkar in order – from top to bottom."
    )
    val helpUse = T(
        "So benutzt du die Karten: Sprich den Text selbst (Arabisch, die Umschrift hilft beim Aussprechen) und tippe bei jeder Wiederholung einmal auf die Karte. Rechts unten siehst du, wie oft (z. B. 0 / 33). Ist die Zahl erreicht, wird die Karte golden ✓. Langes Drücken setzt sie zurück, „Zurücksetzen“ oben alle. Es wird nichts vorgelesen. Tippe auf diese Box, um die Erklärung ein- oder auszuklappen.",
        "Kartları şöyle kullan: Metni kendin oku (okunuş telaffuza yardım eder) ve her tekrarda karta bir kez dokun. Sağ altta kaç kez olduğunu görürsün (örn. 0 / 33). Sayıya ulaşınca kart altın rengi olur ✓. Uzun basmak sıfırlar, üstteki „Sıfırla“ hepsini. Sesli okuma yapılmaz. Açıklamayı açıp kapatmak için bu kutuya dokun.",
        "How to use the cards: recite the text yourself (the transliteration helps with pronunciation) and tap the card once per repetition. Bottom right shows how many (e.g. 0 / 33). When reached, the card turns gold ✓. Long-press resets it, “Reset” at the top resets all. Nothing is read aloud. Tap this box to expand or collapse the explanation."
    )

    // Moschee-Kalender
    val timeSource = T("Woher kommen die Gebetszeiten?", "Namaz vakitleri nereden gelsin?", "Where do the prayer times come from?")
    val srcCalc = T("Berechnen", "Hesapla", "Calculate")
    val srcMosque = T("Kalender meiner Moschee", "Camimin takvimi", "My mosque's calendar")
    val mosqueInfo = T(
        "Übernimmt den Jahreskalender einer Moschee von ihrer Mawaqit-Seite – die Zeiten sind dann identisch mit der Mawaqit-App. Der Kalender wird gespeichert (funktioniert offline) und alle 14 Tage aktualisiert.",
        "Bir caminin yıllık takvimini Mawaqit sayfasından alır – vakitler Mawaqit uygulamasıyla aynı olur. Takvim kaydedilir (çevrimdışı çalışır) ve 14 günde bir güncellenir.",
        "Takes a mosque's yearly calendar from its Mawaqit page – the times are then identical to the Mawaqit app. The calendar is stored (works offline) and refreshed every 14 days."
    )
    val mosqueCurrent = T("Aktuell: %s", "Şu an: %s", "Current: %s")
    val mosqueNone = T("Noch keine Moschee gewählt.", "Henüz cami seçilmedi.", "No mosque selected yet.")
    val mosqueUpdated = T("aktualisiert am %s", "%s tarihinde güncellendi", "updated on %s")
    val mosqueOther = T("Andere Moschee: Mawaqit-Link einfügen", "Başka cami: Mawaqit bağlantısı yapıştır", "Other mosque: paste Mawaqit link")
    val mosqueLinkHint = T(
        "In der Mawaqit-App die Moschee öffnen › Teilen › Link kopieren, oder auf mawaqit.net suchen.",
        "Mawaqit uygulamasında camiyi aç › Paylaş › Bağlantıyı kopyala ya da mawaqit.net'te ara.",
        "Open the mosque in the Mawaqit app › Share › copy link, or search on mawaqit.net."
    )
    val mosqueLoaded = T("Kalender übernommen: %s", "Takvim alındı: %s", "Calendar loaded: %s")
    val mosqueFailed = T(
        "Kalender konnte nicht geladen werden. Ist es ein Mawaqit-Link und besteht eine Internetverbindung?",
        "Takvim yüklenemedi. Bu bir Mawaqit bağlantısı mı ve internet var mı?",
        "Could not load the calendar. Is it a Mawaqit link and is there an internet connection?"
    )
    val mosqueOnlyMawaqit = T("Bitte einen Link von mawaqit.net verwenden.", "Lütfen mawaqit.net bağlantısı kullanın.", "Please use a link from mawaqit.net.")
    val calcHiddenNote = T(
        "Methode, Asr und Korrekturen gelten nur beim Berechnen. Im Moschee-Modus werden die Zeiten der Moschee 1:1 übernommen.",
        "Yöntem, ikindi ve düzeltmeler yalnızca hesaplamada geçerlidir. Cami modunda caminin vakitleri aynen alınır.",
        "Method, Asr and adjustments only apply when calculating. In mosque mode the mosque's times are used 1:1."
    )

    val volume = T("Lautstärke", "Ses seviyesi", "Volume")
    val volumeInfo = T(
        "Lautstärke je Gebet in Prozent der maximalen Wecker-Lautstärke. Während des Gebetsrufs stellt die App die Wecker-Lautstärke darauf ein und danach wieder zurück. 0 % = nur Bildschirm, kein Ton.",
        "Her vakit için azami alarm sesinin yüzdesi. Ezan sırasında uygulama alarm sesini buna ayarlar ve sonra geri alır. %0 = yalnızca ekran, ses yok.",
        "Volume per prayer as a percentage of the maximum alarm volume. During the adhan the app sets the alarm volume accordingly and restores it afterwards. 0 % = screen only, no sound."
    )
    val mainScale = T("Schriftgröße Startseite", "Ana ekran yazı boyutu", "Main screen text size")
    val mainScales = arrayOf(T("Normal", "Normal", "Normal"), T("Groß", "Büyük", "Large"), T("Sehr groß", "Çok büyük", "Very large"))

    val weekdays = arrayOf(
        T("Montag", "Pazartesi", "Monday"), T("Dienstag", "Salı", "Tuesday"),
        T("Mittwoch", "Çarşamba", "Wednesday"), T("Donnerstag", "Perşembe", "Thursday"),
        T("Freitag", "Cuma", "Friday"), T("Samstag", "Cumartesi", "Saturday"),
        T("Sonntag", "Pazar", "Sunday"),
    )
    val months = arrayOf(
        T("Januar", "Ocak", "January"), T("Februar", "Şubat", "February"),
        T("März", "Mart", "March"), T("April", "Nisan", "April"),
        T("Mai", "Mayıs", "May"), T("Juni", "Haziran", "June"),
        T("Juli", "Temmuz", "July"), T("August", "Ağustos", "August"),
        T("September", "Eylül", "September"), T("Oktober", "Ekim", "October"),
        T("November", "Kasım", "November"), T("Dezember", "Aralık", "December"),
    )
    val hijriMonths = arrayOf(
        T("Muharram", "Muharrem", "Muharram"), T("Safar", "Safer", "Safar"),
        T("Rabi' al-Awwal", "Rebiülevvel", "Rabi' al-Awwal"), T("Rabi' ath-Thani", "Rebiülahir", "Rabi' al-Thani"),
        T("Dschumada al-Ula", "Cemaziyelevvel", "Jumada al-Ula"), T("Dschumada al-Akhira", "Cemaziyelahir", "Jumada al-Akhirah"),
        T("Radschab", "Recep", "Rajab"), T("Scha'ban", "Şaban", "Sha'ban"),
        T("Ramadan", "Ramazan", "Ramadan"), T("Schawwal", "Şevval", "Shawwal"),
        T("Dhu l-Qa'da", "Zilkade", "Dhu al-Qa'dah"), T("Dhu l-Hiddscha", "Zilhicce", "Dhu al-Hijjah"),
    )

    fun gregorian(d: java.time.LocalDate, l: Lang): String {
        val wd = weekdays[d.dayOfWeek.value - 1][l]
        val mo = months[d.monthValue - 1][l]
        return when (l) {
            Lang.EN -> "$wd, $mo ${d.dayOfMonth}, ${d.year}"
            Lang.TR -> "${d.dayOfMonth} $mo ${d.year}, $wd"
            Lang.DE -> "$wd, ${d.dayOfMonth}. $mo ${d.year}"
            Lang.AR -> "$wd، ${d.dayOfMonth} $mo ${d.year}"
        }
    }

    fun hijri(d: java.time.LocalDate, offsetDays: Int, l: Lang): String = try {
        val h = HijrahDate.from(d.plusDays(offsetDays.toLong()))
        val day = h.get(ChronoField.DAY_OF_MONTH)
        val month = h.get(ChronoField.MONTH_OF_YEAR)
        val year = h.get(ChronoField.YEAR_OF_ERA)
        "$day ${hijriMonths[month - 1][l]} $year"
    } catch (e: Exception) {
        ""
    }

    // ---------------------------------------------------------------- Ramadan-Modus
    val ramadan = T("Ramadan", "Ramazan", "Ramadan")
    val ramadanDayOf = T("Tag %d von %d", "%d. gün / %d", "Day %d of %d")
    val ramadanTomorrow = T("Morgen beginnt der Ramadan", "Yarın Ramazan başlıyor", "Ramadan begins tomorrow")
    val tomorrowEid = T("Morgen ist Eid", "Yarın bayram", "Eid is tomorrow")
    val imsak = T("Imsak", "İmsak", "Imsak")
    val iftar = T("Iftar", "İftar", "Iftar")
    val sahur = T("Sahur", "Sahur", "Suhoor")
    const val iftarArabic = "الإفطار"
    const val sahurArabic = "السحور"
    val untilIftar = T("Bis Iftar", "İftara kalan", "Until iftar")
    val untilIftarLong = T("Noch bis Iftar", "İftara kalan süre", "Time until iftar")
    val untilSahur = T("Bis Sahur-Ende", "Sahurun bitimine", "Until suhoor ends")
    val untilSahurLong = T("Noch bis Sahur-Ende", "Sahurun bitimine kalan", "Time until suhoor ends")
    val inMin = T("in %d Min.", "%d dk sonra", "in %d min")
    val inHours = T("in %d Std. %02d", "%d sa %02d dk", "in %d h %02d")
    val eidMubarak = T("Eid Mubarak", "Bayramınız mübarek olsun", "Eid Mubarak")
    val eidDayN = T("%d. Festtag", "%d. bayram günü", "Eid day %d")
    val tarawihTime = T("Zeit für Tarawih", "Teravih vakti", "Time for Tarawih")
    val nightQadr = T("%d. Nacht · vielleicht Laylat al-Qadr", "%d. gece · belki Kadir Gecesi", "Night %d · perhaps Laylat al-Qadr")
    val nightLastTen = T("%d. Nacht · die letzten zehn Nächte", "%d. gece · son on gece", "Night %d · the last ten nights")
    val hadithSahur = T("Hadith zum Sahur", "Sahur hadisi", "Hadith on suhoor")
    val hadithRamadan = T("Hadith zum Ramadan", "Ramazan hadisi", "Hadith on Ramadan")
    val quranRamadan = T("Koran zum Ramadan", "Ramazan ayeti", "Qur'an on Ramadan")
    // Sahur-Wecker und Iftar-Bildschirm
    val minutesToImsak = T("Noch %d Min. bis Imsak um %s", "İmsaka %d dk kaldı (%s)", "%d min left until imsak at %s")
    val imsakReached = T("Imsak war um %s", "İmsak vakti %s idi", "Imsak was at %s")
    val snoozeFor = T("%d Min. schlummern", "%d dk ertele", "Snooze %d min")
    val snoozedUntil = T("Der Sahur-Wecker klingelt wieder um %s.", "Sahur alarmı yeniden çalacak: %s.", "The suhoor alarm rings again at %s.")
    val orClap = T("Oder 3× klatschen zum Stoppen", "Ya da durdurmak için 3 kez alkışla", "Or clap 3× to stop")
    val stopSahur = T("Wecker stoppen", "Alarmı durdur", "Stop alarm")
    val sahurRinging = T("Sahur-Wecker klingelt", "Sahur alarmı çalıyor", "Suhoor alarm ringing")
    val timeForIftar = T("Zeit zum Fastenbrechen", "İftar vakti", "Time to break the fast")
    val iftarDuaTitle = T("Bittgebet zum Fastenbrechen", "İftar duası", "Supplication for breaking the fast")
    // Einstellungsseite Ramadan
    val ramadanSection = T("Ramadan-Modus", "Ramazan modu", "Ramadan mode")
    val ramadanModes = arrayOf(T("Automatisch", "Otomatik", "Automatic"), T("An", "Açık", "On"), T("Aus", "Kapalı", "Off"))
    val ramadanStarts = T("Startet voraussichtlich am %s.", "Tahminî başlangıç: %s.", "Expected to start on %s.")
    val ramadanRunning = T("Läuft gerade: Tag %d von %d.", "Şu an sürüyor: %d. gün / %d.", "Running now: day %d of %d.")
    val ramadanOnInfo = T("Der Ramadan-Modus ist jetzt immer an, zum Beispiel zum Ausprobieren oder für andere Fastentage.",
        "Ramazan modu şimdi hep açık; örneğin denemek veya diğer oruç günleri için.",
        "Ramadan mode is now always on, for example to try it out or for other fasting days.")
    val ramadanOffInfo = T("Alle Ramadan-Funktionen sind aus.", "Tüm Ramazan işlevleri kapalı.", "All Ramadan features are off.")
    val ramadanShift = T("Beginn verschieben (Tage)", "Başlangıcı kaydır (gün)", "Shift the start (days)")
    val ramadanShiftInfo = T("Falls deine Moschee früher (−) oder später (+) beginnt.", "Camin daha erken (−) veya daha geç (+) başlıyorsa.", "If your mosque starts earlier (−) or later (+).")
    val ramadanDisplay = T("Anzeige", "Görünüm", "Display")
    val ramadanHeader = T("Kopfzeile mit Tag, Imsak und Iftar", "Gün, imsak ve iftar satırı", "Header with day, imsak and iftar")
    val ramadanCountdown = T("Countdown groß in der Mitte", "Ortada büyük geri sayım", "Large countdown in the middle")
    val ramadanCountdowns = arrayOf(T("Immer", "Her zaman", "Always"), T("Letzte 2 Std.", "Son 2 saat", "Last 2 h"), T("Aus", "Kapalı", "Off"))
    val ramadanCountdownInfo = T("Sonst und nach dem Ramadan gilt deine Auswahl unter „Groß in der Mitte“.",
        "Diğer zamanlarda ve Ramazan'dan sonra „Ortada büyük“ seçimin geçerlidir.",
        "Otherwise and after Ramadan your choice under “Large in the middle” applies.")
    val ramadanRest = T("Restzeit beim nächsten Gebet", "Sıradaki vakitte kalan süre", "Time left at the next prayer")
    val imsakBefore = T("Imsak vor Fajr (Min.)", "Fecirden önce imsak (dk)", "Imsak before Fajr (min)")
    val imsakInfo = T("0 = Imsak und Fajr sind gleich.", "0 = imsak ve fecir aynıdır.", "0 = imsak and Fajr are the same.")
    val sahurAlarm = T("Sahur-Wecker", "Sahur alarmı", "Suhoor alarm")
    val sahurBefore = T("Minuten vor Imsak", "İmsaktan önce (dk)", "Minutes before imsak")
    val nextAlarmAt = T("Klingelt das nächste Mal: %s", "Sonraki alarm: %s", "Rings next: %s")
    val tone = T("Ton", "Ses", "Sound")
    val gradual = T("Langsam lauter werden", "Yavaşça yüksel", "Get louder slowly")
    val snoozeMin = T("Schlummern (Min.)", "Erteleme (dk)", "Snooze (min)")
    val clapStops = T("Mit 3× Klatschen stoppen", "3 kez alkışla durdur", "Stop by clapping 3×")
    val testAlarm = T("Wecker testen", "Alarmı dene", "Test alarm")
    val iftarScreen = T("Iftar-Bildschirm mit Bittgebet", "Dualı iftar ekranı", "Iftar screen with supplication")
    val dua = T("Bittgebet", "Dua", "Supplication")
    val iftarDuaNames = arrayOf(T("Dhahaba z-zama'", "Zehebe'z-zamau", "Dhahaba z-zama'"), T("Allahumma laka sumtu", "Allahümme leke sumtü", "Allahumma laka sumtu"))
    val staysVisible = T("Bleibt sichtbar (Min.)", "Görünür kalma (dk)", "Stays visible (min)")
    val iftarAdhanInfo = T("Der Gebetsruf bleibt so, wie er unter „Gebetsruf“ eingestellt ist.", "Ezan, „Ezan“ altında ayarlandığı gibi kalır.", "The adhan stays as set under “Adhan”.")
    val iftarPreview = T("Iftar-Bildschirm ansehen", "İftar ekranını gör", "View iftar screen")
    val tarawih = T("Tarawih", "Teravih", "Tarawih")
    val tarawihHint = T("Hinweis nach Isha", "Yatsıdan sonra hatırlat", "Reminder after Isha")
    val tarawihAfter = T("Minuten nach Isha", "Yatsıdan sonra (dk)", "Minutes after Isha")
    val tarawihSound = T("Mit leisem Ton", "Hafif sesle", "With a soft sound")
    val lastTen = T("Letzte zehn Nächte", "Son on gece", "Last ten nights")
    val lastTenHint = T("Besonderer Hinweis", "Özel hatırlatma", "Special reminder")
    val lastTenModes = arrayOf(T("Ungerade Nächte", "Tek geceler", "Odd nights"), T("Alle zehn Nächte", "On gecenin hepsi", "All ten nights"))
    val dailyImpulses = T("Tagesimpulse", "Günlük tefekkür", "Daily reflections")
    val ramadanImpulses = T("Impulse zum Ramadan", "Ramazan tefekkürleri", "Ramadan reflections")
    val impulseModes = arrayOf(T("Nur Ramadan", "Yalnız Ramazan", "Ramadan only"), T("Gemischt", "Karışık", "Mixed"))
    val decorTitle = T("Ramadan-Schmuck", "Ramazan süslemesi", "Ramadan decoration")
    val decorInfo = T("Gilt nur im Ramadan und an den Eid-Tagen. Die Farben kommen aus deinem gewählten Design.",
        "Yalnızca Ramazan'da ve bayram günlerinde geçerlidir. Renkler seçtiğin tasarımdan gelir.",
        "Applies only in Ramadan and on the Eid days. The colours come from your chosen design.")
    val decorModes = arrayOf(T("Beides", "İkisi de", "Both"), T("Mondsichel", "Hilal", "Crescent"), T("Laternen", "Fenerler", "Lanterns"), T("Ohne", "Yok", "None"))
    val decorModesLong = arrayOf(T("Mondsichel und Laternen", "Hilal ve fenerler", "Crescent and lanterns"), decorModes[1], decorModes[2], decorModes[3])
    val decorStars = T("Sterne in den letzten zehn Nächten", "Son on gecede yıldızlar", "Stars in the last ten nights")
    val decorEid = T("Schmuck auch an den Eid-Tagen", "Bayram günlerinde de süsleme", "Decoration on the Eid days too")
    val eidSection = T("Eid", "Bayram", "Eid")
    val eidGreeting = T("Eid-Gruß am Ende", "Sonunda bayram tebriği", "Eid greeting at the end")
    val eidDaysLabel = T("Anzahl Tage", "Gün sayısı", "Number of days")

    fun hijriShort(day: Int, month: Int, year: Int, l: Lang) = (if (l == Lang.DE) "$day. " else "$day ") + hijriMonths[month - 1][l] + " $year"
}
