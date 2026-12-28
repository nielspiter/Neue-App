# Leitbild-Verfahren für alle Apps (Inhaber, 13.12.2026)

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Auftrag des Inhabers (13.12.2026, ~20:00 UTC, Chat „Apps · Koordination · Teil 1“, sinngemäß, Kernsätze wörtlich):
„Ich möchte, dass du das quasi im Hintergrund machst für alle Apps. Und dazu die gesamten Erfahrungen, die du jetzt gesammelt
hast, hier bei Wiederwert und bei GainPlate […] durch Erforschung, wie wirklich dann der Branchenführer aussieht, wie ist da die
Menüführung. Und ich möchte das eigentlich, dass du das so versuchst […] nachzubauen mit geringen Änderungen, was das Design
angeht. Und Funktionalität kannst du eigentlich so lassen im ersten Schritt und gar nichts verändern. Nur, dass du genauso wie du
eben zum Beispiel mir verschiedene Szenarien gezeigt hast, wie man das alles visualisieren kann, so möchte ich auch nach deiner
Auswahl Visualisierung haben und Umsetzung für die jeweiligen Apps.“ Beide Zugänge ohne Pause nutzen; Mac aus → über GitHub bauen;
der Inhaber richtet nichts ein.

## Ablauf je App (aus GainPlate und Wiederwert gelernt)

1. **Branchenführer bestimmen.** Aus `docs/branche/` (Marktberichte) und den App-Store-Ranglisten DE/US: die erfolgreichste App
   der Kategorie (Umsatz, Bewertungen, Downloads). Bei GainPlate war es Cal AI, bei Wiederwert die Marktplatz-Apps und Clasify.
2. **Leitbild erforschen, ohne zu kopieren.** Quellen: App-Store-Seite (Bildschirmfotos, Beschreibung, „Neu“-Texte), Hilfe-Seiten
   und Anleitungen des Anbieters, Bewertungen, Berichte, Foren; Videos über Gemini (YouTube-Link, siehe „Videos lesen“ unten) oder Abschriften. Festhalten: Menüleiste, Startseite, Kernabläufe
   Schritt für Schritt, Zahl der Tipps je Kernaufgabe, Bezahlseite. Ergebnis: `Apps/<App>/LEITBILD.md` (eigene Worte, Quellen mit Datum).
3. **Soll = Funktionen und Menüführung des Leitbilds in den Kernfunktionen, im ersten Schritt unverändert.** Eigenes Aussehen:
   eigene Farben, Formen, Schrift, Symbole, eigener Name und eigene Texte. Nie Bilder, Logos, Texte oder Namen des Leitbilds übernehmen
   (feste Regel des Inhabers, Apple-Regel 4.1 gegen Nachahmer). Die App behält ihren echten eigenen Nutzen (Apple 4.3) und ihre
   Aufbau-Variante (`docs/VARIANTEN.md`).
4. **Entwurfsseite wie bei GainPlate** (Design-Artifact): je Bildschirm (Startseite, Kernablauf, Menüleiste, Liste/Verlauf,
   Fortschritt/Ergebnis, Profil, Gesamtbild) zwei Sätze Entwürfe (eigener Satz und unabhängiger Satz eines zweiten Modells), daraus
   eine Rangliste Platz 1–4 mit je einem Satz Begründung. **Seit 14.12.2026 15:00 (Inhaber): zuerst „Grunddesign wählen“ (4–5 begründete, klar verschiedene Farbwelten, Klick färbt alle Bildschirme um), dann** **14:50: je Bildschirm 5 Varianten – 1× „So macht es der Marktführer“ (Nachzeichnung zum Vergleich) + 4 eigene, davon 1 „Empfehlung“ (koordination/SOLL.md Nachtrag 14:50). Vorher: Marke „Wie beim Marktführer“ für den Entwurf mit dessen Aufbau und unter den übrigen, deutlich anderen Entwürfen eine „Empfehlung“; gebaut wird bis zur Wahl mit der Empfehlung (koordination/SOLL.md Nachtrag 14:40).** Der Inhaber wählt je Bildschirm (wie am 13.12. bei GainPlate).
5. **Bauen** nach Wahl des Inhabers auf dem App-Zweig, offline geprüft (kernimport, Quelltext-Wächter, check_strings, Zähl-Annahmen).
6. **Ein Prüflauf + Testversion** (Regel 10.12.: ein Lauf je Testversion; Ja des Inhabers – sein Auftrag vom 13.12. gilt als Ja
   für den einen Lauf je fertiger Testversion). Bau bei GitHub (Repo öffentlich → kostenlos); der Mac ist für diese Apps nicht nötig.
