# Preiswacht – Gegenprüfung (c7de40eeb → 2afe68806)
**Nicht bestanden** · schwer 0 / mittel 1 / klein 0
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1, FM2: brauchen Inhaber, offen.
- FM3 (Suche bei anderen Shops): Abnahme für die erste geteilte Seite erfüllt, siehe Mangel 1. Kein Alarm beim Zuordnen (`StummesCenter`), „Anderes Produkt“ stellt die Wache wieder her, kein Gratis-Platz nötig, Link trägt nur den Produktnamen, Datenschutztexte ergänzt.

## Mittel
1. **Nur die erste geteilte Seite kommt zur Wache.** Sources/Views/RootView.swift:163 vergisst die Suche sofort nach der ersten Übernahme. Ablauf: „Bei anderen Shops suchen“ → Shop B teilen → LimitBell öffnen → zurück in den Browser, Shop C teilen → C wird eine eigene Wache oder öffnet bei drei Wachen die Bezahlseite. Das widerspricht Nachbarsuche.swift:7 („So lange gehören geteilte Seiten zur Suche“, eine Stunde) und UEBERGABE.md; die App sagt es dem Nutzer nicht. Mehrere Seiten zu teilen, bevor man LimitBell öffnet, geht. Der Test prüft Frist und Zuordnung nur einzeln, nicht zwei Seiten nacheinander.

## Nachkontrolle 28.12. abends
**Bestanden: JA** · geprüfter Commit 2e09536c0 (nur Quelltext und Tests gelesen; nichts übersetzt oder ausgeführt, kein Gerät)
- Mangel behoben: `Nachbarsuche.nimm` lässt die Suche weiterlaufen; jede in der Stunde geteilte Seite kommt zur Wache, auch nacheinander und bei voller Gratis-Liste.
- „Anderes Produkt“ stellt den Stand her, gibt jeden seither dazugekommenen Link zurück und beendet die Suche. Schon bekannte Seiten werden nicht doppelt angelegt.
- Der neue Test teilt zwei Seiten nacheinander und prüft auch Ablauf der Stunde und Rückgängig. Nichts anderes beschädigt gefunden.
