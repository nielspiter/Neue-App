# Soll-Konzept (Bauvorgabe vorab): Bauchgefühl

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Bauchgefühl“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B2 (Etiketten, Vorsicht und Familie). Steckbrief: `docs/WELLE2.md`, Zeile 17
(Ordner `Bauchgefuehl`, Proxy-ID `pregnancy`).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Bauchgefuehl/SOLL.md`
und trägt dort den Stand ein. Diese Nische ist gut belegt (acht Store-Seiten und ein Fachartikel geöffnet), aber
nur aus dem US-Store. Deutsche Store-Daten und Reddit-Stimmen fehlen.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Bauchgefuehl.md` (13 Apps, 16 Funktionen). Das Soll deckt 9 von 9
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Viele kleine Apps, keine eingeführte (größte: Pregnancy Safe Food, USA 301 Bewertungen,
  geschrieben 1,8). Ärger: für die Auskunft selbst zahlen, übertriebene Verbotslisten, viele Preisstufen.
- **Ins Soll aufnehmen:** Zutaten bestätigen, bevor das Urteil zum Foto vom Gericht kommt (Vorbild PregnancyPlate);
  Schwangerschaftswoche einmal eintragen; vierte Stufe „in Maßen“ prüfen; sichtbar sagen „Medikamente prüfen wir nicht“.
- **Preis:** einmal für die Schwangerschaft, Richtwert 19,99 bis 24,99 € (MamaCheck 19,99 €, Bumpie 9,99 € je
  Drittel, PregnancyPlate 39,99 €). Entscheidung Niels.
- **Vorsprung laut Soll:** Gelb mit der einen Frage (V2), Suche gratis ohne Netz (P2), deutsche Quellen mit Stand (V1),
  Koffein-Zähler (V3), Speisekarte mit Frage an die Bedienung (P3).
- **Weglassen:** Barcode-Datenbank, Nährstoff-Tagebuch, Wochen-Begleiter, KI-Gespräch, Medikamenten-Urteil.

## 1. Für wen und wofür (ein Satz)

Für Schwangere im deutschsprachigen Raum, die im Laden, in der Küche oder im Restaurant ruhig und mit Grund wissen
wollen, ob ein Essen oder ein Produkt jetzt passt, worauf es ankommt und wann sie Hebamme oder Ärztin fragen sollten.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| The Prenatal Nutrition Library (4,6 bei 215 Bewertungen, US; 19,99 $/Monat oder 189 $/Jahr) | Von Ernährungsberaterinnen gemacht, Fragen an echte Fachleute; Nutzerinnen beschreiben „endlich Ruhe“ | Sehr teuer, kein Foto, nur Nachschlagen |
| SafeMom (4,7 bei 116 Bewertungen, US; 9,99 bis 12,99 $/Monat oder 69,99 $/Jahr) | Breitester Scanner (auch Kosmetik, Nahrungsergänzung), Deutsch vorhanden, Testen vor dem Zahlen wird gelobt | „Produkt nicht erkannt“, Zeitüberschreitung, Zutaten stimmen nicht mit der Packung überein |
| Pregnancy AI Food Companion (4,9 bei 105 Bewertungen, US; 4,99 $/Woche, 14,99 $/Monat) | Kommt unserem Prinzip am nächsten: Foto vom Essen, Speisekarte, Rezept | Teuer, Wochenabo, keine sichtbaren Nutzertexte |