7. **Rückmeldung des Inhabers** (Video vom iPhone oder Auswahl) → nächste Runde. Fertig ist ein Punkt erst, wenn er ihn auf dem
   iPhone gesehen und abgenommen hat.

## Reihenfolge und Verteilung

- Je Familie zuerst der Champion (`docs/PORTFOLIO.md`, „Familien und Champions“), Geschwister-Apps derselben Familie erst danach
  und deutlich unterschieden (sonst Gefahr Apple 4.3, zu ähnliche Apps). Rotstift bleibt ausgenommen (Rechtsfrage), Fahrtenbuch
  braucht die Steuerberater-Prüfung.
- Gleichzeitig höchstens zwei Apps je Zugang in Arbeit (Verbrauch, Reserve Konto 1 ca. 20 %). **Geändert 14.12.2026 (Inhaber: „die Arbeiten insgesamt intensivieren … beide Accounts ausnutzen“): bis zu fünf Leitbild-/Bau-Chats auf Konto 1 gleichzeitig, solange Konto 1 unter ca. 80 % Wochenverbrauch liegt; die 20-%-Reserve bleibt.** Videos: Chat „2 Apps · Videos · Gemini“ (bezahltes Google-Projekt, Inhaber hat am 14.12. ca. 70 nachgeladen); Aufträge in docs/leitbild/videos/auftraege.md.
- **Erweitert 14.12. ~03:35 Wien (Inhaber): bis zu 20 Apps, Liste in koordination/SOLL.md Nachtrag 03:35.** **Neu ab 13.12. ~20:10 UTC (Inhaber): die 10 erfolgversprechendsten Apps zuerst, auch ohne Foto-KI.** Grundlage ist die
  „Rangliste ohne Kapital“ (`koordination/projektordner/branchenreport/rangliste-ohne-kapital.json`, Stand 4.12., Plätze 1–10).
  Das ersetzt die Champion-Liste als Startreihenfolge. Wörtlich: „mit diesen erfolgversprechendsten Apps anfängst. Müssen auch
  nicht diese Foto-KI-Apps sein … mach mal so, dass du 10 Apps dort baust“.

  | Rang | App (Arbeitsname) | Stand / Zuteilung |
  |---|---|---|
  | 1 | Kartenwert (Sammelkarten & Münzen) | **Konto 2** ab 14.12. 01:50 (zuerst Wandklar fertig), Chat „1 App-Programmierung › Kartenwert“ |
  | 2 | Blutdruck- und Werte-Tagebuch (neu, nur Tagebuch, keine Diagnose) | **Konto 2** ab 14.12. (übernommen, Apps/Pulsbuch) |
  | 3 | GainPlate (Kalorien) | läuft (Bau Teil 2) |
  | 4 | Gesprächs-Mitschrift auf dem Gerät (neu) | **Konto 2** ab 14.12. (übernommen, Apps/Wortlaut) |
  | 5 | Trainings-Tagebuch (neu, Haltungscheck wird Baustein) | **Konto 2** (Warteschlange, sobald Zweig claude/training-leitbild übergeben ist) |
  | 6 | Jagd-Karte (neu, Apple-Karten, ohne Flurstücke) | **Konto 2** ab 14.12. |
  | 7 | ~~Getrennte Eltern~~ → **Bibel & Glaube** (Rang 12, neu; günstiger Versuch, YouVersion ist gratis) | Inhaber 13.12.: Nein zum Teilen über iCloud · **Konto 2** ab 14.12. |
  | 8 | Fangbuch (Angeln) | **Konto 2** ab 14.12. (übernommen) |
  | 9 | Angebote & E-Rechnung (Umbau Handfest) | **Konto 2** (Warteschlange) |
  | 10 | ~~Familie orten~~ → **Schlaf-Tagebuch und Wecker** (Rang 13, neu; ohne Meditations-Inhalte) | Inhaber 13.12.: Nein zum Teilen des Standorts · **Konto 2** (Warteschlange) |

  Der Inhaber hat am 13.12. ~20:35 UTC „nein“ zu Getrennte Eltern und Familie orten gesagt (Daten verlassen das Handy); dafür rücken Bibel & Glaube (12) und Schlaf-Tagebuch (13) nach. Getrennte Eltern und Familie orten nicht wieder vorschlagen; Hausaufgaben-Hilfe (11, Rotstift) bleibt
  wegen der Rechtsfrage ausgenommen. Wiederwert wird nur fertig gemacht (Testlinks), Zutatenklar ebenso, wenn Platz frei ist.
  Wandklar (Ersatzliste) und Stilfaden (laut Rangliste „raus“) ruhen; schon Erarbeitetes bleibt im Repo.
