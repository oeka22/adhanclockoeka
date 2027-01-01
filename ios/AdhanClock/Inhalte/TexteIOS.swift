import Foundation

/// Texte, die auf iPhone und iPad anders lauten als auf Android.
enum SI {
    static let tapForFull = T("Tippen, um den ganzen Gebetsruf zu hören", "Ezanın tamamını dinlemek için dokun", "Tap to hear the full adhan", "اضغط لسماع الأذان كاملًا")
    static let renewTitle = T("Bitte einmal öffnen", "Lütfen bir kez açın", "Please open once", "يرجى فتح التطبيق مرة")
    static let renewBody = T("iOS lässt nur eine begrenzte Zahl an Gebetsrufen vorausplanen. Öffne die App kurz, damit die nächsten Tage geplant werden.",
                             "iOS yalnızca sınırlı sayıda ezanın önceden planlanmasına izin verir. Sonraki günlerin planlanması için uygulamayı kısaca aç.",
                             "iOS only lets apps schedule a limited number of adhans ahead. Open the app briefly so the next days can be scheduled.",
                             "يسمح iOS بجدولة عدد محدود من الأذان مسبقًا. افتح التطبيق للحظة لتُجدوَل الأيام القادمة.")
    static let defaultSound = T("Weckton der App", "Uygulamanın alarm sesi", "App alarm tone", "نغمة المنبّه في التطبيق")
    static let audioHint = T("Wähle einen Gebetsruf aus der App, eine Audiodatei von deinem Gerät oder eine eigene Aufnahme. Ohne Auswahl ertönt der Weckton der App.",
                             "Uygulamadan bir ezan, cihazından bir ses dosyası veya kendi kaydını seç. Seçim yoksa uygulamanın alarm sesi çalar.",
                             "Choose an adhan from the app, an audio file from your device or your own recording. Without a choice the app's alarm tone is used.",
                             "اختر أذانًا من التطبيق أو ملفًا صوتيًا من جهازك أو تسجيلك الخاص. بدون اختيار تُستخدم نغمة المنبّه في التطبيق.")
    static let volumeInfo = T("Die Lautstärke gilt je Gebet und wirkt zusätzlich zur Lautstärke des Geräts. Stelle das Gerät für die Wanduhr deshalb laut genug.",
                              "Ses seviyesi her vakit için ayrıdır ve cihazın ses seviyesine ek olarak etki eder. Duvar saati için cihazın sesini yeterince aç.",
                              "The volume applies per prayer and works on top of the device volume. For the wall clock, turn the device volume up enough.",
                              "ينطبق مستوى الصوت على كل صلاة ويعمل بالإضافة إلى مستوى صوت الجهاز. لساعة الحائط ارفع صوت الجهاز بما يكفي.")
    static let howTitle = T("So kommt der Gebetsruf", "Ezan nasıl çalar", "How the adhan plays", "كيف يعمل الأذان")
    static let howInfo = T("App geöffnet (Wanduhr): Der ganze Gebetsruf wird abgespielt, auch bei Stummschaltung.\nApp geschlossen: Apple erlaubt Mitteilungen höchstens 30 Sekunden Ton. Du hörst den Anfang; ein Tippen auf die Mitteilung spielt den ganzen Gebetsruf. Bei Stummschaltung bleibt die Mitteilung lautlos.",
                           "Uygulama açık (duvar saati): Ezanın tamamı çalınır, sessiz modda bile.\nUygulama kapalı: Apple bildirimlerde en fazla 30 saniye sese izin verir. Başlangıcı duyarsın; bildirime dokununca ezanın tamamı çalar. Sessiz modda bildirim sessiz kalır.",
                           "App open (wall clock): the full adhan plays, even when the device is muted.\nApp closed: Apple allows at most 30 seconds of sound for notifications. You hear the beginning; tapping the notification plays the full adhan. When muted, the notification stays silent.",
                           "التطبيق مفتوح (ساعة الحائط): يُشغَّل الأذان كاملًا حتى في الوضع الصامت.\nالتطبيق مغلق: تسمح Apple بـ٣٠ ثانية من الصوت كحد أقصى للإشعارات. تسمع البداية، وبالضغط على الإشعار يُشغَّل الأذان كاملًا. في الوضع الصامت يبقى الإشعار بلا صوت.")
    static let asAlarm = T("Gebetsruf als Wecker", "Ezan alarm olarak", "Adhan as alarm", "الأذان كمنبّه")
    static let asAlarmInfo = T("Klingelt auch bei geschlossener App und Stummschaltung, bis du auf Stopp tippst (ab iOS 26). Gespielt werden die ersten 30 Sekunden, immer wieder.",
                               "Uygulama kapalıyken ve sessiz modda bile, Durdur'a dokunana kadar çalar (iOS 26 ve üzeri). İlk 30 saniye tekrar tekrar çalınır.",
                               "Rings even with the app closed and the device muted until you tap Stop (iOS 26 or later). The first 30 seconds are played repeatedly.",
                               "يرنّ حتى والتطبيق مغلق والجهاز صامت إلى أن تضغط إيقاف (iOS 26 فأحدث). تُكرَّر أول ٣٠ ثانية.")
    static let asAlarmOld = T("Dafür ist iOS 26 oder neuer nötig.", "Bunun için iOS 26 veya üzeri gerekir.", "This needs iOS 26 or later.", "يتطلب ذلك iOS 26 أو أحدث.")
    static let clapInfo = T("Funktioniert, wenn der Gebetsruf in der geöffneten App läuft. Das Mikrofon hört nur in dieser Zeit zu; nichts wird gespeichert. Direkt neben einem sehr lauten Gerät kann die Erkennung unzuverlässig sein.",
                            "Ezan açık uygulamada çalarken çalışır. Mikrofon yalnızca bu sırada dinler; hiçbir şey kaydedilmez. Çok yüksek sesli cihazın hemen yanında algılama güvenilir olmayabilir.",
                            "Works while the adhan plays in the open app. The microphone only listens during that time; nothing is stored. Right next to a very loud device, detection can be unreliable.",
                            "يعمل أثناء رفع الأذان في التطبيق المفتوح. يستمع الميكروفون في هذا الوقت فقط ولا يُحفظ شيء. قد لا يكون الاكتشاف موثوقًا بجانب جهاز صوته عالٍ جدًا.")
    static let adhkarInfo = T("Nach dem Gebetsruf zu Fajr (Morgen-Adhkar) und Maghrib (Abend-Adhkar) folgt ein Adhkar-Audio, wenn der Gebetsruf in der geöffneten App läuft. Stoppen geht wie beim Gebetsruf (Stopp-Knopf, Sperrbildschirm, 3× Klatschen).",
                              "Sabah (Fecir) ve akşam (Mağrib) ezanı açık uygulamada çalınırsa ardından bir ezkâr sesi gelir. Durdurmak ezandaki gibidir (Durdur düğmesi, kilit ekranı, 3 kez alkış).",
                              "After the adhan for Fajr (morning adhkar) and Maghrib (evening adhkar) an adhkar recording follows if the adhan plays in the open app. Stop it like the adhan (stop button, lock screen, clap 3×).",
                              "بعد أذان الفجر (أذكار الصباح) والمغرب (أذكار المساء) يُشغَّل تسجيل للأذكار إذا رُفع الأذان في التطبيق المفتوح. يُوقف مثل الأذان (زر الإيقاف أو شاشة القفل أو التصفيق ٣ مرات).")
    static let search = T("Suchen", "Ara", "Search", "بحث")
    static let fileFromDevice = T("Datei vom Gerät …", "Cihazdan dosya …", "File from device …", "ملف من الجهاز …")
    static let nightInfo = T("Für die Wanduhr, die dauerhaft an ist: Im eingestellten Zeitraum wird die Startseite stark abgedunkelt, damit sie im dunklen Raum kein unnötiges Licht macht. Die Anzeige bleibt lesbar. Beim Gebetsruf wird es wieder hell.",
                             "Sürekli açık duvar saati için: Ayarlanan saatlerde ana ekran iyice karartılır, böylece karanlık odada gereksiz ışık yapmaz. Gösterge okunur kalır. Ezanda yeniden aydınlanır.",
                             "For an always-on wall clock: during the set hours the home screen is dimmed strongly so it gives no unnecessary light in a dark room. It stays readable. During the adhan it becomes bright again.",
                             "لساعة حائط تعمل باستمرار: تُعتَّم الشاشة الرئيسية بقوة في الفترة المحددة حتى لا تضيء الغرفة المظلمة بلا داعٍ. تبقى مقروءة، وتضيء من جديد عند الأذان.")
    static let notifInfo = T("Für Gebetsruf, Erinnerung und Sahur, wenn die App geschlossen ist.", "Uygulama kapalıyken ezan, hatırlatma ve sahur için.", "For the adhan, reminders and sahur while the app is closed.", "للأذان والتذكيرات والسحور عندما يكون التطبيق مغلقًا.")
    static let alarmTitle = T("Wecker", "Alarmlar", "Alarms", "المنبّهات")
    static let alarmInfo = T("Damit der Sahur-Wecker auch bei Stummschaltung und im Fokus klingelt (ab iOS 26).", "Sahur alarmının sessiz modda ve Odak'ta da çalması için (iOS 26 ve üzeri).", "So the sahur alarm also rings when muted and in Focus (iOS 26 or later).", "ليرنّ منبّه السحور حتى في الوضع الصامت وأثناء التركيز (iOS 26 فأحدث).")
    static let wallTitle = T("Als Wanduhr verwenden", "Duvar saati olarak kullan", "Use as a wall clock", "الاستخدام كساعة حائط")
    static let wallInfo = T("Gerät am Strom lassen, „Bildschirm anlassen“ unter Anzeige & Wanduhr einschalten und die App geöffnet lassen. So kommt jeder Gebetsruf vollständig. Mit „Geführter Zugriff“ (iOS-Einstellungen › Bedienungshilfen) bleibt die App fest im Vordergrund.",
                            "Cihazı şarjda bırak, Görünüm ve duvar saati altında „Ekranı açık tut“u aç ve uygulamayı açık bırak. Böylece her ezan tam çalınır. „Yönlendirilmiş Erişim“ (iOS Ayarları › Erişilebilirlik) uygulamayı önde sabit tutar.",
                            "Keep the device plugged in, turn on “Keep screen on” under Display & wall clock and leave the app open. Every adhan then plays in full. “Guided Access” (iOS Settings › Accessibility) keeps the app in front.",
                            "أبقِ الجهاز موصولًا بالكهرباء وفعّل «إبقاء الشاشة مضاءة» ضمن العرض وساعة الحائط واترك التطبيق مفتوحًا. هكذا يُرفع كل أذان كاملًا. ويُبقي «الوصول الموجّه» (إعدادات iOS › تسهيلات الاستخدام) التطبيق في المقدمة.")
    static let sahurInfo = T("Ab iOS 26 klingelt der Sahur-Wecker mit der Freigabe „Wecker“ (Einstellungen › System) auch bei Stummschaltung. Sonst kommen bis zu drei Mitteilungen mit Ton im Abstand von einer Minute.",
                             "iOS 26'dan itibaren sahur alarmı „Alarmlar“ izniyle (Ayarlar › Sistem) sessiz modda da çalar. Aksi halde birer dakika arayla en fazla üç sesli bildirim gelir.",
                             "From iOS 26 the sahur alarm also rings when muted if “Alarms” is allowed (Settings › System). Otherwise up to three notifications with sound arrive one minute apart.",
                             "ابتداءً من iOS 26 يرنّ منبّه السحور حتى في الوضع الصامت عند السماح بـ«المنبّهات» (الإعدادات › النظام). وإلا تصل حتى ثلاثة إشعارات صوتية بفاصل دقيقة.")
    static let privacy = T("Datenschutz", "Gizlilik", "Privacy", "الخصوصية")
    static let privacyInfo = T("Die App sammelt keine Daten: keine Werbung, kein Konto, keine Auswertung. Standort, Einstellungen und Aufnahmen bleiben auf deinem Gerät. Für Ortsnamen fragt die App den Kartendienst von Apple, für Moschee-Kalender die Seite mawaqit.net.",
                               "Uygulama veri toplamaz: reklam yok, hesap yok, analiz yok. Konum, ayarlar ve kayıtlar cihazında kalır. Yer adları için Apple'ın harita hizmeti, cami takvimleri için mawaqit.net kullanılır.",
                               "The app collects no data: no ads, no account, no analytics. Location, settings and recordings stay on your device. Place names come from Apple's map service, mosque calendars from mawaqit.net.",
                               "لا يجمع التطبيق أي بيانات: لا إعلانات ولا حساب ولا تحليلات. يبقى الموقع والإعدادات والتسجيلات على جهازك. تُجلب أسماء الأماكن من خدمة خرائط Apple وتقاويم المساجد من mawaqit.net.")
    static let privacyLink = T("Datenschutzerklärung öffnen", "Gizlilik politikasını aç", "Open privacy policy", "فتح سياسة الخصوصية")
    static let qiblaInfo = T("Qibla: %ld° · %@ km bis Mekka", "Kıble: %ld° · Mekke'ye %@ km", "Qibla: %ld° · %@ km to Makkah", "القبلة: %ld° · %@ كم إلى مكة")
    static let qiblaNote = T("Der Kompass ist eine Orientierungshilfe und kann durch Metall oder Magnete abweichen.", "Pusula yön bulmaya yardımcıdır; metal veya mıknatıs nedeniyle sapabilir.", "The compass is a guide and can be off near metal or magnets.", "البوصلة وسيلة إرشاد وقد تنحرف قرب المعادن أو المغناطيس.")

    /// Hinweise unter den Kacheln der Einstellungen; Seite System lautet auf iOS anders.
    static func pageHint(_ page: Int) -> T {
        page == 6 ? T("Freigaben, Wanduhr, Datenschutz, Diagnose", "İzinler, duvar saati, gizlilik, teşhis", "Permissions, wall clock, privacy, diagnosis", "الأذونات، ساعة الحائط، الخصوصية، التشخيص") : S.pageHints[page - 1]
    }
}

/// Adresse der Datenschutzerklärung (auch in App Store Connect eintragen).
let datenschutzLink = URL(string: "https://oeka22.github.io/adhanclockoeka/datenschutz.html")!
