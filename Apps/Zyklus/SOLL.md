# Soll-Konzept: Zyklusbuch (Zyklus & Kinderwunsch, Projekt „zyklus“)

Stand 14.12.2026 · Grundlage `LEITBILD.md` (Leitbild Flo, DE-Abgleich Clue) · Verfahren `docs/LEITBILD_VERFAHREN.md` Schritt 3
(Funktionen und Menüführung wie Leitbild, eigenes Aussehen). Anzeigename vorläufig **Zyklusbuch** (tauschbar).

## Spitzenplan (30.12.2026)

**Hauptsache:** Calendula sagt ehrlich, wann die nächste Periode ungefähr kommt, und alles bleibt auf dem iPhone.
**Gewolltes Gefühl:** ruhig.
**Signaturmoment:** Am ersten Tag der Periode öffnet sich die Blüte, mit kurzem Erfolgs-Tick (schon gebaut, bleibt).

| Seite | Zweck | Haupthandlung | Danach |
|---|---|---|---|
| Heute | in wie vielen Tagen | Eintragen oder „Periode hat heute begonnen“ | Antwort auf den Eintrag |
| Eintragen | den Tag festhalten | Speichern | zurück, ein Satz aus eigenen Daten |
| Kalender | Tage sehen und ändern | Eintragen, „Periodentage ändern“ | gewählter Tag |
| Verlauf | wie lang die Zyklen sind | Bericht teilen | Muster, Tabelle |
| Ich | Einstellungen und Daten | keine | Unterseiten |

**Verletzte A-Regeln und echte Fehler (alle behoben ✓, noch nicht am Gerät gesehen):**
- ✓ Datenverlust: War „Periodentage ändern“ offen und wurde währenddessen auf „Heute“ eingetragen, löschte „Speichern“ den neuen Tag.
- ✓ Falsche Anzeige: Mit anderem Kalender im iPhone standen fremde Monate über dem Raster; Geburtsjahr und Tageswahl auch.
- ✓ D5 (Farbe nie allein): Periode und fruchtbare Tage waren in Graustufen gleich. Fruchtbar hat jetzt einen gestrichelten Rand.
- ✓ R1: „Rückgängig“ nach „Periode beendet“ war nach einem Neustart weg; bleibt jetzt den ganzen Tag.
- ✓ K7/R3: Ließ sich die Datei zum Teilen nicht erstellen, passierte nichts. Jetzt steht dort ein Satz.
- Offen (K6): Ein halb ausgefülltes Eintragen-Blatt ist weg, wenn iOS die App im Hintergrund beendet.

**Mögliche Probleme und Prüfung:** Zeitzonenwechsel (Test vorhanden), voller Speicher (Test vorhanden, am Gerät selten),
Mitteilungen abgelehnt (Zeile in „Erinnerungen“), Apple 1.4.1 (Quellen unter „Ich“), Gesundheit: überall „geschätzt, nicht zur Verhütung“.

**Am Gerät prüfen:** gestrichelter Rand hell und dunkel und bei größter Schrift; Kalender bei Region Saudi-Arabien oder Thailand;
„Rückgängig“ nach Neustart; VoiceOver auf Heute und Kalender.

**Entscheiden muss Niels:** nichts Neues (die Frage zu den fruchtbaren Tagen aus Abschnitt 12 bleibt).

## 1. Anspruch
Periode, Symptome und Stimmung in wenigen Tipps eintragen, sehen, wann die nächste Periode und die fruchtbaren Tage
ungefähr kommen, und der Frauenärztin einen sauberen Bericht mitgeben – **ohne Konto, ohne Cloud, ohne Gemeinschaft:
alles bleibt auf dem iPhone.** Kein Medizinprodukt: keine Diagnose, **nicht zur Verhütung**.

## 2. Bedarfsblatt: Wer zahlt wofür
- Frauen und Mädchen ab 16 (Altersgrenze im Fragebogen), die ihre Periode verfolgen. Schmerz bei Flo und Co.: Datenschutz-
  Vergangenheit (2019 Daten an Facebook), Konto-Pflicht, Kaufaufforderungen, Abo-Ärger.