- Videos lesen (Inhaber 13.12.): öffentliche YouTube-Videos gehen als Link an Gemini über den schon vorhandenen OpenRouter-Schlüssel
  (Gemini schaut das Video bei Google an; hier ist YouTube nicht erreichbar). GPT-6.3 Astra (seit 11.12.) versteht Videos auch,
  braucht aber die Videodatei selbst und ist teurer; nur für eigene Videos des Inhabers, wenn Gemini nicht reicht.
  Erst ein Probelauf mit einem Video, die echten Kosten kommen ins Repo.
- Ein Bau-Chat je App; Wechsel ab ~150.000 Tokens mit Übergabe im Repo. Koordination über `docs/abstimmung/` und den Koordinator.


## Dauerregel: Recherche, Bildschirm-Katalog, Designvorlagen, Name und Logo (Inhaber, 14.12.2026 ~22:30–23:00 Wien, endgültig)

Gilt für ALLE heutigen und künftigen Apps und Softwareprojekte, für Zugang 1 und Zugang 2, für Claude und Astra. Zentral gespeichert hier
(Zweig claude/project-thread-cznay1), Vorlage für beide Zugänge. Inhaber wörtlich (gekürzt): „Ich möchte dann die Variante D haben [am 14.12. ~23:15 geändert auf Variante C] und … den
Bildschirmkatalog je App … ich möchte eben auch, dass der generelle Stil, das generelle Design jeder App, dass hier unterschiedliche Varianten
entwickelt werden … mehrere Stile, also Designvorlagen … sowohl von Claude als auch von Astra jeweils eine Erstellung … und eine Besprechung
kritisch von beiden Seiten, was besser ist, und dann … das Favorisierte ausgewählt und umgesetzt … Und Gleiches gilt auch für den Namen und für das
Logo.“ / „… das ist das, was auch für Zugang 1 und Zugang 2 gilt und … die Basis ist für alles … Logos … Namen … Auswahl der jeweiligen Screens.“ /
„halte alles … im Projektwissen fest … allgemein der Entwicklung von Softwareprojekten … dezentral … Vorlage für beide.“

### 1. Recherche: 75 Videos je App (Variante C, Inhaber 14.12. ~23:15: „mach's etwas billiger, mach die Variante C“), alle Bildschirme
- **45 Videos des Marktführers (≈ 97 % der Erkenntnisse) + 15 der Nummer 2 + 15 der Nummer 3.** Nummer 2 und 3 = die zwei besten Alternativen (Bewertungen, Umsatz, Ruf).
- Ausgewertet werden **alle Bildschirme der ganzen App** (Menü, Startseite, jeder Ablauf, Ergebnis/Verlauf/Statistik, Einstellungen/Profil,
  Einstieg, Bezahlseite, Sonderfunktionen), nicht einzelne Teile.
