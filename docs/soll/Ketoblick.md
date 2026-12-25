# Soll-Konzept (Bauvorgabe vorab): Ketoblick

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Ketoblick“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B1 (Essen und Ziele). Steckbrief: `docs/WELLE2.md`, Zeile 20 (Ordner `Ketoblick`,
Proxy-ID `keto`, 18+).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Ketoblick/SOLL.md`
und trägt dort den Stand ein. Gut belegt sind nur Carb Manager und Cronometer. Die kleinen Keto-Foto-Apps sind nur
als Suchtreffer bekannt.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Ketoblick.md` (13 Apps, 16 Funktionen). Das Soll deckt 8 von 9
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Carb Manager beherrscht den Markt (737.382 Bewertungen USA), ist aber englisch; in
  Deutschland liegen alle größeren Keto-Apps bei geschriebenen Bewertungen von 1,0 bis 2,7. Kleine Foto-Scanner mit
  „Urteil vor dem Essen“ gibt es schon (My Keto Scanner, CarbZen); ein deutscher Nutzer klagt, dass der Kamerawinkel
  das Urteil ändert.
- **Ins Soll aufnehmen:** Mahlzeit in einem Satz beschreiben, ohne Foto (Vorbild CarbZen); Portion mit drei Knöpfen;
  Kohlenhydrate des Tages als Bild (Vorbild Stupid Simple Keto); große Schrift prüfen.
- **Vorsprung laut Soll:** Spanne und gleiches Ergebnis je Foto (P1, F5), Nachfrage nach Soße und Panade (V1),
  Tausch mit Zahl (V3), fester Gratis-Umfang (F3), keine Werbung (V4).
- **Weglassen:** Rezept-Datenbank, Fasten, Ketose-Aussagen, Blutzucker, Barcode, Werbung.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die sich kohlenhydratarm oder ketogen ernähren und vor dem Essen in Sekunden wissen wollen: Passt
das noch in mein Tagesbudget an Netto-Kohlenhydraten, und wo stecken die versteckten?

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Carb Manager (4,8 bei 737.000 Bewertungen, US; Monat 8,49 $, Jahr 29,99 bis 59,99 $) | Platzhirsch: Netto-Kohlenhydrate als fertige Zahl, über 1 Million Lebensmittel, Barcode unbegrenzt gratis | Eintragen bleibt Handarbeit (suchen, Portion wählen, speichern); viel hinter der Bezahlschranke, Werbung im Gratis-Teil; gleiche Lebensmittel mit verschiedenen Werten. Kein echter Foto-Eintrag (laut einem Konkurrenz-Blog, vorläufig) |
| Cronometer (4,8 bei 101.000 Bewertungen, US; Gold 10,99 $/Monat, 59,99 $/Jahr) | Sehr verlässliche Daten, zeigt Netto-Kohlenhydrate | Kein Keto-Gefühl, überladen, Werbung im Gratis-Teil; kein Foto-Eintrag (laut Konkurrenz-Blog, vorläufig) |
| Kleine Keto-Foto-Apps: KetoSnap, Ketofy It, Carbsnap (vorläufig, wird nachrecherchiert) | Gleiche Idee wie wir: Foto zu Keto-Werten | Bewertung, Preis und Qualität nicht geprüft; keine wirkt nach dem Suchbild wie ein Marktführer |

