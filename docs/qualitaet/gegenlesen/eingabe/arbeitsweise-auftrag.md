# Auftrag: Blinde Flecken und bessere Arbeitsweise (Lauf 28, 2.12.2026)

## Wer fragt und warum

Der Inhaber (kein Entwickler, Einsteiger) lässt fast alles von KI-Agenten bauen: mehrere parallele Claude-Sitzungen
("Stränge"), ein Koordinator, eine Schleife, die alle zwei Stunden von selbst eine neue Runde startet. Er fragt offen
und ohne Aufbauschen: Wo sind unsere blinden Flecken, und wie werden wir (1) besser in der Qualität (Apps, Planung,
Ausführung, Abläufe, Zusammenarbeit mit ihm), (2) schneller und effizienter (Leistung pro Zeit, einfacher, direkter),
(3) kosteneffizienter? Gestaffelt nach Zeithorizont: sofort, kurzfristig (Tage bis 2 Wochen), mittelfristig (bis
Ende Q1 2027), langfristig (falls er im Geschäft bleibt; er bewertet neu, sobald erste Einnahmen kommen). Dazu: Was
sind die wirklichen Kaufgründe der Nutzer? Die optimieren; Unwichtiges nur, wenn es fast nichts kostet (Zeit,
Kontingent, Geld), sonst weglassen. Ein zweites Modell (Claude) beantwortet dieselbe Frage unabhängig; danach gibt es
eine Erwiderungsrunde.

## Rahmen (ehrlich)

- Geschäft: Familie von iPhone-Abo-Apps "Foto rein, KI-Einschätzung raus" auf gemeinsamem Kern (SwiftUI, iOS 17+),
  Proxy auf Cloudflare (OpenAI), Nutzerdaten nur lokal. 27 Apps geplant. Einnahmen bisher: 0. Keine Investoren, keine
  bezahlten Entwickler, keine Marketing-Ausgaben bisher.
- Jetzt aktiv: NUR GainPlate (Zunehm-App für Untergewichtige/Hardgainer: Kalorien und Nährwerte per Foto, Strichcode,
  Suche, Tagebuch, Gewicht, anpassender Plan nach Vorbild MacroFactor). Ziel: einreichbereit Mitte bis Ende Dezember.
  Danach Wiederwert (Gebrauchtwaren-Preis per Foto, Übergabe an Verkaufsplattformen) und Zutatenklar.
- Vorgabe des Inhabers für GainPlate: ABSOLUT ALLE Funktionen von MacroFactor (auch nicht im Video gezeigte), plus die
  besten Ideen von BULKR, Cal AI u. a., plus eigene Alleinstellung, keine bewusste Kürzung. Design ruhig wie Apple.
  Einreichen erst, wenn ALLES fertig ist. Bezahlmodell GainPlate: Gratis nur Kostenloses (Tagebuch, Hand, Strichcode,
  Gewicht), Fotos nur im 14-Tage-Test und im Abo; Tagesgrenze Test 5, Abo 8 Fotos.
- Engpässe: (a) Wochen-Kontingent des Claude-Abos (Ultra, er kauft nichts nach und braucht 20 % für anderes) ist die
  eigentliche Grenze, nicht Geld; niemand misst bisher, welcher Strang wie viel verbraucht. (b) Kein Mac in der
  Arbeitsumgebung: Swift wird nur in der GitHub-CI gebaut (öffentliches Repo, macOS-Rechner gratis). Sein MacBook Pro
  soll ab heute Abend als eigener Bau-Rechner dienen (ist nur etwa 50 % der Zeit an). (c) Geld: OpenAI höchstens 50 €
  im Monat; für alle bezahlten Tests bis GainPlate fertig ist fest 15 € (bisher 4,13 € verbraucht).
- Prüfung: gemeinsame Messlatte (48 KB, über 41 Punkte), unabhängiger Prüfer-Strang (auch eine KI) mit eingefrorenen
  Kriterien, du (Astra) als Gegenleser: bisher 27 Läufe, zusammen etwa 20 $. Dokumente sind groß: Navigationskarte
  GainPlate 4 Fassungen bis 128 KB, ein Video-Urteil 220 KB, Rundenprotokoll 54 KB. Docs-Ordner 1.400 Dateien.
