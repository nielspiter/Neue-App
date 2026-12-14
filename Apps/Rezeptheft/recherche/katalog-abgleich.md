# Nachbesserungs-Abgleich: Bildschirm-Katalog (45 Videos) gegen Rezeptheft

Stand 14.12.2026 · Pflicht nach Dauerregel (`docs/LEITBILD_VERFAHREN.md`, Abschnitt „Dauerregel: Recherche, Bildschirm-Katalog,
Designvorlagen, Name und Logo“, Nr. 2 und 5: alle Entwürfe stützen sich auf Katalog und Zusammenfassung; von Nummer 2/3 nur, was eine
belegte Beschwerde über Nummer 1 behebt, höchstens 3–5).
Quellen: `docs/leitbild/videos/Rezeptheft/BILDSCHIRME.md` (B1–B50, Wege 1–7, Lücken), `ZUSAMMENFASSUNG.md`, Einzel-Auswertungen
`video-03`, `-06`, `-10`, `-11`, `-14-sC5ds2YEN9s`, `-24`, `-32`, `-35`, `-39` (alle auf `cznay1`, maschinell mit Gemini, Stichproben nötig).
Unsere Seite: `SOLL.md`, `recherche/funktionsliste.md` (R1–R64), `Sources/Views/*.swift`, `Sources/Logic/*.swift`, `entwuerfe/v2/theme-werte.md` §5.
Bewertung: **haben wir** · **besser** · **anders** · **bewusst nicht** · **fehlt**. Empfehlung: **Fassung 1** / **später** / **nie**.
Grundsätze der Empfehlung: Nutzen für die Kernaufgabe (Sammeln → Planen → Einkaufen → Kochen), Aufwand ohne Server, nichts verlässt das Gerät.

Hinweis zur Belegqualität: In keinem ReciMe-Video werden Einkaufsliste und Wochenplan live bedient, sie erscheinen nur als Standbild
(Katalog „Lücken“). Auch der Foto-Scan wird nur mündlich beschrieben (Video 10, 11). Tipp-Zahlen von ReciMe für diese Teile sind deshalb Schätzungen.

---

## 1. Funktionen aus dem Katalog, die in `funktionsliste.md` fehlen oder dort anders stehen