Nutzerstimmen zu den kleinen Keto-Foto-Apps wurden nicht gefunden. Deutsche Store-Daten fehlen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Netto-Kohlenhydrate (Kohlenhydrate minus Ballaststoffe) als Hauptwert, immer als Spanne; dazu Fett und Eiweiß | Ergebnis-Foto: größter Wert ist die Spanne Netto-Kohlenhydrate; die Rechnung ist erklärt | offen (noch nicht bewertet) |
| P2 | Tagesbudget mit Restanzeige, frei einstellbar (20 g, 30 g, 50 g oder eigener Wert) | Start zeigt „heute noch frei“; Budget im Profil änderbar; das Gerät rechnet | offen (noch nicht bewertet) |
| P3 | Portion und Zutaten mit einem Tipp berichtigen, dann neu rechnen | Rundgang: Beilage streichen oder halbieren, Wert ändert sich sofort | offen (noch nicht bewertet) |
| P4 | Etikett-Foto für verpackte Ware: Nährwerttabelle lesen, gelesene Werte zeigen, als „vom Etikett“ kennzeichnen | Testfoto Nährwerttabelle: Werte stimmen mit der Packung, Kennzeichnung „vom Etikett“ statt „geschätzt“ | offen (noch nicht bewertet) |
| P5 | Verlauf über Tage und Woche | Wochen-Bildschirm zeigt je Tag den Stand zum Budget | offen (noch nicht bewertet) |
| P6 | Schnelles Nachtragen ohne Foto (gleiche Mahlzeit noch einmal) | Wiederholen mit höchstens zwei Tipps | offen (noch nicht bewertet) |
| P7 | Schutz: 18+, Essstörungs-Hilfe, klarer Satz „kein Rat bei Diabetes-Medikamenten, Epilepsie oder Schwangerschaft; das klärt die Arztpraxis“ | Satz steht im Fragebogen und am Ergebnis; Altersabfrage vorhanden | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Versteckte Kohlenhydrate gezielt abfragen: Soße, Panade, Glasur, Dressing, Süße im Getränk | Bei einem Gericht mit Soße oder Panade kommt genau eine passende Nachfrage; die Antwort verschiebt die Spanne | offen (noch nicht bewertet) |
| V2 | Budget-Ampel vor dem Essen: „passt / knapp / sprengt dein Budget“, vom Gerät gerechnet | Ergebnis zeigt die Stufe bezogen auf den Rest des Tages; gleiche Mahlzeit bei anderem Rest ergibt andere Stufe | offen (noch nicht bewertet) |
| V3 | Tausch am Foto mit Zahl: „Reis weglassen spart etwa 35 bis 45 g“ | Mindestens ein Tausch, der eine erkannte Zutat betrifft, mit Spanne | offen (noch nicht bewertet) |
| V4 | Kein Konto, keine Werbung, wenige Werte auf dem Hauptbildschirm | Sichtprüfung: kein Werbeplatz, keine Anmeldung, höchstens vier Werte im Ergebnis-Kopf | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | So tun, als sähe das Foto den Zucker in der Soße | Testfoto mit Soße: Spanne ist breiter und es kommt eine Nachfrage, keine einzelne Zahl | offen (noch nicht bewertet) |
| F2 | Medizinische Versprechen: „du bist in Ketose“, Ketose-Garantie, Aussagen zu Diabetes oder Epilepsie | Textsuche DE und EN; die App behauptet nie einen Zustand des Körpers | offen (noch nicht bewertet) |
| F3 | Grundfunktionen nachträglich hinter die Schranke schieben | Was am ersten Tag gratis ist, steht in `APP.md` und bleibt gratis | offen (noch nicht bewertet) |
| F4 | Überladene Oberfläche mit Dutzenden Werten | Ergebnis ohne Scrollen: Netto-Spanne, Budget-Stufe, ein Hauptschritt | offen (noch nicht bewertet) |
| F5 | Nachkommastellen und wechselnde Werte für dasselbe Foto | Ganze Gramm als Spanne; gleiches Foto zweimal, gleiches gespeichertes Ergebnis | offen (noch nicht bewertet) |
| F6 | Abnehm-Versprechen und Schuld-Wörter bei „zu viel“ | Durchsicht der Texte; „sprengt das Budget“ sachlich, ohne Vorwurf | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Mahlzeit wird vollständig ausgewertet, bevor eine Bezahlseite erscheint.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein (nur Monat und Jahr).
- **A7:** Netto-Kohlenhydrate als Spanne plus Sicherheitsstufe (sicher / mittel / unsicher).
- **A8:** Kurzer Grund je Kernaussage („weil Reis etwa eine Tasse“, „Soße nicht einschätzbar“).
- **A9:** Ergebnis je Foto speichern; Tages- und Wochenstand rechnet das Gerät aus gespeicherten Werten.
- **A10:** Unscharfes Foto oder kein Essen: ablehnen mit Tipp, zählt nicht als Gratis-Auswertung.
- **A11:** Siehe P3.
- **A12 ⛔:** Nie „keto-sicher“, nie „in Ketose“; „keine Kohlenhydrate erkannt“ ist nicht „keine enthalten“.
- **A13:** „Vom Etikett“ und „geschätzt“ getrennt kennzeichnen; Herkunft der Lebensmittelwerte nennen.
- **A14:** Ein Hauptschritt je Ergebnis („Beilage weglassen, dann passt es“).
- **A15:** Tages- und Wochenverlauf; Erinnerung abschaltbar.
- **A16:** Budget, Rest und Ampel rechnet das Gerät, nicht die KI.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Verlauf frei exportierbar.
- **A18:** Kurzer Fragebogen (Budget, Ziel, Schutzfragen); jede Antwort ändert etwas Sichtbares.
- **A20 ⛔:** Eigene Ergebnis-, Start- und Verlaufsansicht nach `docs/VARIANTEN.md`; sichtbar anders als GainPlate
  und Grünteller.
