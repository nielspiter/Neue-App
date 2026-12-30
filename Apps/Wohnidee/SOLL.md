# Soll-Konzept: Wohnidee (Arbeitsname) – Einrichten mit KI

Stand: 14.12.2026 · Messlatte-Fassung: 3.2 · Code-Stand: noch kein Code · Punktzahl: keine (vor dem Bau) ·
Vermerk: Vorsprung ungeprüft. Leitbild: `Apps/Wohnidee/LEITBILD.md` (Home AI, Abgleich AI Decor, DecAI).

## Spitzenplan (30.12.2026)

**Hauptsache:** Aus dem Foto des eigenen Zimmers werden Schritte mit Preis, die man abhaken kann.
**Gewolltes Gefühl:** Übersicht: Man weiß, was als Nächstes kommt und was vom Budget übrig ist.
**Signaturmoment:** Beim Abhaken füllt sich das Feld des Schritts in der Budgetstrecke blau, dazu ein kurzer Erfolgs-Tick.

| Hauptseite | Zweck | Hauptaktion | Danach |
|---|---|---|---|
| Start | ein Raum, nächster Schritt | Erledigt | nächster Schritt |
| Räume | alle Räume | Neues Foto | Raum öffnen |
| Fahrplan | Schritte und Einkauf | abhaken | Raum öffnen |
| Profil | Abo, Sprache, Daten | keine | Unterseite |
| Raum | Foto, Schritte, Nachher | Schritt abhaken | Nachher-Foto |

### Verstöße und Abhilfe
- ✓ R1 (A): Schritt löschen fragte nach und war dann weg. Jetzt „Rückgängig“, gleicher Platz, gleiche Haken (R2).
- ✓ R1 (A): „Nachher-Foto entfernen“ löschte sofort ohne Weg zurück. Jetzt „Rückgängig“.
- ✓ R1 (A): Möbel im Grundriss entfernen ging nur mit „alles verwerfen“ zurück. Jetzt „Rückgängig“.
- ✓ K6 (A): Wunsch vor der Kamera ging beim Schließen still verloren. Jetzt Rückfrage, wenn getippt wurde.
- ✓ K6 (A): Notiz am Schritt ging verloren, wenn die App im Hintergrund beendet wurde.
- ✓ R3 (A): Ließ sich ein Foto aus der Mediathek nicht laden, geschah nichts. Jetzt Meldung.
- ✓ Kalender: Abbuchungstag auf der Bezahlseite ist immer gregorianisch.
- ✓ B7: Abhaken hat eine Haptik.
- Offen: Wer die Auswertung vor dem Ergebnis schließt, muss den Wunsch neu tippen (K6, nur im Kern-Ablauf lösbar oder durch Merken in der App).
- Sonst keine verletzte A-Regel im Quelltext gefunden. Kontrast, VoiceOver und größte Schrift sind nur am Gerät belegbar.

### Mögliche Probleme, Vorbeugung, Prüfung
- KI-Ausfall oder kein Netz: Fehlerseite mit „Noch einmal“, Fotos bleiben (Flugmodus während der Auswertung).
- Speicher voll: Meldung statt stillem Verlust (Test vorhanden).
- Schutz: Sicherheitshinweise am Schritt und Mieterhinweis unverändert.
- Apple-Prüfung: Beispielbilder sind beschriftet; Preise kommen von Apple.
- Daten: „Rückgängig“ gilt bis zum nächsten Löschen und nur, solange die App läuft.

### Am Gerät prüfen
Rückgängig nach Löschen aus Start, Fahrplan, Raum; VoiceOver darauf; größte Schrift; Region Saudi-Arabien auf der Bezahlseite.

### Nur Niels
Nichts Neues.

## 1. Anspruch