Dazu als Vorbild im Aufbau: PEAR (vier Stufen mit Erklärung, Einmalkauf für die Schwangerschaft; nur 4 Bewertungen,
wird als „zu vorsichtig“ kritisiert) und MamaCheck (48 Stunden frei, dann 3 Analysen pro Woche; nur 1 Bewertung).
Einzige deutsche Ampel-App: Schwangerschaft Lebensmittelampel (3,7 bei 9 Bewertungen im US-Store), seit November
2022 ohne Update, kann nicht scannen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Einstufung je Zutat mit kurzem Grund und dem Namen des Risikos (Listerien, Toxoplasmose, Quecksilber, Vitamin A, Alkohol, Koffein) | Ergebnis-Foto: jede gelbe oder rote Zeile hat „weil …“ und das Risiko beim Namen | offen (noch nicht bewertet) |
| P2 | Drei Wege: Foto vom Gericht, Foto vom Etikett, Suche nach Name. Die Suche ist gratis und geht ohne Netz | Flugmodus: Suche nach „Camembert“ liefert eine Einstufung; ohne Abo nutzbar | offen (noch nicht bewertet) |
| P3 | Speisekarte fotografieren: je Gericht eine Einstufung und die Frage an die Bedienung | Testfoto Speisekarte: Liste der Gerichte mit Stufe und einer Nachfrage | offen (noch nicht bewertet) |
| P4 | Gelesenen Text der Zutatenliste zeigen; Nutzerin kann ihn mit der Packung vergleichen und berichtigen | Ergebnis zeigt den gelesenen Text; nach einer Korrektur wird neu ausgewertet | offen (noch nicht bewertet) |
| P5 | Unlesbares oder abgeschnittenes Etikett ergibt kein Urteil, sondern „bitte neu fotografieren“ | Testfoto abgeschnitten oder unscharf: kein Grün, kein Gelb, sondern Bitte um neues Foto | offen (noch nicht bewertet) |
| P6 | Verlauf der Prüfungen, auch ohne Netz lesbar | Flugmodus: frühere Ergebnisse öffnen sich vollständig | offen (noch nicht bewertet) |
| P7 | „Ersetzt nicht Hebamme oder Ärztin“ im Ergebnis selbst, dazu „Fehler melden“ bei jedem roten oder unklaren Ergebnis | Beides steht auf dem Ergebnis-Bildschirm, nicht nur im Profil | offen (noch nicht bewertet) |
| P8 | Fehlerfreies, ruhiges Deutsch; feste Regel-Texte von Hand geschrieben, nicht maschinell | Durchsicht aller festen Texte; kein Angst-Wort in Überschriften | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Regeln nach deutschen Fachempfehlungen als geprüfte Tabelle auf dem Gerät; Quelle und Stand bei jeder Aussage antippbar | Jede Einstufung nennt Quelle und Stand-Datum; die Einstufung der Grund-Lebensmittel kommt aus der Tabelle, nicht aus der KI-Antwort | offen (noch nicht bewertet) |
| V2 | Gelb heißt „kommt darauf an“ mit der einen entscheidenden Frage („Steht ‚pasteurisiert‘ drauf?“, „durchgegart?“); die Antwort ergibt sofort Grün oder Rot | Testfall Käse: Frage erscheint, Antwort ändert die Stufe auf dem Gerät | offen (noch nicht bewertet) |
| V3 | Koffein-Tageszähler: Getränke eintragen, Summe gegen einen Richtwert mit Quelle (bei den geöffneten Konkurrenz-Apps nicht gesehen, vorläufig) | Zähler rechnet auf dem Gerät; Richtwert nennt Quelle und Stand | offen (noch nicht bewertet) |
| V4 | Ein Preis „einmal für die ganze Schwangerschaft“ statt Dauerabo, kein Wochenabo | Bezahlseite zeigt den Einmalpreis oder einen kurzen Zeitraum; kein Wochenpreis | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Pauschales „meiden“ ohne Grund (der Ingwer-Fehler bei MomEats) | Testliste üblicher, empfohlener Lebensmittel (Ingwer, gegartes Gemüse, pasteurisierter Käse) wird nicht rot | offen (noch nicht bewertet) |
| F2 | Grün bei unlesbarem oder unvollständigem Etikett; „nichts gefunden“ als „passt“ | Siehe P5; Text bei Grün lautet „in dieser Liste nichts Auffälliges gefunden“, nie „sicher“ | offen (noch nicht bewertet) |
| F3 | Beim Foto vom Gericht so tun, als sähe man Garstufe oder Rohmilch | Testfoto Spiegelei oder Käseplatte: Die App sagt „das sehe ich auf dem Foto nicht“ und fragt | offen (noch nicht bewertet) |
| F4 | Wochenabos und viele Preisstufen („cash grab“ bei PregnancyPlate) | Höchstens zwei bis drei klare Preise | offen (noch nicht bewertet) |
| F5 | Zusatzfunktionen stapeln (Tritte zählen, Sprüche, Stimmung) | Funktionsliste: nur Essen, Etikett, Koffein, Erinnerung | offen (noch nicht bewertet) |
| F6 | Angst als Verkaufsargument | Ton der Bezahlseite und der roten Ergebnisse sachlich | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Foto-Prüfung läuft vollständig vor jeder Bezahlseite. Die Suche nach Name bleibt immer frei.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Je Ergebnis eine Sicherheitsstufe (sicher / mittel / unsicher). Hier heißt das: Wie vollständig konnte ich
  lesen oder sehen? Gericht-Foto ist nie „sicher“.
