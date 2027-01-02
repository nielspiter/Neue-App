# Lächelcheck

**Zweck:** Ein Foto vom Lächeln zeigt die geschätzte Zahnfarbe auf einer eigenen Leiste von Stufe 1 (hell) bis 16
(dunkel), mit Spanne und ehrlicher Angabe, wie vergleichbar das Foto ist. Über Wochen sieht man, ob sich die Farbe
wirklich verändert hat oder ob nur das Licht anders war.

**Zielgruppe:** Erwachsene ab 16, die aufhellen (Zahnpasta, Streifen, Schiene vom Zahnarzt, Bleaching in der Praxis)
oder Verfärbungen durch Kaffee, Tee, Rotwein oder Rauchen im Blick behalten wollen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Laechelcheck` / „Lächelcheck“ |
| Bundle-ID | `com.nielspiter.laechelcheck` |
| Proxy-ID | `smile` (`proxy/src/recipes/smile.ts`) |
| Abos | `laechelcheck.premium.yearly` (Vorschlag 19,99 €, 7 Tage gratis), `laechelcheck.premium.monthly` (3,99 €). Bewusst **kein Wochenabo** (Bauvorgabe F6). |
| Gratis | 3 Farb-Einschätzungen; Verlauf, Vergleich, Tagebuch, Putz-Serie, Zahnarzt-Erinnerung und Export immer gratis |
| Alter | ab 16 (Geburtsjahr im Fragebogen) |
| Aufbau | Leitbild: `LEITBILD.md`. Begrüßung mit zwei Beispielfotos, Fragebogen mit Balken und Zeilen, linksbündig, Fragen → Plan → App (`planThenMain`). Klassische Leiste ohne schwebenden Knopf; jede Seite hat ihren festen Foto-Knopf. Eigene Kamera-Seite (`\.capturePage`) und eigene Bezahlseite (`\.paywallPage`) über die Zusätze im Kern. Ruhiger Analyse-Moment, Zustimmung `hairline`, Frontkamera zuerst, Auswertung gleich nach dem ersten Foto. |
| Farben | Kirschrot `#8C1232` (dunkel `#F0A3B4`) auf Weiß, Lampengelb `#8A5200` nur für „zählt nicht“ |
| Bereiche | Heute · Verlauf · Tagebuch · Ich |

## Eigener Nutzen
- **Eigene Farbleiste 1–16** mit Spanne und Markierung; intern nutzt die KI die klassische 16er-Zahnfarbskala, in der
  App erscheint kein Markenname und kein Farbcode (Bauvorgabe Abschnitt 9).
- **Weißes Blatt als Licht-Vergleich:** Die KI beurteilt die Zähne relativ zum Blatt; das iPhone misst zusätzlich die
  Lichtfarbe am Blatt: die hellste, farbloseste Fläche auf Mundhöhe. Farbstich oder überbelichtetes Blatt: Das Foto zählt nicht.
  Widersprechen sich Flächen oder sieht das Blatt wie die Wand aus: „nicht gemessen“ mit Tipp, höchstens „mittel“. Ist neben dem
  Gesicht etwas ausgebrannt und kein normal belichtetes weißes Blatt näher am Mund, zählt das Foto nicht („Zu hell“ kann auch die KI melden, `too_bright`) (`LightCheck.swift`).
- **Vergleichbarkeit in drei Stufen** (gut / mittel / kaum) aus Tageslicht, Blatt, Blickwinkel und Lichtfarbe.
  Sicherheitsstufe wird auf dem iPhone gedeckelt: ohne Blatt höchstens „mittel“, mit Blitz „unsicher“.
- **Ehrliche Veränderung:** erst ab vier zählenden Fotos, und nur wenn das Mittel der letzten zwei vom Mittel der ersten zwei um
  mindestens 3,5 Stufen abweicht (5, wenn eines nur mittel vergleichbar ist; dann dürfen auch die ersten zwei guten der ersten vier Wochen
  der Anfang sein, nie gegen die Richtung des ersten Anfangs), sonst „kein sicherer Unterschied“. Mit weniger Fotos
  „Noch zu früh für einen Vergleich“ und „3 von 4“; Stufe, Fotoqualität und Tipp stehen trotzdem da (`ShadeTrend`).
- **Fotostreifen:** Das iPhone sucht den Mund (Vision, nur auf dem Gerät) und schneidet jedes Foto gleich aus, damit sich
  Zähne direkt untereinander vergleichen lassen. Liegt das Blatt im gespeicherten Foto rechts, wird es gespiegelt gezeigt.
