# Abstimmung Claude + Astra · Runde 2 (15.12.2026 02:50 Wien)

Grundlagen: Astra `docs/qualitaet/gegenlesen/frage-design-flugtracker-2.md` und `frage-name-flugtracker-1.md` (cznay1), Claude `bewertung.md`,
`marke/namen.md`; Regeln SOLL.md 22:55/23:00 und `koordination/DESIGN_STANDARD.md` (Sperre: „KI-/Claude-Look = ja“ kann nicht Platz 1 werden).
Runde 1 (Bordkarte) wurde von der Inhaber-Regel 23:00 überholt; das Astra-Urteil `frage-design-flugtracker-1.md` ist damit erledigt.

## Grundstil
| Stil | Claude | Astra | leicht & modern (Astra) | KI-/Claude-Look (Astra) | gemeinsam |
|---|---|---|---|---|---|
| **Taktlinie** (Astra) | 88 | 89 | ja | nein | **Platz 1** |
| Sichtweite (Astra) | 80 | 84 | ja | nein | 2 (Grün als Hauptakzent nach Standard nur Akzent → schwächer) |
| Höhenluft (Claude) | 89 | 79 | ja | **ja → gesperrt** | 3 |
| Lagune / Luftraum / Startlicht | 77–82 | 71–77 | ja | ja | – |

Claude stimmt Astra zu: Höhenluft ist sauber, aber generisch (blaue Pille, graue Kleinbeschriftung, Statuskürzel „O K“). Taktlinie hat ein eigenes
Markenzeichen aus dem Nutzerproblem „Zeit“ (Zweistrich-Doppelpunkt, maßstäbliche Umsteige-Achse). Einigung in Runde 1 der Abstimmung → übernommen.
Anpassung: Akzent Himbeere #C8175F statt #AC1357 (nach DESIGN_STANDARD keine Weinrot-Nähe als Hauptakzent), Grund #F7F9FC, Onest/Outfit.

## Bildschirm-Verbesserungen von Astra (übernommen)
1. Start: Umstieg als Zeitachse Ankunft → am Gate → Gateschluss mit Puffer (Annahmen sichtbar) – eingebaut (`ConnectionStrip`).
2. Status in der Liste als Wort („Planmäßig“, „+25 min“) statt Kürzel „OK“ – eingebaut.
3. Detail: schmaler Abriss weg, eine Zeit groß + „wie geplant“ bzw. „geplant 12:55 · +15 min“, Infozeile Terminal · Gate · Sitz · Band – eingebaut.
4. Rechte: „Ursache noch offen“ direkt unter dem Betrag; Hinweis weniger pauschal; Frist als „Richtwert Deutschland“ – eingebaut (Texte DE/EN; übrige Sprachen beim Gegenlesen).
5. Logbuch: kein dunkler Balken – schon in Runde 2 ersetzt (feine Linie).
6. Bezahlseite: nur heute verfügbare Leistungen (kein „Live-Stand“) – App-Bezahlseite nennt nur Flüge, Erinnerungen, Export, Prüfer ✓.
7. Datumswahl größer (Heute/Morgen/Wochentag + Datum) – offen für die nächste Runde.

## Name
| Name | Claude | Astra | Prüfung 15.12. (Websuche) | gemeinsam |
|---|---|---|---|---|
| **Avinota** | 17 | 18 | keine Treffer als App/Marke; Ähnlichkeit „Avinor“ (norweg. Flughafenbetreiber) → Register prüfen | **Platz 1** |
| JetFolio | 16 | 18 | kein Treffer; Nähe „Folio“ (Reise-Wallet-App) | Ersatz |
| Paxly | 18 | – | **vergeben** (App Store: Angst-Tagebuch „Paxly“) | raus |
| Volmira / Boarda / Volaro | 15–17 | 17 / – / – | ungeprüft | Reserve |
Übernommen ohne Rückfrage (SOLL.md 19:40): **Avinota** (Anzeigename, Bundle `com.nielspiter.avinota`, Texte). Hürde: Marken-Registerprüfung EUIPO/USPTO vor Einreichung.
Symbol: Astras Idee „Fallblatt-A“, leicht umgesetzt (Outfit Light, feine Fuge, zwei Himbeer-Striche) – `marke/symbol-avinota.svg`.


