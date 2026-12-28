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

---

# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten.
**Stand:** `claude/rezepte-leitbild`, Commit `0453f18dccf11178ae266d867536229a1ab32645`, verglichen mit `50f8c67e1`.

**Urteil: nicht bestanden, aber nahe dran.** Kein schwerer Mangel mehr, 4 mittlere, 12 kleine. N1, N3, N4, N5, N7 und N8 sind behoben, N2 und N6 nur zum Teil. Einer der vier mittleren (R2, bei Zeiten) ist durch den Umbau neu entstanden.

**Wie geprüft:** Eigene Zeilen in acht Sprachen geschrieben, bevor die Muster des Bauers angesehen wurden: 225 Zutatenzeilen und 85 Zeitangaben. Danach gezielt nachgelegt: 193 Zutatenzeilen, 136 Zeitangaben, rund 70 Einkaufsgruppen, 40 Personenangaben, 9 Angaben im Webseiten-Format, 14 ganze Rezepttexte, 26 Temperatur- und Zeitzeilen. Alles unter Linux mit den echten Dateien gerechnet, die Problemzeilen auch mit dem alten Stand. Ansichten nur gelesen. Die Zeilen sind nach üblicher Schreibweise verfasst, nicht aus echten Rezepten abgeschrieben.

**Prüflauf:** 52199355127 (Bau und Tests) und 52199400648 (Fotos) warten um 01:14 UTC noch auf einen Mac. **Ob die Ansichten übersetzen und die Tests auf dem Mac grün sind, ist offen.** Beim Lesen der geänderten Ansichten keinen Typ- oder Übersetzungsfehler gefunden; zwei verdächtige Stellen (gleicher Name für Rückfrage und Funktion, Liste der startbaren Timer) als Nachbau übersetzt, in Ordnung.

## 1. Gezählt

