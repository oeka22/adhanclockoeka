package com.oeka.adhanclock
import java.io.File
import java.time.*
fun q(s: String) = "\"" + s.replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n") + "\""
fun fmt(s: String) = s.replace(Regex("%(\\d+\\$)?s"), "%$1@").replace(Regex("%((?:\\d+\\$)?[0-9]*)d"), "%$1ld")
fun t(x: T, f: Boolean = false): String { val g = { s: String -> q(if (f) fmt(s) else s) }; val ar = Arabic.map[x.en]; return "T(${g(x.de)}, ${g(x.tr)}, ${g(x.en)}, ${if (ar==null) "nil" else g(ar)})" }
val missing = ArrayList<String>()
fun chk(x:T){ if (Arabic.map[x.en]==null) missing.add(x.en) }
fun item(d: DailyItem) = "DailyItem(${d.isQuran}, ${t(d.title)}, ${q(d.arabic)}, ${d.translit?.let(::q) ?: "nil"}, ${t(d.meaning)}, ${q(d.source)})"
fun dhikr(d: Dhikr) = "Dhikr(${q(d.arabic)}, ${q(d.translit)}, ${t(d.meaning)}, ${d.count}, ${q(d.source)}, ${d.note?.let{t(it)} ?: "nil"})"
fun step(s: GuideStep) = "GuideStep(${t(s.title)}, ${t(s.text)}, ${s.arabic?.let(::q) ?: "nil"}, ${s.translit?.let(::q) ?: "nil"}, ${s.meaning?.let{t(it)} ?: "nil"})"
fun list(xs: List<String>, ind: String = "    ") = "[\n" + xs.joinToString(",\n") { "$ind    $it" } + ",\n$ind]"
const val HEAD = "// Automatisch aus der Android-App übernommen (ios/werkzeuge). Nicht von Hand ändern;\n// Abweichungen für iOS stehen in TexteIOS.swift.\n\n"
fun main(a: Array<String>) {
  val out = File(a[0]); out.mkdirs()
  val sb = StringBuilder(HEAD + "enum S {\n")
  for (f in S::class.java.declaredFields) { f.isAccessible = true; if (f.name=="INSTANCE") continue
    val v = f.get(null)
    fun els(l: List<*>) = when (l.first()) { is T -> { l.forEach{chk(it as T)}; "[T] = " + list(l.map { t(it as T, true) }) } is String -> "[String] = " + list(l.map { q(it as String) }) else -> error(f.name) }
    sb.append("    static let ${f.name}")
    sb.append(when (v) { is T -> { chk(v); " = " + t(v, true) } is String -> " = " + q(v); is Array<*> -> ": " + els(v.toList()); is List<*> -> ": " + els(v)
      is Map<*,*> -> ": [String: T] = " + list(v.map { "${q(it.key as String)}: ${t(it.value as T, true)}" }); else -> error(f.name + v) } + "\n") }
  sb.append("}\n"); File(out,"Texte.swift").writeText(sb.toString())
  val c = StringBuilder(HEAD + "enum Content {\n")
  c.append("    static let hadith: [DailyItem] = ${list(DailyContent.hadith.map(::item))}\n    static let quran: [DailyItem] = ${list(DailyContent.quran.map(::item))}\n")
  c.append("    static let atAdhan: [Dhikr] = ${list(Adhkar.atAdhan.map(::dhikr))}\n")
  val all = ArrayList<Dhikr>(); val lines = P.SALAH.map { p -> "$p: " + list(Adhkar.afterSalah(p).map(::dhikr), "        ") }
  c.append("    static let afterSalah: [Int: [Dhikr]] = ${list(lines)}\n")
  c.append("    static let sunnah: [Int: T] = ${list(P.SALAH.map { "$it: ${t(Adhkar.sunnahFor(it))}" })}\n")
  c.append("}\n\nextension Guide {\n")
  c.append("    static let wuduIntro = ${t(Guide.wuduIntro)}\n    static let wuduNote = ${t(Guide.wuduNote)}\n    static let salahIntro = ${t(Guide.salahIntro)}\n    static let salahNote = ${t(Guide.salahNote)}\n")
  c.append("    static let wudu: [GuideStep] = ${list(Guide.wudu.map(::step))}\n    static let salah: [GuideStep] = ${list(Guide.salah.map(::step))}\n")
  c.append("    static let notes: [Int: T] = ${list(P.SALAH.map { "$it: ${t(Guide.prayerNote(it))}" })}\n")
  c.append("    static let parts: [Int: [GuidePart]] = ${list(P.SALAH.map { p -> "$p: [" + Guide.parts(p).joinToString(", ") { "GuidePart(${t(it.label)}, ${q(it.rakat)}, ${it.main})" } + "]" })}\n}\n\n")
  c.append("extension RamadanContent {\n")
  for ((n, d) in listOf("sahur" to RamadanContent.sahur, "tarawih" to RamadanContent.tarawih, "laylatDua" to RamadanContent.laylatDua, "eid" to RamadanContent.eid)) c.append("    static let $n = ${item(d)}\n")
  c.append("    static let iftarDuas: [DailyItem] = ${list(RamadanContent.iftarDuas.map(::item))}\n    static let items: [DailyItem] = ${list(RamadanContent.items.map(::item))}\n}\n\n")
  c.append("extension Src {\n    static let all: [Src] = ${list(Src.entries.map { "Src(id: ${q(it.id)}, key: ${q(it.key)}, title: ${t(it.title)}, info: ${t(it.info)})" })}\n}\n")
  File(out,"Inhalte.swift").writeText(c.toString())
  fun pal(p: Palette) = "Palette(" + listOf(p.bgTop,p.bgBottom,p.card,p.cardStroke,p.accent,p.accentSoft,p.onAccent,p.text,p.muted,p.faint,p.secondary,p.pattern).joinToString(", ") { q(it) } + ", ${p.light})"
  val k = StringBuilder(HEAD + "extension AppTheme {\n    static let all: [AppTheme] = ${list(AppTheme.entries.map { "AppTheme(id: ${q(it.id)}, title: ${t(it.title)}, p: ${pal(it.p)})" })}\n}\n\nextension AppStyle {\n    var title: T {\n        switch self {\n" + AppStyle.entries.joinToString("") { "        case .${it.id}: return ${t(it.title)}\n" } + "        }\n    }\n}\n\n")
  fun lc(s: String) = s.lowercase().replace("arch_tiles","archTiles").replace("dial24","dial24")
  k.append("extension Skin {\n    static let all: [Skin] = ${list(Skins.all.map { "Skin(id: ${q(it.id)}, title: ${t(it.title)}, desc: ${t(it.desc)}, p: ${pal(it.p)}, hero: .${lc(it.hero.name)}, deco: .${lc(it.deco.name)}, list: .${lc(it.list.name)}, heroBg: ${q(it.heroBg)}, heroBg2: ${q(it.heroBg2)}, heroFg: ${q(it.heroFg)}, alt: ${q(it.alt)}, serif: ${it.serif}, plain: ${it.plain})" })}\n}\n")
  File(out,"Designs.swift").writeText(k.toString())
  println("ohne Arabisch: " + missing.distinct())
  println(Skins.all.map{it.hero}.distinct().toString()+Skins.all.map{it.deco}.distinct())
  // Referenzwerte für die Tests
  val g = StringBuilder("{\"times\":[")
  val locs = listOf(Triple(53.55,10.0,"Europe/Berlin"), Triple(41.01,28.95,"Europe/Istanbul"), Triple(21.42,39.83,"Asia/Riyadh"), Triple(59.91,10.75,"Europe/Oslo"), Triple(40.71,-74.0,"America/New_York"), Triple(-33.87,151.21,"Australia/Sydney"))
  var first = true
  for ((la,lo,z) in locs) for (m in Method.entries) for (hl in HighLatRule.entries) for (d in listOf("2027-01-01","2027-02-08","2027-03-28","2027-06-21","2027-10-31")) {
    val han = m.ordinal % 2 == 0
    val r = PrayTimes.compute(LocalDate.parse(d), la, lo, ZoneId.of(z), CalcParams(m, han, hl, intArrayOf(1,0,-2,0,3,0)))
    if (!first) g.append(",\n"); first = false
    g.append("[$la,$lo,\"$z\",\"${m.id}\",$han,\"${hl.id}\",\"$d\",[${r.joinToString(",") { it.toEpochSecond().toString() }}]]") }
  g.append("],\n\"hijri\":["); first = true
  var d = LocalDate.parse("2026-12-01")
  while (d < LocalDate.parse("2030-01-01")) { if (!first) g.append(","); first=false; val h = java.time.chrono.HijrahDate.from(d); g.append("[\"$d\",${h.get(java.time.temporal.ChronoField.YEAR_OF_ERA)},${h.get(java.time.temporal.ChronoField.MONTH_OF_YEAR)},${h.get(java.time.temporal.ChronoField.DAY_OF_MONTH)},${h.lengthOfMonth()}]"); d = d.plusDays(1) }
  g.append("],\n\"state\":["); first = true
  val ctx = android.content.Context(); val p = Prefs(ctx); p.lat=53.55; p.lng=10.0
  val zone = ZoneId.of("Europe/Berlin")
  for (cfg in 0..2) { p.ramadanMode = cfg; if (cfg==0) { p.imsakMinutes = 10; p.lastTenAll=false } else { p.imsakMinutes=0; p.impulsesMixed = true; p.lastTenAll=true }
    var n = ZonedDateTime.of(2027,2,5,0,7,0,0,zone); while (n.isBefore(ZonedDateTime.of(2027,3,14,0,0,0,0,zone))) {
      val day=n.toLocalDate(); val tt=p.timesFor(day,zone); val (ev,di)=DailyContent.current(n,tt[0],tt[4]); val tg=Ramadan.target(p,n); val hd=Ramadan.header(p,n,Lang.DE); val sp=Ramadan.special(p,n); val im=Ramadan.impulse(p,n); val dc=Ramadan.decor(p,n)
      if (!first) g.append(",\n"); first=false
      g.append("[$cfg,${n.toEpochSecond()},${Schedule.next(p,n).prayer},${Schedule.next(p,n).time.toEpochSecond()},$ev,${q(di!!.source+di.arabic.take(12))},${tg?.let{"[${it.iftar},${it.from.toEpochSecond()},${it.to.toEpochSecond()}]"}?:"null"},${hd?.let{q(it.first+it.second)}?:"null"},${sp?.let{q(it.key+it.title(Lang.EN))}?:"null"},${im?.let{q(it.second.source)}?:"null"},${dc?.let{q("${it.moon}${it.lanterns}${it.stars}")}?:"null"},${Ramadan.nextSahur(p,n)?.toEpochSecond()},${Ramadan.nextTarawih(p,n)?.toEpochSecond()},${q(S.gregorian(day,Lang.DE)+S.hijri(day,Ramadan.displayOffset(p,day),Lang.DE))}]")
      n = n.plusMinutes(487) } }
  g.append("]}"); File(out,"referenz.json").writeText(g.toString())
}