Wer sein Zimmer schöner machen will, fotografiert es und bekommt in Sekunden Vorschläge **für genau diesen Raum**:
Fenster, Türen und Grundriss bleiben, wie sie sind. Besser als das Leitbild, weil (a) der Raum wiedererkennbar bleibt,
(b) jeder Vorschlag sagt, was man dafür tun oder kaufen muss und was es ungefähr kostet, (c) die Bezahlseite ehrlich ist
(kein Wochenabo, erstes Ergebnis gratis). Stärkste Alternative: Home AI (Bilder in Sekunden, aber Raum oft nicht
wiederzuerkennen, Wochenabo bis 14,99 $) und kostenlos ChatGPT/Gemini mit einem Foto.

## 2. Bedarfsblatt

Wer zahlt: Mieter und Eigentümer vor Umzug, Renovierung, Neukauf von Möbeln. Moment: „Ich will etwas ändern, weiß
aber nicht was.“ Häufigkeit: in Schüben (Umzug, Frühjahr, neues Zimmer), darum Jahresabo + Monatsabo, kein Wochenabo.
Belegstärke: mittel (Markt US ca. 31,7 Mio. $, DE 22.254 Bewertungen der Top-3, Rangliste „wohn“).
Zurückstellen, wenn: Bild-Umgestaltung nicht machbar und Text-Vorschläge im Test nicht überzeugen.

## 3. Vorlagen-Blatt (Messlatte Nr. 34): übernommen, weggelassen, eigene Zusätze

| Leitbild-Funktion | Wohnidee | Stand |
|---|---|---|
| F1 Zimmer aus einem Foto neu gestalten | **übernommen**: Foto → Raumtyp (erkannt, änderbar) → Stil → Ergebnis. Stufe 1: Plan in Worten + Farbpalette + Änderungsliste; Stufe 2: Bild der Umgestaltung (braucht Bild-KI im Proxy, siehe Abschnitt 10) | offen |
| F2 Stil-Auswahl | **übernommen**, 16 eigene Stile mit eigenen Namen und eigenen Musterbildern (gezeichnet, keine Fotos des Leitbilds) | offen |
| F3 Raumtypen | **übernommen**: Wohnzimmer, Schlafzimmer, Küche, Bad, Arbeitszimmer, Kinderzimmer, Esszimmer, Flur, Balkon | offen |
| F4 Außen/Fassade | **übernommen** als Werkzeug „Haus außen“ (Farbe, Fenster, Tür, Dach) | offen |
| F5 Garten | **übernommen** als Werkzeug „Garten & Balkon“ | offen |
| F6 Möbel/Deko ersetzen | **übernommen** als „Ein Teil ändern“: Gegenstand antippen/benennen → Vorschlag | offen (Stufe 2 für Bild) |
| F7 Wand/Boden/Farbe | **übernommen** als „Farbe & Boden“: Wandfarbe als Farbton mit Namen, passende Bodenarten | offen |
| F8 Galerie/Verlauf | **übernommen** („Meine Räume“), nur auf dem iPhone | offen |
| F9 Vorher/Nachher | **übernommen** (Schieber), sobald Stufe 2 Bilder liefert; in Stufe 1 Foto + Farbtafel | offen |
| F10 Bezahlschranke vor dem ersten Ergebnis | **weggelassen**: erstes Ergebnis gratis (Messlatte A1) | – |
| Wochenabo, schwer kündbar | **weggelassen**: Jahr + Monat, Kündigen-Hinweis auf der Bezahlseite | – |
| Raum nicht wiederzuerkennen | **vermieden**: Rezept muss Fenster, Türen, Heizkörper, Dachschrägen erhalten und nennen | – |
| **Zusatz Z1** Umsetzungsliste | je Vorschlag: was ändern, selbst machbar ja/nein, grober Preis (€ von–bis), Reihenfolge | offen |
| **Zusatz Z2** Fahrplan | „Vom Foto zum fertigen Raum“: Schritte abhaken (Streichen, Möbel, Licht, Deko), Nachher-Foto | offen |
| **Zusatz Z3** Budget-Regler | Vorschläge für 100 € / 500 € / 2.000 € / frei | offen |

