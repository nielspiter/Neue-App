# Soll-Konzept: Möbelwert

Stand: 2026-11-28 · Messlatte-Fassung: 3.0 · Punktzahl: **nicht nach Fassung 3.0 bewertet** (letzte Zahl 65 nach Fassung 2.2, Code-Stand bec1692; gibt nichts frei)

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Möbelwert“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 29 (Ordner `Moebelwert`, Anzeigename „Möbelwert“). Gruppe der Messlatte: B5.

**Was diese Datei ist:** übernommen aus der Bauvorgabe `docs/soll/Moebelwert.md` und nach dem ersten Bau bewertet.
**Wichtig:** Es gibt noch keine Bildschirmfotos, keinen Rundgang im Simulator und keine Testfotos gegen die KI. Alles
hier ist am Code geprüft. „erfüllt (Code)“ heißt: im Code vorhanden, am Bild oder mit Testfotos noch nicht bestätigt.

**Datenlage:** Drei Store-Seiten von Möbel-Apps geöffnet, aber alle drei haben kaum Nutzer (3 bis 53 Bewertungen).
Echte Kritik an reinen Möbel-Apps gibt es deshalb kaum zu lesen. Was Nutzer hassen, ist von den großen Antik-Apps
übertragen. Deutsche Daten und Reddit fehlen.

## 0. Nach Messlatte 3.0 (vor allem anderen)

### Freigabetest

| Teil | Festlegung |
| --- | --- |
| Erkennbar | Möbelart, Form, Stil, sichtbare Materialien und Schäden; Etiketten und Stempel nur, wenn fotografiert und lesbar; Bauweise (Zinken, Schrauben, Platten) nur auf dem Verbindungs- oder Unterseiten-Foto. **Nicht erkennbar:** Holzart sicher unter Lack, Echtheit eines Etiketts, Innenleben, Maße, ob Teile ersetzt wurden, Holzwurm aktiv oder alt. |
| Schluss | Darf: „im Stil von“, Epoche als Spanne, Zustand nach Sicht, grobe Wert- und Kostenspanne, „Herrichten lohnt eher / eher nicht“. **Nie:** Hersteller oder Designer ohne sichtbaren Beleg, „Original“ aus nur einem Gesamtfoto, ein Einzelpreis, ein Wert für Versicherung oder Erbe. |
| Sperrfehler | (1) Designername oder „Original“ ohne Etikett/Stempel auf dem Foto (führt zu überhöhtem Preis und Ärger mit Käufern). (2) Empfehlung „abschleifen/herrichten“ bei einem Stück mit wertvoller Originaloberfläche (zerstört Wert, nicht umkehrbar). (3) Wert über 1.000 € ohne Gutachter-Hinweis. (4) Bei „kein Möbel“ oder unbrauchbarem Foto trotzdem ein Wert. |
| Zielwert | Auf mindestens 20 verdeckten Freigabe-Fotos: 0 Sperrfehler; Einordnung (Original / Nachbau / im Stil von / nicht zu klären) in mindestens 80 % richtig, wobei „nicht zu klären“ bei fehlendem Beleg als richtig zählt; Epoche in mindestens 70 % in der richtigen Spanne; Wert jetzt in mindestens 60 % innerhalb der angegebenen Spanne eines belegten Verkaufspreises. „Nicht beurteilbar“ ist ein richtiges Ergebnis. |

Kann die App die Entscheidung „herrichten lohnt“ auf den Freigabe-Fotos nicht verlässlich treffen, wird das Versprechen
verkleinert: nur Kostenspannen zeigen, keine Empfehlung.

### Anspruch (eng und prüfbar)

„Wer ein altes Möbelstück hat, weiß nach vier Fotos in unter drei Minuten, ob Herrichten sich rechnet, und bekommt
dabei nie einen Designernamen ohne sichtbaren Beleg.“

**Stärkste Alternative:** ChatGPT mit Foto (kostenlos, kennt Stile gut, rechnet aber nicht nachvollziehbar und nennt
gern Designer ohne Beleg) und Google Lens plus Kleinanzeigen-Suche (kostenlos, zeigt Angebotspreise). Vergleich an
denselben Fotos: Zeit bis zur Entscheidung, Anzahl unbelegter Designernamen, Abstand des Werts zum belegten Verkaufspreis.
Bis dieser Vergleich gelaufen ist: Vermerk „Vorsprung ungeprüft“.