- Paare mit Kinderwunsch: fruchtbare Tage, LH-Tests, Basaltemperatur, Sex eintragen.
- Zahlt für: Auswertungen über Monate (Muster „Symptome je Phase“, Längen über 12 Zyklen), Kinderwunsch-Kurve (Temperatur,
  LH), Bericht-PDF über beliebige Zeiträume, eigene Erinnerungen über die Grund-Erinnerung hinaus.
  **Nicht** hinter dem Abo: eintragen, Kalender, Vorausschau, Grund-Erinnerung, Bericht der letzten 3 Zyklen.

## 3. Abgrenzung zur Geschwister-App „Schwangerschaft“ (Apple 4.3)
- Zyklusbuch: Zeit **vor** einer Schwangerschaft (Zyklus, Kinderwunsch). Endet mit „positiver Test“: Die App pausiert Vorausschau
  und Erinnerungen, bleibt neutral und rät zur ärztlichen Bestätigung (kein Glückwunsch, keine Werbung; kein Schwangerschafts-Modus hier).
- Schwangerschaft (anderer Chat): Wochen, Termine, Baby-Entwicklung, Mutterpass. Keine Zyklus-Vorausschau dort.
- Verschiedene Leitbilder (Flo / Nara), verschiedene Aufbau-Varianten, verschiedene Farbwelten. Abgestimmt über
  `koordination/entscheidungen/zyklus.md` und `…/schwangerschaft.md`.

## 4. Freigabetest
Eine Person ohne Erklärung trägt in höchstens 2 Tipps den Periodenbeginn ein, trägt 3 Symptome in höchstens 5 Tipps ein,
findet die Vorausschau der nächsten Periode und erstellt den Bericht – in unter 2 Minuten. Kein Satz der App behauptet eine
Krankheit oder sichere Verhütung.

## 5. Stärkste Konkurrenten
Flo (Leitbild), Clue (Berlin, Datenschutz, 9 €/Jahr), Natural Cycles (Medizinprodukt Verhütung, nur Abgrenzung),
Apple Health „Zyklusprotokoll“ (gratis, auf dem Gerät, aber kein Bericht, wenig Auswertung, keine Kinderwunsch-Hilfe).

## 6. Pflicht (Funktionen wie Leitbild, eigene Namen)
- **Menü (wie Leitbild: Startseite mit Kreis, Kalender, Inhalte, Profil):** Heute · Kalender · [+ Eintragen] · Verlauf · Ich.
  Leiste `.floating` (schwebende Pille, Eintragen rechts). Gemeinschaft und Partner entfallen (Daten bleiben auf dem Handy).
- **Heute:** Wochenleiste oben; großer Zyklus-Ring mit Hauptsatz („Periode Tag 2“ / „Periode in ca. 5 Tagen“ / „Fruchtbare Tage,
  geschätzt“); Knopf „Periode beginnt heute“ bzw. „Periode endet“; Kacheln: Symptome eintragen, Phase heute (eigener kurzer
  Text je Phase), Kinderwunsch-Kachel (nur im Ziel Kinderwunsch), nächste Erinnerung.
- **Eintragen (Blatt):** Tag wählbar (heute vorbelegt); Gruppen als Chips: Blutung (leicht/mittel/stark/Schmierblutung),
  Stimmung, Körper/Schmerzen, Ausfluss, Schlaf & Energie, Verdauung, Sex & Lust, Kinderwunsch (LH-Test, Schwangerschaftstest,
  Basaltemperatur), Pille genommen, Notiz. Ein Tipp je Chip, „Speichern“; Entwurf bleibt beim Wegwischen erhalten; Doppeltipp
  speichert nicht doppelt (Handbuch Schritt 4).
- **Kalender:** Monatsansicht mit eigener Legende (Periode, Vorausschau, fruchtbar geschätzt, Eisprung geschätzt, Einträge);
  „Periodentage bearbeiten“: Tage antippen, Speichern; vergangene Perioden nachtragen.