## 4. Hauptaufgabe mit Tippern bis zum Ziel (Messlatte Nr. 33)

„Zimmer umgestalten“: Mittelknopf (1) → Foto aufnehmen (2) → Stil antippen (3) → „Vorschlag machen“ (4) → Ergebnis.
Raumtyp wird erkannt (kein Tipp nötig). Ziel: 4 Tipps (Leitbild geschätzt 5–6). Übergabe: Teilen als Bild + Liste, Speichern in „Meine Räume“.

## 5. Freigabetest

- Erkennbar: Raumtyp, Fenster/Türen, Lichtverhältnis, Hauptmöbel, Farben, ungefähre Größe (klein/mittel/groß).
- Schluss: Stil- und Farbvorschläge, Möbelarten, Reihenfolge. Nie: Statik, Elektrik, Wände entfernen, Mietrecht
  (Hinweis: „Vor dem Streichen in Mietwohnungen Mietvertrag prüfen“ als allgemeiner Satz).
- Sperrfehler: Vorschlag verlangt Umbau, der im Foto nicht möglich ist (Fenster versetzen) ohne Kennzeichnung.
- „Nicht beurteilbar“: kein Raum im Bild, zu dunkel, nur ein Gegenstand.

## 6. Pflicht

| Nr. | Punkt | Woran ein Test es erkennt |
|---|---|---|
| P1 | Foto → Ergebnis in ≤ 4 Tipps | Zählung im Testlauf |
| P2 | Stile mit Musterbild, Raumtyp änderbar | Bildschirm Stil |
| P3 | Meine Räume mit allen Ergebnissen, Teilen | Bildschirm Liste |
| P4 | 8 Sprachen + Sprachauswahl im Profil (Inhaber 14.12., SOLL.md 04:30/04:40) | Profil → Sprache, check_strings |
| P5 | Ehrliche Bezahlseite: erstes Ergebnis gratis, Jahr + Monat | Bildschirm Bezahlseite |

## 7. Vorsprung

| Nr. | Punkt | Woran ein Test es erkennt |
|---|---|---|
| V1 | Raum bleibt erhalten (Fenster/Türen werden im Ergebnis genannt) | 10 Testfotos, Fenster in 10/10 genannt |
| V2 | Umsetzungsliste mit Preis von–bis und „selbst machbar“ | jedes Ergebnis hat ≥ 4 Schritte mit Preis |
| V3 | Budget-Regler verändert die Vorschläge sichtbar | gleiche Fotos, 100 € vs. 2.000 € |
| V4 | Fahrplan bis zum Nachher-Foto | Fahrplan-Bildschirm |

## 8. Vermeiden

| Nr. | Fehler | Woran erkennbar |
|---|---|---|
| X1 | Bezahlseite vor dem ersten Ergebnis | Erststart-Test |
| X2 | Wochenabo, versteckte Kündigung | Bezahlseite |
| X3 | Fremde Markennamen/Bilder des Leitbilds | Durchsicht Texte und Bilder |
| X4 | Konkrete Kauf-Links mit Provision ohne Kennzeichnung | keine Links in Fassung 1 |

## 8a. Datenblatt

| Was verlässt das iPhone | Wann | An wen |
|---|---|---|
| Raumfoto (bis 4 Fotos, auch Vorbild-Bild), Vorhaben, Raumart, Stil, Budget, Miete, Gegenstand, Wunsch, Korrekturen | beim Anfordern eines Vorschlags | Proxy (Cloudflare) → KI-Anbieter; wir speichern nichts, der KI-Anbieter kann Anfragen kurz vorhalten |
| Sprache, Land | ebenso | wie oben |
| zufällige Gerätekennung | ebenso | nur Proxy, begrenzt Anfragen pro Minute |

Alles andere (Räume, Ergebnisse, Fahrplan, Fotos) bleibt auf dem iPhone und in dessen iCloud-Sicherung, falls der Nutzer eine hat.