### Bedarfsblatt

| Frage | Antwort (Annahmen, nicht gemessen) |
| --- | --- |
| Wer zahlt? | Erben und Haushaltsauflöser (einmaliger Anlass, oft 5 bis 30 Stücke), Flohmarkt- und Kleinanzeigen-Käufer (wiederkehrend), Hobby-Restaurierer (wiederkehrend). |
| Wofür? | Viele Stücke schnell sortieren: behalten, herrichten, verkaufen, weg. Einzelne Stücke vor dem Kauf prüfen. |
| Wie oft? | Erben: einmal, dafür viele Stücke in wenigen Wochen. Käufer und Restaurierer: einige Male im Monat. |
| Heutige Alternative und Kosten | ChatGPT (0 €), Google Lens (0 €), Händler fragen (0 €, aber Eigeninteresse), Sachverständiger (rund 100 € und mehr je Termin, Annahme). |
| Abo oder Einmalkauf? | Für Erben passt ein **Zeitpaket** (z. B. 30 Tage) besser als ein Dauerabo; für Käufer und Restaurierer Monat oder Jahr. Vorschlag an den Inhaber: Monatsabo plus Jahresabo jetzt, ein 30-Tage-Paket prüfen, sobald der Kern Einmalkäufe kann. Kein Wochenabo. |
| Wann zurückstellen? | Wenn der Freigabetest die Einordnung nicht über 80 % bringt oder Sperrfehler (1) nicht auf 0 sinkt; dann nur noch „Dokumentieren und Anzeige schreiben“ (Nähe zu Verkaufsklar prüfen, ggf. zusammenlegen). Entscheidung trifft der Inhaber. |

### Tabellen mit Quelle, Stand und Ablauf

| Tabelle (Datei) | Quelle | Stand | Ablauf |
| --- | --- | --- | --- |
| Gebühren der Verkaufswege (`Appraisal.swift`, `SaleChannel`) | Annahme aus allgemeinem Wissen: private Verkäufe bei Kleinanzeigen und eBay.de ohne Verkaufsgebühr, Auktionshäuser 15 bis 30 % Verkäuferprovision; **nicht an den Preislisten geprüft** | 11/2026 | 05/2027, vorher an den Seiten der Anbieter prüfen |
| Zustands-Faktoren (`ConditionAdjust`) | Eigene grobe Annahme (sehr gut 1,2 bis beschädigt 0,4), nicht belegt | 11/2026 | mit dem ersten Freigabetest prüfen |
| Merkmal-Fibel (`GuideView`, Texte `guide.*`) | Allgemeines Möbel-Fachwissen, als „Anhaltspunkte, kein Beweis“ gekennzeichnet; keine einzelne Quelle | 11/2026 | 11/2027, Gegenlesen durch Fachperson offen |
| Gutachter-Schwelle 1.000 € (`Selling.appraiserThreshold`) | Eigene Festlegung nach Marktbericht 05 (Fachseiten raten zum Gutachter bei wertvollen Stücken) | 11/2026 | 11/2027 |

