# Startbahn – Gegenprüfung (a14a8a6c5 → 003a9f9e4)
**Nicht bestanden** · schwer 0 / mittel 1 / klein 2
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1: braucht Inhaber, offen.
- FM2 (Kalender): nicht gebaut, begründet: docs/avinota/privacy.html:17 sagt zu, den Kalender nicht zu lesen.
- FM3 (Live-Aktivität): gebaut, siehe Mangel 1.
- FM4 (Vorausfüllen): bestanden. Beispiele ausgeschlossen, Sitz/Gate/Boarding leer, Hinweis zum Vergleichen, änderbar.

## Mittel
1. **Live-Aktivität bleibt nach dem Abflug stehen.** Sources/LiveCountdown.swift:50 setzt nur `staleDate`; beendet wird allein in `refresh` (:34), also nur bei geöffneter App. Widget/FlightLiveActivity.swift wertet `context.isStale` nirgends aus, der Zähler bleibt bei null stehen (LiveCountdown.swift:57-63). Ablauf: App 3 Stunden vor Abflug öffnen, danach nicht mehr → nach dem Abflug steht weiter „Abflug 06:50 0:00“ auf dem Sperrbildschirm, bis iOS die Aktivität entfernt. Der Test `testLockScreenCountdownIsHonest` (Tests/WirkungTests.swift, um Z. 429) verspricht „kein 0:00“, prüft aber nur `plan()`.

## Klein
1. „Am Flugtag zählt der Sperrbildschirm …“ (de.lproj/Localizable.strings:500, docs/avinota/privacy.html:13) verschweigt, dass die App dafür in den 8 Stunden vor Abflug geöffnet werden muss; das steht nur in APP.md.
2. Tests abgeschwächt: Tests/WirkungTests.swift:943 und :1677 vergleichen mit `weekdayClock(in:)`, also der Funktion, die auch der Code benutzt; vorher stand dort fester Text („09:25“, „22:25“).

## Nachkontrolle 28.12. abends
**Bestanden: JA** · geprüfter Commit 1ea950edf (nur Quelltext und Tests gelesen; nichts übersetzt oder ausgeführt, kein Gerät)
- Mangel behoben: Ab dem Abflug (`staleDate`, `isStale`) zeigen Sperrbildschirm und Dynamic Island keinen Zähler mehr, sondern „Die eingetragene Abflugzeit ist vorbei“.
- Beide kleinen Mängel behoben: Hinweis auf das Öffnen in den acht Stunden vorher (App und Datenschutzseite); Tests wieder mit festem Text.
- Klein: Zwischen Boarding und Abflug bleibt der Boarding-Zähler bei „0:00“ stehen (Shared/FlightActivity.swift, `lines`). Die Zeit daneben stimmt, darum nicht mittel.
- Offen am Gerät: ob iOS zum Abflug pünktlich neu zeichnet.