## Blindprüfung des eingebauten Stands (15.12.2026 ~04:30 Wien, Claude-Unter-Agent, DESIGN_STANDARD 4)
Grundlage: Nachbildung der Swift-Bildschirme `entwuerfe/gebaut/*.png`. Ergebnis **62/100, nicht bestanden**: (a) teilweise, (b) gemischt,
(c) **ja – zu nah an Pulsbuch „Himbeere“ #C2255C** (auch Pakuno #C41E6E). Hauptpunkte: Himbeer-Pillen für „Planmäßig“, Schattenkarte,
Logbuch-Zahlenkasten, Ich-Seite wie Standard-Einstellungen, Entwickler-Satz in „Suche“.
Umgesetzt (Commit 6ee1cf51): Akzent **Dämmerungs-Orchidee #9C1A9A** (Farbton 301°, freier Bereich im Stilregister, 6,9:1 auf Weiß; dunkel #E58BE2),
Status nur bei Ausnahmen als Marke, sonst grüner Punkt + grauer Text; Bordkarte ohne Schatten; Logbuch: große leichte Kilometerzahl + Erdlinie mit Strichen je Flug;
Tageskarten leicht (Tönung statt Vollfläche); Ich mit App-Schrift, hellem Grund, normaler Überschrift; verständlicher Beispiel-Hinweis.
Offen (Kern, darf die App nicht ändern): Abo-Band im Ich-Reiter, Text „Auswertungen gehören zu Premium“ im Fragebogen → an die Steuerung gemeldet.
Nächster Schritt: zweite Blindprüfung (neuer Unter-Agent) + Astra `frage-design-flugtracker-3` mit denselben Bildern.

## Blindprüfung 2 (15.12.2026 ~05:00 Wien, neuer Claude-Unter-Agent)
Ergebnis **66/100** (a) teilweise, (b) gemischt, (c) teilweise: Orchidee nah an ManuLinea #A3229E und Fonotinta #8C1C9A (inzwischen im Stilregister).
Farbkreis-Auswertung aller gebauten Akzente: freie Lücken nur bei Gelbgrün (83–137°), Gelb (47–83°), Orange-Gelb (22–45°) und Fuchsia (302–328°, schmal).
Entscheidung (Annahme): Orchidee bleibt vorläufig nur für Bedienung; endgültiger Farbton wird mit Astra in `frage-design-flugtracker-3` entschieden (Teil 1 c).
Umgesetzt (Commit 6cc572f7): Warnfarbe Bernstein #B45309 für Verspätung/Geld, Ziffern ohne Striche, Stand überall Punkt + Wort, „Jetzt fordern“ auf Rechte,
Nummernfeld mit feiner Linie, Tageskarten ohne Rahmen, kräftigere Erdlinie, erkennbarer Jahr-Umschalter, Überschrift „Überblick“ im Ich-Reiter.
Abo-Block im Ich-Reiter (Kern): Funkel-Symbol, „ABO“ in Großbuchstaben, dunkle Vollfläche → an die Steuerung gemeldet.


## Blindprüfung 3 (15.12.2026 ~05:20 Wien, neuer Claude-Unter-Agent) – letzte Claude-Runde
Ergebnis **64/100, nicht bestanden**: (c) Orchidee praktisch gleich ManuLinea #A3229E / Fonotinta #8C1C9A; drei Akzente zu viel; schwere Knöpfe; Bordkarte doppelt.
Umgesetzt (Commit c3b9fdb9, Annahme ohne Rückfrage): **Rollfeld-Grün #2F7A14** (größte freie Lücke 83–137°, 5,4:1 auf Weiß; Idee: grüne Mittellinien-Befeuerung
der Rollwege = „freie Fahrt“), nur noch ein Akzent (Verspätung/Geld neutral mit Wort), Kapsel-Hauptknopf 50 pt, Zweitaktionen als Textverweis, Treffer in „Suche“
als Zeile, „Beispiel“ statt Großbuchstaben, App-Symbol grün. Nach drei Claude-Runden entscheidet Astra (`frage-design-flugtracker-3`) mit; bis dahin gilt dieser Stand.