- Gemessen (14.12., 28 Videos Flo, https://claude.ai/artifact/UKHaUaSXGT2WHgx7URAeUF): 15 Videos ≈ 79 %, 30 ≈ 92 %, 45 ≈ 97 %, 60 ≈ 99 %
  der Erkenntnisse über eine App. Gibt es weniger Videos, werden alle vorhandenen genommen (Lücke in der Zusammenfassung nennen).
- Zuständig: Chat „1 App-Programmierung › Hilfsmittel: Videos der Marktführer lesen“ (Links selbst suchen, Gemini, Werkzeug
  docs/leitbild/videos/werkzeug/, Kosten in kosten.csv). Neue App = Block in docs/leitbild/videos/auftraege.md (Ordner, Nr. 1, 2, 3).
- Dazu Internet-Recherche nach SOLL.md Nachtrag 19:30 (App-Store-Seiten, Hilfeartikel, ≥ 40 Bewertungen, Tests, Foren).

### 2. Bildschirm-Katalog je App
- Datei docs/leitbild/videos/<Ordner>/BILDSCHIRME.md: **jeder einzelne Bildschirm** von Nummer 1, 2 und 3 mit Name, Zweck, Inhalt von oben nach unten,
  Knöpfen, Weg dorthin (Tipps), Unterschieden zwischen den drei Apps und Video-Belegen (Video-Nr., Zeitmarke).
- Dazu ZUSAMMENFASSUNG.md mit Abschnitt „Nummer 2/3: belegte Verbesserungen“.
- Regel Nummer 2/3: Nummer 1 ist die Vorlage für Menü, Abläufe, Kernfunktionen; von Nummer 2/3 nur, was eine belegte Beschwerde über Nummer 1 behebt
  oder dort nachweislich besser gelöst ist, höchstens 3–5 je App, Rest „vielleicht später“.

### 3. Mehrere Designvorlagen (Gesamtstile) je App – nicht nur einzelne Bildschirme
- Zuerst wird der **Gesamtstil** der App entschieden, dann die Bildschirme. Eine Designvorlage = vollständiges Aussehen: Farbwelt, Schrift, Formen und
  Ecken, Symbole, Kartenaufbau, Diagramm-Stil, Knöpfe, Menüleiste, Bewegung, hell/dunkel.
- **Mindestens 6 klar verschiedene Designvorlagen je App: mindestens 3 von Claude und mindestens 3 von Astra, unabhängig voneinander erstellt.**
  Jede Vorlage wird an denselben Schlüssel-Bildschirmen gezeigt (mind. Startseite, Hauptablauf, Ergebnis/Verlauf, Profil), damit man sie vergleichen kann.
  Dazu 1 Vergleichsvorlage „So macht es der Marktführer“ (nur zum Vergleich, nie Platz 1; Mindestabstand nach SOLL.md 17:15/17:30).
- **Kritische Besprechung von beiden Seiten:** Claude bewertet Astras und die eigenen Vorlagen, Astra bewertet Claudes und die eigenen, nach festen Kriterien
  (Passung zu App und Zielgruppe, Lesbarkeit und Bedienung, Eigenständigkeit gegenüber dem Marktführer, kein „KI-Look“, Wirkung im App Store,
  Umsetzbarkeit in SwiftUI). Ergebnis: gemeinsame Rangliste Platz 1–6 mit je einem Satz Begründung, Widersprüche offen benannt.
- **Platz 1 wird umgesetzt** (ohne Rückfrage, SOLL.md 18:35); der Inhaber kann jederzeit eine andere Vorlage wählen. Danach Bildschirm-Varianten
  innerhalb des gewählten Stils (wie bisher, auch Claude + Astra).

### 4. Name und Logo: gleiches Verfahren
- Name: je ≥ 8 Vorschläge von Claude und Astra, Prüfung (Marken, App Store, Domains, 8 Sprachen), kritische Besprechung beider, Rangliste, Platz 1 wird genommen.
- Logo: je ≥ 3 Entwürfe von Claude und Astra, passend zu Name und Designvorlage, kritische Besprechung, Rangliste, Platz 1 wird genommen.
- Reihenfolge (SOLL.md 19:50): Recherche → Name → Markenidee → Logo → Designvorlagen → Bildschirme → Bau.

### 5. Grundlage für alle
- Alle Entwürfe (Name, Logo, Designvorlagen, Bildschirme) stützen sich auf Bildschirm-Katalog und Zusammenfassungen; beide Zugänge und Astra bekommen
  dieselben Dateien und nennen in Bewertungen die Belege. Der Bau einer laufenden App wartet nicht; Fehlendes wird nachgeholt und eingearbeitet.

### 6. Geld
- Gemini (Google): ca. 7 Cent je Video (gemessen), ca. 5 € je App bei 75 Videos, ca. 173 € zusätzlich für 43 Apps (höherer Google-Tarif bis ca. 251 €).
  Kostenbremse im Werkzeug; mindestens 10 € bleiben übrig. Astra-Kosten laufen über OpenAI (SOLL.md 20:20).

## Grobe Dauer (Schätzung aus GainPlate und Wiederwert, keine Messung)

Je App bis zur ersten Testversion mit gewähltem Aussehen etwa 3 bis 6 Tage Chat-Arbeit (Leitbild 1 Tag, Entwürfe 1 Tag, Bau 2–4 Tage);
bis zur Abnahme durch den Inhaber 1 bis 3 Rückmelde-Runden. Mit vier Apps gleichzeitig (zwei je Zugang) etwa 5 Durchgänge für
rund 20 Apps, also grob 2 bis 3 Monate bis zu ersten Testversionen aller Apps; Engpässe sind die Rückmeldungen des Inhabers und
das Wochenkontingent, nicht die Bau-Rechner.