- Mit dem Inhaber: Entscheidungen nur noch über einen Fragebogen zum Ankreuzen (Empfehlung vorausgewählt), höchstens
  einmal am Tag; Tagesbericht abends, höchstens 5 Zeilen. Er hat die Apps einmal selbst am iPhone getestet (28.11.,
  Urteil: funktional schlecht, oberflächlich, zu gleich aufgebaut). Seitdem kein echter Nutzer und kein Mensch außer ihm.

## Gemessene Daten (nicht geschätzt)

- CI seit 27.11.: 826 Läufe, davon 380 abgebrochen (46 %), 49 fehlgeschlagen. Von 16.760 Rechner-Minuten entfielen
  8.505 auf abgebrochene Läufe (neuer Push bricht laufenden Lauf ab). Am 28.11. allein 896 Läufe aller Art.
- GainPlate-Zweig: 83 CI-Läufe, 40 abgebrochen, 11 fehlgeschlagen (meist Übersetzungsfehler im Swift-Code, die erst nach
  12 bis 15 Minuten in der CI auffallen). Ein erfolgreicher Lauf heute: 54 Min, davon 8,5 Min Bauen und Testen und
  44,6 Min Bildschirmfotos. Wochenlang hat das niemand gemessen; der Koordinator hatte "der Mac bremst" ungeprüft
  behauptet. Seit heute Fotos nur auf Abruf, Lauf 8 bis 12 Min.
- Foto-Messung (40 Teller mal 3, Modell "Terra"): Kalorien mittlere Abweichung 23 %, 80 % im Drittel, kein Ausreißer;
  kleine Portionen unter 300 kcal 1,43-fach zu hoch (laut Testauswertung über Anweisung oder App nicht lösbar).
  Kosten je Foto etwa 0,5 Cent (96 % aus Zwischenspeicher). Der Messlauf 40×3 dauert 41 Min, weil Aufrufe nacheinander laufen.
- Aktive Stränge für EINE App: 8 (Koordinator, Anforderungen/Messlatte, GainPlate-Bau, Kern, Prüfer, Testen,
  Sammelzweig/Fortschritt, Bau-Variante) plus Schleife alle 2 Stunden.
- Reibungen von heute laut Inhaber: zu viele einzelne Kostenfragen statt einer Gesamtrechnung, zu lange Texte,
  Zwischenfragen, viele parallele Stränge mit Abstimmungsaufwand.

## Deine Aufgaben

1. Die wichtigsten blinden Flecken (höchstens 8), nach Schaden geordnet. Je Fleck: woran man ihn an den Daten oben
   erkennt, was er kostet (Zeit, Kontingent, Geld, Qualität).
2. Was sind für eine App wie GainPlate die wirklichen Kauf- und Bleibegründe (Download, Test, Abschluss, Kündigung)?
   Ordne nach Gewicht. Was davon ist bei uns schwach? Welche geforderten Dinge sind teuer und bringen für Kauf oder
   Bleiben wenig (Kandidaten zum Weglassen oder Verschieben auf nach dem Start)?
3. Höchstens 15 konkrete Vorschläge als Tabelle: Vorschlag, Richtung (Qualität/Tempo/Kosten), Nutzen, Aufwand,
   Kosten (Geld und Kontingent), Zeithorizont (sofort/kurz/mittel/lang), wer (Agenten selbst oder Inhaber), umkehrbar ja/nein.
4. Wo würdest du dem Inhaber widersprechen (auch bei seinen Vorgaben oben)? Mit dem besseren Weg.
5. Was sollten wir ausdrücklich NICHT tun (gut gemeint, aber Zeit- oder Kontingentfresser)?
6. Langfristig (falls Einnahmen kommen): welche Ressourcen oder Strukturen zuerst (z. B. eigener Mac, bezahlte
   Tester, Werbung, Anwalt, ein Mensch auf Stundenbasis), in welcher Reihenfolge und ab welcher Einnahme.

Kurz und dicht, keine Höflichkeiten. Trenne sicher Gewusstes, Erinnertes und Geschätztes. Erfinde keine Zahlen.
