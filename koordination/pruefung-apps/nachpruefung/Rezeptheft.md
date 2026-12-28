# Nachprüfung Rezeptheft (Store-Name CookTab): Funktion, 28.12.2026

**Stand:** Zweig `claude/rezepte-leitbild`, Commit `50f8c67e10038e487350766c112bd8a55aa473dc`. Erste Prüfung dieser App; der Prüfer hat nichts gebaut. Nur Funktion, keine Design-Noten.

**Urteil: nicht bestanden.** 2 schwere, 6 mittlere, 12 kleine Mängel. Einkaufs-Rechnung, Zeitgeber im Hintergrund, Gratis-Grenze, Verhalten ohne Netz und Umgang mit Links sind in Ordnung. Nicht in Ordnung ist das Lesen häufiger Schreibweisen: „1/2 Stunde“ wird ein Zeitgeber von 2 Stunden, „ca. 500 g“ und „Spaghetti 320 g“ werden beim Umrechnen nicht mitgerechnet.

**Wie geprüft:** Quelltext gelesen. Unter Linux die echten Dateien Ingredients, RecipeReader, StepTimes, StepIngredients, ReviewQuestion, Aisle, Mehrzahl, WordForms sowie `IngredientFormat` und `ShoppingProgress` übersetzt (Texte und Sprachwahl nachgebaut) und mit rund 100 eigenen Zeilen gerechnet. Ansichten, Mitteilungen, Texterkennung, Datenablage und Kauf nur gelesen. **Zu diesem Stand gibt es keinen Prüflauf auf GitHub.** Alle Commits seit dem letzten grünen Lauf (50080951639, 17.12., Commit d30878ec1) tragen „[skip ci]“, mehrere „ungetestet“; ob dieser Stand baut, ist offen.

Pfade ohne Angabe: `Apps/Rezeptheft/Sources/`.

## 1. Mängel

### Schwer

| Nr. | Häufigkeit | Ablauf und Ursache | Lösung und Test |
|---|---|---|---|
| N1 Zeitgeber mit Bruch falsch | täglich möglich, in englischen Rezepten Standard | Gerechnet: „1/2 Stunde köcheln“ → **2 Stunden**; „Bake 1 1/2 hours“ → **2 Stunden** statt 1:30; „3/4 Std. backen“ → **4 Stunden**. Der Knopf im Kochmodus heißt dann „2 Stunde“. Wer ihm vertraut, lässt das Essen anbrennen. `StepTimes` (Logic/StepTimes.swift, Muster `number`) kennt nur ½ ¼ ¾ und setzt nach dem Schrägstrich neu an. Die Gesamtzeit beim Text-Import nutzt dieselbe Stelle. Mengen lesen Brüche richtig, nur Zeiten nicht | „a/b“ und „1 a/b“ lesen, dazu ⅓ ⅔; Treffer direkt nach „/“ verbieten. Test: 1/2 Stunde = 1800, 1 1/2 hours = 5400, 3/4 Std. = 2700, je Sprache |
| N2 Zahl nicht am Zeilenanfang | sehr häufig („ca.“, „etwa“, „about“, „circa“, „environ“); „Name + Menge“ ist auf italienischen Seiten üblich (Annahme aus Erfahrung, hier nicht abgerufen) | Gerechnet: „ca. 500 g Kartoffeln“, „etwa 200 ml Milch“, „about 2 cups milk“, „Spaghetti 320 g“, „Uova 4“, „Mehl: 500 g“, „Saft von 2 Zitronen“ haben **keine Menge**. Rezept für 8 statt 4 Personen: Alles verdoppelt sich, diese Zeilen nicht, ohne Hinweis im Rezept. Einkauf: „200 g Mehl“ und „ca. 300 g Mehl“ bleiben zwei Zeilen ohne Vermerk. Beim Prüfen steht nur klein „ohne feste Menge · wird so übernommen“, obwohl eine Menge dasteht; die Zeile gilt als sicher (Logic/Ingredients.swift:218-219) | „ca./etwa/about/circa/environ/około/ongeveer“ vor der Zahl überspringen und als „ca.“ behalten; Menge am Ende lesen („Name 320 g“, „Name: 500 g“, „Uova 4“). Enthält eine Zeile ohne Menge eine Ziffer, nie als sicher werten, sondern nachfragen. Test: diese Zeilen, dazu Umrechnen × 2 |