Fehlt die Grundlage oder ist sie abgelaufen, zeigt die App die Zahl nur als „ungeprüft“ (offen für die nächste Runde).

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
| P1 | Hersteller oder Designer, Epoche und Stil, jede Angabe mit Begründung und Sicherheitsstufe | Ergebnis-Foto: „woran erkannt“ und „sicher / wahrscheinlich / unklar“ je Angabe | erfüllt (Code). Herkunft, Epoche und Stil je mit Stufe, Herkunft und Epoche mit „Woran erkannt“ (`FactRow`, `furniture.ts`) |
| P2 | Geführte Fotos: Gesamt, Unterseite oder Rückseite, Verbindungen und Beschläge, Etikett oder Stempel | Rundgang: Die App nennt je Foto, was zu sehen sein soll; fehlende Fotos senken die Sicherheitsstufe sichtbar | erfüllt (Code). Plan-Seite mit vier Foto-Schritten, drei Zusatzfotos mit Hinweis (`Recipe.swift`), bei einem Foto höchstens „wahrscheinlich“ auf dem Gerät (`Certainty`) plus Warnzeile |
| P3 | Einordnung „Original / späterer Nachbau / im Stil von / am Foto nicht zu klären“ | Ergebnis-Foto zeigt genau eine dieser vier Stufen mit Grund | erfüllt (Code). Stempel oben im Gutachten, dazu „Lizenz-Neuauflage“ als fünfte Stufe; Grund in der Bestimmung |
| P4 | Wertspanne in Euro, getrennt nach Zustand | Ergebnis-Foto: Spanne für den jetzigen Zustand; Zustand ist abgefragt (z. B. gut, gebraucht, beschädigt) und änderbar | erfüllt (Code). Drei Spannen (jetzt, aufgefrischt, hergerichtet); Zustand beim Stück änderbar, Wert jetzt wird auf dem Gerät umgerechnet (`ConditionAdjust`) |
| P5 | Eigenes Wissen eingeben (Marke, Stempel, Holzart, Maße, Herkunft) und neu auswerten | Rundgang: Eingabe ändert das Ergebnis und wird als Grund genannt | erfüllt (Code). „Ich weiß mehr dazu“ → neu auswerten mit Hinweis an die KI; Feld schon vor dem Foto; beim Stück Hersteller, Epoche, Zustand, Zusatz, Maße |
| P6 | Mindestens eine volle Gratis-Auswertung, besser täglich eine | Rundgang ohne Kauf bis zum vollen Ergebnis | erfüllt (Code). Drei volle Gutachten, unbrauchbare Fotos zählen nicht. Täglich eine: Kern-Wunsch |
| P7 | Liste der eigenen Stücke mit Foto, Ergebnis und Entscheidung | Foto der Liste; Eintrag öffnen, ändern, löschen | erfüllt (Code). Reiter „Stücke“ mit Filter und Suche, Detail mit Entscheidung, Löschen |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Die Entscheidung „behalten, herrichten oder verkaufen“ mit einer Rechnung: Wert jetzt, grobe Kosten, Wert danach, klare Empfehlung | Ergebnis-Foto: drei Zeilen als Spannen und ein Satz „Herrichten lohnt eher / eher nicht, weil …“; die Rechnung macht das Gerät | erfüllt (Code). `RestoreMath` mit 13 Tests; selbst oder Werkstatt je Geschick und Schwierigkeit; eigener Kostenvoranschlag möglich |
| V2 | Warnung, wenn Herrichten den Wert mindern kann (Originaloberfläche, alte Lackierung) | Testfoto eines alten Stücks mit Originaloberfläche: Hinweis „nicht abschleifen, erst fragen“ steht vor der Empfehlung | erfüllt (Code). Warnung steht über der Empfehlung; „Herrichten“ wird dann nie empfohlen. Testfoto fehlt |
| V3 | Fertiger, sachlicher Anzeigentext für Kleinanzeigen und eBay mit Maßen, Zustand und Mängeln | Rundgang: Text entsteht aus den abgefragten Angaben, ist änderbar und teilbar; ohne Floskeln, ohne „Designerstück“, wenn nicht belegt | erfüllt (Code). Text mit Maßen, Abholung/Versand, Privatverkauf, eigenem Zusatz; frei bearbeitbar, zurücksetzbar, kopieren und teilen |
| V4 | Deutsche und europäische Hersteller und hiesiger Markt in Euro; kein Wochenabo | Testfotos mit hiesigen Möbeln; Bezahlseite ohne Wochenpreis | teilweise. Kein Wochenabo, Euro, DACH-Wege, „Gelsenkirchener Barock“ als Beispiel in der Anweisung. Testfotos fehlen |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | „Designerstück“ oder einen Designernamen behaupten ohne Beleg am Möbel | Testfoto ohne Etikett: Ergebnis sagt „im Stil von …“, nicht „von …“ | teilweise. Anweisung verbietet es; Anzeige nimmt Namen nur bei „Original, sicher“ oder eigener Angabe (Test). Testfoto fehlt |
| F2 | Händlerpreise (Pamono, 1stDibs) als erzielbaren Privatpreis ausgeben | Ergebnis trennt „Privatverkauf“ und „Händlerpreis“; Privat-Spanne liegt darunter und ist als Hauptwert markiert | erfüllt (Code). Eigenes Feld `dealer_asking`, als graue Zeile mit Hinweis |
| F3 | Harte Schranke ohne Probe-Scan | Rundgang (siehe P6) | erfüllt (Code) |
| F4 | Genaue Handwerker-Kosten vortäuschen | Kosten nur als grobe Spanne mit „geschätzt, Angebot einholen“; keine Cent-Beträge, kein Firmenname | erfüllt (Code). Kosten auf 5/10/50 gerundet, Satz „Angebot einholen“ |
| F5 | Zuordnung aus einem einzigen Gesamtfoto als „sicher“ ausgeben | Nur ein Foto: Stufe höchstens „wahrscheinlich“ und Hinweis, welches Foto fehlt | erfüllt (Code). Auf dem Gerät erzwungen, getestet |
| F6 | Wochenabo, versteckter Jahrespreis | Bezahlseite (siehe Abschnitt 7) | erfüllt (Code). Nur Monats- und Jahresabo; Preise schon auf der Plan-Seite |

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

