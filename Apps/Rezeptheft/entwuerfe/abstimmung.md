# Design-Abstimmung Rezeptheft: Claude ⇄ Zweitprüfer ⇄ Astra

Verfahren: `koordination/SOLL.md` Nachtrag 17:45 und 18:15 (cznay1). Entwürfe `v2/` (Seite `v2/auswahl.html`, Frage `v2/entwuerfe.json`, Punkte `v2/bewertung.md`).
Variantennummern unten = unsere Nummern (1 = Marktführer-Nachzeichnung, nie Platz 1; Buchstaben auf der Seite: 1 = A, 2 = B, … 5 = E).
Astra sah die Varianten 2–5 blind unter eigenen Buchstaben (Zuordnung `v2/astra-schluessel.json`).

## Runde 1 (14.12.2026)

Grundlage: die **erste** Fassung v2 (vor der Nachbesserung nach dem Zweitprüfer). Summen = gewichteter Schnitt (A25 B20 C15 D10 E20 F10), 1–5.

| Bildschirm | Claude Platz 1 (Summe) | Zweitprüfer Platz 1 (Summe) | Astra Platz 1 (Summe) | Astra: unsere 2 / 3 / 4 / 5 | einig? |
|---|---|---|---|---|---|
| Start | 2 (4,80) | 2 (4,15) | 2 (3,90) | 3,90 / 3,90 / 3,15 / 3,00 | ja |
| Speichern | 2 (4,80) | 2 (4,40) | 2 (4,25) | 4,25 / 3,65 / 3,40 / 3,30 | ja |
| Prüfen | 2 (4,80) | 4 (4,45), knapp vor 2 (4,40) | 2 (4,35) | 4,35 / 3,85 / 4,00 / 3,50 | ja (Claude + Astra; Zweitprüfer-Vorschlag eingebaut) |
| Rezept | 2 (4,80) | 2 (4,25) | 2 (4,25) | 4,25 / 2,95 / 3,65 / 3,30 | ja |
| Kochmodus | 2 (4,80) | 2 (4,40) | **3** (4,30) | 4,45 gesperrt / 4,30 / 3,35 / 3,90 | **nein** |
| Plan | 2 (4,80) | 2 (4,25) | 2 (4,25) | 4,25 / 2,45 / 3,75 / 3,55 | ja |
| Einkauf | 2 (4,80) | 2 (4,40) | **5** (3,95) | 4,40 gesperrt / 3,65 / 3,45 / 3,95 | **nein** |
| Kochbücher | 2 (4,90) | 2 (4,25) | 2 (4,50) | 4,50 / 2,75 / 3,25 / 3,45 | ja |

**Einigung 6 von 8.** Grundstil: alle drei Prüfer Stil 1 „Bonschiene“. Astra empfahl Stil 5 (damals „Karteikasten“) als zweite Richtung; der Zweitprüfer
hat Karteikasten wegen des Schriftpaars von Satzbuch „Vereinsheft“ gesperrt, er ist durch „Emaille“ ersetzt.
Astra-Gesamturteil KI-Look: „deutlich näher an Agenturarbeit als an KI-Standard“, 7/10; Kritik: zu viele Versalien/Mono, zu perfekte Beispieldaten,
fehlende Ausnahmezustände.
Astra-Graustufenprobe: Start, Speichern, Prüfen, Rezept, Plan, Kochbücher „klar andere App“; **Kochmodus und Einkauf „eine Kopie“**.
Übergreifend: die schwarze Menüleiste mit fünf gleichen Feldern und mittigem Plus macht alle Seiten dem Marktführer ähnlich.

## Stellungnahme Claude zu den Abweichungen

- **Kochmodus:** Astra hat recht. Unsere 2 ersetzt nur Balken durch Nummern und Pfeile durch beschriftete Knöpfe; die Leserichtung bleibt die des
  Marktführers. Astras Wahl 3 (große Tippflächen) ist für nasse Hände besser, ihr fehlten aber Ausgang, starke Mengen und eine Vorschau. → Neue 2 =
  Zusammenführung aus 3 und Astras Punkten (Ausgang mit Rezeptnamen, Schrittzahl groß und gemerkt, Menge als zweite große Ebene, Timer „18 Min“ antippbar,
  Weiter breit mit „Danach“). Die alte 2 bleibt als Variante 4 „Nummernfelder-Bon“ (für Platz 1 gesperrt), die schwächste alte 4 (Abhakliste) entfällt.
- **Einkauf:** Astras Kopie-Urteil galt der alten 2 mit Umschalter „Gang / Rezept“; die war nach dem Zweitprüfer schon umgebaut (kein Umschalter, Bon-Kopf mit
  Summe). Astras Wahl 5 („Im Laden“) ist im Laden stark, aber ohne Überblick – Astra selbst nennt „erheblichen Änderungsbedarf“ und empfiehlt, die
  zusammengezählte Liste zum eigenständigen Einstieg zu machen. → 2 bleibt Platz 1 und bekommt 5 als **optionalen Fokus** („Im Laden ›“ im Bon-Kopf),
  dazu aufklappbare Herkunft, Abschnitt „Ohne feste Menge“, Rückgängig.
- **Menüleiste:** Einverstanden. Neu als „Bon-Reiter“: hell auf Edelstahl unter einer Schiene, vier ungleich breite Reiter, aktiver Reiter als weißer Bon,
  rechts ein breiter Bon-Knopf „+ Rezept“. Gleiche Ziele, keine fünf gleichen Felder, kein mittiges Plus, nicht schwarz.

## Geändert für Runde 2

| Bildschirm | Änderung |
|---|---|
| alle Platz 1 (+ Einkauf 5) | Menüleiste „Bon-Reiter“ (Kochmodus ohne Menüleiste) |
| Start | Suche + Zahnrad statt Personensymbol, Importzähler entfernt, Einkaufsbon mit 2 Posten |
| Speichern | „Rezept einlesen“, „Zählt als 1 Import, nur wenn das Einlesen klappt“, „Noch 3 kostenlose Importe bis Sonntag“, Plus erklärt |
| Prüfen | „1 Angabe prüfen“, Knöpfe „So übernehmen / Menge ergänzen / Original ansehen“, Schritte aufklappbar |
| Kochmodus | neue 2 (siehe oben); alte 2 → 4 |
| Plan | „14.–20. Dezember“ + „KW 51“, Mahlzeiten untereinander, „Einkaufsliste aktualisieren · nur Neues kommt dazu“ |
| Einkauf | „Im Laden ›“, Herkunft aufklappbar, „Ohne feste Menge“, Rückgängig |
| Kochbücher | „zuletzt benutzt“ nur beim zuletzt benutzten Buch, Namen dürfen umbrechen |

Bewerter 1 nach Runde 2: Start 4,80 · Speichern 4,80 · Prüfen 4,60 · Rezept 4,80 · Kochmodus 4,80 · Plan 4,60 · Einkauf 4,80 · Kochbücher 4,90.
Bilder für Astra Runde 2: Tafeln je Bildschirm (Marktführer grau links, neuer Platz 1 farbig rechts), Kochmodus neu 2 gegen alt 3, Einkauf neu 2 gegen alt 5,
Graustufen-Tafel aller acht Platz-1 neben dem Marktführer.

## Runde 2

_offen (Antwort Astra)_

## Runde 3

_offen_

## Runde 3 – gemeinsame Blindwahl über alle Entwürfe (SOLL.md 18:35 Nr. 2), 14.12. ca. 22:40 Wien
Je Bildschirm drei Entwürfe X/Y/Z (unser Platz 1 aus Runde 2, Astra-Entwurf a und b, Grundstil „Passzettel“), Schlüssel `r3-schluessel.json`.
Einschränkung: Die Grundstile unterscheiden sich sichtbar, die Urheberschaft ist daher erahnbar.
- Claude-Prüfer (unabhängig, ohne Vorwissen, `r3-claude-blind.md`): unser Entwurf gewinnt 6/8 (Start, Rezept, Kochmodus, Plan, Einkauf, Kochbücher);
  Astra gewinnt Speichern (Astra 2-a „Der erkannte Link“) und Prüfen (Astra 3-b „Die offene Frage“). Grundstil: Bonschiene. Aussehen nicht mischen,
  Inhalte übernehmen: eine große Frage mit „Weiter ohne Größenangabe“ + Original zitieren; „Zählt nur, wenn das Einlesen klappt“, „Kein Konto nötig“;
  im Laden ein Gang pro Seite mit großen Haken; Mengen im Schritttext; Schrittleiste im Kochmodus. Zu beheben: Dichte/Größe für den Supermarkt,
  Großbuchstaben-Etiketten in 8 Sprachen, Rot zugleich Handlung und Warnung.
