# Welle 2: 20 weitere Apps (Plätze 11 bis 30 der Marktmatrix)

> **Stand 28.11.2026, 20:00 Wien: aus 30 werden 27 Apps** (Entscheidung des Inhabers, `docs/EINREICHEN.md`).
> Kaufradar geht als Bereich „Angebot prüfen“ in **Wiederwert** auf (dazu Verkaufsklar aus Welle 1 als „Inserat schreiben“),
> Möbelwert geht als Bereich „Möbel“ in **Fundwert** auf. Die Arbeit an diesen Apps wird dort weitergeführt, nicht verworfen.

Stand 28.11.2026. Namen sind Arbeitsnamen (Markenprüfung durch Niels offen). Jede App folgt
`docs/NEUE_APP_HINZUFUEGEN.md` und nimmt ihre Zeile „Welle 2“ aus `docs/VARIANTEN.md`.
Fortschritt: https://claude.ai/artifact/4LWiX5526K6AKvFNbXTEqK

## Regeln für jeden App-Strang

- **Vorrang:** Die Bauvorgabe `docs/soll/<Name>.md` geht diesem Steckbrief vor. Sie wird als `Apps/<Name>/SOLL.md`
  übernommen; gebaut und selbst bewertet wird nach `docs/SCHLEIFE.md` und `docs/MESSLATTE.md`.

- **Basis:** Zweig `claude/project-thread-hebc7k` (Sammelzweig Welle 2, enthält den Stand von
  `claude/project-thread-t4magn`). Eigenen Arbeitszweig davon ableiten. Wenn die App fertig und die CI grün ist,
  den eigenen Zweig in `claude/project-thread-hebc7k` einmischen (fetch + merge, kein rebase, kein force-push)
  und erneut die CI prüfen.
- Nur eigene Dateien: `Apps/<Name>/`, `proxy/src/recipes/<id>.ts`, `docs/<name>/`. Kern nicht ändern,
  Wünsche in `Apps/<Name>/APP.md`.
- **Gegen Apple-Regel 4.3:** eigene Ergebnis-, Start- und Verlaufsansicht, eigenes Symbol, eigene Farbwelt, eigene
  Wortwahl. Nicht die Ansichten einer anderen App kopieren und umbenennen. Die Funktion nie verschlechtern, um
  anders zu wirken. Unterscheidende Funktion (Spalte „Besonderer Nutzen“) muss wirklich gebaut sein.
- Qualität wie Welle 1: Demo-Ergebnis, Bildschirmfotos (`screenshots.txt`), Tests, DE + EN, heller und dunkler
  Modus, Datenschutzseiten, Schätzungen als Schätzung gekennzeichnet.
- Bildschirmfotos-Lauf staut sich: Änderungen bündeln, nicht für jede Kleinigkeit hochladen.

## Die Apps

| # | App (Ordner) | Proxy-ID | Bundle-ID | Zweck | Besonderer Nutzen (Pflicht) | Achtung |
|---|---|---|---|---|---|---|
| 11 | Gruenteller | `vegan` | com.nielspiter.gruenteller | Mahlzeit fotografieren → Nährstoff-Check für vegane Ernährung | Wochen-Ampel für B12, Eisen, Protein, Omega-3, Jod, Calcium; Tauschvorschläge aus dem Foto; Einkaufsliste der Lücken | Keine Diagnose, Hinweis auf Blutwerte beim Arzt. Anzeigename mit Umlaut: „Grünteller“ |
| 12 | Menuewahl | `menu` | com.nielspiter.menuewahl | Speisekarte fotografieren → beste Wahl für das eigene Ziel | Persönliche Top 3 vom Tisch mit Begründung, Bestell-Tipps („Soße extra“), Ziel aus Fragebogen (Abnehmen, Muskel, Vegetarisch, Allergie), Verlauf der Restaurants | Werte nur als grobe Schätzung. Anzeigename „Menüwahl“ |
| 13 | Wandklar | `mold` | com.nielspiter.wandklar | Foto von Fleck an Wand/Decke → Schimmel, Feuchte oder Bauschaden? | Ursachen-Check (Lüften, Wärmebrücke, Leck), Lüftungsplan mit Erinnerungen, Fotoverlauf je Stelle (wächst es?), Mängelanzeige an Vermieter als Text | Gesundheit: bei großer Fläche/Kindern/Asthma Fachfirma. Abgrenzung zu Handfest: Wohnklima und Verlauf statt Reparaturkosten |
| 14 | Stilfaden | `outfit` | com.nielspiter.stilfaden | Outfit fotografieren → Bewertung; Kleiderschrank digital | Kleiderschrank aus Fotos, Kombi-Vorschläge aus vorhandenen Teilen, Kosten pro Tragen, „heute anziehen“ nach Anlass | Keine Körperbewertung, nur Kleidung. Abgrenzung zu Wiederwert: behalten statt verkaufen |
| 15 | Fundwert | `antique` | com.nielspiter.fundwert | Antiquität/Kunst fotografieren → Epoche, Stil, grober Wert | Merkmal-Checkliste (Marke, Signatur, Stempel) mit Zusatzfotos, Wertspanne + Hinweis auf Gutachter, Sammlung mit Gesamtwert, Flohmarkt-Modus | Wert nur Spanne, keine Echtheitsgarantie |
| 16 | Haarbild | `hair` | com.nielspiter.haarbild | Kopfhaut/Haar fotografieren → Haardichte, Muster, Pflegeplan | Gleiche Perspektive per Rahmen, Verlauf alle 4 Wochen mit Vergleich, Norwood/Ludwig-Stufe als Schätzung, Pflegeplan | 18+, keine medizinische Beratung, Arzt bei plötzlichem Ausfall |
| 17 | Bauchgefuehl | `pregnancy` | com.nielspiter.bauchgefuehl | Essen/Etikett fotografieren → in der Schwangerschaft okay? | Ampel je Zutat (Rohmilch, roher Fisch, Koffein-Tageszähler), Schwangerschaftswoche, Folsäure/Jod-Erinnerung | Strenge Vorsicht: im Zweifel Rot, Hebamme/Arzt-Hinweis, Quellen DGE/BZfE. Anzeigename „Bauchgefühl“ |
| 18 | Leichtraum | `declutter` | com.nielspiter.leichtraum | Zimmer/Schrank fotografieren → Ausmist-Plan | Raum in Zonen, je Gegenstand Behalten/Verkaufen/Spenden/Weg, Verkaufswert grob, 15-Minuten-Aufgaben mit Serie, Vorher/Nachher | Abgrenzung zu Wiederwert/Verkaufsklar: Ordnung zuerst, Verkauf nur Nebenweg |
| 19 | Haltungscheck | `exercise` | com.nielspiter.haltungscheck | Foto der Übungsposition → Technik-Check | Gelenkwinkel-Hinweise je Übung (Kniebeuge, Kreuzheben, Liegestütz, Plank), Fehlerliste mit Korrektur, Fortschritt je Übung | Kein Schmerz-Rat, bei Schmerz abbrechen. 16+. Abgrenzung zu Formwerk: Bewegung statt Körperbau |
| 20 | Ketoblick | `keto` | com.nielspiter.ketoblick | Mahlzeit fotografieren → Netto-Kohlenhydrate | Tagesbudget Netto-Carbs, Ketose-Ampel für den Tag, Low-Carb-Alternative zum Foto, Wochenverlauf | Kein Rat bei Diabetes-Medikamenten, Essstörungs-Hilfe aktiv. 18+ |
| 21 | Spurenfrei | `allergy` | com.nielspiter.spurenfrei | Zutatenliste/Gericht fotografieren → enthält meine Allergene? | Eigenes Allergenprofil (14 EU-Hauptallergene + eigene), Treffer markiert, „Spuren von“ getrennt, Karte für Restaurant in Landessprache | Nie „sicher“ versprechen, bei schwerer Allergie Etikett selbst prüfen |
| 22 | Kaufradar → Bereich in Wiederwert | `bargain` | com.nielspiter.kaufradar | Angebot fotografieren (Flohmarkt, Kleinanzeige) → ist der Preis gut? | Marktpreis-Spanne, Verhandlungs-Vorschlag mit Satz zum Kopieren, Wiederverkaufs-Spielraum, Merkliste | Preise als Schätzung; Kern-Bausteine `Pricing/` nutzen |
| 23 | Farbsaison | `colortype` | com.nielspiter.farbsaison | Selfie bei Tageslicht → Farbtyp (Frühling bis Winter, 12 Typen) | Persönliche Farbpalette, Kleidung im Laden fotografieren → passt zu mir?, Make-up-/Haarfarben-Hinweise | Lichttipps vor dem Foto, Gesicht nur für die Analyse, 16+ |
| 24 | Fangbuch | `fishing` | com.nielspiter.fangbuch | Fang fotografieren → Fischart, Länge, Schonmaß | Fangbuch mit Ort/Datum lokal, Schonmaß/Schonzeit je Bundesland als Hinweis (ohne Gewähr), Rekorde, Köder-Statistik | Regeln regional, immer „bitte selbst prüfen“ |
| 25 | Rasenrat | `lawn` | com.nielspiter.rasenrat | Rasen/Unkraut fotografieren → Problem und Pflegeplan | Rasen-Note, Jahres-Pflegekalender mit Erinnerungen, Unkraut-Bestimmung mit biologischer Lösung zuerst | Keine Mittel empfehlen, die verboten sind |
| 26 | Entdeckerfuchs | `kids` | com.nielspiter.entdeckerfuchs | Kind fotografiert Ding → kindgerechte Erklärung und Quiz | Sammelalbum, Frage-Quiz, Vorlesen (System-Sprachausgabe), Eltern-Bereich mit Elternsperre | Apple-Kinder-Kategorie: keine Fremd-Analyse, Bezahlseite hinter Elternsperre, KI-Antworten streng kindgerecht, keine Personen auf Fotos |
| 27 | Zutatenklar | `halal` | com.nielspiter.zutatenklar | Zutatenliste fotografieren → halal/koscher/vegetarisch fraglich? | E-Nummern-Erklärung, Ampel je Zutat mit Begründung, Profil (halal, koscher, beides), Sprachen DE/EN, später TR/AR/ID | Kein religiöses Urteil, „fraglich“ statt „verboten“; Zertifikat-Hinweis |
| 28 | Habgut | `inventory` | com.nielspiter.habgut | Raum/Gegenstand fotografieren → Inventarliste mit Wert | Liste je Raum mit Neuwert-Schätzung, Belege anhängen, PDF für Versicherung (Teilen-Menü), Unterversicherungs-Check | Alles lokal, Export nur über Teilen-Knopf |
| 29 | Moebelwert → Bereich in Fundwert | `furniture` | com.nielspiter.moebelwert | Möbel fotografieren → Designer/Hersteller, Epoche, Wert | Merkmale prüfen (Etikett, Stempel, Bauweise), Wertspanne nach Zustand, Restaurieren lohnt?, Verkaufsplattform-Tipp | Abgrenzung zu Fundwert: nur Möbel/Design, Fokus Verkaufen. Anzeigename „Möbelwert“ |
| 30 | Laechelcheck | `smile` | com.nielspiter.laechelcheck | Foto vom Lächeln → Zahnfarbe, Pflegehinweise | Farbskala (VITA-ähnlich) mit Verlauf, Putz-Serie, Bleaching-Erwartung ehrlich, Zahnarzt-Erinnerung | Keine Diagnose, bei Schmerz/Schwellung Zahnarzt. Anzeigename „Lächelcheck“ |

## Blöcke (je fünf gleichzeitig)

- **A:** Gruenteller, Menuewahl, Wandklar, Stilfaden, Fundwert
- **B:** Haarbild, Bauchgefuehl, Leichtraum, Haltungscheck, Ketoblick
- **C:** Spurenfrei, Kaufradar, Farbsaison, Fangbuch, Rasenrat
- **D:** Entdeckerfuchs, Zutatenklar, Habgut, Moebelwert, Laechelcheck

Ordnernamen ohne Umlaute (Xcode, Bundle-IDs); der Anzeigename in der App darf Umlaute haben.
