# Lapio (Ordner Hausrunde, Projekt „laufen“) – Begründung je Bildschirm

Stand 18.12.2026 · Entscheidungsweg: `koordination/entscheidungen/laufen.md` (cznay1) · Leitbild: `LEITBILD.md` (Strava) · Soll: `SOLL.md`.
Bildschirmfotos der gebauten Fassung: `docs/screenshots/Hausrunde-*.jpg` (Foto-Lauf auf diesem Zweig). Alternativen als Bilder:
`entwuerfe/v2/bilder/` (Grundstile A Morgenlauf, B Reflex = gewählt, C Tartan) und `entwuerfe/alt/bilder/` (5 Aufbau-Varianten je Bildschirm, ältere Optik).
Alle Farben, Schriften und Radien stehen zentral in `Sources/Views/Style.swift`; ein Wechsel auf Stil A oder C ist ein Austausch von ca. 15 Werten (unter 1 Stunde).

## Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) |
|---|---|---|---|
| **Name** | **Lapio** („lap“ = Runde) | kurz, in allen 8 Sprachen gleich gesprochen, sagt „Runde“, ohne Run/Fit/Track-Klischee; Websuche 15.12. und 18.12.: keine App gleichen Namens | Laprio (wenn Lapio markenrechtlich belegt ist), Orbilo (wenn ein weicherer Klang gewünscht ist); alter Arbeitsname Hausrunde nur deutsch verständlich → fiel durch |
| **Logo** | weiße offene Runde auf Schwarz, gelber Bestzeit-Punkt (`icon_motif.py`) | zeigt in einem Zeichen die Kernidee (Runde + Bestzeit-Ich); in der Liste der Lauf-Apps (meist Orange/Blau) sofort zu unterscheiden | „L“ mit Runde (`marke/symbol-claude-2-l.svg`, wenn der Name stärker wirken soll), Wochenband (`symbol-claude-3-wochenband.svg`, wenn das Wochenziel betont werden soll) |
| **Grundstil** | **Reflex**: Weiß, Schwarz als Hauptfarbe, Reflexgelb #C8F031 nur als „Bestzeit-Ich“-Punkt, Jost (große Zahlen Light) | Blindprüfung Claude-Prüfer: Reflex 79 vor Morgenlauf 72 und Tartan 55; erfüllt DESIGN_STANDARD (weiß, feine Linien, eine Akzentfarbe, keine verbotenen Grundtöne); Gelb ist im STILREGISTER sonst nur sparsam/als Fläche vergeben | A Morgenlauf Blau #2F5BFF (wenn es freundlicher/„sportlicher“ wirken soll – aber nah an Kilovia-Kobalt), C Tartan Bahnrot (wenn mehr Energie gewünscht ist – aber Rot kollidiert mit „langsamer“) |
| **Bezahlmodell** | Kern gratis; Plus 3,99 €/Monat oder 24,99 €/Jahr, 7 Tage gratis; Daten bleiben ohne Abo | Strava-Bewertungen klagen über wachsende Bezahlschranke, Preis (bis 79,99 $/Jahr) und verlorene Auswertungen nach Abo-Ende → wir sind deutlich günstiger und ehrlich; bezahlt wird nur der Live-Vergleich und die Bilanzen | nur Einmalkauf 19,99 € (wenn Abo-Müdigkeit überwiegt); Jahresabo 19,99 € (wenn Umwandlung schwach ist) |
| **Datenweg** | Nichts verlässt das iPhone. Keine Kartenkacheln, kein Konto, keine KI | Strava-Klagen zum Datenschutz (Heatmap, Wohnadresse am Start/Ziel); Apple-Datenblatt „Keine Daten erfasst“ ist ein echtes Verkaufsargument | Apple-Karte unter der Strecke (MapKit; schöner, aber Ausschnitt geht an Apple-Kartendienst → Datenblatt-Zeile nötig); Abgleich über iCloud des Nutzers (zweiter Schritt, Aufgabe 37) |
| **Nutzen gegen Apple 4.3** | Hausrunden automatisch erkennen + Live-Abstand zum „Bestzeit-Ich“ + Wochenband, alles ohne Konto | Strava vergleicht über Segmente mit Fremden und braucht ein Konto; Lapio vergleicht nur mit dir selbst, ohne Routen anzulegen | – |

## 1. Begrüßung und Fragebogen (`1-begruessung`, `2-fragebogen-ziel`, `3-plan`)
![Begrüßung](../../docs/screenshots/Hausrunde-1-begruessung.jpg) ![Plan](../../docs/screenshots/Hausrunde-3-plan.jpg)
- **Nutzerziel:** in 30 Sekunden verstehen, was anders ist („zweimal gleich = Hausrunde“), Sportart und Wochenziel wählen, dann sofort los.
- **Warum so:** Fragebogen aus dem Kern (`OnboardingFlow`), Begrüßung + nur 2 Fragen (Sportart, Wochenziel); der Plan zeigt in 4 Schritten, wie eine Hausrunde entsteht – Strava erklärt Segmente gar nicht, Neulinge verstehen sie laut Bewertungen erst spät.
- **Annahmen:** Nutzer wollen kein Konto (Bewertungen „einfach aufzeichnen“).
- **Alternativen:** (a) ohne Fragebogen direkt auf „Heute“ (besser, wenn die Abbruchrate im Fragebogen hoch ist); (b) Plan als 3 Bildseiten statt Liste (besser für Werbefotos).
- **Vorbereitet:** Fragebogen-Ausführungen im Kern (`LayoutVariants`), Umschalten über das Rezept.

## 2. Heute (`4-heute`, `11-heute-dunkel`)
![Heute](../../docs/screenshots/Hausrunde-4-heute.jpg)
- **Nutzerziel:** auf einen Blick: Wie steht meine Woche? Welche Runde laufe ich heute? Ein Tipp zum Start.
- **Warum so:** Platz 1 der Abstimmung „Drei Startfelder“ (Heute-5, Mittelwert beider Bewerter), in Reflex neu gezeichnet: oben drei Startfelder (Lauf/Rad/Gehen) mit der heute wahrscheinlichen Runde und Start mit einem Tipp, darunter das Wochenband (Markenzeichen) mit Ziel, unten die Hausrunden mit Bestzeit und letzter Zeit. Strava zeigt hier einen Feed fremder Leute – genau das, was Bewertungen als Ablenkung beklagen.
- **Alternativen:** `entwuerfe/v2/bilder/A-Heute.jpg` (Morgenlauf, blau – freundlicher), `C-Heute.jpg` (Tartan – kräftiger); Aufbau-Varianten `entwuerfe/alt/bilder/Heute-1…4.jpg` (z. B. Heute-2 großer Kartenkopf: besser, wenn später doch eine Karte kommt; Heute-3 nur Liste: besser für sehr viele Runden).
- **Vorbereitet:** Bilder + HTML-Quellen (`entwuerfe/v2/quellen/`), Stilwerte zentral.

## 3. Aufzeichnen (`5-aufzeichnen`, `12-aufzeichnen-dunkel`)
![Aufzeichnen](../../docs/screenshots/Hausrunde-5-aufzeichnen.jpg)
- **Nutzerziel:** beim Laufen mit einem Blick: Zeit, Strecke, Tempo – und liege ich vor oder hinter meiner Bestzeit?
- **Warum so:** größte Zahl ist der Abstand („+12 s“), weil das die Frage beim Laufen ist; darunter die Bestzeit-Ich-Leiste (Du-Punkt gegen gelben Geisterpunkt). Pause als großer Block, Beenden nur durch kurzes Halten (Anzeige „2 s halten“) (verhindert versehentliches Beenden – häufige Klage in Lauf-Apps). Start bis gespeichert: Start · Halten zum Beenden · Speichern (Strava: 5 Tipps).
- **Annahmen:** GPS-Genauigkeit reicht ab 400 m für die Live-Erkennung (Toleranz in `RouteMatcher`, Tests grün).
- **Alternativen:** `A-/C-Aufzeichnen.jpg`; `alt/Aufzeichnen-1.jpg` (Zeit als größte Zahl – besser für Leute ohne feste Runden), `Aufzeichnen-4.jpg` (Karte oben – besser für fremde Strecken).
- **Sperrbildschirm-Anzeige (seit 19.12.):** Live Activity + Dynamic Island mit Uhr, Strecke und Abstand zum Bestzeit-Ich (Strava/Runna zeigen dort Zeit und Tempo; Lapios Markenzeichen ist der Abstand). Ab Werk an, weil Läufer das Handy meist gesperrt in der Tasche tragen; im Profil abschaltbar. Alternative: nur Zeit + Strecke ohne Abstand (ruhiger), umschaltbar über denselben Schalter-Ort.