- **Verlauf:** Liste der Zyklen mit Länge, Periodenlänge, häufigste Symptome; Mittelwerte und Schwankung; Bericht teilen (PDF/CSV).
- **Ich:** Ziel (Zyklus / Kinderwunsch), übliche Längen, Erinnerungen (Periode in 2 Tagen, fruchtbare Tage, Pille täglich),
  Perioden aus Apple Health übernehmen (nur lesen, auf Tipp), Daten exportieren/löschen, Hinweise, Abo verwalten.
- **Vorausschau:** Mittel der letzten bis zu 6 Zyklen (ohne Ausreißer < 15 oder > 60 Tage), Eisprung ca. 14 Tage vor der nächsten
  Periode, fruchtbar 5 Tage davor bis 1 Tag danach. Schwanken die Zyklen um mehr als 7 Tage, zeigt die App eine Spanne statt
  eines Tages. Überall „geschätzt“; Satz „nicht zur Verhütung geeignet“ im Fragebogen, im Kalender und im Bericht.

## 7. Vorsprung
1. Nichts verlässt das iPhone, kein Konto, keine Gemeinschaft (Hauptkritik am Leitbild).
2. Bericht für die Frauenärztin (PDF/CSV), Grundform gratis.
3. Periode in 1 Tipp, Symptome in 1 + n + 1 Tipps (wie Leitbild) – ohne Kaufaufforderung vor dem ersten Eintrag.
4. Ehrliche Bezahlseite `.calm` mit Abbuchungstag und „was gratis bleibt“.

## 8. Vermeiden
Verhütungs- oder Diagnose-Aussagen („sicher“, „unfruchtbar“, „PCOS“); Abo-Druck; Inhalte Dritter; Farben und Kreis des
Leitbilds; Daten an Dritte; sexualisierte Bilder (Altersfreigabe).

## 9. Datenblatt
Perioden, Symptome, Notizen, Temperaturen nur auf dem iPhone (SwiftData). Kein Server, keine KI, kein Proxy-Rezept, kein Konto.
Bericht verlässt das Gerät nur, wenn die Nutzerin ihn selbst teilt. Apple Health: nur Periodentage lesen, nur auf Tipp und mit Erlaubnis; bleibt auf dem Gerät.

## 10. Preis (Preis-Regel, Handbuch Teil E) – vorläufig
Marktführer Flo: DE-Preis offen (Store gesperrt); Richtwerte 39,99 $/Jahr (Preisportal 2026), 40–50 $/Jahr (Mozilla),
Trustpilot DE nennt Abbuchungen über 39,99 €. Umfeld Clue Plus 9 €/Jahr. Gewählt: **Jahr 35,99 €** (10 % unter 39,99 €),
**Monat 6,99 €**, 7 Tage Test, kein Wochenabo. Nachprüfen, sobald die Video-Auswertung die Bezahlseite zeigt.

## 11. Aufbau-Variante (Abstand ≥ 7 von 15 zu jeder vergebenen Zeile in `docs/VARIANTEN.md` cznay1 und Pulsbuch)
classic · counter · tiles · mittig · planThenMain · calm · calm · none · cards · filled · capsule, solid · grouped · default, semibold
(Stand 19.12., Blindtest v10: Menüleiste `classic` ohne Mittelknopf statt `quiet`, das GainPlate glich; gültig: Sources/Recipe.swift).
Knappste: Menüwahl, Rasenrat, Hausakte (je 7). Geprüft mit Skript (Abstand je Zeile), Meldung zum Eintragen an die Steuerung.

## 12. Heikle Punkte (Frage an den Inhaber auf der Projektseite; bis zur Antwort gilt die Empfehlung)
- Fruchtbare Tage anzeigen: Empfehlung **ja**, immer „geschätzt“ und „nicht zur Verhütung“ (wie Flo und Clue). Hinter einem
  Schalter `FertileWindow.enabled`; vor der Veröffentlichung nur mit seinem Ja.

