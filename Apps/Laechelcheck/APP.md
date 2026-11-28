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
| Aufbau | Zeile „Lächelcheck“ in `docs/VARIANTEN.md`: klassische Leiste mit Kamera-Knopf rechts, Fragebogen mit Segmenten und Kacheln, mittig, Fragen → Plan → App (`planThenMain`), Bezahlseite „Zeitleiste“, Scan-Strahl, Ecken-Rahmen, Fahrplan als Zeitstrahl, Karten mit Schatten, kantige einfarbige Knöpfe, getönter Hintergrund, runde sehr fette Schrift. Zustimmungs-Seite `panel`, Datenschutz-Satz unter dem Titel. Frontkamera zuerst. |
| Farben | Himbeer-Koralle `#D9466F`, Minze `#2BB3A3` |
| Bereiche | Heute · Verlauf · Tagebuch · Profil (Kamera-Knopf „Lächeln“) |

## Eigener Nutzen
- **Eigene Farbleiste 1–16** mit Spanne und Markierung; intern nutzt die KI die klassische 16er-Zahnfarbskala, in der
  App erscheint kein Markenname und kein Farbcode (Bauvorgabe Abschnitt 9).
- **Weißes Blatt als Licht-Vergleich:** Die KI beurteilt die Zähne relativ zum Blatt; das iPhone misst zusätzlich die
  Lichtfarbe am hellsten Bereich (Blatt) nach und stuft Fotos mit Farbstich herunter (`LightCheck.swift`).
- **Vergleichbarkeit in drei Stufen** (gut / mittel / kaum) aus Tageslicht, Blatt, Blickwinkel und Lichtfarbe.
  Sicherheitsstufe wird auf dem iPhone gedeckelt: ohne Blatt höchstens „mittel“, mit Blitz „unsicher“.
- **Ehrliche Veränderung:** gemeldet erst ab 2 Stufen (beide Fotos gut vergleichbar) bzw. 3 Stufen, sonst
  „unverändert“; mit kaum vergleichbaren Fotos „nicht vergleichbar“ (`ShadeTrend`).
- **Verlauf:** Kurve mit Spanne je Foto, Vergleich nebeneinander (erstes Foto oder letztes Mal), Bilanz seit Beginn
  der Aufhellung.
- **Färbe-Tagebuch:** ein Tipp pro Tasse; Wochen-Last und Tipps mit Anlass („Weil du Kaffee trinkst: …“).
- **Aufhellung ehrlich:** Erwartung je Methode ohne Stufen-Versprechen, Hinweis Füllungen/Kronen, EU-Regel
  (Richtlinie 2011/84/EU: frei bis 0,1 % Wasserstoffperoxid, bis 6 % nur über Zahnarzt, nicht unter 18).
- **Putz-Serie** morgens/abends mit Erinnerung, **Zahnarzt-Erinnerung** (6 oder 12 Monate), **Export** als Tabelle.

## Sicherheit
- Keine Diagnose: Das Rezept hat kein Feld für Karies, Zahnfleisch oder Fehlstellung. Nur „lieber anschauen lassen“
  mit neutraler Beschreibung, wenn etwas Auffälliges zu sehen ist.
- Hinweis „ersetzt keine Zahnärztin und keinen Zahnarzt; bei Schmerz, Schwellung, Blutung, abgebrochenem Zahn zum
  Zahnarzt“ an jedem Ergebnis und auf der Startseite.
- Keine Note für das Lächeln oder den Menschen, keine geschönte Vorschau, keine Produktnamen, keine Werbung.
- Fotos ohne sichtbare Zähne werden abgelehnt und kosten keine Gratis-Auswertung.
- Beispielbilder für Bildschirmfotos sind gezeichnet, keine echten Gesichter.

## Offene Punkte für Niels
- Preis: WhiteSmile ist mit Werbung gratis (werbefrei 4,99 $/Monat, 49,99 $/Jahr). Vorschlag hier 19,99 €/Jahr,
  3,99 €/Monat. Bitte bei der Einrichtung bestätigen.
- Name/Anschrift und Support-Adresse in `docs/laechelcheck/privacy.html` und `support.html`.
- Markenprüfung „Lächelcheck“.

## Wünsche an den Kern
- **Mund-Schablone** als wählbare Überlagerung in der Kamera (Lippenumriss + Feld fürs Blatt). Zugesagt für Kern-Runde 2.
- **Weißabgleich vor dem Senden:** Foto auf dem iPhone am weißen Blatt neutralisieren, bevor es an die KI geht
  (heute misst die App den Farbstich nur nach). Zugesagt für Kern-Runde 2.
- **Halb durchsichtiges Vorher-Foto** in der Kamera (gleicher Wunsch wie Wandklar, Haarbild).
- **Blitz fest aus** als Einstellung je App (`ScanFlowConfig`).