## 4. Auswertung (`6-auswertung`)
![Auswertung](../../docs/screenshots/Hausrunde-6-auswertung.jpg)
- **Nutzerziel:** Wo habe ich heute gegenüber meiner Bestzeit gewonnen oder verloren? Speichern.
- **Warum so:** Platz 1 „Heute gegen Bestzeit“: Gesamtzeit groß + Abstand, Streckenumriss (neu 18.12.), Tafel je km mit Abweichungsbalken (grün schneller/rot langsamer), Höhenprofil. Teilen als Bild **ohne Karte und ohne die ersten/letzten 200 m** (Schutzzone; Strava-Klage „Wohnadresse erkennbar“).
- **Alternativen:** Apple-Karte statt Umriss (besser fürs Auge, kostet aber das Datenblatt „Keine Daten erfasst“); `alt/Auswertung-2.jpg` (Raster aus 6 Kennzahlen wie Strava – besser für Zahlenfans); Schutzzone 500 m statt 200 m (besser in Dörfern; Wert in `PrivacyZone.meters`).
- **Vorbereitet:** Schutzzone als eine Zahl im Code; Umriss-Zeichnung `RouteGlyph` wiederverwendet.

## 5. Runden (`7-runden`)
![Runden](../../docs/screenshots/Hausrunde-7-runden.jpg)
- **Nutzerziel:** meine Hausrunden mit Bestzeit, letzter Zeit und Verlauf; Start direkt aus der Zeile.
- **Warum so:** Runden-2 (Abstimmung): Umriss + Name + Bestzeit, Mini-Striche der letzten 12 Zeiten zeigen den Trend ohne Diagramm-Bildschirm.
- **Alternativen:** `A-/C-Runden.jpg`; `alt/Runden-3.jpg` (große Kacheln – besser bei 2–3 Runden), `Runden-4.jpg` (Liste ohne Umriss – besser bei vielen Runden).

## 6. Verlauf (`8-verlauf`)
![Verlauf](../../docs/screenshots/Hausrunde-8-verlauf.jpg)
- **Nutzerziel:** Wochen vergleichen, jede Einheit wiederfinden.
- **Warum so:** gestapelte Wochenbänder (wiederholt das Markenzeichen), darunter Liste mit Herkunft („Lauf · iPhone“). Monats-/Jahresbilanz in Plus (ehrlich angekündigt, Woche bleibt gratis).
- **Alternativen:** `A-/C-Verlauf.jpg`; `alt/Verlauf-3.jpg` (Kalender – besser für Gewohnheits-Läufer), `Verlauf-4.jpg` (12-Wochen-Kurve wie Strava „You“).

## 7. Ich (`9-ich`)
![Ich](../../docs/screenshots/Hausrunde-9-ich.jpg)
- **Nutzerziel:** Wochenziel einstellen, Bestleistungen sehen, Plus verwalten, Daten exportieren oder löschen, Sprache wählen.
- **Warum so:** Ich-2: Wochenziel mit −/+, Plus mit beiden Preisen sichtbar, Zeile „Daten bleiben auf diesem iPhone“, Export CSV, Sprachauswahl (Wie das iPhone + 8).
- **Alternativen:** `A-/C-Ich.jpg`; `alt/Ich-3.jpg` (Bestleistungen als Kacheln oben – besser für ehrgeizige Läufer).

## 8. Bezahlseite (`10-bezahlseite`)
![Bezahlseite](../../docs/screenshots/Hausrunde-10-bezahlseite.jpg)
- **Nutzerziel:** ehrlich sehen, was gratis bleibt und was Plus bringt.
- **Warum so:** Kern-`PaywallView` mit Tabelle gratis/Plus (Aufzeichnen und Hausrunden ✓ gratis), Jahrespreis vorgewählt, 7 Tage gratis klar genannt, Kündigen-Hinweis. Messlatte „ehrliche Bezahlseite“.
- **Alternativen:** Bezahlseiten-Ausführungen des Kerns (`LayoutVariants`); Einmalkauf-Variante (siehe Bezahlmodell).

## Was bewusst später kommt (mit Begründung)
- **Apple Health** (seit 19.12. gebaut, ab Werk aus): schreibt Einheiten als Training mit Spur, übernimmt Läufe der Apple Watch mit Spur, damit auch sie Hausrunden bilden (häufigster Wunsch in Strava-Bewertungen: „Uhr-Läufe ohne Abo“). Aus statt an, weil die Freigabe ein iOS-Blatt zeigt, das beim ersten Start stören würde.
- **Webansicht + iCloud-Abgleich** (Aufgabe 37): erst mit Niels' Ja (Projektregel „Nutzerdaten nur lokal“); Bauplan in `UEBERGABE.md` Teil 4.