### Mittel

| Nr. | Häufigkeit | Ablauf und Ursache | Lösung und Test |
|---|---|---|---|
| N3 Zusatz nach Komma fehlt auf der Einkaufsliste (Allergie) | regelmäßig bei Unverträglichkeit | Gerechnet: „200 g Mehl, glutenfrei“ → Liste „200 g **Mehl**“; mit „300 g Mehl“ → „500 g Mehl“. „200 ml Milch, laktosefrei“ + „300 ml Milch“ → „500 ml Milch“. „Tomaten, getrocknet“ + „Tomaten“ → 500 g Tomaten. „200 g Nudeln (glutenfrei)“ + „100 g Nudeln“ → 300 g glutenfrei. Auch der Vorrat „Mehl“ blendet „Mehl, glutenfrei“ aus. Aus der Zeile „200 ml Sahne, Salz, Pfeffer“ wird „Sahne“. `shoppingName` (Ingredients:664) und `key` (:418) schneiden alles nach dem Komma weg. Im Rezept selbst steht der Zusatz richtig | Nur bekannte Zubereitungswörter wegschneiden (gehackt, gewürfelt, fein …), alles andere behalten und in den Schlüssel nehmen. Test: diese Paare bleiben getrennt und zeigen den Zusatz; „Zwiebel, fein gewürfelt“ weiter „Zwiebel“ |
| N4 Dose verschwindet | häufig (Tomaten, Mais, Thunfisch) | „1 Dose Tomaten“, Antwort „400 g“ → „400 g Tomaten“, Gang Gemüse. Mit „300 g Tomaten“ für den Salat → „**700 g Tomaten**“ frisch. Ebenso ohne Rückfrage „2 Dosen à 400 g Tomaten“ → „800 g Tomaten“; „1 Glas Rotkohl“ → „250 g Rotkohl“ beim Gemüse. Logic/ReviewQuestion.swift `make`, Ingredients:203-209 | Gebinde im Namen halten („2 Dosen Tomaten (je 400 g)“ bzw. „Tomaten aus der Dose“), Gang Vorrat, nicht mit Frischem zusammenzählen. Die Tests `testCanAsksForSize`, `testTwoCansDoubleTheAmount`, `testCountTimesSize` schreiben heute das falsche Verhalten fest und müssen mit |
| N5 Spanne unsichtbar | häufig | „2–3 Knoblauchzehen“ steht überall als „3“, „200–250 g Mehl“ als „250 g“, ohne Hinweis beim Prüfen, im Rezept und beim Teilen. Der obere Wert ist für den Einkauf vernünftig, im Rezept verändert er die Vorlage | Unteren und oberen Wert merken, im Rezept „2–3“ zeigen (umgerechnet „4–6“), Einkauf mit oberem Wert. Test: Anzeige × 1 und × 2 |
| N6 Personenzahl aus „1 Springform“ | häufig bei Kuchen und Blechen | Gerechnet: „1 Springform (26 cm)“, „1 Kuchen“, „1 Blech“ → **1 Portion, ohne Hinweis**; „Springform 26 cm“ → **26**; „100 Plätzchen“ → 50. Beim Einplanen gilt die Haushaltsgröße (PlanView:580): Für 4 Personen kommt der Kuchen vierfach auf die Einkaufsliste, 1 kg Quark wird 4 kg. RecipeReader:239-244 | Nur Zahlen übernehmen, die neben einem Portionswort oder allein stehen; sonst „unbekannt“ mit dem vorhandenen Hinweis, beim Einplanen Faktor 1. Test: diese fünf Angaben |
| N7 Zweiter gleicher Zeitgeber lässt sich nicht starten | regelmäßig (Nudeln 10 Minuten, Soße 10 Minuten) | CookModeView:370-371 blendet den Startknopf aus, wenn im selben Rezept ein Zeitgeber mit gleicher Beschriftung läuft oder abgelaufen und nicht weggetippt ist. Der zweite Schritt hat dann keinen Knopf. Verschiedene Zeiten laufen richtig nebeneinander | Nach Schritt und Stelle statt nach Beschriftung erkennen; Schrittnummer in Zeile und Mitteilung nennen. Test: zwei Schritte mit „10 Minuten“ → zwei Zeitgeber |
| N8 Apples Datenschutz-Datei | jedes Einreichen | `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Es fehlt Datei-Zeitstempel mit **C617.1**: Der Kern liest Zeitstempel (PhotoCore AI/ResultCache.swift:40, 41, 62, 65) und bringt keine eigene Datei mit | Eintrag ergänzen (wie GainPlate). Test: Prüfung der Datei im Bündel |

### Klein

| Nr. | Punkt |
|---|---|
| K1 | Gemischte Obergrenze: „1–1½ TL Salz“ → 1 · „½ TL Salz“, verdoppelt „2 ½ TL Salz“ statt 3; ebenso „1-1 1/2 cups“ |
| K2 | Bruchstrich ⁄ (U+2044, manche Webseiten): „1 1⁄2 tsp“ → 1 · „1⁄2 tsp salt“; verdoppelt falsch |
| K3 | Zweite Menge in der Zeile wird nicht mitgerechnet: „2 EL Öl + 1 EL für die Form“, „4 EL Zucker und 2 EL Honig“, „150 g + 50 g Butter“, „1 kg 200 g“ |
| K4 | Nicht erkannte Einheiten: „gehäufter EL“, „gestr. TL“, „Essl.“, „Dose/n“, „1 (14 oz) can“, „stick“, „quart“, „pint“, „Viertelliter“. Der Text bleibt vollständig, aber ohne Zusammenzählen und Einheitenwechsel |
| K5 | Texterkennung: „1OO g Mehl“ → „1 OO g Mehl“, „l00 g Mehl“ ohne Menge, beides ohne Markierung. Die Sicherheit, die Apple mitliefert, wird nicht genutzt (Importer:162). Stehen Mengen in eigener Spalte, werden „250 g“ und „Mehl“ zwei Zutaten |
| K6 | Text ohne Titel: Die erste Zutat ohne Maßeinheit („4 Eier“) wird Titel und fehlt bei den Zutaten. Sichtbar, aber leicht zu übersehen |
| K7 | „Für 12 Stück“ im Text wird eine Zutat, die Portionszahl bleibt unbekannt (mit Hinweis) |
| K8 | Zwischenüberschriften der Zutaten im Text („Für den Teig:“) fallen weg, bei Links die Namen der Schritt-Abschnitte („Boden“). Die Zutaten selbst bleiben (RecipeReader:536) |
| K9 | Tasse immer 236,6 ml (US), auch deutsche Tasse und Szklanka; „1 Tasse Mehl“ zeigt metrisch „235 ml Mehl“. TL + EL ergibt „20 ml Salz“; amerikanisch „8,45 Tassen Wasser“, „0,12 TL Salz“ |
| K10 | „Saft von 1 Zitrone“ steht bei Getränken und zählt nicht mit „2 Zitronen“ |
| K11 | „eine halbe Stunde“, „anderthalb Stunden“, „1:30 Stunden“ haben keinen Zeitgeber; „1h30“ wird 1 Stunde; über 24 Stunden keiner |
| K12 | Verweigerte oder gestörte Kamera schließt ohne Meldung; keine Sicherung aller Rezepte aus der App heraus, nur Teilen einzelner. APP.md nennt eine Teilen-Erweiterung, die es nicht gibt |

## 2. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Übernahme aus Link | teilweise | Titel, Zeit (PT1H30M = 90), Schritte und einfache Mengen richtig; N2, N5, N6 |
| Übernahme aus Text | teilweise | Überschriften, „Für 4 Personen“, umbrochene Zeilen richtig; N2, K6–K8 |
| Übernahme aus Foto | Logik teilweise, Erkennung am Gerät offen | K5 |
| Mengen und Brüche | bestanden | ½, 1½, 1 1/2, 3/4, 1/8 l, 1.500 g, 1 500 g, 1,500 kg, 2 x 400 g, eine halbe, anderthalb |
| Unsichere Stellen sichtbar | nicht bestanden | „etwas Feta“ wird gefragt; N2 und K5 gelten als sicher |
| Umrechnen Personen | bestanden für erkannte Mengen | 1/8 l × 2 = ¼ l, 3 Zehen × 2 = 6, 200 g × 2 = 400 g. Hinweis, dass Mengen im Schritttext für die alte Zahl gelten: vorhanden |
| Umrechnen Einheiten | bestanden | 500 g = 1,1 lb, 1 Pfund = 500 g, 2 Tassen = 475 ml, 1,5 kg = 3,31 lb; Rest K9 |
| Einkaufsliste | Rechnung bestanden, Benennung nicht | 0,5 l + 700 ml = 1,2 l; 1 EL + 2 TL + 100 ml Öl = 125 ml; 1 lb + 500 g = 954 g; 1 + 2 + 3 Eier = 6; g und EL bleiben getrennt mit Vermerk; Rest nach Abhaken 5 − 2 = 3 und 1,2 kg − 700 g = ½ kg. N3, N4 |
| Zeitgeber im Hintergrund, mehrere | im Code bestanden, Ausnahme N1 und N7 | Endzeit gespeichert, Mitteilung je Zeitgeber, überlebt Schließen; Hinweis bei abgeschalteten Mitteilungen |
| Allergie und Haltbarkeit | keine Aussagen gefunden | nur N3 |
| Urheberrecht bei Links | bestanden | lädt nur die eine Seite und ihr Bild, Quelle steht am Rezept und beim Teilen, nichts wird veröffentlicht |
| Nichts geht verloren | bestanden im Code | Abbrechen fragt nach, gescheitertes Speichern lässt den Entwurf offen; Kochbuch löschen lässt Rezepte stehen. Umbenennen und Löschen eines Kochbuchs melden einen Speicherfehler nicht |
| Gratis-Grenze | bestanden | 5 Importe je Woche, gezählt erst beim Speichern (AddRecipeSheet:604); Fehlversuche zählen nicht |
| Ohne Netz | bestanden | eigene Meldung, nichts gezählt |
| Ohne KI-Adresse | entfällt | keine KI, kein Proxy; kein Beispiel als eigenes Ergebnis möglich |
| Was das Gerät verlässt | bestanden | Datenblatt und `docs/rezeptheft/privacy.html` stimmen mit dem Code überein; Kontaktangaben dort noch Platzhalter |
| Ladentext „ohne Abo“ | im Repo keine Ladentexte der App gefunden | die drei Sätze „Ohne Abo …“ in der App (deutsch gelesen) sind richtig |

**Verlorene Funktionen:** keine gefunden (verglichen mit d30878ec1). Teilen-Erweiterung und Widget wurden nie gebaut und sind auf Fassung 2 verschoben.

## 3. Übersetzung und Tests

- `check_strings.py`: „Übersetzungen OK“; Kameratext in allen 8 Sprachen vorhanden.
- Tests 57 → 139 seit dem letzten grünen Lauf. Gegenüber damals fehlt `testTitleBeatsIdButIdChoosesWithoutMatch` (alte Gerichtsbilder). Am 25. und 26.12. fielen weitere Zeichnungs-Tests mit der alten Bildsprache weg. Keine Abschwächung bei Mengen, Einkauf oder Zeitgebern gefunden.
- **Unter Linux gerechnet: 69 der 139 Tests, alle grün.** Die übrigen brauchen Apples Bausteine. Kein Test deckt N1, N2, N3, N6 oder N7 ab; bei N4 ist das falsche Verhalten festgeschrieben.

## 4. Foto-Motive

- `screenshots.txt` ist umfangreich vorbereitet: leer, alle Hauptseiten hell und dunkel, größte Schrift, Französisch und Polnisch. Alle dort genannten Startargumente gibt es im Quelltext.
- **Im Quelltext vorhanden, aber nicht in der Liste:** `link`, `plain`, `planSheet`, `emptyBook`, `meals`.
- **Ohne eigenes Motiv:** Text einfügen, Fehlermeldung beim Import, Rückfrage zur Dose, abgelaufener Zeitgeber, zwei Zeitgeber zugleich, Kochmodus mit Umrechnungs-Hinweis.
- Das Beispielfoto hat einen Lizenz-Eintrag.

## 5. Funde für alle Apps

- C617.1 fehlt auf diesem Zweig in jeder App außer GainPlate.
- Wer Zeiten oder Mengen aus Text liest: „1/2“, „1 1/2“, „ca.“ und „Name + Menge“ in die Tests nehmen.

## 6. Wartet auf Fotos, Mac oder iPhone

- **Mac:** ob dieser Stand baut und alle 139 Tests grün sind.
- **Fotos:** alle; es gibt noch keine.
- **iPhone:** Texterkennung an echten Kochbuchseiten (Spalten, Brüche), echte Links großer Rezeptseiten, Zeitgeber bei gesperrtem Bildschirm und Stummschaltung, Kauf mit Apple-Testkonto.
