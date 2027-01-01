# Adhan-Clock-oeka für iPhone und iPad

SwiftUI, ab iOS 16, ohne fremde Bibliotheken. Bundle-ID `com.oeka.adhanclock`. Die Android-App liegt unverändert in `app/`.

| Ordner | Inhalt |
|---|---|
| `AdhanClock/Kern` | Gebetszeiten, Ramadan, Einstellungen, Moschee-Kalender |
| `AdhanClock/Ton` | Gebetsruf, Mitteilungen, Wecker, Klatschen |
| `AdhanClock/Oberflaeche` | alle Seiten |
| `AdhanClock/Inhalte` | Texte, Adhkar und Designs – aus dem Android-Code erzeugt (`werkzeuge/texte-aus-android`) |
| `AdhanClock/Klang` | Töne; eine gelöschte Datei verschwindet von selbst aus der Auswahl |
| `AdhanClockTests` | Vergleich mit Werten aus dem Android-Code |
| `AdhanClockBilder` | nimmt die App-Store-Bilder auf |
| `store` | Texte und Angaben für App Store Connect |

## Automatik bei GitHub
- **iOS-App – bauen und testen**: läuft bei jeder Änderung in `ios/`. Screenshots nur, wenn von Hand gestartet oder mit `[bilder]` in der Commit-Nachricht (unter „Artifacts“).
- **iOS-App – an Apple senden (TestFlight)**: von Hand starten. Geheimnisse unter Settings › Secrets and variables › Actions:
  `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` (Inhalt der .p8-Datei). Der Schlüssel braucht die Rolle **Admin**, sonst darf er nicht signieren.

Neue Version: `MARKETING_VERSION` in `AdhanClock.xcodeproj/project.pbxproj` erhöhen; die Build-Nummer zählt von selbst.
