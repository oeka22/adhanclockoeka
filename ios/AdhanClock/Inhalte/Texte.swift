// Automatisch aus der Android-App übernommen (ios/werkzeuge). Nicht von Hand ändern;
// Abweichungen für iOS stehen in TexteIOS.swift.

enum S {
    static let prayerNames: [T] = [
        T("Fajr", "İmsak", "Fajr", "الفجر"),
        T("Sonnenaufgang", "Güneş", "Sunrise", "الشروق"),
        T("Dhuhr", "Öğle", "Dhuhr", "الظهر"),
        T("Asr", "İkindi", "Asr", "العصر"),
        T("Maghrib", "Akşam", "Maghrib", "المغرب"),
        T("Isha", "Yatsı", "Isha", "العشاء"),
    ]
    static let prayerArabic: [String] = [
        "الفجر",
        "الشروق",
        "الظهر",
        "العصر",
        "المغرب",
        "العشاء",
    ]
    static let nextPrayer = T("Nächstes Gebet", "Sıradaki vakit", "Next prayer", "الصلاة القادمة")
    static let remaining = T("verbleibend", "kaldı", "remaining", "متبقٍّ")
    static let morningImpulse = T("Impuls am Morgen", "Sabah tefekkürü", "Morning reflection", "تأمل الصباح")
    static let eveningImpulse = T("Impuls am Abend", "Akşam tefekkürü", "Evening reflection", "تأمل المساء")
    static let quran = T("Koran", "Kur'an", "Qur'an", "القرآن")
    static let hadith = T("Hadith", "Hadis", "Hadith", "حديث")
    static let openAdhkar = T("Adhkar & Sunnah zum Gebet", "Namaz zikirleri ve sünnetler", "Adhkar & Sunnah for this prayer", "الأذكار والسنن لهذه الصلاة")
    static let settings = T("Einstellungen", "Ayarlar", "Settings", "الإعدادات")
    static let noLocation = T("Kein Standort gesetzt – tippe hier, um ihn festzulegen.", "Konum ayarlanmadı – ayarlamak için dokun.", "No location set – tap here to set it.", "لم يُحدَّد موقع – اضغط هنا لتحديده.")
    static let timeFor = T("Zeit für %@", "%@ vakti", "Time for %@", "حان وقت %@")
    static let adhanPlaying = T("Gebetsruf läuft", "Ezan okunuyor", "Adhan playing", "الأذان يُرفع")
    static let stop = T("Stopp", "Durdur", "Stop", "إيقاف")
    static let tapForAdhkar = T("Tippen für Adhkar und Sunnah-Gebete", "Zikirler ve sünnetler için dokun", "Tap for adhkar and sunnah prayers", "اضغط للأذكار والسنن")
    static let reminderIn = T("%@ in %ld Minuten", "%@ vaktine %ld dakika", "%@ in %ld minutes", "%@ بعد %ld دقيقة")
    static let adhanOn = T("Gebetsruf an", "Ezan açık", "Adhan on", "الأذان مفعّل")
    static let adhanOff = T("Gebetsruf aus", "Ezan kapalı", "Adhan off", "الأذان متوقف")
    static let atAdhan = T("Beim Gebetsruf", "Ezan okunurken", "During the adhan", "أثناء الأذان")
    static let sunnahPrayers = T("Sunnah-Gebete", "Sünnet namazları", "Sunnah prayers", "السنن الرواتب")
    static let afterSalah = T("Nach dem Gebet", "Namazdan sonra", "After the prayer", "بعد الصلاة")
    static let tapToCount = T("Bei jeder Wiederholung einmal auf die Karte tippen.", "Her tekrarda karta bir kez dokun.", "Tap the card once per repetition.", "اضغط على البطاقة مرة لكل تكرار.")
    static let reset = T("Zurücksetzen", "Sıfırla", "Reset", "إعادة")
    static let source = T("Quelle", "Kaynak", "Source", "المصدر")
    static let language = T("Sprache", "Dil", "Language", "اللغة")
    static let showTranslit = T("Umschrift anzeigen", "Okunuşu göster", "Show transliteration", "إظهار النطق اللاتيني")
    static let showArabic = T("Arabische Schrift anzeigen", "Arapça yazıyı göster", "Show Arabic script", "إظهار الخط العربي")
    static let nowLabel = T("Jetzt", "Şimdi", "Now", "الآن")
    static let atLabel = T("%@ um", "%@ vakti", "%@ at", "%@ في")
    static let location = T("Standort", "Konum", "Location", "الموقع")
    static let useGps = T("Aktuellen Standort verwenden", "Mevcut konumu kullan", "Use current location", "استخدام الموقع الحالي")
    static let searchCity = T("Stadt suchen", "Şehir ara", "Search city", "البحث عن مدينة")
    static let cityHint = T("z. B. Köln", "örn. Köln", "e.g. Cologne", "مثلًا: كولونيا")
    static let manualCoords = T("Koordinaten (Breite, Länge)", "Koordinatlar (enlem, boylam)", "Coordinates (lat, lng)", "الإحداثيات (العرض، الطول)")
    static let save = T("Übernehmen", "Uygula", "Apply", "تطبيق")
    static let method = T("Berechnungsmethode", "Hesaplama yöntemi", "Calculation method", "طريقة الحساب")
    static let asrMadhhab = T("Asr-Berechnung", "İkindi hesabı", "Asr calculation", "حساب العصر")
    static let asrStandard = T("Standard (Shafi'i, Maliki, Hanbali)", "Standart (Şafii, Maliki, Hanbeli)", "Standard (Shafi'i, Maliki, Hanbali)", "الجمهور (الشافعي، المالكي، الحنبلي)")
    static let asrHanafi = T("Hanafi", "Hanefi (Asr-ı sani)", "Hanafi", "الحنفي")
    static let highLat = T("Regel für hohe Breiten", "Yüksek enlem kuralı", "High-latitude rule", "قاعدة خطوط العرض العليا")
    static let highLatNames: [T] = [
        T("Winkelbasiert (empfohlen)", "Açıya dayalı (önerilen)", "Angle-based (recommended)", "حسب الزاوية (موصى به)"),
        T("Nachtmitte", "Gecenin ortası", "Middle of the night", "منتصف الليل"),
        T("Ein Siebtel der Nacht", "Gecenin yedide biri", "One seventh of the night", "سُبع الليل"),
        T("Keine", "Yok", "None", "لا شيء"),
    ]
    static let offsets = T("Korrektur in Minuten", "Dakika düzeltmesi", "Adjustment in minutes", "تعديل بالدقائق")
    static let adhanSection = T("Gebetsruf", "Ezan", "Adhan", "الأذان")
    static let adhanFor = T("Gebetsruf bei", "Ezan okunacak vakitler", "Adhan for", "الأذان لـ")
    static let adhanSound = T("Gebetsruf-Audiodatei", "Ezan ses dosyası", "Adhan audio file", "ملف صوت الأذان")
    static let fajrSound = T("Eigene Datei für Fajr", "İmsak için ayrı dosya", "Separate file for Fajr", "ملف منفصل للفجر")
    static let chooseFile = T("Datei wählen", "Dosya seç", "Choose file", "اختيار ملف")
    static let defaultSound = T("Standard-Weckton des Geräts", "Cihazın varsayılan alarm sesi", "Device default alarm sound", "صوت المنبّه الافتراضي للجهاز")
    static let sameAsOthers = T("Wie bei den anderen Gebeten", "Diğer vakitlerle aynı", "Same as other prayers", "مثل الصلوات الأخرى")
    static let test = T("Testen", "Dene", "Test", "تجربة")
    static let reminderBefore = T("Vorab-Erinnerung (Minuten, 0 = aus)", "Önceden hatırlatma (dakika, 0 = kapalı)", "Reminder before (minutes, 0 = off)", "تذكير قبل الصلاة (بالدقائق، ٠ = متوقف)")
    static let display = T("Anzeige", "Görünüm", "Display", "العرض")
    static let keepScreenOn = T("Bildschirm anlassen (Wanduhr-Modus)", "Ekranı açık tut (duvar saati)", "Keep screen on (wall clock mode)", "إبقاء الشاشة مضاءة (وضع ساعة الحائط)")
    static let hijriOffset = T("Hijri-Datum Korrektur (Tage)", "Hicri tarih düzeltmesi (gün)", "Hijri date adjustment (days)", "تعديل التاريخ الهجري (أيام)")
    static let permissions = T("Berechtigungen", "İzinler", "Permissions", "الأذونات")
    static let exactAlarmInfo = T("Für pünktliche Gebetsrufe die Berechtigung „Wecker & Erinnerungen“ erlauben.", "Ezanın tam vaktinde okunması için „Alarmlar ve hatırlatıcılar“ iznini verin.", "Allow “Alarms & reminders” so the adhan plays exactly on time.", "اسمح بـ«المنبّهات والتذكيرات» ليُرفع الأذان في وقته تمامًا.")
    static let openSettings = T("Erlauben", "İzin ver", "Allow", "سماح")
    static let batteryInfo = T("Tipp: Akku-Optimierung für Adhan-Clock-oeka deaktivieren, damit der Gebetsruf zuverlässig kommt.", "İpucu: Ezanın güvenilir okunması için Adhan-Clock-oeka uygulamasında pil optimizasyonunu kapatın.", "Tip: disable battery optimisation for Adhan-Clock-oeka so the adhan is reliable.", "نصيحة: أوقف تحسين البطارية لتطبيق Adhan-Clock-oeka ليعمل الأذان بموثوقية.")
    static let locating = T("Standort wird ermittelt …", "Konum belirleniyor …", "Locating …", "جارٍ تحديد الموقع …")
    static let locationFailed = T("Standort nicht gefunden.", "Konum bulunamadı.", "Location not found.", "لم يُعثر على الموقع.")
    static let locationSet = T("Standort gesetzt: %@", "Konum ayarlandı: %@", "Location set: %@", "تم تحديد الموقع: %@")
    static let nextAdhan = T("Nächster Gebetsruf: %@", "Sıradaki ezan: %@", "Next adhan: %@", "الأذان القادم: %@")
    static let audioHint = T("Wähle eine MP3-Datei eines Gebetsrufs von deinem Gerät. Ohne Datei wird der Standard-Weckton verwendet.", "Cihazınızdan bir ezan MP3 dosyası seçin. Dosya seçilmezse varsayılan alarm sesi çalar.", "Pick an adhan MP3 from your device. Without a file the default alarm sound is used.", "اختر ملف أذان MP3 من جهازك. بدون ملف يُستخدم صوت المنبّه الافتراضي.")
    static let design = T("Design", "Tasarım", "Design", "التصميم")
    static let designPage = T("Designs", "Tasarımlar", "Designs", "التصاميم")
    static let designIntro = T("Tippe auf eine Vorschau, um das Design zu übernehmen. Alle Funktionen bleiben in jedem Design gleich.", "Tasarımı uygulamak için bir önizlemeye dokunun. Tüm işlevler her tasarımda aynı kalır.", "Tap a preview to apply the design. All functions stay the same in every design.", "اضغط على معاينة لتطبيق التصميم. تبقى جميع الوظائف كما هي في كل تصميم.")
    static let chooseDesign = T("Alle Designs ansehen ›", "Tüm tasarımları gör ›", "Browse all designs ›", "عرض جميع التصاميم ›")
    static let currentDesign = T("Aktuelles Design", "Geçerli tasarım", "Current design", "التصميم الحالي")
    static let classicDesign = T("Klassisch", "Klasik", "Classic", "كلاسيكي")
    static let classicDesc = T("Das bisherige Design mit Ring – mit 5 Farben und 4 Stilen.", "Halkalı önceki tasarım – 5 renk ve 4 stil ile.", "The original ring design – with 5 colours and 4 styles.", "التصميم الأصلي بالحلقة – بخمسة ألوان وأربعة أنماط.")
    static let newDesigns = T("Neue Designs", "Yeni tasarımlar", "New designs", "تصاميم جديدة")
    static let active = T("aktiv", "etkin", "active", "مفعّل")
    static let colors = T("Farben", "Renkler", "Colours", "الألوان")
    static let sources = T("Quellen", "Kaynaklar", "Sources", "المصادر")
    static let sourcesInfo = T("Deaktivierte Quellen werden nicht mehr für Tagesimpulse und Adhkar verwendet. Ein Inhalt bleibt sichtbar, solange mindestens eine seiner Quellen aktiv ist.", "Kapatılan kaynaklar artık günlük tefekkür ve zikirler için kullanılmaz. Bir içerik, kaynaklarından en az biri açık olduğu sürece gösterilir.", "Disabled sources are no longer used for daily reflections and adhkar. An item stays visible as long as at least one of its sources is enabled.", "المصادر المعطّلة لا تُستخدم بعد الآن للتأملات اليومية والأذكار. يبقى العنصر ظاهرًا ما دام أحد مصادره مفعّلًا.")
    static let itemsCount = T("%ld Inhalte", "%ld içerik", "%ld items", "%ld عنصر")
    static let allSourcesOff = T("Alle Quellen für den Tagesimpuls sind deaktiviert.", "Günlük tefekkür için tüm kaynaklar kapalı.", "All sources for the daily reflection are disabled.", "جميع مصادر التأمل اليومي معطّلة.")
    static let defaultForAll = T("Standard für alle Gebete", "Tüm vakitler için varsayılan", "Default for all prayers", "الافتراضي لجميع الصلوات")
    static let perPrayer = T("Individuell je Gebet", "Vakte göre ayrı", "Individual per prayer", "لكل صلاة على حدة")
    static let useDefault = T("wie Standard", "varsayılan gibi", "same as default", "مثل الافتراضي")
    static let file = T("Datei", "Dosya", "File", "ملف")
    static let link = T("Link", "Bağlantı", "Link", "رابط")
    static let enterLink = T("Audio-Link eingeben", "Ses bağlantısı girin", "Enter audio link", "أدخل رابط الصوت")
    static let linkHint = T("Direkter https-Link zu einer Audiodatei (z. B. …/adhan.mp3). Die Datei wird einmal heruntergeladen und offline abgespielt.", "Bir ses dosyasına doğrudan https bağlantısı (örn. …/ezan.mp3). Dosya bir kez indirilir ve çevrimdışı çalınır.", "Direct https link to an audio file (e.g. …/adhan.mp3). The file is downloaded once and played offline.", "رابط https مباشر لملف صوتي (مثل …/adhan.mp3). يُحمَّل الملف مرة واحدة ويُشغَّل دون اتصال.")
    static let downloading = T("Wird heruntergeladen …", "İndiriliyor …", "Downloading …", "جارٍ التحميل …")
    static let downloadOk = T("Gebetsruf gespeichert", "Ezan kaydedildi", "Adhan saved", "تم حفظ الأذان")
    static let downloadFailed = T("Download fehlgeschlagen. Ist es ein direkter Link zu einer Audiodatei?", "İndirme başarısız. Bağlantı doğrudan bir ses dosyasına mı?", "Download failed. Is it a direct link to an audio file?", "فشل التحميل. هل هو رابط مباشر لملف صوتي؟")
    static let youtubeNotSupported = T("YouTube-Links werden nicht unterstützt: YouTube erlaubt nicht, nur den Ton aus Videos abzuspielen. Bitte einen direkten Link zu einer MP3-Datei verwenden.", "YouTube bağlantıları desteklenmez: YouTube, videolardan yalnızca sesin çalınmasına izin vermez. Lütfen doğrudan bir MP3 bağlantısı kullanın.", "YouTube links are not supported: YouTube does not allow playing only the audio of videos. Please use a direct link to an MP3 file.", "روابط يوتيوب غير مدعومة: لا يسمح يوتيوب بتشغيل صوت المقاطع فقط. يرجى استخدام رابط مباشر لملف MP3.")
    static let httpsOnly = T("Bitte einen https-Link verwenden.", "Lütfen https bağlantısı kullanın.", "Please use an https link.", "يرجى استخدام رابط https.")
    static let cancel = T("Abbrechen", "İptal", "Cancel", "إلغاء")
    static let ok = T("OK", "Tamam", "OK", "موافق")
    static let qibla = T("Qibla-Kompass", "Kıble pusulası", "Qibla compass", "بوصلة القبلة")
    static let adhkarShort = T("Adhkar", "Zikirler", "Adhkar", "الأذكار")
    static let qiblaShort = T("Qibla", "Kıble", "Qibla", "القبلة")
    static let qiblaInfo = T("Qibla: %ld° · %,d km bis Mekka", "Kıble: %ld° · Mekke'ye %,d km", "Qibla: %ld° · %,d km to Makkah", "القبلة: %ld° · ‏%,d كم إلى مكة")
    static let compassHint = T("Handy flach halten und drehen, bis die Kaaba oben am Pfeil steht.", "Telefonu düz tut ve Kâbe oku üstteki işarete gelene kadar dön.", "Hold the phone flat and turn until the Kaaba points to the top marker.", "أمسك الهاتف أفقيًا ودُر حتى تشير الكعبة إلى العلامة العلوية.")
    static let calibrate = T("Kompass ungenau: Handy einige Male in Form einer liegenden 8 bewegen und von Metall/Magneten fernhalten.", "Pusula hassas değil: telefonu birkaç kez yatay 8 çizerek hareket ettir, metal ve mıknatıslardan uzak tut.", "Compass inaccurate: move the phone in a figure-8 a few times and keep it away from metal/magnets.", "البوصلة غير دقيقة: حرّك الهاتف على شكل الرقم 8 عدة مرات وأبعده عن المعادن والمغناطيس.")
    static let noCompassData = T("Der Kompass-Sensor liefert keine Daten. Bitte das Handy neu starten oder prüfen, ob eine Hülle mit Magnet stört.", "Pusula sensörü veri vermiyor. Telefonu yeniden başlat veya mıknatıslı kılıfın etkisini kontrol et.", "The compass sensor delivers no data. Restart the phone or check whether a magnetic case interferes.", "مستشعر البوصلة لا يرسل بيانات. أعد تشغيل الهاتف أو تحقّق مما إذا كان غطاء مغناطيسي يسبب تشويشًا.")
    static let facingQibla = T("Richtung Qibla", "Kıble yönündesin", "Facing the qibla", "باتجاه القبلة")
    static let turnRight = T("%ld° nach rechts drehen", "%ld° sağa dön", "Turn %ld° right", "استدر %ld° يمينًا")
    static let turnLeft = T("%ld° nach links drehen", "%ld° sola dön", "Turn %ld° left", "استدر %ld° يسارًا")
    static let noCompass = T("Dieses Gerät hat keinen Kompass-Sensor.", "Bu cihazda pusula sensörü yok.", "This device has no compass sensor.", "لا يحتوي هذا الجهاز على مستشعر بوصلة.")
    static let guide = T("Gebetsanleitung", "Namaz rehberi", "Prayer guide", "دليل الصلاة")
    static let guideShort = T("Anleitung", "Rehber", "Guide", "الدليل")
    static let structure = T("Aufbau des %@-Gebets", "%@ namazının yapısı", "Structure of the %@ prayer", "هيئة صلاة %@")
    static let rakat = T("Rakʿa", "rekât", "rak'ah", "ركعة")
    static let wuduTitle = T("Gebetswaschung (Wudu)", "Abdest", "Ablution (wudu)", "الوضوء")
    static let salahTitle = T("So wird gebetet – Schritt für Schritt", "Namaz nasıl kılınır – adım adım", "How to pray – step by step", "كيف تصلي – خطوة بخطوة")
    static let ringBig = T("Großer Wert im Kreis", "Halkadaki büyük değer", "Large value in the ring", "القيمة الكبيرة في الحلقة")
    static let ringOptions: [T] = [
        T("Countdown bis zum Gebet", "Vakte kalan süre", "Countdown to prayer", "العدّ التنازلي للصلاة"),
        T("Uhrzeit des Gebets", "Vaktin saati", "Time of the prayer", "وقت الصلاة"),
        T("Aktuelle Uhrzeit", "Şu anki saat", "Current time", "الوقت الحالي"),
    ]
    static let leftLabel = T("Noch", "Kalan", "Left", "متبقٍ")
    static let centerBig = T("Groß in der Mitte", "Ortada büyük", "Large in the middle", "كبير في الوسط")
    static let centerOptions: [T] = [
        T("Restzeit", "Kalan süre", "Time left", "الوقت المتبقي"),
        T("Gebetszeit", "Vakit saati", "Prayer time", "وقت الصلاة"),
        T("Uhrzeit", "Saat", "Clock", "الساعة"),
    ]
    static let centerInfo = T("Die Werte tauschen nur den Platz – die Schriftgröße bleibt an ihrer Position (Mitte groß, Seiten klein).", "Değerler yalnızca yer değiştirir – yazı boyutu konumunda kalır (ortası büyük, yanlar küçük).", "The values only swap places – the font size stays with its position (middle large, sides small).", "تتبادل القيم أماكنها فقط – ويبقى حجم الخط ثابتًا في موضعه (الوسط كبير والجانبان صغيران).")
    static let headerClock = T("Uhrzeit oben anzeigen", "Saati üstte göster", "Show clock at the top", "إظهار الساعة في الأعلى")
    static let showSeconds = T("Sekunden anzeigen", "Saniyeleri göster", "Show seconds", "إظهار الثواني")
    static let clockSize = T("Größe der Uhrzeit oben", "Üstteki saatin boyutu", "Size of the top clock", "حجم الساعة العلوية")
    static let sizes: [T] = [
        T("Klein", "Küçük", "Small", "صغير"),
        T("Mittel", "Orta", "Medium", "متوسط"),
        T("Groß", "Büyük", "Large", "كبير"),
    ]
    static let at = T("um %@", "saat %@", "at %@", "في %@")
    static let presets = T("Vorschläge (Wikimedia Commons)", "Öneriler (Wikimedia Commons)", "Suggestions (Wikimedia Commons)", "اقتراحات (ويكيميديا كومنز)")
    static let presetInfo = T("Frei lizenzierte Aufnahmen. Tippen lädt die Datei herunter. Lizenz und Urheber: Dateiseite auf commons.wikimedia.org.", "Serbest lisanslı kayıtlar. Dokununca dosya indirilir. Lisans ve sahibi: commons.wikimedia.org dosya sayfası.", "Freely licensed recordings. Tap to download. Licence and author: file page on commons.wikimedia.org.", "تسجيلات بترخيص حر. اضغط للتحميل. الترخيص والمؤلف: صفحة الملف على commons.wikimedia.org.")
    static let orOwnLink = T("Oder eigener Link:", "Veya kendi bağlantın:", "Or your own link:", "أو رابطك الخاص:")
    static let styleLabel = T("Stil", "Stil", "Style", "النمط")
    static let choose = T("Auswählen", "Seç", "Choose", "اختيار")
    static let more = T("Weitere", "Diğer", "More", "المزيد")
    static let fileFromPhone = T("Datei vom Handy …", "Telefondan dosya …", "File from phone …", "ملف من الهاتف …")
    static let clapHint = T("3× klatschen zum Stoppen", "Durdurmak için 3 kez alkışla", "Clap 3× to stop", "صفّق ٣ مرات للإيقاف")
    static let clapSetting = T("Gebetsruf durch 3× Klatschen stoppen", "Ezanı 3 kez alkışlayarak durdur", "Stop the adhan by clapping 3×", "إيقاف الأذان بالتصفيق ٣ مرات")
    static let clapInfo = T("Funktioniert, solange der Gebetsruf läuft und die App (Glocke oder Startseite) sichtbar ist. Das Mikrofon hört nur in dieser Zeit zu; nichts wird gespeichert. Bei sehr lautem Gebetsruf direkt neben dem Gerät kann die Erkennung unzuverlässig sein.", "Ezan çalarken ve uygulama (zil veya ana ekran) görünürken çalışır. Mikrofon yalnızca bu sırada dinler; hiçbir şey kaydedilmez. Ezan cihazın hemen yanında çok yüksek sesle çalıyorsa algılama güvenilir olmayabilir.", "Works while the adhan is playing and the app (bell or home screen) is visible. The microphone only listens during that time; nothing is stored. With a very loud adhan right next to the device detection may be unreliable.", "يعمل أثناء رفع الأذان وما دام التطبيق (الجرس أو الشاشة الرئيسية) ظاهرًا. لا يستمع الميكروفون إلا في هذا الوقت، ولا يُحفظ شيء. وإذا كان الأذان عاليًا جدًا بجوار الجهاز فقد لا يكون الاكتشاف موثوقًا.")
    static let adhkarPlaying = T("Adhkar läuft", "Ezkâr okunuyor", "Adhkar playing", "الأذكار تُتلى")
    static let builtinAdhan = T("In der App enthalten", "Uygulamada mevcut", "Included in the app", "مضمَّن في التطبيق")
    static let adhkarAudioSection = T("Adhkar nach dem Gebetsruf (Morgen & Abend)", "Ezandan sonra ezkâr (sabah ve akşam)", "Adhkar after the adhan (morning & evening)", "الأذكار بعد الأذان (الصباح والمساء)")
    static let adhkarAudioInfo = T("Nach dem Gebetsruf zu Fajr (Morgen-Adhkar) und Maghrib (Abend-Adhkar) wird direkt im Anschluss ein Adhkar-Audio abgespielt – als MP3-Datei, Link oder eigene Aufnahme, genau wie beim Gebetsruf. Stoppen geht wie beim Gebetsruf (Stopp-Knopf, Benachrichtigung, 3× Klatschen).", "Sabah (Fecir) ve akşam (Mağrib) ezanından hemen sonra bir ezkâr sesi çalınır – ezandaki gibi MP3 dosyası, bağlantı veya kendi kaydın. Durdurma ezandaki gibidir (durdur düğmesi, bildirim, 3 kez alkış).", "Right after the adhan at Fajr (morning adhkar) and Maghrib (evening adhkar) an adhkar audio is played – as MP3 file, link or own recording, just like the adhan. Stop it like the adhan (stop button, notification, clap 3×).", "بعد أذان الفجر (أذكار الصباح) والمغرب (أذكار المساء) يُشغَّل صوت أذكار مباشرة – كملف MP3 أو رابط أو تسجيل خاص، تمامًا كالأذان. ويُوقَف كالأذان (زر الإيقاف، الإشعار، التصفيق ٣ مرات).")
    static let adhkarAudioOn = T("Adhkar nach dem Gebetsruf abspielen", "Ezandan sonra ezkârı çal", "Play adhkar after the adhan", "تشغيل الأذكار بعد الأذان")
    static let adhkarModes: [T] = [
        T("Aus", "Kapalı", "Off", "إيقاف"),
        T("Automatisch", "Otomatik", "Automatic", "تلقائي"),
        T("Auswahl", "Seçim", "Choose", "اختيار"),
    ]
    static let adhkarModeInfo: [T] = [
        T("Keine Adhkar-Wiedergabe nach dem Gebetsruf.", "Ezandan sonra ezkâr çalınmaz.", "No adhkar playback after the adhan.", "لا تشغيل للأذكار بعد الأذان."),
        T("Das gewählte Adhkar startet direkt nach dem Gebetsruf.", "Seçilen ezkâr ezandan hemen sonra başlar.", "The chosen adhkar starts right after the adhan.", "تبدأ الأذكار المختارة مباشرة بعد الأذان."),
        T("Nach dem Gebetsruf erscheint 30 Sekunden lang ein Fenster mit allen passenden Adhkar – eins antippen zum Starten. Es wird nichts automatisch abgespielt.", "Ezandan sonra 30 saniye boyunca uygun tüm ezkârların listesi görünür – başlatmak için birine dokun. Otomatik çalma olmaz.", "After the adhan a window with all matching adhkar is shown for 30 seconds – tap one to start. Nothing plays automatically.", "بعد الأذان تظهر لمدة ٣٠ ثانية نافذة بكل الأذكار المناسبة – اضغط على أحدها للبدء. لا يُشغَّل شيء تلقائيًا."),
    ]
    static let adhkarPickTitle = T("Adhkar abspielen?", "Ezkâr çalınsın mı?", "Play adhkar?", "تشغيل الأذكار؟")
    static let adhkarPickMorning = T("Morgen-Adhkar", "Sabah ezkârı", "Morning adhkar", "أذكار الصباح")
    static let adhkarPickEvening = T("Abend-Adhkar", "Akşam ezkârı", "Evening adhkar", "أذكار المساء")
    static let closesIn = T("Schließt in %ld s", "%ld sn içinde kapanır", "Closes in %ld s", "يُغلق بعد %ld ث")
    static let close = T("Schließen", "Kapat", "Close", "إغلاق")
    static let adhkarCustom = T("Eigene Auswahl", "Kendi seçimin", "Own choice", "اختيارك")
    static let adhkarMorning = T("Morgen-Adhkar (nach Fajr)", "Sabah ezkârı (Fecir sonrası)", "Morning adhkar (after Fajr)", "أذكار الصباح (بعد الفجر)")
    static let adhkarEvening = T("Abend-Adhkar (nach Maghrib)", "Akşam ezkârı (Mağrib sonrası)", "Evening adhkar (after Maghrib)", "أذكار المساء (بعد المغرب)")
    static let adhkarNone = T("kein Audio gewählt", "ses seçilmedi", "no audio chosen", "لم يُختر صوت")
    static let adhkarAfterStop = T("Adhkar auch abspielen, wenn der Gebetsruf gestoppt wird", "Ezan durdurulsa da ezkârı çal", "Play adhkar even if the adhan is stopped", "تشغيل الأذكار حتى لو أُوقف الأذان")
    static let adhkarAfterStopInfo = T("An: Wer den Gebetsruf stoppt, hört direkt danach das Adhkar. Aus: Stopp beendet Gebetsruf und Adhkar zusammen.", "Açık: Ezanı durduran hemen ardından ezkârı duyar. Kapalı: Durdur, ezanı ve ezkârı birlikte bitirir.", "On: stopping the adhan starts the adhkar right away. Off: stop ends adhan and adhkar together.", "تشغيل: إيقاف الأذان يبدأ الأذكار فورًا. إيقاف: زر الإيقاف ينهي الأذان والأذكار معًا.")
    static let pageDisplay = T("Anzeige & Wanduhr", "Görünüm ve duvar saati", "Display & wall clock", "العرض وساعة الحائط")
    static let pageTimes = T("Gebetszeiten", "Namaz vakitleri", "Prayer times", "مواقيت الصلاة")
    static let pageAdhan = T("Gebetsruf", "Ezan", "Adhan", "الأذان")
    static let pageAdhkar = T("Adhkar", "Ezkâr", "Adhkar", "الأذكار")
    static let pageContent = T("Inhalte & Quellen", "İçerik ve kaynaklar", "Content & sources", "المحتوى والمصادر")
    static let pageSystem = T("System", "Sistem", "System", "النظام")
    static let pageRamadan = T("Ramadan", "Ramazan", "Ramadan", "رمضان")
    static let pageTitles: [T] = [
        T("Anzeige & Wanduhr", "Görünüm ve duvar saati", "Display & wall clock", "العرض وساعة الحائط"),
        T("Gebetszeiten", "Namaz vakitleri", "Prayer times", "مواقيت الصلاة"),
        T("Gebetsruf", "Ezan", "Adhan", "الأذان"),
        T("Adhkar", "Ezkâr", "Adhkar", "الأذكار"),
        T("Inhalte & Quellen", "İçerik ve kaynaklar", "Content & sources", "المحتوى والمصادر"),
        T("System", "Sistem", "System", "النظام"),
        T("Ramadan", "Ramazan", "Ramadan", "رمضان"),
    ]
    static let pageHints: [T] = [
        T("Sprache, Arabisch, Umschrift, Hadith-Schrift, Knöpfe, Design, Nachtmodus", "Dil, Arapça, okunuş, hadis yazısı, düğmeler, tasarım, gece modu", "Language, Arabic, transliteration, hadith font, buttons, design, night mode", "اللغة، العربية، النطق اللاتيني، خط الحديث، الأزرار، التصميم، الوضع الليلي"),
        T("Standort, Moschee-Kalender, Berechnung, Korrekturen", "Konum, cami takvimi, hesaplama, düzeltmeler", "Location, mosque calendar, calculation, corrections", "الموقع، تقويم المسجد، الحساب، التصحيحات"),
        T("Ton und Lautstärke je Gebet, Erinnerung, Klatschen, Aufnahmen", "Vakit başına ses ve seviye, hatırlatma, alkış, kayıtlar", "Sound and volume per prayer, reminder, clapping, recordings", "الصوت ومستواه لكل صلاة، التذكير، التصفيق، التسجيلات"),
        T("Morgen- und Abend-Adhkar nach dem Gebetsruf", "Ezandan sonra sabah ve akşam ezkârı", "Morning and evening adhkar after the adhan", "أذكار الصباح والمساء بعد الأذان"),
        T("Hadith- und Koran-Quellen, eigene Quellen", "Hadis ve Kur'an kaynakları, kendi kaynaklar", "Hadith and Quran sources, own sources", "مصادر الحديث والقرآن، مصادرك الخاصة"),
        T("Berechtigungen, Akku, Diagnose, Einrichtung, Version", "İzinler, pil, teşhis, kurulum, sürüm", "Permissions, battery, diagnosis, setup, version", "الأذونات، البطارية، التشخيص، الإعداد، الإصدار"),
        T("Countdown, Sahur-Wecker, Iftar, Tarawih, Schmuck, Eid", "Geri sayım, sahur alarmı, iftar, teravih, süsleme, bayram", "Countdown, suhoor alarm, iftar, Tarawih, decoration, Eid", "العد التنازلي، منبّه السحور، الإفطار، التراويح، الزينة، العيد"),
    ]
    static let hadithSize = T("Schriftgröße Hadith/Sure", "Hadis/sure yazı boyutu", "Hadith/surah font size", "حجم خط الحديث/السورة")
    static let hadithSizes: [T] = [
        T("Sehr klein", "Çok küçük", "Very small", "صغير جدًا"),
        T("Klein", "Küçük", "Small", "صغير"),
        T("Mittel", "Orta", "Medium", "متوسط"),
        T("Normal", "Normal", "Normal", "عادي"),
        T("Groß", "Büyük", "Large", "كبير"),
    ]
    static let buttonsMode = T("Knöpfe auf der Startseite", "Ana ekrandaki düğmeler", "Buttons on the home screen", "الأزرار على الشاشة الرئيسية")
    static let buttonsModes: [T] = [
        T("Immer sichtbar", "Hep görünür", "Always visible", "ظاهرة دائمًا"),
        T("Bei Berührung", "Dokununca", "On touch", "عند اللمس"),
    ]
    static let buttonsInfo = T("„Bei Berührung“: Adhkar, Qibla, Anleitung und Einstellungen sind ausgeblendet; ein Tippen auf den Bildschirm zeigt sie 10 Sekunden lang.", "„Dokununca“: Ezkâr, Kıble, Rehber ve Ayarlar gizlidir; ekrana dokunmak onları 10 saniye gösterir.", "“On touch”: Adhkar, Qibla, Guide and Settings are hidden; tapping the screen shows them for 10 seconds.", "«عند اللمس»: الأذكار والقبلة والدليل والإعدادات مخفية؛ لمس الشاشة يُظهرها لمدة ١٠ ثوانٍ.")
    static let diagnosis = T("Diagnose & Einrichtung", "Teşhis ve kurulum", "Diagnosis & setup", "التشخيص والإعداد")
    static let setupAgain = T("Einrichtungs-Assistent erneut starten", "Kurulum sihirbazını yeniden başlat", "Run the setup assistant again", "تشغيل مساعد الإعداد مرة أخرى")
    static let stopAdhkar = T("Adhkar stoppen", "Ezkârı durdur", "Stop adhkar", "إيقاف الأذكار")
    static let nowPlaying = T("Läuft", "Çalıyor", "Playing", "قيد التشغيل")
    static let remainingFmt = T("noch %@", "kalan %@", "%@ left", "متبقٍّ %@")
    static let minimize = T("Ausblenden", "Gizle", "Hide", "إخفاء")
    static let dayNight = T("Tag/Nacht-Wechsel", "Gündüz/gece değişimi", "Day/night switch", "التبديل بين النهار والليل")
    static let dayNightInfo = T("Automatisch wechseln: ab Fajr das Tag-Design, ab Maghrib das Nacht-Design. Ist der Wechsel aus, gilt das unten gewählte Design.", "Otomatik değişim: Fecirden itibaren gündüz tasarımı, Mağribden itibaren gece tasarımı. Kapalıysa aşağıda seçilen tasarım geçerlidir.", "Switch automatically: from Fajr the day design, from Maghrib the night design. When off, the design chosen below applies.", "تبديل تلقائي: من الفجر تصميم النهار، ومن المغرب تصميم الليل. عند الإيقاف يُطبَّق التصميم المختار أدناه.")
    static let dayDesign = T("Tag-Design", "Gündüz tasarımı", "Day design", "تصميم النهار")
    static let nightDesign = T("Nacht-Design", "Gece tasarımı", "Night design", "تصميم الليل")
    static let setupTitle = T("Willkommen", "Hoş geldiniz", "Welcome", "أهلًا وسهلًا")
    static let setupSteps: [T] = [
        T("Sprache", "Dil", "Language", "اللغة"),
        T("Standort", "Konum", "Location", "الموقع"),
        T("Gebetsruf", "Ezan", "Adhan", "الأذان"),
        T("Freigaben", "İzinler", "Permissions", "الأذونات"),
        T("Design", "Tasarım", "Design", "التصميم"),
    ]
    static let setupLocInfo = T("Für genaue Gebetszeiten wird dein Standort benötigt. Alternativ kannst du den Kalender deiner Moschee verwenden.", "Doğru vakitler için konumun gerekir. Alternatif olarak camiinin takvimini kullanabilirsin.", "Accurate times need your location. Alternatively you can use your mosque's calendar.", "المواقيت الدقيقة تحتاج إلى موقعك. ويمكنك بدلًا من ذلك استخدام تقويم مسجدك.")
    static let setupLocate = T("Standort automatisch ermitteln", "Konumu otomatik bul", "Detect location automatically", "تحديد الموقع تلقائيًا")
    static let setupMosque = T("Moschee-Kalender / Stadt wählen …", "Cami takvimi / şehir seç …", "Choose mosque calendar / city …", "اختيار تقويم مسجد / مدينة …")
    static let setupAdhanInfo = T("Wähle den Gebetsruf und die Lautstärke für alle Gebete. Später kannst du beides je Gebet ändern.", "Tüm vakitler için ezanı ve ses seviyesini seç. Sonra her vakit için ayrı değiştirebilirsin.", "Choose the adhan and volume for all prayers. You can change both per prayer later.", "اختر الأذان ومستوى الصوت لجميع الصلوات. يمكنك لاحقًا تغييرهما لكل صلاة.")
    static let setupDesignInfo = T("Wähle das Aussehen. Du kannst es jederzeit unter Einstellungen › Anzeige & Wanduhr ändern.", "Görünümü seç. İstediğin zaman Ayarlar › Görünüm ve duvar saati altında değiştirebilirsin.", "Choose the look. You can change it any time under Settings › Display & wall clock.", "اختر المظهر. يمكنك تغييره في أي وقت من الإعدادات › العرض وساعة الحائط.")
    static let next = T("Weiter", "İleri", "Next", "التالي")
    static let back = T("Zurück", "Geri", "Back", "رجوع")
    static let skip = T("Überspringen", "Atla", "Skip", "تخطٍّ")
    static let finish = T("Fertig", "Bitti", "Done", "تم")
    static let allow = T("Erlauben", "İzin ver", "Allow", "سماح")
    static let permNotif = T("Benachrichtigungen", "Bildirimler", "Notifications", "الإشعارات")
    static let permNotifInfo = T("Für Gebetsruf, Erinnerung und den Stopp-Knopf in der Benachrichtigung.", "Ezan, hatırlatma ve bildirimdeki durdur düğmesi için.", "For the adhan, reminders and the stop button in the notification.", "للأذان والتذكيرات وزر الإيقاف في الإشعار.")
    static let permExact = T("Exakte Wecker", "Tam zamanlı alarmlar", "Exact alarms", "المنبّهات الدقيقة")
    static let permFull = T("Vollbild beim Gebetsruf", "Ezanda tam ekran", "Full screen at adhan", "ملء الشاشة عند الأذان")
    static let permLocation = T("Standort", "Konum", "Location", "الموقع")
    static let permLocationInfo = T("Für die automatische Berechnung der Gebetszeiten, die Qibla und Moscheen in der Nähe.", "Vakitlerin otomatik hesaplanması, kıble ve yakındaki camiler için.", "For automatic prayer times, the qibla and nearby mosques.", "لحساب المواقيت تلقائيًا، والقبلة، والمساجد القريبة.")
    static let permMic = T("Mikrofon", "Mikrofon", "Microphone", "الميكروفون")
    static let permMicInfo = T("Für „3× Klatschen zum Stoppen“ und eigene Aufnahmen. Es wird nur während des Gebetsrufs bzw. der Aufnahme zugehört, nichts wird gespeichert.", "„3 kez alkışla durdur“ ve kendi kayıtların için. Yalnızca ezan veya kayıt sırasında dinlenir, hiçbir şey saklanmaz.", "For “clap 3× to stop” and own recordings. It only listens during the adhan or a recording; nothing is stored.", "لـ«صفّق ٣ مرات للإيقاف» وللتسجيلات الخاصة. لا يستمع إلا أثناء الأذان أو التسجيل، ولا يُحفظ شيء.")
    static let permBattery = T("Akku-Optimierung aus", "Pil optimizasyonu kapalı", "Battery optimisation off", "إيقاف تحسين البطارية")
    static let setupPermsInfo = T("Damit der Gebetsruf zuverlässig kommt, braucht die App diese Freigaben. Du kannst sie auch später unter Einstellungen › System erteilen.", "Ezanın güvenilir çalması için uygulamanın bu izinlere ihtiyacı var. Bunları daha sonra Ayarlar › Sistem altında da verebilirsin.", "For a reliable adhan the app needs these permissions. You can also grant them later under Settings › System.", "ليُرفع الأذان بموثوقية يحتاج التطبيق إلى هذه الأذونات. ويمكنك منحها لاحقًا من الإعدادات › النظام.")
    static let nearbyMosques = T("Moscheen in der Nähe suchen (Mawaqit)", "Yakındaki camileri ara (Mawaqit)", "Find nearby mosques (Mawaqit)", "البحث عن مساجد قريبة (مواقيت)")
    static let mosqueSearchWord = T("Moschee nach Name oder Stadt suchen", "Camiyi ada veya şehre göre ara", "Search mosque by name or city", "البحث عن مسجد بالاسم أو المدينة")
    static let mosquePickTitle = T("Moscheen in die Kalender-Liste aufnehmen", "Camileri takvim listesine ekle", "Add mosques to the calendar list", "إضافة المساجد إلى قائمة التقاويم")
    static let mosqueAdd = T("Aufnehmen", "Ekle", "Add", "إضافة")
    static let mosqueNoneFound = T("Keine Moschee auf Mawaqit gefunden.", "Mawaqit'te cami bulunamadı.", "No mosque found on Mawaqit.", "لم يُعثر على مسجد في مواقيت.")
    static let mosqueSearchFailed = T("Mawaqit ist gerade nicht erreichbar. Bitte später noch einmal versuchen.", "Mawaqit'e şu an ulaşılamıyor. Lütfen daha sonra tekrar dene.", "Mawaqit can't be reached right now. Please try again later.", "تعذّر الوصول إلى مواقيت الآن. يرجى المحاولة لاحقًا.")
    static let mosqueNeedLocation = T("Bitte zuerst den Standort ermitteln.", "Lütfen önce konumu belirle.", "Please determine the location first.", "يرجى تحديد الموقع أولًا.")
    static let myMosques = T("Meine Moscheen", "Camilerim", "My mosques", "مساجدي")
    static let suggestions = T("Vorschläge", "Öneriler", "Suggestions", "اقتراحات")
    static let adhanRandom = T("Zufälliger Gebetsruf", "Rastgele ezan", "Random adhan", "أذان عشوائي")
    static let adhanRandomInfo = T("Bei jedem Gebet wird einer der eingebauten Gebetsrufe zufällig gewählt (nie zweimal hintereinander derselbe). Die Lautstärke je Gebet gilt weiter.", "Her vakitte yerleşik ezanlardan biri rastgele seçilir (art arda aynısı gelmez). Vakit başına ses seviyesi geçerli kalır.", "For every prayer one of the built-in adhans is chosen at random (never the same twice in a row). The volume per prayer still applies.", "في كل صلاة يُختار أحد الأذانات المضمّنة عشوائيًا (لا يتكرر مرتين متتاليتين). ويبقى مستوى الصوت لكل صلاة ساريًا.")
    static let adhkarRandom = T("Zufälliges Adhkar", "Rastgele ezkâr", "Random adhkar", "أذكار عشوائية")
    static let adhkarRandomInfo = T("Morgens und abends wird eines der eingebauten Adhkar zufällig gewählt.", "Sabah ve akşam yerleşik ezkârlardan biri rastgele seçilir.", "In the morning and evening one of the built-in adhkar is chosen at random.", "في الصباح والمساء يُختار أحد الأذكار المضمّنة عشوائيًا.")
    static let stopAdhan = T("Gebetsruf stoppen", "Ezanı durdur", "Stop adhan", "إيقاف الأذان")
    static let nightSection = T("Nachtmodus (Bildschirm dimmen)", "Gece modu (ekranı karart)", "Night mode (dim the screen)", "الوضع الليلي (تعتيم الشاشة)")
    static let nightInfo = T("Für die Wanduhr, die dauerhaft an ist: Nachts wird die Startseite stark abgedunkelt, damit sie im dunklen Raum kein unnötiges Licht macht. Die Anzeige bleibt lesbar und an. „Nach Uhrzeit“ dimmt im eingestellten Zeitraum. „Helligkeitssensor“ dimmt automatisch, sobald es im Raum dunkel ist (nur wenn das Gerät einen Lichtsensor hat). Beim Gebetsruf wird die Glocke immer in normaler Helligkeit gezeigt.", "Sürekli açık duvar saati için: Gece ana ekran belirgin şekilde karartılır, karanlık odada gereksiz ışık yapmaz. Ekran okunabilir ve açık kalır. „Saate göre“ ayarlanan zaman aralığında karartır. „Işık sensörü“ oda karardığında otomatik karartır (cihazda ışık sensörü varsa). Ezan sırasında zil her zaman normal parlaklıkta gösterilir.", "For the wall clock that is always on: at night the home screen is dimmed strongly so it does not light up a dark room. The display stays on and readable. “By time” dims within the set period. “Light sensor” dims automatically as soon as the room is dark (only if the device has a light sensor). During the adhan the bell is always shown at normal brightness.", "لساعة الحائط المضاءة دائمًا: في الليل تُعتَّم الشاشة الرئيسية بقوة حتى لا تضيء الغرفة المظلمة. تبقى الشاشة مضاءة ومقروءة. «حسب الوقت» يعتّم في الفترة المحددة. «مستشعر الضوء» يعتّم تلقائيًا عندما تظلم الغرفة (فقط إن كان للجهاز مستشعر ضوء). أثناء الأذان يُعرض الجرس دائمًا بالسطوع العادي.")
    static let nightModes: [T] = [
        T("Aus", "Kapalı", "Off", "إيقاف"),
        T("Nach Uhrzeit", "Saate göre", "By time", "حسب الوقت"),
        T("Lichtsensor", "Işık sensörü", "Light sensor", "مستشعر الضوء"),
    ]
    static let nightFrom = T("Dimmen ab (Uhr)", "Karartma başlangıcı (saat)", "Dim from (hour)", "التعتيم من (الساعة)")
    static let nightTo = T("Dimmen bis (Uhr)", "Karartma bitişi (saat)", "Dim until (hour)", "التعتيم حتى (الساعة)")
    static let nightLevel = T("Helligkeit nachts", "Gece parlaklığı", "Brightness at night", "السطوع ليلًا")
    static let nightLevels: [T] = [
        T("Sehr dunkel", "Çok karanlık", "Very dark", "مظلم جدًا"),
        T("Dunkel", "Karanlık", "Dark", "مظلم"),
        T("Gedämpft", "Kısık", "Dimmed", "خافت"),
    ]
    static let noLightSensor = T("Dieses Gerät hat keinen Lichtsensor – es wird nach Uhrzeit gedimmt.", "Bu cihazda ışık sensörü yok – saate göre karartılır.", "This device has no light sensor – dimming by time instead.", "لا يحتوي هذا الجهاز على مستشعر ضوء – يتم التعتيم حسب الوقت بدلًا من ذلك.")
    static let sensorFound = T("Lichtsensor gefunden ✓", "Işık sensörü bulundu ✓", "Light sensor found ✓", "تم العثور على مستشعر الضوء ✓")
    static let nightLux = T("Dimmen unter (Lux)", "Şunun altında karart (lüks)", "Dim below (lux)", "التعتيم تحت (لوكس)")
    static let nightLuxHint = T("Tipp: Mach das Licht im Raum aus und schau, welcher Wert angezeigt wird. Stell die Grenze etwas darüber ein. Typisch: dunkler Raum 0–5 Lux, Lampe an 30–200 Lux.", "İpucu: Odadaki ışığı kapat ve hangi değerin gösterildiğine bak. Sınırı bunun biraz üstüne ayarla. Tipik: karanlık oda 0–5 lüks, lamba açık 30–200 lüks.", "Tip: switch off the room light and see which value is shown. Set the limit a little above it. Typical: dark room 0–5 lux, lamp on 30–200 lux.", "نصيحة: أطفئ ضوء الغرفة وانظر إلى القيمة المعروضة، ثم اضبط الحد أعلى منها بقليل. عادةً: غرفة مظلمة ٠–٥ لوكس، مصباح مضاء ٣٠–٢٠٠ لوكس.")
    static let lastAdhan = T("Letzter Gebetsruf: nach %ld s beendet – %@ (%@)", "Son ezan: %ld sn sonra bitti – %@ (%@)", "Last adhan: ended after %ld s – %@ (%@)", "آخر أذان: انتهى بعد %ld ث – %@ (%@)")
    static let endReasons: [String: T] = [
        "end": T("bis zum Ende abgespielt", "sonuna kadar çalındı", "played to the end", "شُغِّل حتى النهاية"),
        "button": T("Stopp-Knopf", "Durdur düğmesi", "stop button", "زر الإيقاف"),
        "clap": T("durch Klatschen gestoppt", "alkışla durduruldu", "stopped by clapping", "أُوقف بالتصفيق"),
        "notification": T("über die Benachrichtigung gestoppt", "bildirimden durduruldu", "stopped via notification", "أُوقف من الإشعار"),
        "max": T("Höchstdauer 7 Min. erreicht", "azami süre 7 dk doldu", "maximum 7 min reached", "بلغ الحد الأقصى ٧ دقائق"),
        "tone": T("Standard-Weckton nach 30 s beendet", "varsayılan alarm sesi 30 sn sonra bitti", "default alarm tone ended after 30 s", "انتهت نغمة المنبّه الافتراضية بعد ٣٠ ث"),
        "error": T("Fehler beim Abspielen der Audiodatei", "ses dosyası çalma hatası", "error playing the audio file", "خطأ في تشغيل الملف الصوتي"),
    ]
    static let sensorNow = T("Lichtsensor jetzt: %ld Lux", "Işık sensörü şu an: %ld lüks", "Light sensor now: %ld lux", "مستشعر الضوء الآن: %ld لوكس")
    static let fullScreenInfo = T("Vollbild beim Gebetsruf erlauben (zeigt die Glocke auch bei gesperrtem Bildschirm).", "Ezan sırasında tam ekrana izin ver (kilitli ekranda da zili gösterir).", "Allow full screen for the adhan (shows the bell even on the lock screen).", "اسمح بملء الشاشة للأذان (يُظهر الجرس حتى على شاشة القفل).")
    static let recordings = T("Eigene Aufnahmen", "Kendi kayıtlarım", "My recordings", "تسجيلاتي")
    static let recordingsInfo = T("Nimm einen Gebetsruf über das Mikrofon auf (max. 3 Minuten). Aufnahmen erscheinen bei „Auswählen“ in der Liste der Gebetsrufe.", "Mikrofonla bir ezan kaydet (en fazla 3 dakika). Kayıtlar „Seç“ listesinde görünür.", "Record an adhan with the microphone (max. 3 minutes). Recordings appear in the list under “Choose”.", "سجّل أذانًا بالميكروفون (بحد أقصى ٣ دقائق). تظهر التسجيلات في القائمة تحت «اختيار».")
    static let noRecordings = T("Noch keine Aufnahmen.", "Henüz kayıt yok.", "No recordings yet.", "لا توجد تسجيلات بعد.")
    static let newRecording = T("Neue Aufnahme", "Yeni kayıt", "New recording", "تسجيل جديد")
    static let startRecording = T("Aufnahme starten", "Kaydı başlat", "Start recording", "بدء التسجيل")
    static let stopRecording = T("Aufnahme beenden", "Kaydı durdur", "Stop recording", "إيقاف التسجيل")
    static let recordAgain = T("Neu aufnehmen", "Yeniden kaydet", "Record again", "تسجيل مرة أخرى")
    static let recordHint = T("Halte das Handy nah an die Tonquelle.", "Telefonu ses kaynağına yakın tut.", "Hold the phone close to the sound source.", "قرّب الهاتف من مصدر الصوت.")
    static let recording = T("Aufnahme läuft …", "Kaydediliyor …", "Recording …", "جارٍ التسجيل …")
    static let recordDone = T("Fertig. Gib der Aufnahme einen Namen und speichere sie.", "Bitti. Kayda bir ad ver ve kaydet.", "Done. Give the recording a name and save it.", "تم. أعطِ التسجيل اسمًا واحفظه.")
    static let recordFailed = T("Aufnahme fehlgeschlagen.", "Kayıt başarısız.", "Recording failed.", "فشل التسجيل.")
    static let recordingName = T("Name, z. B. Adhan Papa", "Ad, örn. Babamın ezanı", "Name, e.g. Dad's adhan", "الاسم، مثلًا: أذان أبي")
    static let deleteRecording = T("Aufnahme löschen?", "Kayıt silinsin mi?", "Delete recording?", "حذف التسجيل؟")
    static let delete = T("Löschen", "Sil", "Delete", "حذف")
    static let restoreSources = T("Gelöschte Quellen wiederherstellen", "Silinen kaynakları geri yükle", "Restore deleted sources", "استعادة المصادر المحذوفة")
    static let deleteSource = T("Quelle löschen?", "Kaynak silinsin mi?", "Delete source?", "حذف المصدر؟")
    static let deleteSourceInfo = T("Ihre Inhalte werden nicht mehr verwendet.", "İçerikleri artık kullanılmayacak.", "Its content will no longer be used.", "لن يُستخدم محتواه بعد الآن.")
    static let addSource = T("Quelle per URL hinzufügen", "URL ile kaynak ekle", "Add source by URL", "إضافة مصدر عبر رابط")
    static let sourceName = T("Name der Quelle", "Kaynağın adı", "Name of the source", "اسم المصدر")
    static let sourceUrlHint = T("https-Adresse einer Text- oder JSON-Datei mit Hadithen/Versen. Am besten eine Datei im Beispiel-Format (siehe quellen/beispiel.json im Projekt). Normale Webseiten werden in Absätze zerlegt – das Ergebnis ist dann weniger sauber.", "Hadis/ayet içeren bir metin veya JSON dosyasının https adresi. En iyisi örnek formattaki bir dosya (projede quellen/beispiel.json). Normal web sayfaları paragraflara ayrılır – sonuç daha az düzenli olur.", "https address of a text or JSON file with hadiths/verses. Best is a file in the example format (see quellen/beispiel.json in the project). Normal web pages are split into paragraphs – the result is less clean.", "عنوان https لملف نصي أو JSON يحتوي أحاديث/آيات. الأفضل ملف بصيغة المثال (انظر quellen/beispiel.json في المشروع). صفحات الويب العادية تُقسَّم إلى فقرات – والنتيجة أقل ترتيبًا.")
    static let sourceLoaded = T("%ld Inhalte geladen", "%ld içerik yüklendi", "%ld items loaded", "تم تحميل %ld عنصر")
    static let sourceFailed = T("Keine Inhalte gefunden.", "İçerik bulunamadı.", "No content found.", "لم يُعثر على محتوى.")
    static let refresh = T("Aktualisieren", "Yenile", "Refresh", "تحديث")
    static let ownSource = T("Eigene Quelle", "Kendi kaynağın", "Own source", "مصدر خاص")
    static let helpTitle = T("Was ist das? – Erklärung", "Bu nedir? – Açıklama", "What is this? – Explanation", "ما هذا؟ – شرح")
    static let helpWhat = T("Adhkar (Einzahl: Dhikr) sind kurze Gedenkworte und Bittgebete, die der Prophet ﷺ rund um das Gebet gesprochen hat. Die Sunnah ist seine Praxis – also das, was er selbst regelmäßig getan hat. Nichts davon ist Pflicht, aber es bringt viel Lohn und hilft, ruhig und bewusst zu beten. Diese Seite ist in drei Teile gegliedert:", "Zikirler, Peygamber ﷺ'in namaz etrafında söylediği kısa anma sözleri ve dualardır. Sünnet onun uygulamasıdır – yani düzenli olarak kendisinin yaptığı şeyler. Bunların hiçbiri farz değildir, ama çok sevaplıdır ve namazı huzurla ve bilinçli kılmaya yardım eder. Bu sayfa üç bölümden oluşur:", "Adhkar (singular: dhikr) are short words of remembrance and supplications the Prophet ﷺ said around the prayer. The Sunnah is his practice – what he himself did regularly. None of it is obligatory, but it brings great reward and helps to pray calmly and consciously. This page has three parts:", "الأذكار (مفردها ذِكر) كلمات قصيرة وأدعية كان النبي ﷺ يقولها حول الصلاة. والسنة هي هديه – ما كان يفعله بانتظام. لا شيء منها واجب، لكنها عظيمة الأجر وتعين على الصلاة بخشوع وحضور. في هذه الصفحة ثلاثة أقسام:")
    static let helpAdhan = T("Was man sagt, während der Muezzin ruft und direkt danach – bevor das Gebet beginnt.", "Müezzin ezan okurken ve hemen ardından – namaz başlamadan önce söylenenler.", "What to say while the muezzin calls and right afterwards – before the prayer begins.", "ما يُقال أثناء الأذان وبعده مباشرة – قبل بدء الصلاة.")
    static let helpSunnah = T("Freiwillige Gebete, die man zusätzlich vor oder nach dem Pflichtgebet (Fard) betet. „Muʾakkada“ heißt: der Prophet ﷺ hat sie fast nie ausgelassen. Wie man sie betet, steht in der Anleitung.", "Farz namazdan önce veya sonra ayrıca kılınan nafile namazlar. „Müekked“: Peygamber ﷺ'in neredeyse hiç terk etmediği sünnetler. Nasıl kılınacağı rehberde anlatılır.", "Voluntary prayers performed in addition to the obligatory (fard) prayer, before or after it. “Mu'akkadah” means the Prophet ﷺ almost never left them. How to pray them is in the guide.", "صلوات تطوع تُؤدّى مع الفريضة، قبلها أو بعدها. «مؤكدة» تعني أن النبي ﷺ لم يكد يتركها. وكيفية أدائها في الدليل.")
    static let helpAfter = T("Nach dem Friedensgruß (Salam) sitzen bleiben und die Adhkar der Reihe nach sprechen – von oben nach unten.", "Selam verdikten sonra oturmaya devam et ve zikirleri sırayla, yukarıdan aşağıya oku.", "After the closing salam remain seated and recite the adhkar in order – from top to bottom.", "بعد التسليم ابقَ جالسًا واقرأ الأذكار بالترتيب – من الأعلى إلى الأسفل.")
    static let helpUse = T("So benutzt du die Karten: Sprich den Text selbst (Arabisch, die Umschrift hilft beim Aussprechen) und tippe bei jeder Wiederholung einmal auf die Karte. Rechts unten siehst du, wie oft (z. B. 0 / 33). Ist die Zahl erreicht, wird die Karte golden ✓. Langes Drücken setzt sie zurück, „Zurücksetzen“ oben alle. Es wird nichts vorgelesen. Tippe auf diese Box, um die Erklärung ein- oder auszuklappen.", "Kartları şöyle kullan: Metni kendin oku (okunuş telaffuza yardım eder) ve her tekrarda karta bir kez dokun. Sağ altta kaç kez olduğunu görürsün (örn. 0 / 33). Sayıya ulaşınca kart altın rengi olur ✓. Uzun basmak sıfırlar, üstteki „Sıfırla“ hepsini. Sesli okuma yapılmaz. Açıklamayı açıp kapatmak için bu kutuya dokun.", "How to use the cards: recite the text yourself (the transliteration helps with pronunciation) and tap the card once per repetition. Bottom right shows how many (e.g. 0 / 33). When reached, the card turns gold ✓. Long-press resets it, “Reset” at the top resets all. Nothing is read aloud. Tap this box to expand or collapse the explanation.", "طريقة استخدام البطاقات: اقرأ النص بنفسك (النطق اللاتيني يساعد على اللفظ) واضغط على البطاقة مرة لكل تكرار. أسفل اليمين يظهر العدد (مثلًا ٠ / ٣٣). عند البلوغ تصبح البطاقة ذهبية ✓. الضغط المطوّل يعيدها، و«إعادة» في الأعلى يعيد الجميع. لا يُقرأ شيء بصوت عالٍ. اضغط على هذا المربع لإظهار الشرح أو إخفائه.")
    static let timeSource = T("Woher kommen die Gebetszeiten?", "Namaz vakitleri nereden gelsin?", "Where do the prayer times come from?", "من أين تأتي مواقيت الصلاة؟")
    static let srcCalc = T("Berechnen", "Hesapla", "Calculate", "الحساب")
    static let srcMosque = T("Kalender meiner Moschee", "Camimin takvimi", "My mosque's calendar", "تقويم مسجدي")
    static let mosqueInfo = T("Übernimmt den Jahreskalender einer Moschee von ihrer Mawaqit-Seite – die Zeiten sind dann identisch mit der Mawaqit-App. Der Kalender wird gespeichert (funktioniert offline) und alle 14 Tage aktualisiert.", "Bir caminin yıllık takvimini Mawaqit sayfasından alır – vakitler Mawaqit uygulamasıyla aynı olur. Takvim kaydedilir (çevrimdışı çalışır) ve 14 günde bir güncellenir.", "Takes a mosque's yearly calendar from its Mawaqit page – the times are then identical to the Mawaqit app. The calendar is stored (works offline) and refreshed every 14 days.", "يأخذ التقويم السنوي لمسجد من صفحته على مواقيت – فتكون المواقيت مطابقة لتطبيق مواقيت. يُحفظ التقويم (يعمل دون اتصال) ويُحدَّث كل ١٤ يومًا.")
    static let mosqueCurrent = T("Aktuell: %@", "Şu an: %@", "Current: %@", "الحالي: %@")
    static let mosqueNone = T("Noch keine Moschee gewählt.", "Henüz cami seçilmedi.", "No mosque selected yet.", "لم يُختر مسجد بعد.")
    static let mosqueUpdated = T("aktualisiert am %@", "%@ tarihinde güncellendi", "updated on %@", "حُدِّث في %@")
    static let mosqueOther = T("Andere Moschee: Mawaqit-Link einfügen", "Başka cami: Mawaqit bağlantısı yapıştır", "Other mosque: paste Mawaqit link", "مسجد آخر: ألصق رابط مواقيت")
    static let mosqueLinkHint = T("In der Mawaqit-App die Moschee öffnen › Teilen › Link kopieren, oder auf mawaqit.net suchen.", "Mawaqit uygulamasında camiyi aç › Paylaş › Bağlantıyı kopyala ya da mawaqit.net'te ara.", "Open the mosque in the Mawaqit app › Share › copy link, or search on mawaqit.net.", "افتح المسجد في تطبيق مواقيت › مشاركة › انسخ الرابط، أو ابحث في mawaqit.net.")
    static let mosqueLoaded = T("Kalender übernommen: %@", "Takvim alındı: %@", "Calendar loaded: %@", "تم تحميل التقويم: %@")
    static let mosqueFailed = T("Kalender konnte nicht geladen werden. Ist es ein Mawaqit-Link und besteht eine Internetverbindung?", "Takvim yüklenemedi. Bu bir Mawaqit bağlantısı mı ve internet var mı?", "Could not load the calendar. Is it a Mawaqit link and is there an internet connection?", "تعذّر تحميل التقويم. هل هو رابط من مواقيت، وهل يوجد اتصال بالإنترنت؟")
    static let mosqueOnlyMawaqit = T("Bitte einen Link von mawaqit.net verwenden.", "Lütfen mawaqit.net bağlantısı kullanın.", "Please use a link from mawaqit.net.", "يرجى استخدام رابط من mawaqit.net.")
    static let calcHiddenNote = T("Methode, Asr und Korrekturen gelten nur beim Berechnen. Im Moschee-Modus werden die Zeiten der Moschee 1:1 übernommen.", "Yöntem, ikindi ve düzeltmeler yalnızca hesaplamada geçerlidir. Cami modunda caminin vakitleri aynen alınır.", "Method, Asr and adjustments only apply when calculating. In mosque mode the mosque's times are used 1:1.", "الطريقة والعصر والتعديلات تُطبَّق فقط عند الحساب. في وضع المسجد تُستخدم مواقيت المسجد كما هي.")
    static let volume = T("Lautstärke", "Ses seviyesi", "Volume", "مستوى الصوت")
    static let volumeInfo = T("Lautstärke je Gebet in Prozent der maximalen Wecker-Lautstärke. Während des Gebetsrufs stellt die App die Wecker-Lautstärke darauf ein und danach wieder zurück. 0 % = nur Bildschirm, kein Ton.", "Her vakit için azami alarm sesinin yüzdesi. Ezan sırasında uygulama alarm sesini buna ayarlar ve sonra geri alır. %0 = yalnızca ekran, ses yok.", "Volume per prayer as a percentage of the maximum alarm volume. During the adhan the app sets the alarm volume accordingly and restores it afterwards. 0 % = screen only, no sound.", "مستوى الصوت لكل صلاة كنسبة مئوية من أقصى صوت للمنبّه. أثناء الأذان يضبط التطبيق صوت المنبّه عليها ثم يعيده بعد ذلك. ٠٪ = الشاشة فقط، دون صوت.")
    static let mainScale = T("Schriftgröße Startseite", "Ana ekran yazı boyutu", "Main screen text size", "حجم خط الشاشة الرئيسية")
    static let mainScales: [T] = [
        T("Normal", "Normal", "Normal", "عادي"),
        T("Groß", "Büyük", "Large", "كبير"),
        T("Sehr groß", "Çok büyük", "Very large", "كبير جدًا"),
    ]
    static let weekdays: [T] = [
        T("Montag", "Pazartesi", "Monday", "الاثنين"),
        T("Dienstag", "Salı", "Tuesday", "الثلاثاء"),
        T("Mittwoch", "Çarşamba", "Wednesday", "الأربعاء"),
        T("Donnerstag", "Perşembe", "Thursday", "الخميس"),
        T("Freitag", "Cuma", "Friday", "الجمعة"),
        T("Samstag", "Cumartesi", "Saturday", "السبت"),
        T("Sonntag", "Pazar", "Sunday", "الأحد"),
    ]
    static let months: [T] = [
        T("Januar", "Ocak", "January", "يناير"),
        T("Februar", "Şubat", "February", "فبراير"),
        T("März", "Mart", "March", "مارس"),
        T("April", "Nisan", "April", "أبريل"),
        T("Mai", "Mayıs", "May", "مايو"),
        T("Juni", "Haziran", "June", "يونيو"),
        T("Juli", "Temmuz", "July", "يوليو"),
        T("August", "Ağustos", "August", "أغسطس"),
        T("September", "Eylül", "September", "سبتمبر"),
        T("Oktober", "Ekim", "October", "أكتوبر"),
        T("November", "Kasım", "November", "نوفمبر"),
        T("Dezember", "Aralık", "December", "ديسمبر"),
    ]
    static let hijriMonths: [T] = [
        T("Muharram", "Muharrem", "Muharram", "محرّم"),
        T("Safar", "Safer", "Safar", "صفر"),
        T("Rabi' al-Awwal", "Rebiülevvel", "Rabi' al-Awwal", "ربيع الأول"),
        T("Rabi' ath-Thani", "Rebiülahir", "Rabi' al-Thani", "ربيع الآخر"),
        T("Dschumada al-Ula", "Cemaziyelevvel", "Jumada al-Ula", "جمادى الأولى"),
        T("Dschumada al-Akhira", "Cemaziyelahir", "Jumada al-Akhirah", "جمادى الآخرة"),
        T("Radschab", "Recep", "Rajab", "رجب"),
        T("Scha'ban", "Şaban", "Sha'ban", "شعبان"),
        T("Ramadan", "Ramazan", "Ramadan", "رمضان"),
        T("Schawwal", "Şevval", "Shawwal", "شوّال"),
        T("Dhu l-Qa'da", "Zilkade", "Dhu al-Qa'dah", "ذو القعدة"),
        T("Dhu l-Hiddscha", "Zilhicce", "Dhu al-Hijjah", "ذو الحجة"),
    ]
    static let ramadan = T("Ramadan", "Ramazan", "Ramadan", "رمضان")
    static let ramadanDayOf = T("Tag %ld von %ld", "%ld. gün / %ld", "Day %ld of %ld", "اليوم %ld من %ld")
    static let ramadanTomorrow = T("Morgen beginnt der Ramadan", "Yarın Ramazan başlıyor", "Ramadan begins tomorrow", "غدًا يبدأ رمضان")
    static let tomorrowEid = T("Morgen ist Eid", "Yarın bayram", "Eid is tomorrow", "غدًا العيد")
    static let imsak = T("Imsak", "İmsak", "Imsak", "الإمساك")
    static let iftar = T("Iftar", "İftar", "Iftar", "الإفطار")
    static let sahur = T("Sahur", "Sahur", "Suhoor", "السحور")
    static let iftarArabic = "الإفطار"
    static let sahurArabic = "السحور"
    static let untilIftar = T("Bis Iftar", "İftara kalan", "Until iftar", "حتى الإفطار")
    static let untilIftarLong = T("Noch bis Iftar", "İftara kalan süre", "Time until iftar", "الوقت المتبقي للإفطار")
    static let untilSahur = T("Bis Sahur-Ende", "Sahurun bitimine", "Until suhoor ends", "حتى نهاية السحور")
    static let untilSahurLong = T("Noch bis Sahur-Ende", "Sahurun bitimine kalan", "Time until suhoor ends", "الوقت المتبقي للسحور")
    static let inMin = T("in %ld Min.", "%ld dk sonra", "in %ld min", "بعد %ld د")
    static let inHours = T("in %ld Std. %02ld", "%ld sa %02ld dk", "in %ld h %02ld", "بعد %ld س %02ld د")
    static let eidMubarak = T("Eid Mubarak", "Bayramınız mübarek olsun", "Eid Mubarak", "عيد مبارك")
    static let eidDayN = T("%ld. Festtag", "%ld. bayram günü", "Eid day %ld", "يوم العيد %ld")
    static let tarawihTime = T("Zeit für Tarawih", "Teravih vakti", "Time for Tarawih", "حان وقت التراويح")
    static let nightQadr = T("%ld. Nacht · vielleicht Laylat al-Qadr", "%ld. gece · belki Kadir Gecesi", "Night %ld · perhaps Laylat al-Qadr", "ليلة %ld · لعلها ليلة القدر")
    static let nightLastTen = T("%ld. Nacht · die letzten zehn Nächte", "%ld. gece · son on gece", "Night %ld · the last ten nights", "ليلة %ld · العشر الأواخر")
    static let hadithSahur = T("Hadith zum Sahur", "Sahur hadisi", "Hadith on suhoor", "حديث عن السحور")
    static let hadithRamadan = T("Hadith zum Ramadan", "Ramazan hadisi", "Hadith on Ramadan", "حديث عن رمضان")
    static let quranRamadan = T("Koran zum Ramadan", "Ramazan ayeti", "Qur'an on Ramadan", "آية عن رمضان")
    static let minutesToImsak = T("Noch %ld Min. bis Imsak um %@", "İmsaka %ld dk kaldı (%@)", "%ld min left until imsak at %@", "بقي %ld د على الإمساك الساعة %@")
    static let imsakReached = T("Imsak war um %@", "İmsak vakti %@ idi", "Imsak was at %@", "كان الإمساك الساعة %@")
    static let snoozeFor = T("%ld Min. schlummern", "%ld dk ertele", "Snooze %ld min", "غفوة %ld د")
    static let snoozedUntil = T("Der Sahur-Wecker klingelt wieder um %@.", "Sahur alarmı yeniden çalacak: %@.", "The suhoor alarm rings again at %@.", "يرن منبّه السحور مجددًا الساعة %@.")
    static let orClap = T("Oder 3× klatschen zum Stoppen", "Ya da durdurmak için 3 kez alkışla", "Or clap 3× to stop", "أو صفّق ٣ مرات للإيقاف")
    static let stopSahur = T("Wecker stoppen", "Alarmı durdur", "Stop alarm", "إيقاف المنبّه")
    static let sahurRinging = T("Sahur-Wecker klingelt", "Sahur alarmı çalıyor", "Suhoor alarm ringing", "منبّه السحور يرن")
    static let timeForIftar = T("Zeit zum Fastenbrechen", "İftar vakti", "Time to break the fast", "حان وقت الإفطار")
    static let iftarDuaTitle = T("Bittgebet zum Fastenbrechen", "İftar duası", "Supplication for breaking the fast", "دعاء الإفطار")
    static let ramadanSection = T("Ramadan-Modus", "Ramazan modu", "Ramadan mode", "وضع رمضان")
    static let ramadanModes: [T] = [
        T("Automatisch", "Otomatik", "Automatic", "تلقائي"),
        T("An", "Açık", "On", "تشغيل"),
        T("Aus", "Kapalı", "Off", "إيقاف"),
    ]
    static let ramadanStarts = T("Startet voraussichtlich am %@.", "Tahminî başlangıç: %@.", "Expected to start on %@.", "البداية المتوقعة: %@.")
    static let ramadanRunning = T("Läuft gerade: Tag %ld von %ld.", "Şu an sürüyor: %ld. gün / %ld.", "Running now: day %ld of %ld.", "جارٍ الآن: اليوم %ld من %ld.")
    static let ramadanOnInfo = T("Der Ramadan-Modus ist jetzt immer an, zum Beispiel zum Ausprobieren oder für andere Fastentage.", "Ramazan modu şimdi hep açık; örneğin denemek veya diğer oruç günleri için.", "Ramadan mode is now always on, for example to try it out or for other fasting days.", "وضع رمضان مفعّل الآن دائمًا، مثلًا للتجربة أو لأيام الصيام الأخرى.")
    static let ramadanOffInfo = T("Alle Ramadan-Funktionen sind aus.", "Tüm Ramazan işlevleri kapalı.", "All Ramadan features are off.", "جميع ميزات رمضان متوقفة.")
    static let ramadanShift = T("Beginn verschieben (Tage)", "Başlangıcı kaydır (gün)", "Shift the start (days)", "تعديل البداية (أيام)")
    static let ramadanShiftInfo = T("Falls deine Moschee früher (−) oder später (+) beginnt.", "Camin daha erken (−) veya daha geç (+) başlıyorsa.", "If your mosque starts earlier (−) or later (+).", "إذا بدأ مسجدك أبكر (−) أو لاحقًا (+).")
    static let ramadanDisplay = T("Anzeige", "Görünüm", "Display", "العرض")
    static let ramadanHeader = T("Kopfzeile mit Tag, Imsak und Iftar", "Gün, imsak ve iftar satırı", "Header with day, imsak and iftar", "سطر اليوم والإمساك والإفطار")
    static let ramadanCountdown = T("Countdown groß in der Mitte", "Ortada büyük geri sayım", "Large countdown in the middle", "عدّ تنازلي كبير في الوسط")
    static let ramadanCountdowns: [T] = [
        T("Immer", "Her zaman", "Always", "دائمًا"),
        T("Letzte 2 Std.", "Son 2 saat", "Last 2 h", "آخر ساعتين"),
        T("Aus", "Kapalı", "Off", "إيقاف"),
    ]
    static let ramadanCountdownInfo = T("Sonst und nach dem Ramadan gilt deine Auswahl unter „Groß in der Mitte“.", "Diğer zamanlarda ve Ramazan'dan sonra „Ortada büyük“ seçimin geçerlidir.", "Otherwise and after Ramadan your choice under “Large in the middle” applies.", "في غير ذلك وبعد رمضان يسري اختيارك في «كبير في الوسط».")
    static let ramadanRest = T("Restzeit beim nächsten Gebet", "Sıradaki vakitte kalan süre", "Time left at the next prayer", "الوقت المتبقي عند الصلاة التالية")
    static let imsakBefore = T("Imsak vor Fajr (Min.)", "Fecirden önce imsak (dk)", "Imsak before Fajr (min)", "الإمساك قبل الفجر (دقائق)")
    static let imsakInfo = T("0 = Imsak und Fajr sind gleich.", "0 = imsak ve fecir aynıdır.", "0 = imsak and Fajr are the same.", "0 = الإمساك والفجر في الوقت نفسه.")
    static let sahurAlarm = T("Sahur-Wecker", "Sahur alarmı", "Suhoor alarm", "منبّه السحور")
    static let sahurBefore = T("Minuten vor Imsak", "İmsaktan önce (dk)", "Minutes before imsak", "دقائق قبل الإمساك")
    static let nextAlarmAt = T("Klingelt das nächste Mal: %@", "Sonraki alarm: %@", "Rings next: %@", "الرنين القادم: %@")
    static let tone = T("Ton", "Ses", "Sound", "النغمة")
    static let gradual = T("Langsam lauter werden", "Yavaşça yüksel", "Get louder slowly", "ارتفاع الصوت تدريجيًا")
    static let snoozeMin = T("Schlummern (Min.)", "Erteleme (dk)", "Snooze (min)", "الغفوة (دقائق)")
    static let clapStops = T("Mit 3× Klatschen stoppen", "3 kez alkışla durdur", "Stop by clapping 3×", "الإيقاف بالتصفيق ٣ مرات")
    static let testAlarm = T("Wecker testen", "Alarmı dene", "Test alarm", "تجربة المنبّه")
    static let iftarScreen = T("Iftar-Bildschirm mit Bittgebet", "Dualı iftar ekranı", "Iftar screen with supplication", "شاشة الإفطار مع الدعاء")
    static let dua = T("Bittgebet", "Dua", "Supplication", "الدعاء")
    static let iftarDuaNames: [T] = [
        T("Dhahaba z-zama'", "Zehebe'z-zamau", "Dhahaba z-zama'", "ذهب الظمأ"),
        T("Allahumma laka sumtu", "Allahümme leke sumtü", "Allahumma laka sumtu", "اللهم لك صمت"),
    ]
    static let staysVisible = T("Bleibt sichtbar (Min.)", "Görünür kalma (dk)", "Stays visible (min)", "مدة الظهور (دقائق)")
    static let iftarAdhanInfo = T("Der Gebetsruf bleibt so, wie er unter „Gebetsruf“ eingestellt ist.", "Ezan, „Ezan“ altında ayarlandığı gibi kalır.", "The adhan stays as set under “Adhan”.", "يبقى الأذان كما هو مضبوط في «الأذان».")
    static let iftarPreview = T("Iftar-Bildschirm ansehen", "İftar ekranını gör", "View iftar screen", "عرض شاشة الإفطار")
    static let tarawih = T("Tarawih", "Teravih", "Tarawih", "التراويح")
    static let tarawihHint = T("Hinweis nach Isha", "Yatsıdan sonra hatırlat", "Reminder after Isha", "تذكير بعد العشاء")
    static let tarawihAfter = T("Minuten nach Isha", "Yatsıdan sonra (dk)", "Minutes after Isha", "دقائق بعد العشاء")
    static let tarawihSound = T("Mit leisem Ton", "Hafif sesle", "With a soft sound", "مع نغمة خافتة")
    static let lastTen = T("Letzte zehn Nächte", "Son on gece", "Last ten nights", "العشر الأواخر")
    static let lastTenHint = T("Besonderer Hinweis", "Özel hatırlatma", "Special reminder", "تذكير خاص")
    static let lastTenModes: [T] = [
        T("Ungerade Nächte", "Tek geceler", "Odd nights", "الليالي الوترية"),
        T("Alle zehn Nächte", "On gecenin hepsi", "All ten nights", "الليالي العشر كلها"),
    ]
    static let dailyImpulses = T("Tagesimpulse", "Günlük tefekkür", "Daily reflections", "التأملات اليومية")
    static let ramadanImpulses = T("Impulse zum Ramadan", "Ramazan tefekkürleri", "Ramadan reflections", "تأملات رمضانية")
    static let impulseModes: [T] = [
        T("Nur Ramadan", "Yalnız Ramazan", "Ramadan only", "رمضان فقط"),
        T("Gemischt", "Karışık", "Mixed", "متنوعة"),
    ]
    static let decorTitle = T("Ramadan-Schmuck", "Ramazan süslemesi", "Ramadan decoration", "زينة رمضان")
    static let decorInfo = T("Gilt nur im Ramadan und an den Eid-Tagen. Die Farben kommen aus deinem gewählten Design.", "Yalnızca Ramazan'da ve bayram günlerinde geçerlidir. Renkler seçtiğin tasarımdan gelir.", "Applies only in Ramadan and on the Eid days. The colours come from your chosen design.", "تظهر في رمضان وأيام العيد فقط. الألوان من التصميم الذي اخترته.")
    static let decorModes: [T] = [
        T("Beides", "İkisi de", "Both", "كلاهما"),
        T("Mondsichel", "Hilal", "Crescent", "الهلال"),
        T("Laternen", "Fenerler", "Lanterns", "الفوانيس"),
        T("Ohne", "Yok", "None", "لا شيء"),
    ]
    static let decorModesLong: [T] = [
        T("Mondsichel und Laternen", "Hilal ve fenerler", "Crescent and lanterns", "الهلال والفوانيس"),
        T("Mondsichel", "Hilal", "Crescent", "الهلال"),
        T("Laternen", "Fenerler", "Lanterns", "الفوانيس"),
        T("Ohne", "Yok", "None", "لا شيء"),
    ]
    static let decorStars = T("Sterne in den letzten zehn Nächten", "Son on gecede yıldızlar", "Stars in the last ten nights", "نجوم في العشر الأواخر")
    static let decorEid = T("Schmuck auch an den Eid-Tagen", "Bayram günlerinde de süsleme", "Decoration on the Eid days too", "الزينة في أيام العيد أيضًا")
    static let eidSection = T("Eid", "Bayram", "Eid", "العيد")
    static let eidGreeting = T("Eid-Gruß am Ende", "Sonunda bayram tebriği", "Eid greeting at the end", "تهنئة العيد في الختام")
    static let eidDaysLabel = T("Anzahl Tage", "Gün sayısı", "Number of days", "عدد الأيام")
}
