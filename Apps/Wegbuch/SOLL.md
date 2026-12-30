# Soll-Konzept: Wegbuch (Projekt „fahrtenbuch“)

Stand 14.12.2026 · Grundlage: `Apps/Wegbuch/LEITBILD.md` (Leitbild Driversnote), älteres Soll vom 4.12.
(`koordination/projektordner/fahrtenbuch/SOLL.md` auf `cznay1`, Abschnitte Pflicht P1–P15, Vorsprung V1–V4, Vermeiden X1–X7 gelten
weiter), Annahmen `Apps/Wegbuch/ANNAHMEN.md`. Regel Leitbild-Verfahren Schritt 3: Funktionen und Menüführung des Leitbilds in den
Kernfunktionen unverändert; eigenes Aussehen, eigener Name, eigene Texte.

## Spitzenplan (30.12.2026)

**Hauptsache:** Jede Fahrt ist rechtzeitig und vollständig im Buch, am Monatsende gibt es das PDF.
**Signaturmoment:** Beim Eintragen färbt sich die Fahrt und rückt als Stück ins Kilometerband (schon gebaut, ruhig bei „Bewegung reduzieren“).
**Gewolltes Gefühl:** ordentlich und erledigt.

| Seite | Zweck | Hauptaktion | Danach |
|---|---|---|---|
| Eingang | offene Fahrten, älteste Frist | einordnen | nächste Fahrt |
| Fahrten | Buch nach Monat | Fahrt öffnen | ändern, Lücke nachtragen |
| Neu (Aktion in der Mitte) | Fahrt, Stand, Aufzeichnung | eine wählen | Eingang |
| Bericht | Zeitraum prüfen | PDF teilen | fertig |
| Mehr | Fahrzeuge, Orte, Sicherung, Abo | Zeile wählen | Unterseite |

### Gefunden und behoben
- ✓ Region Saudi-Arabien: Daten (auch im PDF) und Datumswähler waren islamisch, Monate in „Fahrten“ und „Bericht“ nach islamischen Monaten geschnitten.
- ✓ Zweiter Tipp beim Schließen: Fahrt (Lücke nachtragen), Teilstück (Aufteilen) oder Tachostand konnten doppelt im Buch landen.
- ✓ Regel 4: Wegwischen verwarf Eingaben im Fahrtformular, beim Einordnen und beim Ort ohne ein Wort. Jetzt Nachfrage.
- ✓ R1: Ein gespeicherter Ort war mit einem Tipp unwiderruflich weg. Jetzt Nachfrage.
- Tests: `Tests/SicherheitTests.swift`.

### A-Regeln (Maßstab preisgekrönte Apps)
- Verletzt waren K6 (Eingaben verloren) und R1 (Ort), beide behoben. K1 bis K3 treffen kaum zu (keine KI; Tacho-Foto wird bestätigt).
- Noch offen: Fahrzeug- und Tachostand-Formular verwerfen beim Wegwischen ohne Nachfrage (kurze Eingaben).
- T3, D3, D4, D18: im Quelltext kein Verstoß gesehen, am Gerät nicht belegt.

### Mögliche Probleme
| Was | Vorbeugung | Prüfen |
|---|---|---|
| Speichern scheitert | Meldung, Blatt bleibt offen | voller Speicher, gesperrtes iPhone |
| Fahrterkennung bricht ab | Lücke bleibt sichtbar | echte Fahrten |
| Ortung oder Mitteilungen abgelehnt | Eintragen von Hand | Erlaubnis ablehnen |
| Finanzamt erkennt nicht an | nie „anerkannt“, Hinweis im Bericht | Steuerberater |

**Am Gerät prüfen:** Region Saudi-Arabien (Daten, Wähler, PDF), Wegwischen mit Eingaben, doppelter Tipp, größte Schrift, VoiceOver.
**Nur Niels:** Name und Anschrift im Bericht, Preis, Prüfung durch Steuerberater.

## 1. Ein Satz
Jede Fahrt landet im Posteingang und ist mit einem Wisch eingeordnet, bevor die 7-Tage-Frist abläuft; am Monatsende gibt es ein PDF,
in dem jede Änderung sichtbar bleibt. Alles bleibt auf dem iPhone, ohne Konto und ohne Stecker.

## 2. Menüleiste (wie das Leitbild: vier Reiter + Plus)
| Platz | Wegbuch | Leitbild | Inhalt |
| --- | --- | --- | --- |
| 1 | **Eingang** (Start) | Posteingang | offene Fahrten, Zähler am Reiter, älteste Frist oben, Wisch rechts = geschäftlich, links = privat, „Alle bestätigen“ |
| 2 | **Fahrten** | Fahrten / Alle | Buch nach Monat, lückenlos, Filter Fahrzeug, Fahrtdetail mit Änderungsverlauf |
| Mitte | **＋** | Plus | Fahrt von Hand · Kilometerstand (Tacho-Foto oder Zahl) · Fahrt starten/stoppen |
| 3 | **Bericht** | Bericht | Zeitraum, Fahrzeug, Vorschau, PDF/CSV teilen; darunter Jahr: geschäftlich/privat, Vergleich Fahrtenbuch gegen 1-%-Regel (V2) |
| 4 | **Mehr** | Einstellungen | Fahrzeuge, Orte, Arbeitszeiten, Auto-Erfassung, Erinnerungen, Sicherung, Abo, Datenschutz |

## 3. Kernabläufe (Tipps: Leitbild → Wegbuch)
| Ablauf | Leitbild | Wegbuch (Ziel) |
| --- | --- | --- |
| erkannte Fahrt einordnen | 2–3 | 1 Wisch (Zweck aus Ort/Arbeitszeit vorgewählt) |
| alle bestätigen | 2 | 2 |
| Fahrt von Hand | 7–9 | 5–7 (letzte Orte als Vorschlag) |
| Kilometerstand | 4–5 | 3 (Foto, Zahl bestätigen) oder Zahl tippen |
| Monatsbericht PDF | 6–8 | 3 (Bericht → Monat → Teilen) |

## 4. Übernommen / weggelassen / eigener Nutzen
- **Übernommen:** Posteingang mit Bestätigen und „Alle“, Einordnung geschäftlich/privat (+ Arbeitsweg), automatische Einordnung nach
  Arbeitszeit und gespeichertem Ort, Fahrt von Hand mit Routenwahl, Kilometerstände mit gelber Unstimmigkeit, Bericht mit Vorschau
  PDF/Tabelle, Änderungsprotokoll mit Verzug („+3 Tage“), 7-Tage-Erinnerung, Fahrzeuge, Orte, Gratisgrenze 15 Fahrten im Monat.
- **Weggelassen (Daten bleiben auf dem Handy, Apple 4.1):** Konto, Cloud, Web, Teams, Erstattung für Arbeitgeber, Bluetooth-Plakette,
  KI-Assistent; keine Bilder, Farben, Texte oder Namen des Leitbilds.
- **Eigener Nutzen (Apple 4.3):** Einträge mit Prüfsummen-Kette und Protokoll **in der App** (nicht nur im PDF), Tacho-Foto mit
  Bestätigung, Vergleichsrechner gegen die 1-%-Regel, Fristen-Zähler, rein lokal ohne Konto, deutlich günstiger.

## 5. Erster Stand (Testversion 1)
Eingang, Fahrten, Fahrt von Hand, Kilometerstand von Hand, Kette mit Korrekturzeilen, Frist 7 Tage mit Erinnerung, Bericht PDF + CSV,
Fahrzeuge, Orte, Mehr, ehrliche Bezahlseite, DE + EN. Auto-Erfassung im Hintergrund (Bewegung + Standort) als zweiter Schritt in
derselben Testversion, wenn der Bau es zulässt; Tacho-Foto, 1-%-Rechner und Österreich danach.

## 6. Aufbau-Variante (`docs/VARIANTEN.md`, Abstand ≥ 7 von 15 geprüft: kleinster Abstand 8)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wegbuch (Fahrtenbuch) | dock | bar | tiles | links | planThenMain | timeline | calm | none | cards | filled | block, solid | tinted | default, semibold |
Eintrag in `docs/VARIANTEN.md` meldet der App-Chat an die Steuerung (eine Schreibstelle).

## 7. Farbe, Schrift, Name
Asphalt-Blaugrau `#33414E` / dunkel `#9FB3C4`, Signalgelb `#F4B400` nur für Fristen und Warnungen. Systemschrift mit tabellarischen
Ziffern. Symbol: Weg mit Haken (kein Auto, keine Marke). Name Wegbuch, Untertitel „Fahrtenbuch & Kilometer“.

## 8. Preis (Vorschlag 4.12., Geld entscheidet der Inhaber)
Jahr 44,99 €, Monat 5,99 €, 7 Tage gratis, kein Wochenabo. Gratis: Buch von Hand bis 15 Fahrten im Monat; Lesen und Export bereits
gespeicherter Fahrten immer.

## 9. Design-Regeln 14.12.2026 (SOLL.md Nachträge 15:40–18:15, Konto 2)
- **Kein KI-Look** (Nachtrag 18:15 B, feste Anforderung): keine gleich runden Karten mit weichem Schatten, kein 2×2-Kachelraster, keine Symbole
  im farbigen Kreis, keine Begrüßung als Kopf, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji- oder Funkel-Symbole,
  keine Creme-Grün-Welt, keine zentrierten Standard-Leerzustände. Höchstens eines davon, begründet. Pflicht: bewusste Ungleichheit im Raster,
  mind. 3 Schriftstufen, eigene Symbole, Diagramme aus der Sache (Tacho, Kilometer-Kette, Frist), echte Beispielinhalte, Tonfall der Zielgruppe.
- **Eigenständig** (15:40–17:30): 5 eigene Grundstile mit eigenem Schriftpaar (Stilregister), je Bildschirm 5 Varianten inkl. Marktführer-Nachzeichnung
  (Driversnote); Platz 1 nur mit ≥ 4/6 sichtbaren und ≥ 3/6 Aufbau-Unterschieden, 2 Markenzeichen auf dem Start, Bewertung A25 B20 C15 D10 E20 F10.
- **Abstimmung mit Astra** (17:45/18:15 A): bis zu 3 Runden; Ergebnis gilt als freigegeben. Alle anderen Entwürfe bleiben in `entwuerfe/`
  und sind über zentrale Stil-Werte austauschbar. Ablauf: `entwuerfe/bewertung.md`, `entwuerfe/abstimmung.md`.

## 10. Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50, Anforderung)
1. **Internationaler Name:** ein Name für alle Länder, nicht deutsch, kein Wortspiel nur einer Sprache, leicht zu sprechen/schreiben in DE EN FR ES IT PT NL PL,
   nichts Unpassendes in diesen Sprachen, Marke EU/USA nicht belegt, App-Store-Name frei, ≤ 12 Zeichen. „Wegbuch“ fällt durch (deutsch) → neuer Name
   (Claude ≥ 8 + Astra ≥ 8, Prüfung, blinde Abstimmung bis 3 Runden, dann übernehmen). Untertitel je Sprache übersetzt, Name bleibt gleich.
2. **Mehrsprachig von Anfang an:** 8 Sprachen + Sprachumschalter (Mehr → Sprache), Store-Texte und Bildschirmfotos je Sprache.
3. **Reihenfolge:** Name → Markenidee (1 Satz) → App-Symbol → Grundstile aus derselben Markenidee → Bildschirm-Varianten. Name, Symbol und Design gehören sichtbar zusammen.
4. **Abstimmung:** jede Stufe Claude + Astra unabhängig, blind gemeinsam bewertet, bis 3 Runden, Zusatzkriterium „passt zu Name und Markenidee“, dann ohne Rückfrage übernehmen.
5. Ergebnisse und alle verworfenen Vorschläge in `Apps/Wegbuch/marke/`; Marken-/Namensrisiko in `koordination/HUERDEN.md`.