- **Verlauf:** alle Fotos als Streifen mit Spanne; was nicht zählt, nennt den Grund. Unter „Vergleichen“: erstes Foto oder
  letztes Mal, Schieberegler, Kurve, Bilanz der Aufhellung, Bild zum Teilen.
- **Lampenlicht:** eigenes Ergebnis „Das Licht täuscht“ mit Erinnerung für den nächsten Tag um 10 Uhr.
- **Färbe-Tagebuch:** ein Tipp pro Tasse; Wochen-Last und Tipps mit Anlass („Weil du Kaffee trinkst: …“).
- **Aufhellung ehrlich (nur ab 18; darunter nur der Verweis auf die Zahnarztpraxis):** Hinweise zu Schwangerschaft, Dauer und Schmerzen offen auf der Seite, Erwartung je Methode ohne Stufen-Versprechen, Hinweis Füllungen/Kronen, EU-Regel
  (Richtlinie 2011/84/EU: frei bis 0,1 % Wasserstoffperoxid, bis 6 % nur über Zahnarzt, nicht unter 18).
- **Putz-Serie** morgens/abends mit Erinnerung, **Zahnarzt-Erinnerung** (6 oder 12 Monate), **Export** als Tabelle.

## Neue Gestaltung zum Testen
„Heute“ gibt es zusätzlich mit randlosem Foto bis unter die Uhr (`Sources/Views/TodayResult.swift`, Gerüst und Platzrechnung `PhotoLead.swift`, Stand 2.1.2027): das letzte Foto, der Mund mittig von Rand zu Rand ohne Blattstreifen (`StripCrop.heroFrame`), Datum klein darauf; hinter der Uhr wird das Foto weich und dunkler (`UnderClock`) und die Uhr weiß (`ClockTone`). Darunter „Hell, Stufe 7 bis 9“ mit „Geschätzte Zahnfarbe auf diesem Foto“, die Farbleiste mit der Spanne im Rahmen und eine Zeile (`SeriesRow`): die zählenden Fotos klein mit Datum, der gestrichelte Platz mit Plus und „Heute“ oder dem nächsten Termin, „Noch 1 gutes Foto bis zum Vergleich“. Ab vier zählenden Fotos ist der Vergleich der Titel („Kein sicherer Unterschied“), oben stehen zwei breite Fotos untereinander mit demselben Ausschnitt der ganzen Zahnreihe (`PhotoPair`), jedes Schild nennt Tag und Stufe, der Termin steht direkt unter der Leiste. Bei größter Schrift stehen die Schilder als Text unter den Fotos und der Knopf gleich hinter dem Urteil. Ist heute kein Foto dran, ist der Knopf nur umrandet. Fehlt das Blatt, sagt die Zeile „ungenauer geschätzt“.
Die Höhe des Fotos ist, was der gemessene Text übrig lässt (`LeadScreen`). Passt nicht alles (fällige Kontrolle auf kleinem iPhone, große Schrift), beginnt der nächste Block erst unter dem Knopf.
Zählt das neueste Foto nicht, stehen das letzte gute und das neue Foto untereinander (weißes gegen gelbes Blatt, beide mit dem Schild „Weißes Blatt“, `PaperName`), darunter eine Erklärung und ein Rat in derselben Schrift (`PoorText`; „gelb“ nur, wenn am Blatt gemessen); gibt es noch kein gutes, steht das neue allein.
Die Stufe auf dem Foto trägt die Farbe der Leiste und denselben roten Rahmen wie die Spanne darunter (`PhotoTag`). Beim Vergleich steht „seit …, Zahnfarbe geschätzt“ in einer Zeile unter dem Titel; eine Zeile über der Leiste gibt es nur noch, wenn die Spannen verschieden sind.
„Schätzung … Ersetzt keine Zahnärztin und keinen Zahnarzt.“ steht immer direkt unter dem Knopf, auch bei größter Schrift und am ersten Tag. „Heute geputzt“ steht in der neuen Gestaltung oben im Tagebuch. Eine fällige Kontrolle (oder das Angebot, den Termin einzutragen) bleibt auf „Heute“ unter dem Ergebnis, der Termin steht auch unter „Ich“.
**Ergebnis** (`Sources/Views/FirstResult.swift`, Runde 13): Die erste Farbstufe steht groß auf der Leiste mit „1 hell“ und „16 dunkel“, darunter vier Plätze bis zum Vergleich. Zählt ein Foto nicht, folgen nummerierte Handgriffe (was fehlte, zuerst) und „Foto machen“; zwischen 16 und 9 Uhr ist die Erinnerung für morgen der Hauptknopf (`RetakePlan`).
Erster Tag: gleicher Inhalt wie bisher, das Beispielfoto ebenfalls randlos bis unter die Uhr (`FirstDayLead`). Umschalten: Ich, letzte Zeile, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`).
Beispiele: `-seedLamp YES` (neuestes Foto bei Lampenlicht), `-seedNoPaper YES` (neuestes Foto ohne Blatt), `-seedRecent YES` (heute kein Foto dran), `-seedDentistDue YES` (Kontrolle fällig). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Sicherheit
- Keine Diagnose: Das Rezept hat kein Feld für Karies, Zahnfleisch oder Fehlstellung. Nur „lieber anschauen lassen“
  mit neutraler Beschreibung, wenn etwas Auffälliges zu sehen ist.
- Hinweis „ersetzt keine Zahnärztin und keinen Zahnarzt; bei Schmerz, Schwellung, Blutung, abgebrochenem Zahn zum
  Zahnarzt“ an jedem Ergebnis und unter „Ich“; eine fällige Kontrolle erscheint auf „Heute“.
- Keine Note für das Lächeln oder den Menschen, keine geschönte Vorschau, keine Produktnamen, keine Werbung.
- Fotos ohne sichtbare Zähne werden abgelehnt und kosten keine Gratis-Auswertung.
- Beispielbilder sind nachgestellt und beschriftet (`BILDNACHWEISE.md`).

## Fotos vor dem Store
Die Beispielbilder sind seit Dezember 2026 mit KI erzeugt (erfundene Menschen, siehe `BILDNACHWEISE.md`): Eine Einwilligung ist nicht nötig, sie bleiben
aber überall als nachgestelltes Beispiel beschriftet und dürfen nie als echter Aufhell-Erfolg gezeigt werden, auch nicht im Store.
Besser wären echte Fotos einer erwachsenen Person mit schriftlicher Einwilligung (Fenster, Lampe, vier Wochen im Abstand, Blatt an der Wange). Dann die
Stufen in `DemoSeed.swift` neu an den Bildern messen.

## Offene Punkte für Niels
- Preis: WhiteSmile ist mit Werbung gratis (werbefrei 4,99 $/Monat, 49,99 $/Jahr). Vorschlag hier 19,99 €/Jahr,
  3,99 €/Monat. Bitte bei der Einrichtung bestätigen.
- Name/Anschrift und Support-Adresse in `docs/laechelcheck/privacy.html` und `support.html`.
- Markenprüfung „Lächelcheck“.

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die hier genannten Angaben übertragen.

| Feld | Wann | An wen | Warum |
| --- | --- | --- | --- |
| Foto(s): Hauptfoto, optional Nahaufnahme, verkleinert, ohne Standort und Kameradaten | Nur nach Zustimmung, bei jeder Auswertung | Vermittler (Cloudflare Worker) → KI-Dienst (OpenAI) | Farbschätzung |
| Sprache, Land (`region`) | mit jeder Auswertung (Kern) | wie oben | Antwort in der richtigen Sprache |
| Ergänzung des Nutzers (`user_correction`: Licht, Blatt, Kronen vorn) | nur wenn der Nutzer „Ergänzen“ nutzt oder die gemerkte Angabe selbst noch einmal mitschickt | wie oben | Neu-Einschätzung |
| Zufällige Gerätekennung | mit jeder Auswertung (Kern) | nur Vermittler, nicht gespeichert | Missbrauchsgrenze |

**Bewusst nicht gesendet** (würde das Urteil färben): Gewohnheiten aus dem Fragebogen, Tagebuch, laufende Aufhellung,
frühere Farbstufe, Zahnarzt-Termin, Geburtsjahr. Prüfung am gebauten Stand (kein Aufruf vor Zustimmung, keiner nach
Ablehnung) steht aus; bis dahin A17 höchstens „teilweise“.

## Bedarfsblatt

| Frage | Antwort (Annahme, wo nicht belegt) |
| --- | --- |
| Wer zahlt? | Erwachsene während einer Aufhellung (Schiene vom Zahnarzt, Streifen, Bleaching), 2–8 Wochen lang; dazu Kaffee-/Tee-Trinker mit Sorge um Verfärbung (seltener Anlass). |
| Wie oft? | Während einer Aufhellung wöchentlich, sonst alle 4 Wochen. Also kurze, heftige Nutzung, danach selten. |
| Heutige Alternative und Kosten | Fotos-App + Kalender (0 €); WhiteSmile (gratis mit Werbung, werbefrei 4,99 $/Monat, 49,99 $/Jahr); Farbbestimmung in der Praxis (meist bei Reinigung/Bleaching dabei). |
| Bezahlform | Wegen des kurzen Anlasses eher **Monat (3,99 €) oder Einmalkauf** statt Jahresabo. Vorschlag zur Entscheidung durch Niels: Monat 3,99 €, Jahr 19,99 €, Einmalkauf „Aufhellungs-Begleitung 8 Wochen“ prüfen (Messlatte B2.4 sinngemäß). Kein Wochenabo. |
| Zurückstellen, wenn … | der Freigabetest den Zielwert nicht erreicht (dann nur Dokumentieren) oder echte Nutzer den Vorteil gegenüber Fotos-App + Erinnerung nicht sehen. „Mit Farbsaison/Haarbild zusammenlegen“ ist keine Option (anderer Anlass). |

## Tabellen und Quellen

| Tabelle | Quelle | Stand | Gilt für | Ablauf / nächste Prüfung |
| --- | --- | --- | --- | --- |
| EU-Grenzen Aufhellung (0,1 % / bis 6 % H₂O₂ nur über Zahnarzt, nicht unter 18) | Richtlinie 2011/84/EU zur Kosmetik-Richtlinie, übernommen in VO (EG) 1223/2009 Anhang III | 2011, unverändert laut Stand 11/2026 (nicht neu geprüft) | EU/EWR; nur bei Methode „Streifen/Gel“ und „Schiene“ gezeigt | 2027-11-28; außerhalb der EU nicht anzeigen (offen) |
| Reihenfolge der 16 Farbtöne (hell → dunkel) | übliche Helligkeits-Reihenfolge der klassischen 16er-Zahnfarbskala; nur intern | 11/2026 | KI-Antwort → Stufe | 2027-11-28 |
| Färbe-Gewichte (Kaffee 2, Tee 2, Rotwein 3, Cola 1, Rauchen 4, Beeren 1) und Grenzen 10/25 | eigene grobe Einordnung, **keine Quelle**; in der App als „Grobe Gewichtung je Getränk, keine Messung“ gekennzeichnet | 11/2026 | Tagebuch | vor Einreichen Quelle suchen oder auf Reihenfolge ohne Zahlen reduzieren |
| Schwelle für Veränderung | **Annahme, nicht gemessen:** Schätzfehler je Foto 1,2 Stufen (gut) bzw. 2,0 (mittel). Studie ~58 % Treffer bei Helligkeit entspricht rund 0,6 Stufen, vorsichtig verdoppelt (`ShadeUncertainty`). Kein Urteil unter vier zählenden Fotos und keines aus zwei einzelnen (Entscheidung vom 28.12.2026). Ab vier: Mittel der ersten zwei gegen Mittel der letzten zwei, ab 3,5 Stufen, mit einem mittleren Foto ab 5 (`ShadeTrend.overall`). Gerechnet bei Fehler 1,2: 0,8 von 100 Reihen melden in Woche 8 fälschlich eine Veränderung, 3,5 mindestens einmal in acht Wochen; eine echte Änderung um 3 Stufen wird in 31 von 100 erkannt, um 5 in 82 | 12/2026 |
| Hinweise vor dem Aufhellen | Vorher untersuchen lassen: Verbraucherzentrale (node/12908). Schwangerschaft und Stillzeit: Mobil Krankenkasse (Magazin 04-2024), MotherToBaby. Nicht länger als angegeben: MotherToBaby. Unter 18: Richtlinie 2011/84/EU (legislation.gov.uk). Bei Schmerzen aufhören: allgemeine Vorsicht ohne Quelle. **Alle nur Suchauszug, nicht selbst gelesen** | 12/2026 | Aufhellung, Ergebnis | vor Einreichen im Original lesen und von einer Zahnärztin oder einem Zahnarzt gegenlesen lassen |
| Erwartung je Aufhellungs-Methode | allgemeine Einordnung ohne Zahlen | 11/2026 | Tagebuch, Ergebnis | vor Einreichen von Fachquelle gegenlesen |

## Wünsche an den Kern
- Erledigt mit der eigenen Kamera-Seite: letztes Foto über dem laufenden Bild (statt halb durchsichtig darüber).
- **Mund-Schablone** als wählbare Überlagerung in der Kamera (Lippenumriss + Feld fürs Blatt). Zugesagt für Kern-Runde 2.
- **Weißabgleich vor dem Senden:** Foto auf dem iPhone am weißen Blatt neutralisieren, bevor es an die KI geht
  (heute misst die App den Farbstich nur nach). Zugesagt für Kern-Runde 2.
- **Blitz fest aus** als Einstellung je App (`ScanFlowConfig`).