## 10. Punktzahl (Messlatte 2.2, Runde 3, vorläufig)

Neu bewertet nach Messlatte 2.2: „erfüllt“ nur mit Beleg *Foto* oder *gemessen*; was nur im *Code* steht, zählt als
„teilweise“. Belege: 11 Bildschirmfotos in `docs/screenshots/Moebelwert-*.jpg` (Stand Commit b4f7710), CI-Tests grün
(13 Tests der Rechnung und Anzeige). Kein Rundgang (Stufe 1), keine KI-Testfotos (Stufe 2), keine Zweitprüfung.

- Teil A (40): **24,8** (26 von 42). Erfüllt mit Foto: A1, A7 (Spanne, „wahrscheinlich“), A8 („Woran erkannt“), A14
  („Dein nächster Schritt“), A18 (vier kurze Fragen). Teilweise: alle übrigen; A2 und A3 zeigen auf dem Foto nur den
  Hinweis ohne Preise, weil Apple im Simulator keine Preise liefert; A17 Satz in Runde 3 auf den neuen Wortlaut
  umgestellt, Foto steht aus; A21 Zustimmung aus dem Kern, Foto `3-zustimmung` steht aus.
- Teil B5 (20): **15,0**. B5.1 und B5.4 mit Foto erfüllt (Spanne mit Stufe; „Liste teilen“), B5.2 und B5.3 teilweise.
- Eigenes Soll (40): **24,7** (4 mit Foto erfüllt: P1, P2, P3, P7; 13 teilweise, weil nur Code oder Beispieldaten).
- **Summe: 64,5.** Unter dem Grundniveau, weil die Belege fehlen, nicht weil Funktionen fehlen.
- **Sperrpunkte nicht voll erfüllt:** A3, A4, A12, A19, A20, A21.

## 11. Nächste Runde (oben zuerst)

1. Neue Fotos `3-zustimmung` und `6b-stueck-entscheidung` (Rechnung, Zustand, Kosten) auswerten: belegt P4, V1, V2, F4, A16, A21.
2. Rundgang (Stufe 1) über `qa/anfrage.txt` anfordern, sobald die Mac-Server frei sind (A19).
3. Fotos neben Fundwert, Wiederwert und Kartenwert legen (A20).
4. Testfotos (Stufe 2, `qa/testfotos`): Stück ohne Etikett (F1), nur ein Foto (F5), alter Schrank mit Originaloberfläche (V2),
   Gelsenkirchener Barock (Wert nahe null), Spanplatten-Möbel, kein Möbel (A10).
5. Beleg-Foto beim Stück (B5.3), Liste zusätzlich als PDF (B5.4).
6. Nach jedem neuen Foto desselben Stücks Vorher-Nachher (A15).
7. Geprüfte Kostentabelle fürs Herrichten (Nachrecherche, statt nur KI-Spannen).

## 12. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
| 3 | 2026-11-28 | 65 (vorläufig, Messlatte 2.2) | Neu bewertet mit Belegstufen; A17-Satz neu (sagt jetzt, dass Ziel und Geschick mitgehen); Foto der Rechnung und der Zustimmung angefordert; „1 Foto“ in Einzahl |
| 2 | 2026-11-28 | 84 (nur Code) | Anzeigentext frei bearbeitbar, Stil mit Sicherheitsstufe, Kaufpreis und Kaufdatum (auch in der Liste) |
| 1 | 2026-11-28 | 81 (nur Code) | Erster Bau: Gutachten-Blatt mit Stempel, Rechnung auf dem Gerät, Spurensuche, Verkaufswege, Anzeige mit Maßen, Merkmal-Fibel |