- **A8:** Siehe P1.
- **A9:** Gleiches Produkt, gleiches Ergebnis: Ergebnisse speichern; Grund-Einstufung aus der Tabelle auf dem Gerät.
- **A10:** Siehe P5; abgelehnte Fotos zählen nicht als Gratis-Auswertung.
- **A11:** Siehe P4; außerdem Antworten auf die Gelb-Frage ändern das Ergebnis.
- **A12 ⛔:** Das Wort „sicher“ nie als Urteil über ein Lebensmittel; kein „garantiert“, kein „unbedenklich“.
- **A13:** Quelle und Stand je Regel (V1). Der Steckbrief nennt DGE und BZfE: Der App-Strang muss die Regeln dort
  selbst nachlesen und mit Datum ablegen. „Aus der Tabelle“ und „von der KI geschätzt“ getrennt kennzeichnen.
- **A14:** Ein Hauptschritt je Ergebnis („Frag, ob der Käse pasteurisiert ist“, „Gut durchgaren, dann passt es“).
- **A15:** Verlauf; Koffein über den Tag; Erinnerungen abschaltbar.
- **A16:** Tabelle, Koffein-Rechnung und Gelb-Fragen laufen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Schwangerschaftswoche und Profil verlassen das Gerät nicht als Personen-Daten.
- **A18:** Kurzer Fragebogen: Schwangerschaftswoche oder Termin, Toxoplasmose-Status (mit „weiß ich nicht“),
  Ernährungsform. Jede Antwort ändert Ergebnisse sichtbar.
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; sichtbar anders als Spurenfrei und Zutatenklar.
- **B2.1:** Siehe P4. **B2.2:** Ampel mit Grund, Gelb als „kommt darauf an“ (V2), weder zu lasch noch pauschal zu
  streng. **B2.3:** Siehe P7. **B2.4:** Siehe V4.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf, Gesundheits-Hinweis, Profil.
- **Einmalpreis (V4):** Ob der Kern einen Einmalkauf oder einen festen Zeitraum ohne Verlängerung anbieten kann,
  ist zu prüfen. Wenn nicht: Wunsch an den Kern in `APP.md`, nicht selbst eine zweite Bezahlseite bauen.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Nie falsches Grün: unlesbar heißt neu fotografieren, Gericht-Foto heißt nachfragen (P5, F2, F3, A12).
2. Nicht zu streng: Gelb mit der einen entscheidenden Frage statt pauschal Rot (V2, F1).
3. Deutsche Regeln als geprüfte Tabelle mit Quelle und Stand, in sauberem Deutsch (V1, P8, A13).
4. Gelesenen Text zeigen, berichtigen, Fehler melden (P4, P7).
5. Ehrliches Geld-Modell: Suche frei, erste Prüfung frei, Einmalpreis für die Schwangerschaft (P2, V4, A1).

## 9. Widersprüche zum Steckbrief

- **„Im Zweifel Rot“ widerspricht dem Marktbefund.** Nutzerinnen strafen zu strenge Apps ab (Ingwer bei MomEats,
  „zu vorsichtig“ bei PEAR); wer immer warnt, wird nicht mehr ernst genommen. Vorschlag: **Rot nur bei belegtem
  Risiko. Im Zweifel Gelb mit der entscheidenden Frage. Nicht lesbar heißt gar kein Urteil.** Das ist weiterhin
  vorsichtig, aber begründet.
- **Dauerabo passt nicht zur begrenzten Zeit.** Messlatte B2.4 und der Marktbericht verlangen einen Einmalpreis oder
  kurzen Zeitraum. Der Steckbrief sagt dazu nichts. Hängt am Kern (siehe Abschnitt 7).
- **Folsäure/Jod-Erinnerung:** Der Marktbericht nennt sie nicht als Vorsprung und warnt vor gestapelten
  Zusatzfunktionen. Vorschlag: nur als schlichte, abschaltbare Erinnerung ohne Dosis („wie mit deiner Ärztin
  besprochen“). Der eigentliche Vorsprung sind V1 bis V3.
- **Im Steckbrief fehlen** Suche nach Name ohne Netz, Speisekarte und Toxoplasmose-Status. Laut Marktbericht hat die
  Konkurrenz das schon; hier als Pflicht aufgenommen.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |
