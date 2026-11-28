# Rasenrat

**Zweck:** Rasen oder Unkraut fotografieren und sofort sehen, wie es um Dichte, Farbe, Moos und Unkraut steht (je in
Stufen mit Grund, keine Gesamtnote), welche Ursachen in Frage kommen und wie man sie unterscheidet, und was jetzt der
eine wichtigste Schritt ist, mit Menge in Gramm für die eigene Fläche. Dazu ein Pflegekalender fürs ganze Jahr und ein
gratis Mengenrechner. Unkraut wird bestimmt und immer ohne Gift bekämpft.

**Zielgruppe:** Hausbesitzer und Gartenfreunde mit eigenem Rasen, die keine Fachleute sind und keinen Unkrautvernichter
benutzen wollen oder dürfen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Rasenrat` / „Rasenrat“ |
| Bundle-ID | `com.nielspiter.rasenrat` |
| Proxy-ID | `lawn` (`proxy/src/recipes/lawn.ts`) |
| Abos | `rasenrat.premium.yearly` (Vorschlag 24,99 €, 3 Tage gratis), `rasenrat.premium.monthly` (4,99 €). Bewusst kein Wochenabo (Marktbericht 06: Erkennungszeichen der Billig-Klone) |
| Gratis | 3 Prüfungen (unbrauchbare Fotos zählen nicht) |
| Aufbau | Menü mit großem Mittelknopf, Fragebogen mit Zähler „2 von 7“, Kacheln, Titel mittig, Fragen → Rasenplan → App, Bezahlseite „Vergleich“, Analyse mit Scan-Strahl, Rahmen hochkant, Fahrplan als Karten, Karten gefüllt, Knöpfe eckig einfarbig, Hintergrund gruppiert, Schrift Serif/extra fett |
| Farben | Moosgrün `#3B6E22`, Stroh-Gold `#D4A72C` |

## Eigener Nutzen
- **Befund in vier Merkmalen** (Dichte, Farbe, Moos, Unkraut) je „gut / mittel / schwach / nicht zu sehen“ mit Grund aus
  dem Foto, dazu grob der betroffene Anteil („etwa ein Viertel“). Bewusst keine Rasen-Note (Bauvorgabe, A7).
- **Ursachen mit Probe:** je Problem bis zu drei Ursachen (wahrscheinlich / möglich / eher nicht), jeweils „woran erkannt“
  und „so prüfst du es“ (z. B. Sode anheben, Spatenprobe, Bodentest). Dazu „Am Foto nicht zu klären“.
- **Hauptschritt:** eine Karte oben im Ergebnis mit Aufgabe, Zeitfenster und Menge, gerechnet auf dem iPhone.
- **Stellen-Verlauf:** Fotos einer Stelle zuordnen („Am Zaun“), Vorher und Jetzt nebeneinander, Merkmal-Verlauf.
  Nachkontrollen einer gespeicherten Stelle zählen nicht als Gratis-Auswertung.
- **Unkraut-Bestimmung** mit Zeigerwert und Lösungen in fester Reihenfolge: natürlich → von Hand → Pflege.
- **Jahres-Pflegekalender** aus fester Tabelle (Stand 11/2026, „bitte selbst prüfen“), angepasst an Nutzung, Sonne,
  Klima (mild / durchschnittlich / rau), Probleme und Südhalbkugel; Erinnerungen nur lokal; Plan als Text teilen.
- **Mengenrechner** gratis und ohne Foto: Dünger, Nachsaat, Neuansaat, Kalk, Wasser; Wert je m² änderbar, Warnung bei
  zu viel. Die KI nennt nie Mengen.
- „Wir verkaufen nichts: keine Marken, keine Provision“ auf der Startseite.

## Besonderheiten
- **Keine Mittel empfehlen, die verboten sind:** Die KI-Anweisung verbietet Unkrautvernichter, Pflanzenschutzmittel,
  Markennamen, Wirkstoffe und Hausmittel wie Essig oder Salz. Dünger wird nur „ohne Unkrautvernichter“ empfohlen,
  Kalk nur nach Bodentest.
- Alle Werte und Mengen sind als Schätzung/Richtwert gekennzeichnet. Kein Mindestalter.
- Abgrenzung: keine andere App der Familie befasst sich mit Garten oder Pflanzen.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/rasenrat/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- A21: Zustimmungs-Bildschirm vor dem ersten Foto mit Namen des KI-Dienstes (Sperrpunkt, nicht selbst gebaut).
- B6.4 / P7: tägliche Gratis-Auswertung zusätzlich zu den ersten Gratis-Auswertungen.
- A11: „Neu auswerten“ mit demselben Foto nach geänderten Angaben, ohne neue Gratis-Auswertung zu verbrauchen.
