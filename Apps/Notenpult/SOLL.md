# Soll-Konzept: Notenpult (Projekt „instrument“, Instrument lernen)

## Spitzenplan (30.12.2026)
**Hauptsache:** Das eigene Notenblatt wird zum Übeplan, und jeder saubere Durchgang hebt das Tempo um eine Stufe.
**Gefühl:** ruhig und zuversichtlich, wie ein guter Lehrer, der daneben sitzt.
**Signaturmoment (vorhanden, bleibt):** Nach „Sauber“ springt die Note auf der eigenen Tempotreppe eine Stufe höher, und der Ton dazu klingt eine Stufe höher.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
|---|---|---|---|
| Pult | was heute drankommt | „Takte 9–16 üben“ | Üben |
| Stücke | alle Stücke mit Stand | „Neues Stück“ | Foto oder ohne Foto |
| Üben | Noten, Tempo, Takt | „Start“, danach „Sauber“ oder „Nochmal“ | nächstes Tempo |
| Werkzeuge | Metronom, Stimmgerät | „Start“ | zurück zum Pult |
| Tagebuch | geübte Minuten, Notizen | „Neuer Eintrag“ | Eintrag ändern |

**Verstöße gegen A-Regeln und Abhilfe**
- K6 ✓ Ließ sich nichts mehr sichern (Speicher voll), merkte es niemand. Jetzt steht es über der Menüleiste, mit „Nochmal versuchen“.
- K6 ✓ Beendete iOS die App beim Üben im Hintergrund, fehlten Zeit und Notiz im Tagebuch. Jetzt stehen sie schon beim Verlassen da.
- K6 ✓ Schließen am Ergebnis verwarf ohne Rückfrage die einzige Gratis-Auswertung. Jetzt fragt die App einmal nach.
- K6 ✓ Neues Stück, Abschnitt und Eintrag gingen beim Schließen oder Wischen still verloren. Jetzt fragt das Kreuz, Wischen schließt nicht.
- K7 ✓ Getippte Taktzahl eines vorhandenen Stücks sprang zurück, sobald ein Abschnitt gesichert wurde.
- R1 ✓ Aufnahme und Tagebuch-Eintrag waren mit einem Tipp endgültig weg. Jetzt „Rückgängig“, ohne Zeitablauf.
- R1 bleibt: Stück löschen, Stück ersetzen und Seite entfernen fragen vorher, weil Fotos und Aufnahmen endgültig gelöscht werden.
- ✓ Zweimal schnell getippt legt weder Stück noch Eintrag doppelt an.
- ✓ Datum und Datumswähler zählen überall gregorianisch, auch mit Region Saudi-Arabien.
- ✓ Nach dem Sprachwechsel folgen Kamera und Zustimmung sofort, nicht erst nach dem Neustart.

**Mögliche Probleme und Vorbeugung**
- Zeilen nicht erkannt: Das ganze Foto steht da, dazu „Takte markieren“ (Tests `NotenlesenTests`, `FeinschliffTests`).
- KI liest Takte falsch: Der Vorschlag ist eine Vorschau mit „Ändern“; Unsicheres steht als Satz darüber.
- KI fällt aus: Fehlerseite mit „Nochmal versuchen“, der Versuch zählt nicht; ein Stück geht auch ganz ohne Foto.
- Anruf beim Üben: Metronom hält an, die Aufnahme wird gesichert (Tests `TakeRecorderTests`).
- Apple-Prüfung: Mikrofon und Ton im Hintergrund sind in `APPREVIEW.md` begründet.

**Am Gerät prüfen:** Rückgängig-Zeile in den Aufnahmen (SE, größte Schrift), Rückfrage auf iOS 26, Datumswähler mit Region Saudi-Arabien,
Klick und Bild über Bluetooth, App beim Üben aus dem App-Umschalter beenden und das Tagebuch ansehen.
**Offen (A):** K6: Wird die App beendet, während ein fertiger Vorschlag offen ist, ist er weg. D3, D4 und D18 sind nur im Quelltext geprüft, nicht am Gerät.
**Nur Niels:** Preise bestätigen, Name und Marke prüfen lassen, App-Eintrag bei Apple anlegen.