| Frage | Ergebnis |
|---|---|
| Menge falsch gelesen und still als sicher geführt | erste Liste (225): keine falsche Zahl; 2 Zeilen ohne Menge gelten als sicher („le jus d'un citron“, „l EL Senf“). Nachgelegt: alle Formen „1 … und eine halbe“ in ES, PT, FR, IT, PL (R1), Schrägstrich-Spannen bis 10 (R2), Temperaturzeilen (R4) |
| Einheit nicht erkannt, Text bleibt richtig stehen | 18 Zeilen (K1) |
| Falsch zusammengezählt (Einkauf) | 1 Gruppe: „Mehl“ + „Mehl, für Allergiker glutenfrei“ → 500 g Mehl, der Zusatz steht darunter (K2) |
| Falsche Menge nach Änderung der Personenzahl | nur R1, R2, R4; dazu bleibt „le jus d'un citron“ ohne Hinweis gleich (K3) |
| Falsche Kochzeit | erste Liste (85): 2 falsch, 1 ohne Timer; nachgelegt: R2 und K4 |

## 2. Mängel

### Mittel

| Nr. | Häufigkeit | Ablauf und Ursache | Lösung und Test |
|---|---|---|---|
| R1 „Eineinhalb“ hinter der Einheit (Rest von N2, schon vorher so) | auf Spanisch, Portugiesisch, Französisch und Italienisch übliche Schreibweise | „2 tazas y media de harina“ → 2 Tassen, Name „y media de harina“, gilt als sicher. Doppelte Personenzahl: „4 Tassen y media de harina“ statt 5. Ebenso „1 xícara e meia“, „1 kg e mezzo“, „1 tasse et demie“, „1 litre et demi“, „1 szklanka i pół“, „1 kg 500 de farine“. Im Einkauf eigene Zeile neben „harina“. Bei Zeiten ist dieselbe Form gelöst (`NumberReader.andHalf`), bei Mengen wird sie nicht benutzt (Ingredients.swift, `leading` nach `readUnit`) | Nach der Einheit `andHalf` lesen und dazurechnen. Beginnt der Name danach noch mit „y media“, „e mezzo“ … oder einer Zahl: nachfragen. Test: je Sprache eine Zeile, × 1 und × 2 |
| R2 „8/10 Minuten“ wird ein Bruch (bei Zeiten **neu durch den Umbau**) | auf Italienisch üblich („8/10 minuti“, „4/5 cucchiai“), auch in FR, ES, NL | „Lessare 8/10 minuti“ → Timer **48 Sekunden**; „5/10 min“ → 30 Sekunden; „2/3 minuti“ → 40 Sekunden. Der alte Stand hatte 10, 10 und 3 Minuten. Bei Mengen (schon vorher so): „4/5 cucchiai di olio“ → 0,8 EL, „5/6 Tomaten“ → 0,83, beides sicher. „10/12“ wird richtig nachgefragt. Ursache: Zahlen.swift, `fromDigits` nimmt jeden Nenner aus 2, 3, 4, 5, 6, 8, 10, 16 | Brüche nur 1/2, 1/3, 2/3, 1/4, 3/4, 1/8, 3/8, 5/8, 7/8, 1/5, 1/6, 1/16. Alles andere („4/5“, „5/6“, „8/10“) ist eine Spanne oder wird nachgefragt. Vor Minuten auch „2/3“ und „3/4“ als Spanne, vor Stunden als Bruch. Test: diese Zeilen |
| R3 Personenzahl aus „1“, „1 Springform“ (Rest von N6) | Kuchen, Brot und Gebäck von Seiten mit dem verbreiteten WordPress-Zusatz WP Recipe Maker, der die Angabe doppelt schreibt (als Zahl und als Text; [Beleg](https://github.com/the-artifabrian/quartermaster/issues/377), nicht an einer echten Seite abgerufen) | `["1","1 Springform"]` → **1 Portion, bekannt**, keine Rückfrage. Für 4 Personen eingeplant: aus 1 kg Quark werden wieder 4 kg. `["12","12 Muffins"]` → 12 Portionen, beim Einplanen für 4 nur ein Drittel. RecipeReader.swift `draft(from:)` nimmt den ersten lesbaren Eintrag, also die nackte Zahl. Der Test des Bauers prüft nur den einfachen Text | Gibt es einen Eintrag mit Wörtern, entscheidet nur dieser; die nackte Zahl gilt nur allein. Test: `["1","1 Springform"]` und `["12","12 Muffins"]` unbekannt mit Originalangabe, `["4","4 Portionen"]` = 4 |
| R4 Temperatur und Backzeit werden mit umgerechnet (schon vorher so) | Texte und Karten ohne Überschrift „Zubereitung“, auf denen unter den Zutaten „180 °C 60 Min.“ steht | „180 °C 60 Min.“ ist eine sichere Zutat mit Menge 180. Doppelte Personenzahl: „**360 °C** 60 Min.“; „350°F 25 min“ → 700; „Gasstufe 4“ → 8; „45 Min. bei 180 °C“ → 90 Min. Steht auch auf der Einkaufsliste. In den Schritten bleiben °C, °F und Gasstufe immer unverändert | Folgt auf die erste Zahl °, °C, °F, „Grad“, „F“, Minuten oder Stunden, oder steht „Gasstufe“, „Gas Mark“, „Stufe“ davor: keine Zutat, sondern Schritt; mindestens nie umrechnen und nicht einkaufen. Test: diese Zeilen, dazu ein ganzer Text ohne Überschrift |

### Klein

| Nr. | Punkt |
|---|---|
| K1 | Einheiten nicht erkannt: „Eßlöffel“ (alte Schreibung, häufig in alten Kochbüchern), „Pfd.“, „Tas.“, „Pr.“, „P.“, „T“, „t“, „c.“, „C“, „tblsp.“, „cuill.“, „łyż.“, „szkl.“, „etti“, „pond“, „250 gMehl“. Anzeige und Umrechnung stimmen, zählt aber nicht mit „EL“ zusammen. „1 Msp.“ wird als „1 Prise“ angezeigt |
| K2 | „Mehl, für Allergiker glutenfrei“ zählt mit „Mehl“ zusammen, weil „für“ als Verwendung gilt. Der Zusatz steht unter der Zeile. Wörter wie „glutenfrei“, „laktosefrei“, „vegan“, „ohne“ sollten immer trennen |
| K3 | „le jus d'un citron“, „le zeste d'un citron“ (mit Artikel) haben keine Menge und gelten als sicher; „l EL Senf“ vom Foto ebenso |
| K4 | Zeiten zu kurz oder zu lang: „three-quarters of an hour“ mit Bindestrich → 1 Stunde statt 45 Min. (neu, vorher kein Timer), „un'ora e tre quarti“, „une heure un quart“ und „1 Stunde 30“ → 1 Stunde, „3 Minuten 30 Sekunden“ → zwei Timer. Kein Timer: „hora y media“, „20'“, „eine knappe Stunde“, „przez godzinę“ |
| K5 | **Sicherung:** Die App nennt sie „Alle Rezepte sichern“ (Englisch „Back up all recipes“), darunter „Als Textdatei, lesbar in jeder App“. Dass Fotos, Kochbücher und Plan fehlen und es kein Zurückspielen gibt, sagt sie **nicht**. Klein nur, weil beim Handywechsel das iPhone-Backup greift. Ein Satz genügt: „Ohne Fotos, Kochbücher und Plan. Zum Aufheben, nicht zum Zurückspielen.“ |
| K6 | „Alle Daten löschen“ räumt die zuletzt erzeugte Sicherungsdatei im Zwischenspeicher nicht weg (Components.swift:199, ProfileView `deleteAll`); iOS löscht sie irgendwann selbst |
| K7 | Ältere gespeicherte Rezepte mit geratener Personenzahl (Vorgabe 2, oder 1 aus „1 Springform“) gelten als bekannt und werden weiter umgerechnet, ohne Hinweis. Betrifft nur, wer die App vor diesem Stand benutzt hat; abhelfen kann man nur unter „Bearbeiten“ |
| K8 | „Portionenzahl unbekannt. Mengen wie im Original.“ sagt nicht, dass man sie unter „Bearbeiten“ nachtragen kann |
| K9 | „Für eine Springform (26 cm)“ (Zahlwort) wird eine Zutat mit Rückfrage; mit „1“ richtig |
| K10 | „Allergiehinweis: enthält Nüsse und Ei“ und „Contains: gluten, egg, milk“ unter den Zutaten werden eine sichere Zutat und landen auf der Einkaufsliste. Geht nicht verloren |
| K11 | „Kartoffeln, mehligkochend“ steht im Gang Vorrat (wegen „mehl“) |
| K12 | Rückfragen, die nicht nötig wären: „2 Dosen Kichererbsen à 240 g Abtropfgewicht“, „1 Dose passierte Tomaten 400 g“, „Farina 00 250 g“, „evtl. 1 EL Honig“ |

## 3. N1 bis N8

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 Zeiten mit Bruch | **behoben**, neuer Fehler R2 | „1/2 Stunde“ 30 Min., „1 1/2 hours“ 90, „3/4 Std.“ 45, „1½“, „anderthalb“, „1:30 Std.“, „1h30“, „mezz'ora“, „półtorej godziny“. Der Knopf nennt die gelesene Dauer und darunter den Wortlaut |
| N2 Zahl nicht am Anfang | **teilweise**: R1, R4 | „ca. 1,5 kg“, „environ 600 g“, „Uova 3“, „Latte intero 200 ml“, „Zucchine 2-3“, „Saft einer halben Orange“ richtig, auch × 2. „1 Eigelb + 1 EL Milch“, „je 1 TL …“, „2O0 g“, „I/2 l“ werden nachgefragt |
| N3 Zusätze und Allergene | **behoben**, Rest K2 | glutenfrei, laktosefrei, vegan, eifrei, milchfrei, ungesalzen in Klammern, nach Komma und vor dem Wort: in allen Sprachen getrennt |
| N4 Dose | **behoben** | „1 Dose Tomaten (400 g)“, „300 g Tomaten“ und „1 Dose Tomaten“ bleiben getrennt mit Vermerk, Gang Vorrat |
| N5 Spannen | **behoben** | „2-3“ × 2 = „4–6“; Einkauf 2–3 + 4 = 6–7 |
| N6 Personenzahl | **teilweise**: R3 | „1 Springform“, „12 Muffins“, „24 cookies“, „1 loaf“ allein: unbekannt mit Rückfrage; „4-6 Personen“, „serves 12“, „Für zwei Personen“ richtig |
| N7 Zwei gleiche Timer | **behoben** im Code | nach Schritt und Stelle erkannt (CookTimers `startable`), Schritt in Zeile und Mitteilung |
| N8 Datenschutz-Datei | **behoben** | CA92.1 und C617.1 vorhanden, Test liest die Datei im Bündel |

## 4. Weitere Schwerpunkte

- **Drei richtiggestellte Tests: berechtigt.** `testCanAsksForSize`, `testTwoCansStayTwoCans` (früher `testTwoCansDoubleTheAmount`) und `testCountTimesSize` schrieben das in N4 beanstandete Verhalten fest. Die neuen Erwartungen prüfen mehr als vorher (Zahl, Einheit, Größe, Name). Keiner entfernt: 139 alte bleiben, 37 neue in `ZeilenTests.swift`.
- **Unbekannte Personenzahl:** Rückfrage mit Originalangabe, „Weiß ich nicht“ gilt; Plan und Einkauf rechnen dann nicht um. Nachtragen passt bereits geplante Einträge an.
- **Löschen:** Rezept verschwindet auch aus Plan, Einkauf und Timern, mit Nachfrage; Kochbuch löschen lässt Rezepte stehen, Speicherfehler wird jetzt gemeldet. Rest K6.
- **Ohne KI-Adresse:** entfällt weiter, die App hat keine KI. Beispielrezepte gibt es nur über Startargumente für Bildschirmfotos, nie als eigenes Ergebnis.
- **Temperaturen** in Schritten (°C, °F, Umluft, Gasstufe) bleiben wörtlich und werden nie als Zeit gelesen; nur R4.
- **Was das Gerät verlässt:** unverändert; die Sicherung geht nur über das Teilen-Blatt des Nutzers.
- `check_strings.py`: „Übersetzungen OK“.
- **Verlorene Funktionen:** keine gefunden.

## 5. Nicht prüfbar

Mac: Bau und 176 Tests. iPhone: Kameraabbruch und gesperrte Kamera, Texterkennung an echten Karten und Spalten, Teilen-Blatt der Sicherung, zwei Timer bei gesperrtem Bildschirm. Fotos: noch keine.

## 6. Für alle Apps

Wer Zahlen liest: „8/10 minuti“ (Spanne, kein Bruch) und „1 taza y media“ in die Tests. Wer Rezeptdaten von Webseiten liest: Personenzahl als Liste aus Zahl und Text.

---

# 28.12., Funktion nach Lauf 2

Frischer Blick auf den Umbau, nichts gebaut. Nur Funktion, keine Design-Noten. Geprüft: R1 bis R4, K1 bis K12, neue Fehler.
**Stand:** `claude/rezepte-leitbild`, Commit `728a185c0f34a6343257e66831233ec122ffabea`, verglichen mit `0453f18dc`.

**Urteil: Funktion am Quelltext bestanden.** 0 schwer, 0 mittel, 11 kleine Restpunkte. R1 bis R4 sind behoben. Die Freigabe hängt noch am Mac: **Lauf 52202368454 wartete um 01:32 UTC weiter auf einen Mac.** Ob die Ansichten übersetzen und die 193 Tests grün sind, ist offen. Der Prüfzweig `b6f834025` enthält denselben App- und Kern-Stand.

## 1. Erste Messung mit neuen Zeilen

Geschrieben, bevor Bericht, Muster und Tests angesehen wurden. Zeilen sind selbst verfasst, nicht aus echten Rezepten abgeschrieben.

| Liste | Ergebnis |
|---|---|
| 104 schwierige Zutaten, 8 Sprachen („einhalb“, Schrägstrich, Grad und Minuten im Namen) | **1 Zahl still falsch** („7/8 fette di pancetta“ → 0,875). 3 Zeilen gelten ohne Menge als sicher („kilo y medio de mejillones“, „litr i pół rosołu“, „tweeënhalve eetlepel suiker“). 3 sind mehrdeutig und werden als Bruch gelesen („3/4 Karotten“, „2/3 Zehen“, „3/4 foglie“). 25 werden nachgefragt, meist Schrägstrich-Mengen |
| 30 Temperaturen, Gasstufen, Zeiten zwischen den Zutaten | 30 von 30 richtig: nicht umgerechnet, nicht als Zutat |
| 57 Zeitangaben | 46 richtig, 11 anders als erwartet, alle zu kurz außer einer konstruierten Zeile („Gas Stufe 3 1/2 Stunde“ → 3½ Stunden). Siehe L1, L2 |
| 28 Portionsangaben von Webseiten | keine falsch; 2 unnötig als unbekannt gefragt („für 4“, Zahl als eigenes Datenfeld) |
| Einkauf: 16 neue Gruppen und alle Gruppen vom letzten Mal | nichts Falsches mehr zusammengezählt; Allergie-Zusätze bleiben immer getrennt |

Die 85 + 136 Zeiten und rund 420 Zutaten vom letzten Mal nochmals gerechnet: keine Zeile schlechter als vorher.

**Fragt die App zu oft?** Nein. 125 gewöhnliche, saubere Zeilen in acht Sprachen: **2 Rückfragen (1,6 %)**, beide sinnvoll (Dose ohne Größe). Auffällig bleibt nur, dass jede Zeile mit „nach Geschmack“, „q.b.“, „to taste“ oder „etwas“ gefragt wird (10 von 10, auch früher schon so). In italienischen Rezepten sind das oft zwei bis drei Fragen je Rezept, siehe L6.

## 2. R1 bis R4 und die kleinen Punkte

| Punkt | Ergebnis |
|---|---|
| R1 „y media“ nach der Einheit | **behoben**, auch × 2 („2 tazas y media“ → 5 Tassen); bei unbekanntem Gefäß („1 vaso y medio“) Rückfrage |
| R2 Schrägstrich | **behoben**: „8/10 minuti“ 8 Min., „15/20 Min.“ 15 Min.; „4/5 cucchiai“, „5/6 pomodorini“ werden nachgefragt |
| R3 Personenzahl | **behoben**: `["1","1 Springform"]`, `["24","24 mini muffins"]` unbekannt mit Originalangabe, `["4","4 people"]` = 4 |
| R4 Temperatur als Zutat | **behoben** in allen acht Sprachen; im Text wird daraus ein Schritt, bei Webseiten bleibt die Zeile wörtlich stehen und wird nicht gekauft |
| K1, K2, K3, K5, K6, K8, K9, K10, K11, K12 | behoben. Der Satz zur Sicherung sagt in allen acht Sprachen, dass Fotos, Kochbücher und Plan fehlen und nichts zurückgespielt wird |
| K4 Zeiten | die genannten behoben, Rest L1 |
| K7 alte Rezepte | behoben durch Hinweis, siehe L7 |

## 3. Kleine Restpunkte

| Nr. | Punkt |
|---|---|
| L1 | Halbe hinter der Einheit bei Minuten und in Sonderformen: „2 minuti e mezzo“, „10 minutes et demie“, „dez minutos e meio“ ohne die halbe Minute; „Zwei Stunden und eine halbe“ → 2 Std.; „1 hora e 45“ → 1 Std.; „one-and-a-half hours“ mit Bindestrichen → 30 Min. Der Knopf nennt die Dauer vor dem Start |
| L2 | „2/3 ore“, „2/3 heures“ (meist „zwei bis drei Stunden“) → 40 Min. Folgt der Empfehlung der letzten Nachprüfung; besser: vor Stunden in der Mehrzahl („ore“, „heures“) als Spanne lesen, „2/3 d'heure“ und „2/3 Stunde“ als Bruch |
| L3 | **Neu:** „1 kg 405 Mehl“ → 1,405 kg, „1 l 100 % Apfelsaft“ (mit Leerzeichen vor %) → 1,1 l „% Apfelsaft“, beides sicher. „405er“, „100%“ und „3,5 %“ sind richtig. Nur anhängen, wenn danach „de“, „di“, „d'“ oder g/ml folgt |
| L4 | **Neu:** Eine Zutat, die mit einer Zeit beginnt („2 Std. eingeweichte Cashews“), gilt als Zeitangabe. Sie bleibt sichtbar, fehlt aber auf der Einkaufsliste, ohne Hinweis |
| L5 | „kilo y medio de …“, „litr i pół …“, „tweeënhalve …“ und „7/8 fette“ siehe oben. „mezzo chilo“, „półtora litra“, „półtora kilograma“: Zahl richtig, Einheit bleibt im Namen |
| L6 | „Sale q.b.“, „Salz nach Geschmack“: Rückfrage „Welche Menge?“ ist überflüssig, wenn die Zeile keine Ziffer enthält |
| L7 | „Diese Portionenzahl war vielleicht nur geschätzt“ erscheint auch bei richtigen alten Rezepten für 1 oder 2 Personen. Vorsichtig formuliert, verschwindet nach einmal „Bearbeiten“ und „Sichern“, ändert nichts, betrifft nur Rezepte aus älteren Ständen |
| L8 | „1 EL Honig“ + „evtl. 1 EL Honig“ → „ca. 2 EL Honig“; das „evtl.“ geht verloren |
| L9 | „1 cucharada y media cebolla“ (ein Löffel und eine halbe Zwiebel) → 1,5 EL Zwiebel; „1 cup and half an onion“ ebenso. Seltene Schreibweise |
| L10 | „5–10′ anbraten“ nimmt den oberen Wert (10 Min.), sonst gilt der untere |
| L11 | „300 g circa di ricotta“ behält „circa di“ im Namen; „Contains nuts“ ohne Doppelpunkt gilt als Zutat |

## 4. Geänderte Erwartungen

**Zehn eigene des Bauers:** Neun sind berechtigt, eine ist unschädlich.

| Änderung | Urteil |
|---|---|
| Sieben Mengen mit Schrägstrich: Rückfrage statt Spanne | berechtigt. „5/6 cup“ kann ein Bruch sein; nachfragen ist sicherer. Nicht verschwiegen |
| „2 c. flour“ bleibt wörtlich | berechtigt. „c.“ heißt je nach Sprache Tasse oder Löffel; Zahl und Umrechnung stimmen, nur zählt es nicht mit „cup“ zusammen |
| „1/2 minuto“ = 30 Sekunden | berechtigt, echter Bruch |
| „3 min. gereifte Bananen“ gestrichen | als Zeile künstlich, die Streichung verdeckt aber eine echte, seltene Lücke (L4) |

**Acht in `ZeilenTests.swift`:** alle berechtigt, keine Abschwächung.

| Zeile | Neu | Urteil |
|---|---|---|
| „1 Msp. Muskat“ | Msp. statt Prise | richtig, das Wort des Rezepts bleibt |
| „le zeste d'un citron“ | 1 | richtig |
| „Farina 00 250 g“ | 250 g | richtig; dazu folgerichtig aus der Liste „unsicher“ entfernt |
| „un etto di prosciutto“ | 100 g | richtig |
| „evtl. 2 EL Zucker“, „eventuell 1 Chili“ | gelesen | richtig, „evtl.“ bleibt im Rezept sichtbar (Einkauf L8) |
| „12/15 Minuten“ | Timer 12 Min. | richtig, gleiche Form wie „8/10 minuti“ |

Kein Test entfernt: 139 + 37 alte, 17 neue.

## 5. Nicht prüfbar

Mac: Bau und Tests (Lauf wartet). Fotos: keine vom neuen Stand; Lauf 52199400648 zeigt noch Lauf 1. iPhone: Kamera, Texterkennung, Teilen-Blatt, Timer bei gesperrtem Bildschirm. In den geänderten Ansichten beim Lesen kein Übersetzungsfehler gefunden. `check_strings.py`: „Übersetzungen OK“.
