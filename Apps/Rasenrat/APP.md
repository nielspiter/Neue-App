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
| Abos | `rasenrat.premium.yearly` (Vorschlag 24,99 €, 7 Tage gratis), `rasenrat.premium.monthly` (4,99 €). Bewusst kein Wochenabo (Marktbericht 06: Erkennungszeichen der Billig-Klone) |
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

## Datenblatt (was das Gerät verlässt)
Gespeichert wird nur auf dem iPhone. Zur Auswertung werden nur Foto und die hier genannten Angaben übertragen,
und nur nach der Zustimmung (Kern) und nur wenn der Nutzer auf „Auswerten“ tippt.

| Feld | Wann | An wen | Wozu |
|---|---|---|---|
| 1 bis 3 Fotos, verkleinert, ohne Ort und Kameradaten (Kern `ImagePrep`) | je Auswertung | Vermittler (Cloudflare Worker), dann OpenAI | Befund |
| `mode` (Rasen oder Unkraut) | je Auswertung | dto. | Art der Auswertung |
| `lawn_use` (Zier-, Spiel-, Schatten-, Neuer Rasen) | je Auswertung | dto. | Einordnung, z. B. kein Vertikutieren im ersten Jahr |
| `sun` (sonnig, halbschattig, schattig) | je Auswertung | dto. | Schatten als Ursache für Moos |
| `climate` (mild, durchschnittlich, rau) | je Auswertung | dto. | Jahreszeit einordnen |
| `month`, `hemisphere` | je Auswertung | dto. | Jahreszeit |
| `description` (freier Text, nur wenn eingegeben) | je Auswertung | dto. | Ergänzung des Nutzers |
| `app`, `locale`, `region` (Kern) | je Auswertung | dto. | Rezept und Sprache |

Bewusst **nicht** gesendet: Fläche, Boden, Mäher, Sorgen aus dem Fragebogen, Name der Stelle, frühere Ergebnisse
(würden das Urteil färben; den Vergleich mit dem letzten Foto rechnet das Gerät). Kein Standort.
Noch offen (Messlatte 3.0, Regel 4): am gebauten Stand prüfen, dass vor der Zustimmung und nach Ablehnung kein Aufruf
erfolgt und der Vermittler keine Fotos protokolliert. Bis dahin gilt A17 als „teilweise“.

## Bedarfsblatt
- **Wer zahlt wofür:** Hausbesitzer mit Problemstelle (Moos, Lücken, Unkraut) für unbegrenzte Befunde und Stellen-
  Verlauf. Rechner und Kalender bleiben gratis.
- **Wie oft kommt der Anlass vor:** saisonal, März bis Oktober; typisch 3 bis 8 Fotos im Jahr, Nachkontrollen
  derselben Stelle alle 3 bis 6 Wochen. Im Winter kaum Nutzung.
- **Heutige Alternative und Kosten:** Packungsangabe und Gartenmarkt-Beratung (gratis), ChatGPT mit Foto (gratis oder
  im eigenen Abo), Rasen-Apps von Düngerherstellern (gratis, aber an Produkte gebunden), Gärtner vor Ort (ab etwa
  50 € je Besuch, Annahme).
- **Abo oder Einmalkauf:** Wegen des saisonalen Anlasses ist ein Jahresabo oder ein Saison-Einmalkauf ehrlicher als ein
  Monatsabo. Vorschlag: Jahresabo als Hauptangebot, Monatsabo nur daneben; Einmalkauf „Saison“ als Frage an den Kern.
- **Zurückstellen, wenn:** der Freigabetest (SOLL.md) die Ursachen nicht verlässlich genug trennt oder Nutzer im
  Vergleich mit ChatGPT plus Packungsangabe keinen Vorteil sehen. Entscheidung trifft der Inhaber.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/rasenrat/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- Beispielpreise auf der Bezahlseite (`PlanOffer.samples`) zeigen fest „3 Tage“; bitte `config.trialDays` nehmen (Rasenrat: 7).
- Knopfstil `.secondary`: Akzentfarbe auf 12 % Akzent-Hintergrund ist im dunklen Modus schwach; Rasenrat hellt den Akzent im dunklen Modus selbst auf.
- A21: erledigt durch Kern-Runde 1 (Zustimmungs-Seite vor der ersten Auswertung).
- B6.4 / P7: tägliche Gratis-Auswertung zusätzlich zu den ersten Gratis-Auswertungen.
- A11: „Neu auswerten“ mit demselben Foto nach geänderten Angaben, ohne neue Gratis-Auswertung zu verbrauchen.