Stand 14.12.2026 (Fassung 1, Konto 2). Vorlage docs/SOLL_VORLAGE.md, Leitbild: LEITBILD.md (Simply Piano).

## 1. Eigener Nutzen (Apple 4.3) – die Nische

**Der Übe-Begleiter für die eigenen Noten.** Für alle, die schon ein Instrument spielen oder Unterricht haben (Musikschule, Lehrer, Chor,
Blaskapelle, Wiedereinsteiger) – egal welches Instrument. Simply Piano bringt fertige Kurse für ein Instrument; Notenpult arbeitet mit
dem Notenblatt, das auf dem Pult liegt:

1. **Notenblatt fotografieren** (bis zu 4 Seiten, Kern-Ablauf `ScanFlowView`): die KI liest Titel, Tonart, Taktart, Tempo-Angabe, Zahl der Takte,
   schwierige Stellen (Vorzeichenwechsel, schnelle Läufe, Lagenwechsel) und schlägt einen **Übeplan in Abschnitten** vor (Takte 1–8, 9–16 …).
2. **Abschnitt üben** mit eingebautem **Metronom mit Tempo-Leiter** (langsam beginnen, nach sauberem Durchgang +4 Schläge/Minute)
   und **Stimmgerät** (Mikrofon, alles auf dem Gerät).
3. **Übe-Tagebuch**: Minuten, Tempo erreicht je Abschnitt, Notiz vom Lehrer; Aufnahme eines Durchgangs zum Selbstvergleich (bleibt auf dem Gerät).
4. **Fahrplan bis zum Auftritt/zur Stunde**: Datum eingeben → wie viel pro Tag (Kern `RoadmapView`).

Nicht übernommen vom Leitbild: eigene Kurse/Liedbibliothek (Lizenz- und Inhaltskosten, Kapital „B“), Spielerkennung Note für Note (zu schwer
und ungenau laut Bewertungen). Übernommen (vertrauter Ablauf): Fragebogen beim Einstieg, tägliche kurze Übung, Serien, Sterne → bei uns
„sauber gespielt“-Häkchen je Abschnitt, Bezahlseite mit Probezeit.

## 2. Daten

Nur das Foto des Notenblatts geht zur Auswertung an den Proxy (Kernfunktion, im Datenblatt; Proxy speichert nichts). Tagebuch, Aufnahmen,
Stimmgerät, Metronom: nur auf dem Gerät. Kein Konto, keine Anmeldung; später Abgleich über iCloud des Nutzers (2. Schritt).

## 3. Menüleiste (Variante je docs/VARIANTEN.md: eigene, fünf Punkte)

Pult (Start: heutiges Stück + nächster Abschnitt) · Stücke (Liste der fotografierten Noten) · [Foto, Mitte] · Tagebuch · Profil.
Werkzeuge Metronom und Stimmgerät liegen als dauerhafte Leiste auf dem Pult (ein Tipp), nicht im Menü versteckt.

## 4. Bezahlseite (ehrlich)

Frei: 1 Stück, Metronom, Stimmgerät, Tagebuch. Plus: unbegrenzt Stücke, Fahrplan, Aufnahmen-Vergleich. Annahme: 4,99 €/Monat, 29,99 €/Jahr
(deutlich unter Simply Piano ca. 170 $/Jahr), 7 Tage Probezeit. Preise sind Annahme → Hürde „Preis festlegen“.

## 5. Kein KI-Look (Pflicht, SOLL.md Nachtrag 18:15 B)

