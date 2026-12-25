# Soll-Konzept (Vorab-Fassung, Bauvorgabe): Möbelwert

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Möbelwert“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 29 (Ordner `Moebelwert`, Anzeigename „Möbelwert“). Gruppe der Messlatte: B5.

**Was diese Datei ist:** die Vorgabe, nach der der App-Strang baut. Sobald der Code im Zweig liegt, wird sie nach
`Apps/Moebelwert/SOLL.md` übernommen und dort bewertet. Stand ist deshalb überall „offen (noch nicht bewertet)“.

**Datenlage:** Drei Store-Seiten von Möbel-Apps geöffnet, aber alle drei haben kaum Nutzer (3 bis 53 Bewertungen).
Echte Kritik an reinen Möbel-Apps gibt es deshalb kaum zu lesen. Was Nutzer hassen, ist von den großen Antik-Apps
übertragen. Deutsche Daten und Reddit fehlen.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Moebelwert.md` (11 Apps, 15 Funktionen). Das Soll deckt 8 von 8
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Reine Möbel-Erkenner sind klein und schwach (Marcel: 63 Bewertungen USA, geschrieben
  3,4; im deutschen Store keine einzige Bewertung). Echte Konkurrenz sind die Antiquitäten-Apps aus
  `Fundwert.md` und die Bildersuche von Google.
- **Ins Soll aufnehmen:** Holzart als eigene Zeile mit Sicherheitsstufe; Link „ähnliche Angebote ansehen“; Fotos
  aus der Galerie müssen gehen.
- **Vor dem Bau klären:** eigene App oder Bereich in Fundwert. Für die eigene App muss „behalten, herrichten oder
  verkaufen“ (V1) der Einstieg sein, sonst ist sie Fundwert zu ähnlich (Apple-Regel 4.3).
- **Vorsprung laut Soll:** Entscheidung mit Rechnung (V1), Warnung vor Wertminderung (V2), Original oder Nachbau (P3),
  geführte Fotos (P2), Privatpreis getrennt vom Händlerpreis (F2).
- **Weglassen:** Marktplatz, Einkaufs-Suche, 3D, Bau-Anleitungen, Designer-Namen ohne Beleg.

## 1. Für wen und wofür (ein Satz)

Für Menschen in Deutschland, Österreich und der Schweiz, die ein altes oder gebrauchtes Möbelstück geerbt, gefunden
oder im Keller stehen haben und wissen wollen: Was ist das, was ist es in diesem Zustand wert, und soll ich es
behalten, herrichten oder verkaufen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Curio und Relic (allgemeine Antik-Apps; 4,8 bei 17.000 und 4,7 bei 8.300 Bewertungen, US) | Große Nutzerbasis, erkennen Möbel mit | Nichts Möbel-Eigenes (Bauweise, Restaurierung); Werte gelten als überhöht; Abo-Ärger |
| Patina - Identify & Value (4,9 bei nur 9 Bewertungen, vorläufig) | Bestes Spezial-Konzept: Wert laut Anbieter aus „recent sales“, fertige eBay-Beschreibung, Suche im Verlauf | Winzig; ohne Abo kein einziger Scan; Wochenabo 5,99 $ |
| Google Lens plus Marktplätze (Chairish, Pamono, 1stDibs; Marktplätze nur Suchtreffer, vorläufig) | Kostenlos, findet ähnliche Stücke | Nur Angebotspreise von Händlern, keine Einschätzung des eigenen Stücks |

Als faires Muster fällt FurnAI auf (5,0 bei nur 3 Bewertungen): ein Gratis-Scan pro Tag. Die übrigen
„Furniture Identifier“ sind austauschbare Klone. Größte Lücke laut Bericht: Niemand beantwortet „behalten,
restaurieren oder verkaufen?“, und niemand führt durch die Fotos, die eine sichere Bestimmung braucht.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Hersteller oder Designer, Epoche und Stil, jede Angabe mit Begründung und Sicherheitsstufe | Ergebnis-Foto: „woran erkannt“ und „sicher / wahrscheinlich / unklar“ je Angabe | offen (noch nicht bewertet) |
| P2 | Geführte Fotos: Gesamt, Unterseite oder Rückseite, Verbindungen und Beschläge, Etikett oder Stempel | Rundgang: Die App nennt je Foto, was zu sehen sein soll; fehlende Fotos senken die Sicherheitsstufe sichtbar | offen (noch nicht bewertet) |
| P3 | Einordnung „Original / späterer Nachbau / im Stil von / am Foto nicht zu klären“ | Ergebnis-Foto zeigt genau eine dieser vier Stufen mit Grund | offen (noch nicht bewertet) |
| P4 | Wertspanne in Euro, getrennt nach Zustand | Ergebnis-Foto: Spanne für den jetzigen Zustand; Zustand ist abgefragt (z. B. gut, gebraucht, beschädigt) und änderbar | offen (noch nicht bewertet) |
| P5 | Eigenes Wissen eingeben (Marke, Stempel, Holzart, Maße, Herkunft) und neu auswerten | Rundgang: Eingabe ändert das Ergebnis und wird als Grund genannt | offen (noch nicht bewertet) |
| P6 | Mindestens eine volle Gratis-Auswertung, besser täglich eine | Rundgang ohne Kauf bis zum vollen Ergebnis | offen (noch nicht bewertet) |
| P7 | Liste der eigenen Stücke mit Foto, Ergebnis und Entscheidung | Foto der Liste; Eintrag öffnen, ändern, löschen | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Die Entscheidung „behalten, herrichten oder verkaufen“ mit einer Rechnung: Wert jetzt, grobe Kosten, Wert danach, klare Empfehlung | Ergebnis-Foto: drei Zeilen als Spannen und ein Satz „Herrichten lohnt eher / eher nicht, weil …“; die Rechnung macht das Gerät | offen (noch nicht bewertet) |
| V2 | Warnung, wenn Herrichten den Wert mindern kann (Originaloberfläche, alte Lackierung) | Testfoto eines alten Stücks mit Originaloberfläche: Hinweis „nicht abschleifen, erst fragen“ steht vor der Empfehlung | offen (noch nicht bewertet) |
| V3 | Fertiger, sachlicher Anzeigentext für Kleinanzeigen und eBay mit Maßen, Zustand und Mängeln | Rundgang: Text entsteht aus den abgefragten Angaben, ist änderbar und teilbar; ohne Floskeln, ohne „Designerstück“, wenn nicht belegt | offen (noch nicht bewertet) |
| V4 | Deutsche und europäische Hersteller und hiesiger Markt in Euro; kein Wochenabo | Testfotos mit hiesigen Möbeln; Bezahlseite ohne Wochenpreis | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | „Designerstück“ oder einen Designernamen behaupten ohne Beleg am Möbel | Testfoto ohne Etikett: Ergebnis sagt „im Stil von …“, nicht „von …“ | offen (noch nicht bewertet) |
| F2 | Händlerpreise (Pamono, 1stDibs) als erzielbaren Privatpreis ausgeben | Ergebnis trennt „Privatverkauf“ und „Händlerpreis“; Privat-Spanne liegt darunter und ist als Hauptwert markiert | offen (noch nicht bewertet) |
| F3 | Harte Schranke ohne Probe-Scan | Rundgang (siehe P6) | offen (noch nicht bewertet) |
| F4 | Genaue Handwerker-Kosten vortäuschen | Kosten nur als grobe Spanne mit „geschätzt, Angebot einholen“; keine Cent-Beträge, kein Firmenname | offen (noch nicht bewertet) |
| F5 | Zuordnung aus einem einzigen Gesamtfoto als „sicher“ ausgeben | Nur ein Foto: Stufe höchstens „wahrscheinlich“ und Hinweis, welches Foto fehlt | offen (noch nicht bewertet) |
| F6 | Wochenabo, versteckter Jahrespreis | Bezahlseite (siehe Abschnitt 7) | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ Erstes Ergebnis vor der Bezahlseite:** Gratis-Auswertung im Rezept festlegen (P6).
- **A7 und B5.1 Spanne, Sicherheitsstufe, Preisquelle:** feste Felder im Antwortformat (`proxy/src/recipes/furniture.ts`): Spanne unten und oben, Markt, Stufe. Kein Feld für eine Einzelzahl. Gutachter- oder Fachhändler-Hinweis bei hoher Spanne.
- **A8 Begründung:** „woran erkannt“ je Angabe; „warum lohnt Herrichten (nicht)“.
- **A10 Schlechte Fotos:** kein Möbel im Bild, zu dunkel, nur ein Ausschnitt: ablehnen mit Tipp, zählt nicht.
- **A11 und B5.2 Korrigieren und neu auswerten:** siehe P5; auch Zustand und Kosten sind von Hand änderbar.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** Echtheit und Designer nur mit Beleg (F1, F5); „Einschätzung nach Foto, kein Gutachten“.
- **A13 Quelle und Stand:** Werte tragen „geschätzt von der KI“, solange keine belegten Verkäufe vorliegen. Nie „echte Verkäufe“.
- **A14 Nächster Schritt:** genau eine Empfehlung aus V1, mit Handlung („so inserieren“, „diesen Fachbetrieb-Typ fragen“, „Unterseite fotografieren“).
- **A9 Gleiches Foto, gleiches Ergebnis:** Ergebnis speichern, nicht bei jedem Öffnen neu rechnen.
- **A16 Mehr als ChatGPT:** Die Restaurier-Rechnung läuft auf dem Gerät; der Anzeigentext ist das fertige Schriftstück.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte; Liste und Anzeigentext frei teilbar, auch ohne Abo (B5.4).
- **A18 Fragebogen kurz:** nur Fragen, die das Ergebnis ändern (Ziel: behalten oder verkaufen; traue ich mir Herrichten selbst zu).
- **B4.3 sinngemäß:** Anzeigentext sachlich, mit abgefragtem Zustand und Mängeln.
- **A4 ⛔ Kein Wochenabo:** Die App legt nur Monats- und Jahresprodukt an.
- **A20 ⛔ Eigenständig:** eigene Ergebnis-Seite mit der Dreier-Entscheidung; klar anders als Fundwert (siehe Abschnitt 9).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Kamera und Ablauf mit bis zu vier Fotos (`ScanFlowView`), Preis-Baustein und Plattform-Vergleich (`Pricing/`), Profil, Menüleiste.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Die Entscheidung „behalten, herrichten oder verkaufen“ mit Rechnung** (V1, V2). Das ist die Lücke, die niemand füllt, und der Grund, warum diese App eine eigene App ist.
2. **Geführte Fotos von Unterseite, Verbindungen und Etikett** (P2, F5). Ohne sie ist jede Zuordnung unsicher.
3. **Ehrliche Einordnung Original, Nachbau, im Stil von** (P3, F1).
4. **Wertspanne nach Zustand, Privatpreis getrennt vom Händlerpreis** (P4, F2).
5. **Sachlicher Anzeigentext und fairer Einstieg ohne Wochenabo** (V3, P6, F6).

## 9. Widersprüche und Hinweise zum Steckbrief

- **„Fokus Verkaufen“ ist nicht die Lücke.** Verkaufen können Patina (eBay-Text) und unsere eigenen Apps Wiederwert und Verkaufsklar schon. Die Lücke laut Bericht ist die Entscheidung davor. Vorschlag: Leitfrage der App wird „behalten, herrichten oder verkaufen?“; Verkaufen ist einer von drei Ausgängen.
- **Nähe zu Fundwert bleibt ein Risiko für Apple-Regel 4.3.** „Möbel fotografieren, Hersteller, Epoche, Wert“ ist dasselbe wie Fundwert, nur enger. Eigenständig wird die App erst durch Rechnung, geführte Bauweise-Fotos und Anzeigentext. Diese drei müssen vor der Bezahlseite sichtbar sein.
- **„Restaurieren lohnt?“ braucht Kostenzahlen, die wir nicht belegt haben.** Im Bericht stehen keine Preise für Restaurierung. Vorschlag: grobe Stufen (klein, mittel, groß) mit breiter Spanne, vom Nutzer überschreibbar, klar als Schätzung; keine Zahl aus der KI ohne Kennzeichnung. Eine geprüfte Tabelle wäre eine Aufgabe für die Nachrecherche.
- **„Verkaufsplattform-Tipp“:** nur hiesige Plattformen und ohne Händlerpreise als Versprechen (F2).
- **Vorläufig, wird nachrecherchiert:** echte Nutzerstimmen zu Möbel-Apps, deutsche Store-Daten, die Marktplätze (nur Suchtreffer).

## 10. Punktzahl

Noch keine. Wird vergeben, sobald die App gebaut ist und geprüft werden kann.

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