- **B1.1:** Nach verstecktem Fett und vor allem nach versteckten Kohlenhydraten fragen; Portion anpassbar.
- **B1.2:** Gemischte Gerichte als unsicherer kennzeichnen als Einzelzutaten.
- **B1.3:** Siehe P6.
- **B1.4:** Essstörungs-Hilfe eingeschaltet, keine Abnehm-Versprechen, Ziel bleibt „keto“.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf, Altersabfrage, Essstörungs-Hilfe, Abzeichen und Serien.
- Einen Barcode-Leser gibt es im Kern laut Projektbeschreibung nicht. Nicht selbst bauen; wenn gewünscht, als Wunsch
  an den Kern notieren. Das Etikett-Foto (P4) ist der Ersatz.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Ehrliche Netto-Spanne mit Nachfrage nach versteckten Kohlenhydraten (P1, V1, F1).
2. Budget-Ampel vor dem Essen, vom Gerät gerechnet (P2, V2, A16).
3. Berichtigen mit einem Tipp und stabiles, gespeichertes Ergebnis (P3, A9, F5).
4. Etikett-Foto für verpackte Ware, klar getrennt von der Schätzung (P4, A13).
5. Schutz und Sprache: 18+, kein Körper-Zustand, kein Rat bei Medikamenten (P7, F2, A12).

## 9. Widersprüche zum Steckbrief

- **„Ketose-Ampel für den Tag“ ist heikel.** Ein Foto vom Essen weiß nicht, ob jemand in Ketose ist. Der Marktbericht
  nennt „Ketose-Garantie“ ausdrücklich unter Vermeiden, und Apple prüft Gesundheitsaussagen streng (Regel 1.4.1).
  Vorschlag: **Budget-Ampel** („passt / knapp / sprengt dein Budget“). Sie sagt nur etwas über das Essen und das selbst
  gewählte Budget. Das Wort „Ketose“ nicht als Zustand des Nutzers verwenden.
- **Das Foto allein ist kein Vorsprung.** Die Suche zeigt schon mehrere kleine Keto-Foto-Apps. Der Vorsprung muss
  aus V1 und V2 kommen (ehrlich nachfragen, Antwort vor dem Essen), nicht aus „wir können Foto“.
- **Der Marktbericht nennt Barcode oder Etikett-Foto als Pflicht**, der Steckbrief nicht. Vorschlag: Etikett-Foto
  als Pflicht (P4), Barcode nur als Wunsch an den Kern.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |
