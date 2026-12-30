# Soll-Konzept: Aspekta – Astro-Tagebuch (Projekt „astrologie“; Name gewählt 15.12.2026, marke/abstimmung.md)

## Spitzenplan (30.12.2026)

Hauptsache: Aspekta zeigt, in welchem Winkel der Himmel von heute zur eigenen Geburt steht, und prüft mit dem Tagebuch ehrlich, ob das zur Stimmung passt.
Signaturmoment: Der Winkel zwischen dem Mond von heute und der eigenen Geburt steht als Zeichnung groß auf „Heute“ (vorhanden, unverändert).
Gewolltes Gefühl: ruhig und neugierig.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
|---|---|---|---|
| Heute | Tagessatz mit Grund | Tag mit Foto eintragen | Rechnung, Ausblick, Tagebuch |
| Horoskop | eigener Geburtshimmel | Planet antippen | Person vergleichen |
| Tagebuch | Tage und Muster | Tag eintragen | Muster-Bericht |
| Himmel | wo die Planeten gerade stehen | Handy an den Himmel halten | zurück zur Liste |
| Profil | Geburtsdaten, Einstellungen | Ändern | Einstellungen |

Verletzte A-Regeln und Abhilfe:
- R1 ✓ Eintrag und Person löschen fragte vorher nach. Jetzt sofort gelöscht, unten „Rückgängig“, läuft nicht ab.
- K6 ✓ Geburtsdaten und Vergleichs-Person ließen sich mit angefangenen Angaben wegwischen.
- D4 ✓ Rote Löschen-Schrift hatte auf Weiß nur 3,6 : 1. Eigenes dunkleres Rot.
- B6 ✓ Aufklappen im Horoskop beachtet jetzt „Bewegung reduzieren“.
- D2 offen: Stimmungswörter und die Zeile unten auf der Bezahlseite dürfen beim Verkleinern unter 11 pt fallen. Erst am Gerät ansehen (Polnisch, Französisch, SE).

Fehler behoben:
- ✓ Auf iPhones mit Region Saudi-Arabien standen islamische Daten, auch im Tageswähler und in den Monatsüberschriften.
- ✓ Schlug das Sichern beim Löschen fehl, blieb es still (Person) oder halb gelöscht (Eintrag).

Mögliche Probleme, Vorbeugung, Prüfung:
| Problem | Vorbeugung | Prüfen |
|---|---|---|
| Schriftgröße wird geändert, während ein Blatt offen ist: Eingabe weg (die Seiten werden neu gezeichnet) | offen | Im Kontrollzentrum beim Schreiben ändern |
| KI-Ausfall oder kein Netz beim Foto | Kern zeigt den Grund, nichts wird gezählt, „nur Text“ geht immer | Flugmodus |
| Krisentelefone falsch | nur aus Suchauszügen belegt | vor Veröffentlichung bei jedem Träger nachsehen |
| Apple 4.3 (Horoskop-Klon) | Himmel, nachrechenbare Winkel, Tagebuch vorn | Prüfnotiz |
| Deutung wirkt wie Rat zu Gesundheit oder Geld | feste Sätze, Hinweis auf „Heute“ und im Profil | Textprüfung |
| „Alle Daten löschen“ meldet ein Scheitern nicht | offen (Kern-Seite) | - |

Am Gerät prüfen: „Rückgängig“-Zeile über der Menüleiste (Tagebuch, Horoskop, größte Schrift), Wegwischen der Blätter, Daten mit Region Saudi-Arabien, VoiceOver im Kernablauf.
Nur Niels: Rechtliche Angaben, Preise, Ja zur Veröffentlichung.


Stand: 15.12.2026 · Messlatte-Fassung: 3.2 · Code-Stand: erster App-Ordner (Heute, Horoskop, Himmel, Tagebuch, Vergleich, Profil), CI-Lauf 1 · Punktzahl: – (noch nichts gebaut) · Vermerk: Vorsprung ungeprüft

Quellen: `Apps/Astrologie/LEITBILD.md` (Co–Star, Vergleich Nebula, CHANI), Startauftrag `koordination/start/astrologie.md`,
Entscheidungen `koordination/entscheidungen/astrologie.md`, Hürden `koordination/HUERDEN.md`.

## 1. Anspruch (ein enger, prüfbarer Satz)

Für Menschen, die Astrologie als **Spiegel zur Selbstbeobachtung** nutzen (nicht als Wahrsagung): Die App verbindet das eigene
Geburtshoroskop mit dem **echten Himmel über dem Nutzer** (Kamera) und mit einem **Foto-Tagebuch**, das nach Wochen ehrlich zeigt,
ob die eigenen Tage zu den Planeten-Stellungen passen oder nicht – alles auf dem iPhone, ohne Konto.
Messbar besser als Co–Star: (1) 0 Daten zum Geburtszeitpunkt verlassen das Handy (Co–Star: Konto, Kontakte, 8 Datenarten),
(2) Tagestext freundlich und mit Begründung „warum“ (Co–Star: ruppig, ohne Grund), (3) eigener Tagebuch-Abgleich mit
ehrlicher Trefferquote (gibt es bei keinem Marktführer), (4) Freunde-Vergleich ohne Bezahlung je Person.
Stärkste Alternative: Co–Star gratis; kostenlose Web-Rechner (astro.com) für das Geburtshoroskop; Papier-Tagebuch.

## 2. Bedarfsblatt: Wer zahlt wofür

| Feld | Inhalt |
|---|---|
| Wer zahlt | Frauen und Männer 18–40, die Co–Star/CHANI kennen, Tagebuch oder „Journaling“ mögen, Datenschutz wichtig finden |
| Der Moment | (a) morgens: Tagestext lesen; (b) abends: Foto + ein Satz zum Tag; (c) nach 4 Wochen: „Was sagt mein Monat?“ (Muster-Bericht) |
| Wie oft | täglich (Tagestext), 3–7 × pro Woche Tagebuch, monatlich Bericht |
| Heutige Alternative und Preis | Co–Star Pro 8,99 $/Monat bzw. 2,99 $ je Person; CHANI 11,99 $/Monat; Nebula 7,99 $/Woche |
| Form | Abo „Plus“: 4,99 €/Monat oder 34,99 €/Jahr mit 7 Tagen gratis (Annahme, unter allen Wettbewerbern); kein Wochen-Abo |
| Gratis bleibt | Geburtshoroskop komplett, Tagestext mit Tun/Lassen, Himmel per Kamera, 2 Vergleiche, Tagebuch schreiben (ohne Auswertung) |
| Bezahlt | Tagebuch-Auswertung durch die KI + Muster-Berichte, unbegrenzte Vergleiche, „Frag deinen Himmel“ (KI-Fragen), Jahresvorschau |
| Belegstärke | mittel (Umsatz der Kategorie belegt, Tagebuch-Bedarf nur indirekt über Journaling-Apps) |
| Zurückstellen, wenn | Apple lehnt nach 2 Einreichungen mit 4.3 ab, oder im TestFlight nutzen < 30 % das Tagebuch mehr als 3 × |

## 3. Freigabetest

- **Erkennbar (Foto):** Tagebuch-Foto: Stimmung/Licht/Ort-Art (draußen, Menschen, Essen, Arbeit) als Stichworte; Himmel-Kamera: Lage der
  Planeten wird **berechnet** (Lage-Sensoren + eigene Rechnung), nicht aus dem Foto geraten.
- **Schluss erlaubt:** „An Tagen mit Mond im Quadrat zu deiner Sonne hast du öfter ‚müde‘ geschrieben (5 von 7)“ – immer mit Anzahl und
  Hinweis „Zusammenhang, kein Beweis“.
- **Schluss nie:** Gesundheit, Schwangerschaft, Tod, Unfall, Geld-/Börsenentscheidungen, Trennungsratschläge, Vorhersagen über Dritte.
- **Sperrfehler:** Planetenstand falsch um mehr als 1° (gegen Referenz-Ephemeride); Geburtsdaten im Klartext beim Proxy; angstmachende
  Texte; Abo-Bedingungen unklar.
- **Genauigkeit:** alle Körper ≤ 0,02°, Aszendent/Häuser ≤ 0,01°, Auf-/Untergang ≤ 2 Min. (gemessen 22.12.2026 gegen Swiss Ephemeris, Werte in APP.md; Tests/ReferenzTests.swift).
- **„Nicht beurteilbar“:** Muster-Bericht erst ab 14 Tagebuch-Tagen; ohne Geburtszeit keine Häuser/Aszendent (deutlich gesagt).

## 4. Die stärksten Konkurrenten und Alternativen

| App oder Weg | Größte Stärke | Größte Schwäche | Beleg |
|---|---|---|---|
| Co–Star (Marktführer) | Kurzer Tagessatz + Tun/Lassen, Marke, Freunde | ruppig, Bezahlschranke je Person, Konto + Kontakte | LEITBILD.md 3–4 |
| Nebula | Umsatz, Handlesen per Kamera, Live-Berater | teures Wochen-Abo, Wahrsage-Ton | LEITBILD.md 1 |
| CHANI | Textqualität, Ruhe, Meditation | 11,99 $/Monat, kein Vergleich mit Freunden | LEITBILD.md 1 |
| The Pattern | psychologischer Ton, „Bonds“ | 3,8 ★, Fehler | LEITBILD.md 1 |
| TimePassages | genaue Berechnung für Kenner | trocken, wenig Alltag | LEITBILD.md 1 |
| astro.com (Web) | kostenlos, genau | kein Alltag, alte Oberfläche | allgemein bekannt |

## 5. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
|---|---|---|---|---|
| P1 | Geburtshoroskop auf dem Gerät: Sonne–Pluto, Mond, Mondknoten, Aszendent, MC, Häuser (Placidus, umstellbar auf Ganze Zeichen) | Einheitstest gegen 10 Referenz-Horoskope (Abweichung siehe 3) | Rechnung fertig (Swift, noch nicht in der CI übersetzt) | Sources/Astro, Tests/EphemerisTests.swift, tools/astro_ref_test.py |
| P2 | Einstieg: Name/Spitzname, Geburtsdatum, Geburtszeit (mit „weiß ich nicht“), Geburtsort (Suche), Zustimmung zur KI-Auswertung | UI-Test ≤ 6 Bildschirme bis Startseite | offen | – |
| P3 | Tagestext: ein Satz + 3 Tun / 3 Lassen, jedes mit „warum“ (Transit dazu) | Startseite zeigt Satz, Listen, Begründung beim Antippen | offen | – |
| P4 | Transite heute („Tiefer schauen“): aktive Aspekte zum eigenen Horoskop mit Stärke und Dauer | Liste mit Orbis und Datum Anfang/Ende | offen | – |
| P5 | Freunde/Partner vergleichen: Daten eintippen oder per QR von Handy zu Handy; Synastrie-Aspekte, Text | Vergleich ohne Netz möglich | offen | – |
| P6 | Tägliche Mitteilung, Uhrzeit wählbar, freundlicher Ton, abschaltbar | Einstellung + Test-Mitteilung | offen | – |
| P7 | Text als Bild teilen (Tageskarte, Vergleich) | Teilen-Blatt mit Bild | offen | – |
| P8 | 8 Sprachen DE EN FR ES IT PT NL PL mit Sprachauswahl im Profil, sofort wirksam | check_strings grün, Umschalter wirkt ohne Neustart | offen | – |
| P9 | Ehrliche Bezahlseite (Preis, Testzeit, Kündigung, was gratis bleibt), StoreKit 2 | Bezahlseite nennt alle vier Punkte | offen | – |
| P10 | Schutz: Altersgrenze 16+, Hinweis „Unterhaltung und Selbstbeobachtung, keine Wissenschaft, keine Beratung“, Krisen-Hinweis bei belastenden Tagebuch-Einträgen | Text sichtbar im Einstieg und Profil | offen | – |
| P11 | Daten exportieren/löschen (Profil) | Export-Datei, Löschen leert alles | offen | – |

## 6. Vorsprung (sichtbar besser)

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
|---|---|---|---|---|
| V1 | **Himmel per Kamera:** Handy an den Himmel halten → Planeten, Mond, Sonne (auch unter dem Horizont) eingeblendet, eigene Geburts-Planeten markiert, „dein Mars steht gerade dort“ | Lage stimmt mit Referenz (± 2° bei kalibriertem Kompass) | Rechnung fertig (Sky.swift), Kamera-Ansicht offen | tools/sky_ref_test.py: Höhe ≤ 0,16° |
| V2 | **Foto-Tagebuch mit Transit-Abgleich:** abends Foto + Satz + Stimmung (5 Stufen); KI liest Stichworte aus Bild/Text; nach 14/28 Tagen Muster-Bericht mit Trefferquote und „kein Zusammenhang gefunden“ als gleichwertiges Ergebnis | Bericht zeigt Anzahl Tage, Quote, ehrlichen Satz | offen | – |
| V3 | **Kein Konto, nichts verlässt das Handy außer Foto/Frage zur Auswertung** – sichtbar als Datenblatt in der App | Netzprotokoll im Test: keine Geburtsdaten | offen | – |
| V4 | **Vergleich ohne Einzelkauf:** jede Person im Abo, 2 gratis | Kein Bezahlschritt je Person | offen | – |

## 7. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand | Beleg |
|---|---|---|---|---|
| X1 | Ruppiger/verletzender Ton (Co–Star) | Textprüfung: keine Abwertung, kein „du bist …“ als Urteil | offen | LEITBILD 4 |
| X2 | Angst-Vorhersagen (Krankheit, Tod, Unglück) | Sperrliste im Prompt + Test mit 50 Transiten | offen | – |
| X3 | Wiederholung gleicher Sätze | 30 Tage simuliert: < 10 % gleiche Sätze | offen | LEITBILD 4 |
| X4 | Bezahlschranke vor dem ersten Nutzen | Gratis-Teil laut 2 ohne Bezahlseite erreichbar | offen | LEITBILD 3 |
| X5 | Kontakte-Abgleich, Einladungs-Druck | Kein Kontakte-Zugriff im Code | offen | LEITBILD 4 |
| X6 | Wochen-Abo mit kurzem Test (Nebula) | Nur Monat/Jahr | offen | LEITBILD 1 |
| X7 | Einreichen als Horoskop-Klon (Apple 4.3) | Prüfnotiz für Apple stellt V1–V3 in den Vordergrund; App-Store-Text beginnt mit Himmel + Tagebuch | offen | LEITBILD 7 |

## 8. Datenblatt (auch in `APP.md`)

| Daten | Verlässt das iPhone? | Wann, an wen | Zweck |
|---|---|---|---|
| Geburtsdatum, -zeit, -ort, Name | **nein** | – | Berechnung auf dem Gerät |
| Ortssuche (Suchwort) | ja | bei der Eingabe des Geburtsorts, an Apple (Karten-Suche des Systems) | Koordinaten + Zeitzone finden |
| Tagebuch-Foto (verkleinert) | ja, mit Zustimmung (3 gratis, danach Abo) | beim Tagebuch-Foto, an unseren Proxy → KI-Anbieter, nichts gespeichert | Stichworte/Stimmung lesen |
| Tagebuch-Satz und Stimmung | **nein** (geändert 15.12.: Satz bleibt auf dem Gerät) | – | Muster-Bericht auf dem Gerät |
| Frage an „Frag deinen Himmel“ + Liste der Planetenstände (Zeichen/Grad, ohne Datum/Ort) | ja, nur mit Abo | beim Fragen, Proxy → KI | Antwort schreiben |
| Kamera-Bild Himmel | **nein** | – | nur Anzeige |
| Lage-Sensoren, Standort (ungefähr) | **nein** | – | Himmel-Berechnung auf dem Gerät |
| Freunde-Daten | **nein** (QR direkt von Handy zu Handy) | – | Vergleich |

Rechen-Grundlage: eigene Umsetzung veröffentlichter Rechenwege (Meeus, „Astronomical Algorithms“; VSOP87-Kurzreihen) – keine fremde
Bibliothek mit Lizenzpflicht (Swiss Ephemeris wäre AGPL/kostenpflichtig → bewusst nicht). Zeitzonen-Geschichte aus iOS (tz-Datenbank).

## 9. Kein KI-Look (SOLL.md Nachtrag 18:15 B, feste Anforderung)