| Nr. | Funktion (Katalog) | Beleg | In Funktionsliste | Rezeptheft heute (Code) | Stand | Empfehlung | Begründung |
|---|---|---|---|---|---|---|---|
| K1 | **Zwischenablage-Hinweis schon beim App-Start** (Banner „Rezept speichern?“ über der Startseite) | B22; V8, V9, V11, V12, V14 | R1/R2 nur „im Plus-Blatt“ | Erkennung erst im Plus-Blatt (`AddRecipeSheet`, `UIPasteboard.hasURLs`, ohne zu lesen) | anders | **Fassung 1** | Spart den Weg über „+“. `hasURLs` liest nichts, daher keine iOS-Abfrage und nichts verlässt das Gerät. Aufwand S |
| K2 | **Einfügen und Holen in einem Tipp** (ReciMe: „Paste“ startet den Import) | B22 → B23; Weg 3 | – | Plus → „Link holen“ → eigener Bildschirm → „Einfügen“ → „Rezept holen“ (4 Tipps bis zum Lesen) | langsamer | **Fassung 1** | `PasteButton` direkt im Link-Feld des Plus-Blatts, gleich danach lesen. Die iOS-Abfrage „Einfügen erlauben“ fällt weiterhin weg, das ist besser als ReciMe. Aufwand S |
| K3 | **Fehlerbild mit „Trotzdem prüfen“**, wenn kein vollständiges Rezept gefunden wird | B23 („Oh no!“ → „Review Import“); V8–V12 | nicht genannt | `Importer.Failure.noRecipe` zeigt nur eine rote Meldung, keine Weiterarbeit | fehlt | **Fassung 1** | Seitentext bzw. Bildunterschrift in die Prüfansicht übernehmen (Zeilen „unsicher“ markiert). Damit wird ein Fehlversuch zu einem Rezept. Gratis-Zähler nur bei Speichern. Aufwand S–M |
| K4 | **Ausweichen auf die Webseite des Erstellers**, wenn die Bildunterschrift kein Rezept enthält | B23 (TikTok-Banner); V4, V25 | R4/R5 nur „Ton/Bild“ | nur og:description des Links | fehlt | **später** | Zweiter Seitenabruf auf dem Gerät, ohne Server möglich. Lohnt sich erst mit Teilen-Erweiterung. Aufwand M |
| K5 | **In-App-Browser mit Websuche** („Website/Browser“ im Plus-Blatt, Paprika-Reiter „Browser“) | B20, B21, B33, B35; Weg 2 | nicht genannt | fehlt (nur Link einfügen) | fehlt | **später** | Die Teilen-Erweiterung aus Safari deckt denselben Zweck mit weniger Aufwand ab. Ein eigener Browser bringt Datenschutz-Fragen (Cookies, Suchanbieter). Aufwand M |
| K6 | **„Zur Einkaufsliste“ direkt von der Rezeptseite**, ohne zu planen | B25 Schnellaktion „Groceries“, B31; Paprika B37/B41; V4, V5, V14, V32 | nicht genannt (R45 nur „aus dem Plan“) | fehlt: Zutaten landen nur über den Plan auf der Liste | fehlt | **Fassung 1** | Häufiger Fall „nur dieses eine Rezept einkaufen“. Lösung ohne Bruch von V1/X4: unser Modell `ShoppingExtra` oder ein Plan-Eintrag „ohne Tag“. Aufwand M |
| K7 | **Hinzufügen-Fenster: Portionen + Zutaten abwählen** („Choose Ingredients“, „You might already have“) | B31, B41, B45; V24, V34, V35, V39 | V3 „Vorrat“ nur dauerhaft | dauerhafter Vorrat (`PantryStaple`), kein Abwählen für eine Woche | anders | **Fassung 1** (zusammen mit K6) | Paprika-Stärke laut Zusammenfassung („Zutaten-Abwahl vor Import“). Behebt die belegte Klage „unnötige Einkäufe“. Aufwand S, wenn mit K6 gebaut |
| K8 | **Zutaten auf der Rezeptseite abhaken/durchstreichen** | B25 (Ankreuzkreise), B37 (Paprika); V12, V33, V34 | nicht genannt | fehlt (Zutatenzeilen nicht antippbar) | fehlt | **Fassung 1** | Beim Bereitstellen der Zutaten nützlich, rein lokal. Nur für die geöffnete Rezeptseite merken. Aufwand S |
| K9 | **Timer aus Zeitangaben im Text** („5 Minuten“ antippen, mehrere Timer gestapelt) | B37 (Paprika); Pestle V12/V23; Zusammenfassung Empfehlung 5 | nicht genannt | fehlt (weder Rezeptseite noch Kochmodus) | fehlt | **Fassung 1** (Kochmodus) | Meistgelobtes Kochmuster bei Nr. 2. Zeiten mit `NSRegularExpression` in 8 Sprachen erkennen, Hinweis per lokaler Mitteilung, ohne Server. Aufwand M |
| K10 | **Aktiven Schritt antippen = hervorheben** (Rezeptseite) | B37 (Paprika); V12, V35 | – | fehlt (Kochmodus ersetzt es teilweise) | anders | **später** | Der Kochmodus mit „Danach“-Vorschau deckt den Zweck ab. Aufwand S |
| K11 | **Bewertung mit Sternen** („Your rating“), Sortierung „Top Rated“ | B25, B34, B43; V5, V7, V15 | nicht genannt | fehlt (kein Feld im Modell) | fehlt | **später** | Wichtig für die Rezeptwahl erst ab vielen Rezepten. Braucht ein neues Modellfeld. Aufwand S |
| K12 | **„Als gekocht markieren“ sichtbar** | B25 (V5), B49 (KptnCook) | R35 teilweise | Kochmodus-Ende setzt `lastCookedAt`, wird aber nirgends gezeigt | anders | **später** | Zuerst sichtbar machen: „zuletzt gekocht vor 12 Tagen“ auf der Rezeptseite (S). Ein Koch-Tagebuch kommt danach |
| K13 | **Zutaten-Abschnitte** („Für die Soße:“) auf Rezept- und Prüfseite | B25 („For the Meatballs:“) | nicht genannt | Parser kennt nur wenige Kopfzeilen (`RecipeReader.ingredientHeaders`), Abschnitte werden nicht angezeigt | fehlt | **später** | Fehlende Abschnitte führen zu doppelten Zutaten („Butter“ zweimal). Für V1 klären: zählen wir sie dann richtig zusammen? Aufwand M |
| K14 | **Rezept als PDF / Drucken** | B26; V7, V15 | R34 „fehlt“ | fehlt | fehlt | **später** | Mit `ImageRenderer` ohne Server machbar. Der Wunsch „ganzes Kochbuch als PDF“ (K24) passt zu R63 Sicherung. Aufwand S–M |
| K15 | **Suche + Filter auf der Startseite** (Zutaten, Gesamtzeit, Sortieren) | B19 (V5, V32), B42 (Samsung) | R21–R23 | Suche nur in Kochbücher/Rezeptliste (`searchable`), kein Sortieren, kein Zeitfilter | anders | **Fassung 1: Sortieren**, später: Filter | Sortieren (neu/A–Z/Zeit) ist S. Die Suche bleibt bewusst auf Kochbücher (theme-werte §5 „kein Suchfeld auf Start“) |
| K16 | **Einkaufsliste teilen** | B40 (Paprika „Share“); V12 | R52 „fehlt“ | fehlt (`ShoppingView` ohne `ShareLink`) | fehlt | **Fassung 1** | Haushalte mit zwei Einkaufenden. Als Text, verlässt das Gerät nur auf Wunsch des Nutzers. Aufwand S |
| K17 | **Plan: Zwischenablage „ungeplante Gerichte“ + Ziehen** | B44 (Samsung); Weg 6, V24 | R42 nur „verschieben“ | fehlt | fehlt | **später** | Das Muster stammt von Nr. 3, eine belegte Klage über ReciMe gibt es dazu nicht. Unser Kontextmenü genügt für Fassung 1. Aufwand M |
| K18 | **Monats-/Tagesansicht im Plan** | B38 (Paprika) | – | Woche mit Pfeilen | bewusst nicht | **nie** | Wochenplan ist die Kernaufgabe, ReciMe zeigt nur die Woche |
| K19 | **Online bestellen (Instacart)** | B30 (V5) | R53 bewusst nicht | – | bewusst nicht | **nie** | Kein Partner in DE, Daten gingen an Dritte |
| K20 | **Onboarding mit Ziel-, Herkunfts-, Alters-, Gewohnheitsfragen, Social Proof, Lade-Schau, Bewertungsdialog, Mitteilungs-Bitte** | B1–B15; Weg 1 (≈ 17 Tipps) | R57 „kürzer“ | 4 Fragen (`Recipe.questions`) + „Bereit“-Seite (`ReadyView`) | besser | **nie** (für die Werbe-Fragen) | Die belegte Klage „aufdringlich“ (Zusammenfassung) ist unser Vorteil. Herkunft und Alter würden Daten sammeln |
| K21 | **Rabatt-Bezahlseite beim Schließen („75 % für immer“)**, drei Test-Stufen | B17, B18; V1, V4, V13, V21 | nicht genannt | `.calm`, schließbar, erst nach 1. Rezept | bewusst nicht | **nie** | Widerspricht „Ehrliche Bezahlseite“ (CLAUDE.md, X1/X2) |
| K22 | **Erinnerung vor Ende der Testzeit** („Remind me before my trial ends“) | B16, B18 | nicht genannt | nur Abbuchungstag sichtbar (Kern `.calm`) | fehlt | **später** | Als lokale Mitteilung ohne Server möglich, passt zu X2. Erst nötig, wenn die Testzeit eingeschaltet ist. Aufwand S |
| K23 | **Import-Anleitungen / „1-Min-Anleitung“-Banner / Kurzbefehl einrichten** | B19, B32; V13 | R12 Kurzbefehle | kurzer Hinweis `add.fast` im Plus-Blatt | anders | **Fassung 1** (mit Teilen-Erweiterung) | Ohne Erklärung findet kaum jemand „Rezeptheft“ im Teilen-Menü (bei TikTok unter „Mehr“). Eine Seite mit 3 Bildern genügt. Aufwand S |
| K24 | **Trending/Community-Rezepte, Freunde einladen, Community, Desktop** | B32; V4, V5 | R25, R64 | – | bewusst nicht | **nie** (Community) / später (Web, 2. Schritt) | Braucht Server und Inhalte von Dritten |
| K25 | **„Du brauchst“ / „Hast du bestimmt zu Hause“ auf der Rezeptseite** | B48 (KptnCook); V26, V27 | – | Vorrat nur in der Einkaufsliste | anders | **später** | Vorrat (`PantryStaple`) könnte auf der Rezeptseite grau erscheinen. Aufwand S |
| K26 | **Kochbuch-Ordner „Zuletzt“, „Favoriten“, „Papierkorb“** | B34 (Paprika), B50 (KptnCook) | R24, R62 | „Zuletzt“ auf Start, Favoriten-Feld ohne Ansicht, kein Papierkorb | teilweise | **später** | Der Papierkorb (R62) wiegt schwerer als Favoriten, weil es kein Konto zum Wiederherstellen gibt |
| K27 | **Kontingent-Anzeige in der Vorschau** („7/9 smart imports left“) | B19, B24 | R16 | Lochstreifen im Plus-Blatt, Zähler auf Start | haben wir | – | – |
| K28 | **Kochbuch beim Speichern wählen** | B24 („Select cookbook“) | – | Etiketten + „+ Neu“ in `ReviewRecipeView` | haben wir | – | Bei uns ohne extra Fenster, also 1 Tipp weniger |