## 9. Aufbau-Variante (docs/VARIANTEN.md)

Vorschlag siehe `APP.md` („Aufbau“); Abstand zu jeder vergebenen Zeile mindestens 7 von 15 (geprüft per Skript 14.12.).

## 10. Stufen

1. **Fassung 1 (Testversion):** Text-Ergebnis (Stilbeschreibung, Farbpalette mit Farbtönen, Änderungsliste mit Preis,
   Fahrplan), Werkzeuge Innen, Außen, Garten, Farbe & Boden, Ein Teil ändern; 8 Sprachen.
2. **Fassung 2: Bild der Umgestaltung** (Kern des Leitbilds). Braucht im Proxy einen Bild-Ausgang (z. B. Gemini-Bildmodell
   über den vorhandenen Google-Anbieter). Das ist eine Änderung an `proxy/src/index.ts` (gemeinsamer Teil) → zentrale
   Aufgabe, nicht in diesem App-Zweig; dazu laufende Kosten je Bild → Frage an den Inhaber (Geld) auf der Projektseite.
3. Webversion/Apple-ID/iCloud: nur, wenn das Leitbild sie bekommt (derzeit nicht, LEITBILD.md Abschnitt 7).

## 11. Verlauf der Runden

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
|---|---|---|---|---|
| 0 | 14.12.2026 | Soll | – | Leitbild und Soll angelegt |

- Runde 24.12.2026: Farbe testen, Möbel stellen, Einkauf und Ausgaben, eigene Schritte, Räume ohne Vorschlag, Raumart, Wunsch, Korrektur, anderer Stil, Vorhang (Start und Ergebnis), neue Leiste, eigene Schrift, 16 gezeichnete Stil-Räume. Noch nicht gebaut.

## Kein KI-Look (SOLL.md Nachtrag 18:15 B, feste Anforderung)
- Grundstil „Grundriss“ (Fassung 4, `entwuerfe/v4/`): Pauspapier-Grau, Tusche-Schwarz, ein Fineliner-Ultramarin; Schibsted Grotesk + IBM Plex Mono; 0 px Ecken, Haarlinien, Maßketten.
- Verbotene Muster vermeiden: keine runden Schattenkarten, keine 2×2-Kacheln, keine Symbole im Farbkreis, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas/Emoji/KI-Funkeln, keine zentrierten Leer-Zustände.
- Eigene Elemente: Raumfoto mit nummerierten Stellen = Schrittliste; Maßkette für Fortschritt und Budget; Materialtafeln statt Stilbilder; Farbkarte mit Namen; Raumbuch; Bauzeitenplan; Datenblatt „Was Ihr Foto verlässt“.
- Je Bildschirm ein eigenes Hauptelement (gegen „gleiche Schablone“); Etiketten mind. 12 pt.
- Prüfung: blinder Zweitbewerter 14.12. „eher Agentur“; Astra-Runde läuft (`entwuerfe/abstimmung.md`).

## Marke und Gestaltung (SOLL.md Nachtrag 19:50)
1. Internationaler Name für alle Länder (≤ 12 Zeichen, sprechbar in DE/EN/FR/ES/IT/PT/NL/PL, Marke EU/USA frei, App-Store-Name frei); Untertitel je Sprache übersetzt. „Wohnidee“ fällt durch → Name-Abstimmung Claude + Astra (`marke/namen.md`).
2. 8 Sprachen und Sprachumschalter im Profil (vorhanden).
3. Reihenfolge: Name → Markenidee → Logo → Grundstile → Bildschirme; der Grundstil „Grundriss“ wird nach der Namenswahl gegen Name und Markenidee geprüft (Zusatzkriterium „passt zu Name und Markenidee“).
4. Jede Stufe: Claude und Astra unabhängig, blind gemeinsam bewertet, bis 3 Runden, dann übernommen; alle Vorschläge bleiben in `marke/`.