## 14. Kein KI-Look und eigenständiges Design (Inhaber 14.12.2026, SOLL.md Nachträge 15:40–18:15 auf cznay1)
- 5 eigene Grundstile mit Inspiration, eigenem Schriftpaar und eigener Formensprache; nicht Creme + Serife + Grün/Rost, keine weißen Rundkarten mit weichem Schatten,
  keine Verläufe, kein Glas, keine Emoji, keine Funkel-Symbole. Eintrag im Stilregister (cznay1), kein gleicher Startaufbau wie eine andere App.
- Je Bildschirm 5 Varianten: 1 × „So macht es der Marktführer (Flo)“ (nur Vergleich, nie gebaut), 4 eigene, 1 Empfehlung. Platz 1 nach Bewertung A25 B20 C15 D10 E20 F10
  (zwei Bewerter), nur bei ≥ 4 von 6 sichtbaren und ≥ 3 von 6 Aufbau-Punkten anders als Flo und Graustufen-Gegenprobe „klar andere App“.
- Mindestens 2 eigene Markenzeichen auf „Heute“; höchstens 1 KI-Standardmuster (begründet); Schrift-Rangordnung mit ≥ 3 Stufen; Diagramme passend zur Sache.
- Abstimmung mit Astra (bis 3 Runden), Ergebnis `entwuerfe/abstimmung.md`; Ergebnis gilt als vorab freigegeben, alle anderen Entwürfe bleiben erhalten.
- Umsetzung: alle Farben, Schriften, Ecken nur über zentrale Stil-Werte (`Palette`/Theme in `Recipe.swift`), damit ein Stilwechsel ohne Umbau geht.

## 15. Marke und Gestaltung (Inhaber 14.12.2026, SOLL.md Nachträge 19:40 und 19:50 auf cznay1)
- Internationaler Name: ein Name für alle Länder, nicht deutsch, kein Wortspiel nur einer Sprache, leicht in DE EN FR ES IT PT NL PL, nichts Unpassendes,
  Marke in EU/USA frei, App-Store-Name weltweit frei; Untertitel je Sprache übersetzt. Arbeitsname „Zyklusbuch“ fällt durch (deutsch) → neuer Name.
- Reihenfolge: Name → Markenidee (ein Satz) → App-Symbol → Grundstile aus derselben Idee → Bildschirm-Varianten. Name, Symbol und Design gehören sichtbar zusammen.
- Jede Stufe: Claude und Astra unabhängig, blinde gemeinsame Bewertung, bis 3 Runden, dann übernommen. Zusatzkriterium „passt zu Name und Markenidee“.
- 8 Sprachen + Sprachumschalter (Ich → Sprache) sind gebaut; App-Store-Texte und Bildschirmfotos je Sprache folgen.
- Ergebnis in Apps/Zyklus/marke/ (Name, Markenidee, Symbol-Dateien, abgeleitete Grundstile, verworfene Vorschläge).

## 13. Verlauf der Runden
- 14.12.2026: Entwurfsseite Platz 1–4 (https://claude.ai/artifact/M9YGakzTddWWj4ZoempDmc); gebaut wird mit Platz 1 bis zur Wahl des Inhabers.
  Menüleiste nach Kern-`floating`: Pille Heute · Kalender · Verlauf · Ich, Eintragen-Knopf rechts daneben (Entwurf Leiste-A2).
- 14.12.2026: Leitbild und Soll angelegt (Konto 1).
- 24.12.2026: Überarbeitung (gültig vor Abschnitt 6): Startseite mit der Blüte statt Ring/Bogen, eine Frage nach dem Fragebogen, Erinnerungen
  anfangs aus und neutral, keine fruchtbaren Tage mit Pille oder bei Verspätung, sichern und einlesen, Quellen unter „Ich“.
- 25.12.2026: Neues Bild der App: die Linie, die sich ab heute teilt, statt der Blüte (Begrüßung, Heute, Bezahlseite, Symbol). Vorhersage immer als Spanne, mindestens ±1 Tag, ohne zwei abgeschlossene Zyklen ±3. Dick = eingetragen, dünn = geschätzt. Eigene Bezahlseite `CyclePaywall`.