**Fehler in der Zusammenfassung:** `ZUSAMMENFASSUNG.md` (Einkaufsliste, „Werbe-Aussage“) wertet den Schalter „Consolidate Ingredients“
aus **Video 39** als Beleg für ReciMe. Video 39 zeigt aber **Paprika 3.5.1** (Steckbrief Video 39). Diese Angabe gehört zu Nr. 2, nicht zum Leitbild.

---

## 2. Bedienwege in Tipps: ReciMe gegen Rezeptheft

Gezählt ab geöffneter Start-/Kochbuchseite bzw. ab geöffneter Quell-App. ReciMe nach Katalog-Wegen 2/3 und Zusammenfassung „Kernabläufe“.
Rezeptheft aus dem Code abgeleitet (`RootView`, `AddRecipeSheet`, `ReviewRecipeView`, `RecipeDetailView`, `PlanView`, `ShoppingView`, `HomeView`).

| Ablauf | ReciMe (Tipps, Beleg) | Rezeptheft heute (Tipps, Code-Weg) | Ergebnis |
|---|---|---|---|
| **Import per Teilen-Menü** (Safari/Instagram → App) | **3–5**: Teilen → ReciMe-Symbol (ggf. „Mehr“) → Kochbuch → „Save“ (V2, V4, V17, V32) | **nicht möglich**. Ersatzweg über Link kopieren: Teilen → „Link kopieren“ → App öffnen → „+“ → „Link holen“ → „Einfügen“ → „Rezept holen“ → „Speichern“ = **8** | **deutlich langsamer** (größter Nachteil, R1) |
| **Link aus Zwischenablage** (Instagram-Link kopiert) | **7–8**: Teilen → Kopieren → App → „Paste“ → „Allow Paste“ → („Load“) → „Import to ReciMe“ → „Save“ (Weg 3, V8, V9) | **8** (s. o.), dafür ohne iOS-Abfrage „Einfügen erlauben“ und ohne Zwischen-Webansicht | gleich. Mit K1+K2 wären es **6** (App → Banner „Einfügen“ → Speichern + 3 in der Quell-App), also schneller |
| **Link einfügen im Programm** | **5** über Browser-Suche (Weg 2), mit fertigem Link ≈ 4: „+“ → „Website“ → Einfügen → Import → „Save“ | **5**: „+“ → „Link einfügen“ → „Einfügen“ → „Rezept holen“ → „Speichern“ | gleich. Mit K2 **3** („+“ → Einfügen-Knopf → „Speichern“) |
| **Foto / Kochbuch-Seite** | **≈ 4–5** (nur mündlich belegt, V10, V11): „+“ → „Camera“ → Auslöser → (prüfen) → „Save“ | **6**: „+“ → Feld „Foto“ → Auswahl „Foto“/„Bildschirmfoto“ → Auslöser → „Sichern“ (Apple-Scanner) → „Speichern“. Ohne Plus: Bezahlseite | **1–2 langsamer** (Zwischenfrage `confirmationDialog`). Vorschlag: zwei getrennte Felder „Kochbuch-Seite“ und „Bildschirmfoto“ statt Rückfrage |
| **Plan füllen** (Rezept auf einen Tag) | **3**: Reiter „Meal Plan“ → „+“ am Tag → Rezept antippen (B28/B29, V4) | **3**: Reiter „Plan“ → „+ Rezept einplanen“ → Rezept antippen (Mahlzeit vorgewählt: erste freie, `chooseMeal`) | gleich. Vorteil: Freitext-Eintrag, Portionen je Eintrag |
| **Plan füllen von der Rezeptseite** | ? (Knopf „Meal Plan“ belegt, Fenster nicht gezeigt), Paprika **6** (Weg 5) | **2–4**: „Planen“ → (Tag) → (Mahlzeit) → „Einplanen“ | gleich/schneller als Paprika |
| **Einkaufsliste erzeugen** (Woche mit 4 Rezepten) | **2 je Rezept** = 8: Rezept → „Groceries“ → „Add items“ (B31, V14). Oder Knopf „Add to groceries“ im Plan (V5), laut V3 keine automatische Übernahme | **0**: Die Liste wird automatisch aus dem Plan der Woche berechnet (`ShoppingBuilder`). Ansehen mit **1** Tipp (Reiter „Einkauf“ oder Leiste im Plan) | **deutlich schneller** |
| **Ein einzelnes Rezept auf die Liste** (ohne Plan) | **2**: „Groceries“ → „Add items“ | **nur über den Plan**: „Planen“ → Tag → „Einplanen“ → Reiter „Einkauf“ = **4**, außerdem steht das Rezept dann im Plan | **langsamer** (K6) |
| **Kochmodus** | **2**: Rezeptkachel → „Start“/„Cook step by step“ (ab Kochbuch 3) | **1** für das heutige Gericht („Kochen“ auf dem Heute-Bon der Startseite). Sonst **4**: Kochbücher → Buch/Alle → Rezept → „Kochen“ | heute schneller, sonst gleich |
| **Rezept teilen** | **2**: „Share“ oder „…“ → „Share“ | **1**: Teilen-Symbol oben rechts | schneller |
| **Einstieg bis zur ersten Nutzung** | **≈ 17** (Weg 1) inkl. 2 Bezahlseiten | 4 Fragen + „Bereit“ ≈ **6**, keine Bezahlseite vor dem 1. Rezept | **deutlich schneller** |

