# Rondaro (Autolupe): Meisterentwurf
**Nur diese App:** Sie zeigt am Auto, wo der Schaden sitzt, mit dem Foto davon und dem Betrag dazu.
**Zeichen: die Linse.** Ein runder Ausschnitt aus dem eigenen Foto, roter Ring, Linie zur Stelle am Auto, Preisschild auf dem Rand. Ohne Foto keine Linse, ohne Fund kein Betrag.
Leere Linse (grün gestrichelt) = hier fehlt dein Foto. Rot = Fund. Grün = Handlung, erledigt, im Vergleich das hervorgehobene Auto. Verworfen: nummerierte Punkte, Balken, Ringe mit Prozent, Lichtlinie (zu abstrakt).

**Zwei Aufbauten** (`quelle/skizzen.png`): A Auto mit Linsen, B Foto randlos mit kleinem Auto. A trägt Garage und Bericht: Ort, Beleg und Betrag auf einen Blick, bei B sieht man nur einen von drei Funden. B trägt die Seite „Fund“.

| Bild | Satz |
|---|---|
| 01 Einstieg | Ein Schaden am Auto, sein Foto, sein Preis. |
| 02 Garage (09 dunkel, 08 größte Schrift) | Drei Funde an meinem Golf, 450 bis 850 € Spielraum. |
| 03 Rundgang | Hier stehst du, hier fehlt dein Foto. |
| 04 Fund | Diese Delle, 200 bis 400 €, frag danach. |
| 05 Prüfbericht | Drei belegte Funde ergeben die Summe. |
| 06 Vergleich | Drei Autos nebeneinander wie auf dem Parkplatz. |
| 07 Bezahlseite | So geht das bei jedem Auto, das du ansiehst. |
| 10 Profil | Meine Funde liegen nur auf diesem iPhone. |

**Rechnung (eine Quelle, `quelle/lib.js`):** Golf Delle 200–400, Reifen 200–300, Kratzer 50–150 = 450–850; Angebot 12.900, danach 12.050–12.450. Astra 100–250: 11.550–11.700. Octavia 450–750: 10.650–10.950.
**Herkunft der Beträge:** KI-Schätzung nach üblichen Werkstattpreisen in Deutschland (so verlangt es `proxy/src/recipes/autolupe.ts`). Steht auf 04 und 05.

**Maße (393 × 852):** Rand 20. Garage: Auto 384 hoch (Bild 4,40 m), Linse 94, Ring 3 mit 3 weißem Abstand, Stelle 10, Linie 2,5, Preisschild 30 hoch / 16 halbfett. Einstieg-Linse 214. Rundgang: Auto 600, leere Linse 132. Bericht-Linse 78, Vergleich 58. Titel 32/39 halbfett, Summe 46 normal, Text 17, Nebentext 15/13. Knopf 54, runde Knöpfe 44.
**Farben:** vorhandene Werte aus `Pruefbericht.swift` (Knopf #00846C / dunkel #2FD1B5); Ring #E5392B / dunkel #FF6A5C statt Pin #D92D20; Löschen-Text #C62A1E.
**Bewegung:** Nach der Auswertung schrumpft der Ausschnitt aus dem großen Foto zur Linse und gleitet an seine Stelle am Auto, dann zählt die Summe hoch. Im Rundgang fährt das Auto zur nächsten Station. Bei „Bewegung reduzieren“ nur Überblenden.

## Bauaufträge
1. `Views/TopViewMap.swift`: Zeichnung durch `oben.webp` / `oben-dunkel.webp` ersetzen (selbst gerechnet mit `oben.py`, ohne Marke). `StationPin` nur noch für offen und fertig; neue Ansicht `FindingLens` (Foto, `spotX/spotY`, Ausschnitt, Ring, Linie, Preis). Ort je Station in Metern; Funde einer Station untereinander versetzen.
2. Fund **ohne** Fundstelle oder ohne Foto: kein Bildausschnitt erfinden, sondern kleiner roter Punkt am Auto und Textzeile „Stelle nicht markiert“. Mehr als vier Funde: die vier wichtigsten als Linse, Rest „und 2 weitere“.
3. `Model/Inspection.swift` `mapPoint`: Station Reifen liegt heute immer rechts vorn; für das Beispiel links vorn (x 2). Die Seite kennt die App nicht, im Text daher nur „Vorderreifen“.
4. `Views/GarageView.swift`: Aufbau 02. Darunter beim Scrollen wie bisher „Neuen Rundgang starten“ und Zeitleiste. Tipp auf Linse öffnet Seite 04. Größte Schrift: keine Preisschilder am Auto, Beträge im Bericht.
5. `Views/WalkView.swift`: Aufbau 03. Auto waagerecht und senkrecht ziehbar, Tipp auf „6 von 12 fertig“ zeigt das ganze Auto mit allen Stationen. Tipps kürzen.
6. `Views/StationResultView.swift`: Aufbau 04, Preisschild am Ring; Tipp auf den zweiten Ring wechselt den Fund. Mehrere Fotos wie bisher wischen.
7. `Views/ReportView.swift`: Aufbau 05. Reifenprofil, Kilometer, Warnleuchten, offene Stationen, Vergleich-Schalter und Löschen bleiben darunter; Warnleuchte und Tacho-Widerspruch stehen vor den Funden.
8. **Fehler „12.500 € gegen 12.100 bis 12.500 €“:** `Views/ReportsView.swift`, `columnTable` und `stackedCar` geben nur `realistic.high` aus. Beide müssen `low` und `high` zeigen wie `facts()` im Bericht. Test: gleicher Text in Bericht, Vergleich und PDF.
9. **Fehler „1 Fotos“:** `Views/ProfileView.swift` + `profile.data` in 8 Sprachen: Einzahl für Berichte und für Fotos getrennt bilden.
10. `Sources/DemoData.swift`: Beispiel auf die sechs Funde oben umstellen, jeder mit Foto und Fundstelle; „Spalt Haube“ ohne Foto entfällt. Marke „Beispiel“ bleibt in der App an jedem Beispielbericht (in den Bildern 02, 04, 05, 06 zur Beurteilung des echten Zustands weggelassen).
11. `proxy/src/recipes/autolupe.ts`: `reason` soll in einem zweiten kurzen Satz nennen, welche Arbeit der Betrag abdeckt („Ausbeulen ohne Lackieren“). Kein neues Feld nötig.
12. `Recipe.swift` / Kern-Bezahlseite: Beispielbild 07 statt Vorteilsliste. Preise und Datum liefert Apple; Gratis-Tage nur, wo Apple sie nennt.
13. Wort „Fund“ statt „Befund“ überall gleich (Vorschlag, 8 Sprachen). Checklisten (nicht gezeichnet): bleiben eine ruhige Liste; oben das Auto ohne Linsen.

## Fotos
Alle Schadensbilder sind selbst gerechnet (Blender: `kotfluegel2.py`, `reifen.py`), **keine echten Fotos**. Vor dem Store gebraucht, eigene Aufnahmen ohne Kennzeichen, 4:3, Schräglicht: (1) Kotflügel vorn rechts mit Delle über dem Radlauf und Kratzern dahinter, Rad ganz im Bild; (2) eingeschlagener Vorderreifen mit wenig Profil, frontal auf die Lauffläche; (3) Kratzer am roten, (4) Delle am silbernen Auto.