- Verboten (höchstens 1 begründet): Lila/Blau-Verlauf und Sternenstaub-Glitzer (das KI-Klischee der Kategorie!), Glas-Effekte, gleich
  runde Karten mit Schatten, 2×2-Kachelraster, Symbol im Farbkreis vor jeder Zeile, „Guten Morgen, …“-Kopf, Fortschrittsring als
  Hauptelement, Emoji-Tierkreis, Funkel-Symbole, zentrierte Leer-Zustände nach Schablone.
- Pflicht: eigenes Raster mit Ungleichheit (Tagessatz groß, Rest klein), ≥ 3 Schriftstufen mit eigenem Schriftpaar, **eigene Tierkreis-
  und Planetenzeichen** im App-Stil (gezeichnet, nicht Unicode), Diagramme aus der Sache erfunden (Kreis des Horoskops als echtes
  Messinstrument, Transit als Zeitstrahl/Bogen, Tagebuch-Abgleich als Punkt-Streifen statt Balken), echte Beispieltexte, eigener
  Tonfall (warm, klug, leicht trocken – nie ruppig), Details mit Absicht (Gradeinteilung, Ephemeriden-Tabelle, Sternkarten-Raster).
- Abstand zum Marktführer Co–Star (Schwarz-Weiß, Strichzeichnungen, Großbuchstaben-Sätze): in ≥ 4 von 6 sichtbaren Punkten und
  ≥ 3 von 6 Aufbau-Punkten anders (Nachträge 17:15/17:30); Prüfung blind durch Claude-Unter-Agent und Astra.

## 10. Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50)

1. **Internationaler Name:** ein Name für alle Länder, ≤ 12 Zeichen, in DE EN FR ES IT PT NL PL leicht zu sprechen, keine peinliche
   Bedeutung, kein „Astro…/…Star/Horo…“-Allerweltsname, Marke EU/USA frei, App-Store-Name frei. Claude und Astra je ≥ 8 Vorschläge,
   blind bewertet, bis 3 Runden, Ergebnis ohne Rückfrage übernommen. **Gewählt 15.12.2026: „Aspekta“** (Claude + Astra, 2 Runden, marke/abstimmung.md). Markenidee, Farben und Symbole: marke/abstimmung.md, marke/logo-v2/. Gestaltung nach Projektstandard Design 23:25 (weiß, SF Pro, Akzent Mitternachtsblau #1B2550) – ersetzt die älteren Stilregeln in Abschnitt 9, soweit sie widersprechen.
2. **Markenidee** in einem Satz (aus dem Namen), dann **Logo** (je ≥ 3 SVG von Claude und Astra), dann **Grundstile** (≥ 5 eigene + Astra ≥ 1)
   aus derselben Markenidee, dann **Bildschirm-Varianten** (je Bildschirm Marktführer-Nachzeichnung + ≥ 4 eigene + ≥ 2 Astra).
3. Mehrsprachig von Anfang an (8 Sprachen, Sprachumschalter), App-Store-Untertitel je Sprache übersetzt, Name gleich.
4. Ergebnis und verworfene Vorschläge in `Apps/Astrologie/marke/`, Entwürfe in `Apps/Astrologie/entwuerfe/`.

## 11. Bildschirme (Grundlage für Entwürfe)

1. Start/Heute (Tagessatz, Tun/Lassen mit Warum, Mond heute, Einstieg Tagebuch)
2. Mein Horoskop (Kreis + Planetenliste, Antippen → Deutung)
3. Himmel (Kamera mit Einblendung)
4. Tagebuch (Eintrag + Muster-Bericht)
5. Vergleich (Person wählen/QR, Ergebnis)
6. Einstieg (Geburtsdaten)
7. Bezahlseite
8. Profil (Sprache, Mitteilung, Daten, Hinweise)

Hauptaufgabe mit Tippern: App öffnen → Tagestext lesen = 0 Tipps; Tagebuch-Eintrag = 3 Tipps (Knopf, Foto, Sichern) + Satz.

## 12. Punktzahl

- Teil A (40): – · Teil B (20): – · Eigenes Soll (40): –
- Offene Sperrpunkte: alle (noch kein Code). Selbstnote: –

## 13. Verlauf der Runden

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
|---|---|---|---|---|
| 1 | 14.12.2026 | Soll 1 | – | Erste Fassung aus LEITBILD.md (Konto 2) |