**Zusammengefasst:** Schneller sind wir bei Einkaufsliste, Einstieg, „heute kochen“ und Teilen. Langsamer sind wir (1) beim Speichern aus
anderen Apps (kein Teilen-Menü, 8 statt 3–5 Tipps), (2) beim Einkaufen eines einzelnen Rezepts ohne Plan (4 statt 2, mit Nebenwirkung im Plan)
und (3) beim Link aus der Zwischenablage bzw. beim Foto, weil je ein Zwischenschritt zu viel ist („Link holen“ → eigener Bildschirm → „Einfügen“;
Rückfrage Foto/Bildschirmfoto).

---

## 3. Vorsprung V1 prüfen: Zählt ReciMe gleiche Zutaten zusammen?

| Video | Was zu sehen/hören ist | Bedeutung |
|---|---|---|
| **3** (ReciMe Review 2026, 01:55–02:22) | Kritik im Video: gleiche Zutaten werden **nicht** zusammengefasst, „eggs“ steht bei 3 Rezepten 3-mal da. Dazu: Plan und Liste synchronisieren nicht automatisch | **gegen ReciMe**, jüngster Beleg (2026) |
| **6** (ReciMe Review 2025, App 4.0.4, 01:50–01:56) | Gezeigte Store-Bewertungen: Liste „rigid“, Kategorien nicht umsortierbar, „merge duplicate items“ fehlt | **gegen ReciMe** (Stand Juli 2025) |
| **14** (ReciMe Smart Grocery 2025, 00:36–00:54) | Sprecher: „pull ingredients from your planned recipes“. Zusammenzählen wird **nicht gezeigt** | kein Beleg dafür |
| **4** (03:10), **5**, **32** (00:16) | Liste mit Mengen (z. B. „garlic 8 cloves“), aber kein Zusammenzählen aus verschiedenen Rezepten sichtbar | kein Beleg, weder dafür noch dagegen |
| **39** (06:54) | Schalter „Consolidate Ingredients“, aber in **Paprika 3.5.1**, nicht ReciMe | Nr. 2 hat die Funktion (ein Rechenbeispiel wird nicht gezeigt) |
| **24** (Samsung Food) | Zusammenrechnen nicht gezeigt | kein Beleg |
| **35** (Paprika, 01:54) | „consolidate grocery lists“ nur mündlich | Nr. 2, nur Behauptung |

**Ergebnis:** Kein einziges der 45 Videos zeigt, dass ReciMe gleiche Zutaten zusammenzählt. Zwei Videos (3 von 2026, 6 von 2025) belegen das
Gegenteil. Die Gegenaussage von WhistleOut (`funktionsliste.md` R47) wird durch die Videos **nicht** gestützt.

**Folge für V1 im Soll:**
1. V1 bleibt als Vorsprung gegenüber dem Leitbild. Neuer Vermerk: „durch Video 3 (2026) und Video 6 (2025) gestützt, Gegenbeleg nur mündlich (Video 14)“.
   Den Vermerk „Vorsprung ungeprüft“ im Soll-Kopf für V1 auf „vorläufig bestätigt“ setzen. Endgültig erst nach eigenem Gegentest mit der echten
   ReciMe-App (2 Rezepte mit „Eier“ planen, Liste fotografieren), weil die Videos die Liste nur als Standbild zeigen.
2. V1 ist **nicht marktweit einzigartig**: Paprika (Nr. 2) hat einen Schalter zum Zusammenführen (Video 39). Unser Vorteil muss deshalb in der
   **Art** des Zusammenzählens liegen, und genau das sollte der Test prüfen: Umrechnen zwischen Einheiten (200 g + 0,5 kg), Anzeige „aus 3 Rezepten“
   und Unsicheres als Zeile „prüfen“ statt still falsch. Im App-Store-Text deshalb nicht „als einzige“ schreiben.
3. Der zweite belegte Vorteil aus Video 3 (Plan und Liste laufen bei ReciMe getrennt) steht bisher nur als X4/R45 im Soll. Vorschlag: als eigener
   Vorsprung **V5 „Liste folgt dem Plan ohne Übertragen“** aufnehmen (Test: Plan ändern → Liste ändert sich ohne Tipp).
4. Neue Testfälle für V1 (Lücke 1 der Zusammenfassung: unterschiedliche Einheiten): „1 Bund Koriander“ + „15 g Koriander“ ergibt **keine** Summe,
   sondern Zeile „prüfen“. Dazu Zutaten-Abschnitte (K13): „Butter“ aus Teig und Streuseln desselben Rezepts ergibt eine Zeile.

---

## 4. Bildschirme: Katalog gegen unsere 8 Bildschirme

| Unser Bildschirm (Code) | Katalog-Gegenstück | Was der Katalog inhaltlich zeigt | Was bei uns inhaltlich fehlt | Urteil |
|---|---|---|---|---|
| **Start** (`HomeView`) | B19 ReciMe Startseite/Kochbücher; B34/B35 Paprika; B47 KptnCook | Kochbuch-Raster, Gratis-Zähler, Tutorial-Banner, (Suche + Filter), Zwischenablage-Banner (B22) | Zwischenablage-Hinweis (K1); Hinweis „So speicherst du aus Instagram“ (K23). Kochbücher sind bewusst nicht auf Start (eigener Reiter) | **bestätigt mit Verbesserung.** Unser Start (Woche, Heute-Bon mit „Kochen“, Einkaufsbon, Zuletzt, Zähler) beantwortet „was koche ich heute“ schneller als ReciMes Ordner-Raster. Ergänzen: K1, K23 |
| **Speichern** (`AddRecipeSheet`) | B20 Import-Blatt (Website, Camera, Paste Text, Write from scratch); B21 Browser; B22 | 4 Wege in einem Blatt, Browser-Suche | Browser-Suche (K5, später); Einfügen in einem Tipp (K2). Foto/Bildschirmfoto ist hinter einer Rückfrage versteckt | **verbessern**: K2, zwei getrennte Foto-Felder. Sonst bestätigt (Link groß oben, Zähler sichtbar) |
| **Prüfen** (`ReviewRecipeView`) | B23 Lade-/Fehlerbild; B24 Vorschau vor dem Speichern; B36 Paprika Editiermaske | Titel, Bild, Zutaten, Schritte, „Edit recipe“, Kochbuch wählen, „Save“. Fehlerbild mit „Review Import“ | Fehlerweg „Trotzdem prüfen“ (K3); Hinweis, wenn auf die Webseite ausgewichen wurde (K4, später) | **bestätigt, besser** (unsichere Zeilen mit „So lassen / Menge eintragen / Löschen“, „10 von 11 sicher“). Ergänzen: K3 |
| **Rezept** (`RecipeDetailView`) | B25/B26 ReciMe; B37 Paprika; B43 Samsung; B48 KptnCook | Schnellaktionen Kochbücher/Plan/**Einkauf**/Teilen; Notizen, Zeiten, Bewertung, Quelle; Portionen ±, Umrechnen, Zutaten **abhaken**, „Add to groceries“; „Start“; Nährwerte; Menü PDF/Drucken/Löschen | „Zur Einkaufsliste“ (K6/K7), Zutaten abhaken (K8), „zuletzt gekocht“ (K12), Bewertung (K11, später), PDF (K14, später). Nährwerte bewusst nicht | **verbessern**: K6+K7, K8. Bestätigt: Portionen groß, metrisch/US, Quelle, Notiz, Teilen 1 Tipp, „Planen“/„Kochen“ unten fest |
| **Kochmodus** (`CookModeView`) | B27 ReciMe; B49 KptnCook; Pestle (V12/V23) | Vollbild, „Schritt 3 von 5“, Fortschritt, Weiter/Zurück, Wischen, Bildschirm bleibt an; KptnCook: Zutaten des Schritts, „Als gekocht markieren“; Pestle: Zeit antippen = Timer | Timer aus Zeitangaben (K9) | **bestätigt, teils besser** (Zutaten des Schritts mit Mengen, „Danach“-Vorschau, Nummernfelder zum Springen, Zutaten einblendbar, Bildschirm an). Ergänzen: K9 |
| **Plan** (`PlanView`) | B28/B29 ReciMe; B38/B39 Paprika; B44 Samsung | Woche mit Pfeilen, Tagesliste, Mahlzeiten-Etiketten, „+“ je Tag → Rezeptsuche, „Add to groceries“; Samsung: ungeplante Gerichte + Ziehen | Ziehen/Verschieben (K17, später) | **bestätigt, besser** (Leiste „Einkaufsliste dieser Woche“ statt manueller Übertragung, Freitext, Portionen je Eintrag, Plan teilen) |
| **Einkauf** (`ShoppingView`) | B30/B31 ReciMe; B40/B41 Paprika; B45/B46 Samsung | Gänge, Abhaken, Rezept-Karussell als Quelle, Sortieren nach Gang, Suche, „Order online“; Paprika: Filter Alle/Gekauft/Zu kaufen, **Teilen**, Pantry | Liste teilen (K16); Abwählen je Woche (K7) | **bestätigt, besser** (zusammengezählt mit „aus N Rezepten“, nach Gang/Rezept, eigene Gänge-Reihenfolge, Vorrat, Woche wählbar). Ergänzen: K16 |
| **Kochbücher** (`CookbooksView`, `RecipeListView`) | B19 (Raster), B34 Paprika (Kategorien, Sortieren), B50 KptnCook (Favoriten + Filter) | Kacheln mit Anzahl, „New cookbook“, Suche, Sortieren, Favoriten, Top Rated, Papierkorb | Sortieren (K15), Favoriten-/Papierkorb-Ansicht (K26, später) | **bestätigt** (Anzahl groß, „Alle Rezepte“, Suche, Umbenennen/Löschen, „aus Kochbuch entfernen“ ≠ löschen). Ergänzen: Sortieren |

### Bildschirme, die ReciMe hat und wir nicht (bzw. nur im Kern)

| ReciMe-Bildschirm | Haben wir? | Empfehlung |
|---|---|---|
| Onboarding B1–B15 (≈ 14 Seiten, Social Proof, Ziele, Herkunft, Alter, Mitteilungen, Bewertung) | Kern-`OnboardingFlow` mit 4 Fragen + `ReadyView` | **beibehalten, nicht nachbauen.** Höchstens eine Seite „So speicherst du aus Instagram/TikTok“ (K23) im Einstieg, sobald die Teilen-Erweiterung da ist |
| Bezahlseiten B16 (Standard), B17 (Rabatt), B18 (3 Test-Stufen) | Kern-`PaywallView` `.calm`, nach dem 1. Rezept bzw. beim 6. Import | **nur eine ehrliche Bezahlseite (bestätigt).** Rabatt- und Stufenseiten: nie. Erinnerung vor Testende: später (K22) |
| B21 In-App-Browser | nein | **später** (K5). Teilen aus Safari zuerst |
| B22 Zwischenablage-Banner | nur im Plus-Blatt | **Fassung 1** (K1) |
| B26 Rezept-Menü mit PDF/Drucken | Menü mit Bearbeiten, Kochbücher, Löschen | PDF/Drucken **später** (K14) |
| B31 „Zur Einkaufsliste“-Fenster | nein | **Fassung 1** (K6+K7) |
| B32 Profil/Einstellungen (Konto, Abo wiederherstellen, Sprache, Hilfe, Anleitungen, Trending, Einladen, Abmelden, Version) | `ProfileView`: Sprache, Einheiten, Haushalt, Mahlzeiten, Vorrat, Gänge, Abo/Wiederherstellen, Datenschutz, Hilfe, Alles löschen, „nur auf dem iPhone“ | **bestätigt.** Ergänzen: „Import-Anleitung“ (K23), **Sicherung/Export** (R63, bisher fehlend, wichtiger als bei ReciMe, weil es kein Konto gibt). Konto, Abmelden, Trending, Einladen: nie |
| Suche als eigener Bereich (Samsung B42, Paprika B34) | Suche in Kochbücher und in der Plan-Auswahl | **bestätigt, so lassen** |
| Paprika-Pantry (B33) | Vorrat „habe ich immer“ | **bestätigt** (Paprikas Pantry wird in keinem Video bedient, siehe Lücken) |

---

## 5. Kurzliste „In Fassung 1 einbauen“ (nach Nutzen sortiert)

| Rang | Punkt | Warum (Beleg) | Aufwand |
|---|---|---|---|
| 1 | **Teilen-Erweiterung** (R1) mit einer Anleitungsseite (K23) | Hauptweg des Leitbilds: 3–5 statt 8 Tipps (V2, V4, V17, V32). Ohne sie verfehlen wir das eigene Soll „≤ 3 Tipps“ (P1) | L |
| 2 | **„Zur Einkaufsliste“ auf der Rezeptseite** mit Portionen und Zutaten-Abwahl (K6 + K7) | ReciMe-Schnellaktion (B25/B31, V14) und Paprika-Stärke (B41, V35). Schließt die Lücke „ein Rezept ohne Plan“ | M |
| 3 | **Zwischenablage-Banner auf Start + Einfügen in einem Tipp** (K1 + K2) | B22 in 6 Videos. Senkt den Link-Weg von 8 auf 6 Tipps und im Programm von 5 auf 3 | S |
| 4 | **Fehlerweg „Trotzdem prüfen“** bei `noRecipe` (K3) | B23 „Review Import“ (V8–V12). Ein Fehlversuch endet sonst ohne Ergebnis | S–M |
| 5 | **Timer aus Zeitangaben im Kochmodus** (K9) | Meistgelobtes Kochmuster (Paprika B37, Pestle V12/V23, Zusammenfassung Empfehlung 5) | M |
| 6 | **Einkaufsliste teilen** als Text (K16 = R52) | Paprika B40 „Share“; ReciMe-Klage K16 | S |
| 7 | **Zutaten auf der Rezeptseite abhaken** (K8) | B25, B37 (V12, V33, V34) | S |
| 8 | **Sortieren** der Rezeptliste (neu / A–Z / Zeit) (K15) + Foto-Feld ohne Rückfrage (zwei Felder) | B19, B34 (V5, V32); spart 1 Tipp beim Foto | S |

Danach (später): Sicherung/Export (R63) noch vor Bewertung und Papierkorb, PDF (K14), Ausweichen auf die Webseite (K4), Browser (K5),
Ziehen im Plan (K17), Zutaten-Abschnitte (K13), Erinnerung vor Testende (K22).

Für das Soll: P1 (≤ 3 Tipps) bleibt ohne Punkt 1 „offen“. V1 bekommt den Vermerk „vorläufig bestätigt (Video 3, 6), Gegentest offen“.
V5 „Liste folgt dem Plan“ wird neu vorgeschlagen. In der Zusammenfassung ist Video 39 als Paprika zu berichtigen.