Keine gleich runden Karten mit Schatten, keine 2×2-Kacheln, keine Symbole in farbigen Kreisen, keine Begrüßung „Guten Morgen“, kein
Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji, keine Funkel-/KI-Symbole. Stattdessen: Notenlinien und Taktstriche als
Raster, Abschnitte als Takt-Streifen, Tempo-Leiter als eigenes Diagramm (Stufen wie eine Tonleiter), Pult-Kante als Kopfelement, eigene
Symbole (Stimmgabel, Pendel, Fermate), Texte im Ton des Musikunterrichts („Takte 9–16 noch wackelig – heute bei 76“).

## 6. Markenzeichen auf dem Start (≥ 2)

1. **Takt-Streifen** des aktuellen Stücks: jeder Abschnitt ein Kästchen zwischen Taktstrichen, gefüllt = sauber, schraffiert = wackelig.
2. **Tempo-Leiter**: Treppe vom Start- zum Zieltempo, aktueller Stand markiert.

## 7. Sprachen

DE, EN, FR, ES, IT, PT, NL, PL, Sprachauswahl im Profil (Nachtrag 04:40). Musikbegriffe je Land prüfen (H/B, Do-Re-Mi in FR/ES/IT/PT).

## 8. Zweiter Schritt (später)

Abgleich über iCloud, Apple-Watch-Metronom (Vibration), MIDI-Eingang.

## 9. Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50)

1. Internationaler Name: „Notenpult“ ist deutsch und nur Arbeitsname. Claude (marke/namen-claude.md, Platz 1 „Ripeto“) und Astra (frage-name-instrument-1)
   schlagen unabhängig vor; gemeinsame Wahl bis 3 Runden, dann übernommen. Marken-/App-Store-/Domain-Prüfung vor Veröffentlichung (Hürde).
2. Mehrsprachig: 8 Sprachen und Sprachumschalter im Profil (vorhanden), Store-Texte und Bildschirmfotos je Sprache.
3. Reihenfolge: Name → Markenidee → Logo/App-Symbol → Grundstil (Stichplatte wird auf den Namen geprüft) → Bildschirme. Ergebnis in marke/.

## Marke und Gestaltung (Stand 14.12.2026)
- Name: **NotaVolta** (Einigung Claude + Astra, entwuerfe/abstimmung.md). Markenidee (Astra): „NotaVolta macht aus dem eigenen Notenblatt einen verlässlichen Weg
  durch das Stück – jede bewusst gespielte Wiederholung verändert etwas.“ Grundstil Stichplatte ist seit 23:05 abgelöst (zu schwer, Serifen-Titel, dicke Kante) – siehe Abschnitt 10.
- Logo: Notenlinien + Wiederholungszeichen + Zinnober-Tempo-Treppe (marke/logo-gemeinsam-1.svg), vorläufig bis Astra Runde 2.

## 10. Grundstil leicht und modern (SOLL.md Nachträge 22:55 und 23:00, Pflicht mit Sperrwirkung)
- Vorbild Cal AI (nicht kopieren): hell, luftig, viel Weißraum, reines Weiß oder kühles Hellgrau, moderne Grotesk, große leichte Zahlen (Tempo, Minuten),
  feine 1-px-Linien oder dezente Schatten, sanft gerundete Flächen, wenige Akzente.
- Verboten: dicke Kanten/Bänder (die alte „Pult-Kante“), Serifen-Titel (Bodoni), Papier/Stich/Stempel-Optik, Beige/Creme, klobige Knöpfe, Folien-Optik.
- Prüfung: Beige-Prüfung der Farbwerte automatisch (entwuerfe/rendere.js), Blindfrage an Claude-Unter-Agent und Astra „leicht und modern wie eine aktuelle
  Spitzen-App?“ und „KI-/Claude-Standarddesign?“. Durchgefallene Entwürfe können nicht Platz 1 werden.
- Umsetzung 14./15.12.2026: alte Entwürfe nach entwuerfe/alt/, neue Grundstile (Claude: Volta, Kammerton, Pianissimo; Astra: 3 eigene) und je Bildschirm
  neue Varianten in entwuerfe/v2/, Abstimmung bis 3 Runden, Platz 1 in NotenpultStyle.swift (`NotenpultStyle.current`).