- Astra: ausstehend (`frage-design-rezepte-3`).
- Astra (`frage-design-rezepte-3`): Platz 1 Start astra-a, Speichern astra-b, Prüfen astra-a, Rezept astra-a, Kochmodus claude, Plan claude, Einkauf astra-a,
  Kochbücher claude (Zuordnung über `r3-schluessel.json`). Einig mit Claude-Prüfer: Kochmodus, Plan, Kochbücher (3/8). Übernahmen siehe Astra Abschnitt 2.

## Neuer Projektstandard (DESIGN_STANDARD.md, Inhaber 14.12. 23:25, Vorrang)
Grundstil „Bonschiene“ (Rot, Papier/Bons, Zackenkante, Mono-Großbuchstaben, dunkle Bänder) widerspricht dem Standard (hell, leicht, wie Cal AI). Neu: Entwürfe v3
(`entwuerfe/v3/`, 3 helle Grundstile, Platz 1 je Bildschirm aus Runde 1–3 abgeleitet, Übernahmen Astra) + Astra entwirft nach Standard (`frage-design-rezepte-entwurf-2`);
danach Blindtest nach DESIGN_STANDARD §4 (Claude-Prüfer + Astra), bis 3 Runden, Platz 1 ohne Rückfrage einbauen. Aufbau-Entscheidungen aus Runde 1–3 bleiben gültig.

## v3 (Projektstandard) – Runde 1 und 2, 15.12.
- Runde 1: Claude-Prüfer bestanden (knapp), Astra (`frage-design-rezepte-4`): (b) „KI“ → nicht bestanden (keine Genusswirkung, Karten-Baukasten, Platzhalter, schwerer Kochmodus).
- Runde 2 (Speise-Zeichnungen, weniger Karten, Kochmodus hell): Claude-Prüfer (`v3/blindtest-r2-claude.md`) bestanden, keine hohen Einwände;
  Blindwahl gegen Astras eigenen Entwurf (`astra-v3/`, Schlüssel `v3/blind-schluessel.json`): unser Entwurf 6/8 (Start, Speichern, Rezept, Kochmodus, Plan, Kochbücher),
  Astra Prüfen und Einkauf → Übernahmen: Verzweigung der Herkunft im Einkauf, Rückfrage-Knöpfe, „Bildschirm bleibt an“.
- Astra Runde 2 (`frage-design-rezepte-5`) und Symbol (`frage-logo-rezepte-1`): **nachholen** – OpenAI-Guthaben leer (insufficient_quota, 15.12. ca. 02:50 UTC), gemeldet.
  Bis dahin gilt Runde 2 + Übernahmen als **vorläufiger** Platz 1 (SOLL.md 23:40 Nr. 4) und wird eingebaut.

## Astra Runde 5 (Blindtest §4 Runde 2, 23.12., `docs/qualitaet/gegenlesen/frage-design-rezepte-5.md` auf cznay1, ca. 0,43 $)
- §4: **JA / MENSCHLICH / NEIN → bestanden.** Hohe Einwände: 0 → **Einigung**. Keine dritte Stilrunde.
- Blindwahl: eingebaute Platz-1-Tafel gewinnt 7 von 8 Bildschirmen (Ø 89,8/100, Runde 1: 80,6). Abweichung nur Einkauf: kompakteres Zeilenmuster
  der Gegenvariante (Menge+Artikel als Einheit, Herkunft „3 Zitronen: 2 Pasta, 1 Ofenfeta“ nur bei Bedarf aufklappen), Mengenlogik bleibt.
- Mittlere Punkte für die nächste Feinrunde (kein Hindernis): Risotto-Zeichnung genauer (M1), neutrales Ersatzbild für importierte Rezepte ohne Motiv (M2),
  Einkaufszeilen ruhiger + Beispieldaten vollständig (M3/M4), „Unbekannt – 1 Dose beibehalten“ als eigene Zeile (M5), Kontrast/Trefferflächen (M6),
  Akzent gegen Stilregister prüfen (M7). Kleinere Texte: „Rezept speichern“ einheitlich, „3 neue Zutaten prüfen“ statt „Ansehen“, Bildstapel Backen/Weihnachtsbäckerei unterscheiden.
- Annahme (Konto 1): Grundrichtung freigegeben; die Punkte oben werden in der Feinrunde nach der ersten Testversion umgesetzt (Prüfung nur auf dem Mac in der CI).
