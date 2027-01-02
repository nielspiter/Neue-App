# Wohnidee (Arbeitsname)

**Zweck:** Zimmer, Hausfassade oder Garten fotografieren, Stil wählen und Vorschläge für genau diesen Raum bekommen:
Farben, Möbel, Licht, Deko, mit Umsetzungsliste, grobem Preis und Fahrplan bis zum Nachher-Foto. Fenster, Türen und
Grundriss bleiben, wie sie sind. Leitbild: Home AI (HUBX), Abgleich AI Decor (`LEITBILD.md`).

**Zielgruppe:** Mieter und Eigentümer in Europa (DE, EN, FR, ES, IT, PT, NL, PL) vor Umzug, Renovierung oder Möbelkauf.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.wohnidee` (Vorschlag) |
| Proxy-ID | `interior` (`proxy/src/recipes/interior.ts`, neu) |
| Abos | `wohnidee.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `wohnidee.premium.monthly` (5,99 €); kein Wochenabo (Messlatte A4) |
| Gratis | 3 Vorschläge; Farbe testen, Möbel stellen, eigene Räume und Schritte, Einkaufsliste, Ausgaben, Teilen ohne Abo |
| Aufbau | klassische Leiste mit vier gleich breiten Feldern ohne Kamera-Knopf (`.classic`), Begrüßung in der App (`EinstiegView`: ein Zimmer in drei Etappen) → eine Frage unter einem Beispiel-Schlafzimmer (`FrageView`, zwei große Flächen) → sofort erstes Foto, eigene Bezahlseite (`EtapioPaywall`: Küche mit drei Schritten und Preisen), Analyse ruhig, ohne Kamerarahmen, eigenes Profil mit Feldern für die Gratisvorschläge zuerst |
| Farben | Weiß und kühles Grau. Ultramarin `#2B3BE8` = erledigt (und der Knopf, der erledigt), Schwarz = jetzt dran, gewählt, Hauptknöpfe, Grau mit Zahl = kommt noch, ganz hell = bleibt übrig; Schrift Schibsted Grotesk (OFL, `Resources/Fonts`) |
| Bereiche | Start (ein Raum groß, ein Schritt, ein Knopf) · Räume · Fahrplan (Schritte und Einkauf) · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache (Wie das iPhone + 8) |

## Eigener Nutzen (Apple 4.2 und 4.3)
- **Die Schritte im eigenen Foto** (Markenzeichen): Nummern liegen dort im Raumfoto, wo etwas geschieht. Die KI schätzt die Stelle (`spot` im Proxy-Rezept), der Nutzer kann sie verschieben oder selbst setzen.
- **Beispielzimmer, das sich mit jedem Schritt ändert** (`Beispielraum`, `BeispielZimmer`): Vor dem ersten Foto zeigt Start das Beispielzimmer; ein Feld der Strecke antippen zeigt es nach diesem Schritt mit Preis. „Beispiel ›“ öffnet den ganzen Beispiel-Vorschlag. Sechs Bilder im selben Ausschnitt, immer als Beispiel beschriftet.
- **Beispielstück am Schritt** (`Musterstueck`): Neben der Beschreibung steht ein Ausschnitt aus dem fertigen Beispielzimmer (Vorhang, Couchtisch, Papierleuchte, große Pflanze), nur wenn der Schritt das Stück eindeutig nennt. Ins eigene Foto wird nichts gelegt außer Nummer und Farbprobe.
- **Budgetstrecke**: Die volle Breite ist das Budget. Ein Feld je Schritt, breit nach Kosten, blau mit Haken wenn erledigt; ohne bezahlten Preis zählt der obere geschätzte. So ist das helle Ende genau das, was laut Zeile darunter mindestens übrig bleibt.
- **Sicherheitshinweise am Schritt** (`Sicherheit.swift`): Strom, Kippen, Bohren, Leiter, Fassade, je nach Arbeit. Hängende Möbel haben immer den Bohrhinweis, auch flache.
- **Maße und Suche je Schritt** (`SchrittBlatt`): oben die Stelle im eigenen Foto mit der Strecke (nicht in größter Schrift), darunter worauf es ankommt, Suchwörter zum Kopieren (die App öffnet keinen Shop), eigene Maße und Notizen.
- **Bezahlter Preis beim Abhaken** (`BezahltBlatt`): fragt einmal bei Schritten, die etwas kosten; das Feld darf leer bleiben. Die Strecke darunter rechnet beim Tippen mit, ebenso beim Bearbeiten eines Schritts (`BudgetVorschau`).
- **Neues Foto vom Stand**: ersetzt während der Arbeit das erste Foto; ohne es heißt das alte Foto „Vor dem Start“.
- **Geschafft**: fertiger Raum groß als Vorhang aus echtem Vorher und Nachher. Eine berechnete Farbprobe heißt überall „Farbprobe“, nie „Nachher“.
- **Farbe testen**: Wand im eigenen Foto antippen, neue Farbe sehen, Licht und Schatten bleiben; Farbbedarf in Litern; Farbton und Liter gehen als Notiz in den Schritt zum Streichen und auf die Einkaufsliste, auch ohne Preis; fehlt so ein Schritt, fragt die App beim Sichern, ob sie ihn anlegen soll (`Farbziel.swift`). Läuft ohne Netz und ohne KI (`WallPaint.swift`). Auch weiße Wände werden an Decke und Wandecken begrenzt (geprüft an den gerechneten Prüfbildern in `Tests/Bilder` und am fotografischen Beispielzimmer; je nach Licht nicht immer mit einem Tipp); nachbessern mit weiteren Tipps, „Ausnehmen“ und dem Regler „Wie weit die Farbe reicht“ (0 % ist die engste, 100 % die weiteste Stufe; der Griff steht genau auf der Zahl, und ohne angetippte Wand gibt es keinen Regler). Dunklere oder sattere Gegenstände am Rand der Wand werden zurückgenommen. Lange scharfe Kanten (Deckenkante, Fensterrahmen, Heizkörper, Schrankseite) halten die Farbe auf, und jeder Punkt vergleicht sich mit der Wand direkt daneben; alte Flecken deckt der Anstrich zu. Grenzen: Hat die Decke denselben Weißton ohne sichtbare Kante, färbt sie mit; Zierleisten und Ziegelwände brauchen mehrere Tipps.
- **Möbel stellen**: Raum von oben im Maßstab, Abstände in cm, Überschneidungen und blockierte Tür in Rot (`RoomPlan.swift`).
- **Vorschlag mit Farbprobe**: Ist die Wand farbig und die Farbe im Vorschlag eindeutig, zeigt der Vorschlag sofort Vorher und neue Wandfarbe im eigenen Foto (das Schild sagt, dass nur die Wand gefärbt ist). Titel „5 Schritte zu …“, weil das Bild den Stil nicht zeigt; bei weißen Wänden tippt der Nutzer selbst.
- **Einkauf und Ausgaben**: aus den Schritten aller Räume, geordnet nach Art der Anschaffung mit Maß oder Menge, mit echtem Preis gegen das Budget.
- Vorschlag nur für diesen Raum: nennt, was bleibt; Raumart, Wunsch und Korrektur möglich; anderer Stil mit demselben Foto.
- Räume auch ohne Vorschlag anlegen. Nachher-Foto mit durchscheinendem altem Foto.
- Abgrenzung: Habgut (Hausrat für die Versicherung, gezeichneter Grundriss als Bild): Etapio zeigt das Zimmer nur im eigenen Foto; der Raum von oben ist hier bloß Werkzeug. Leichtraum (Ausmisten), Wandklar (Schimmel), Fundwert (Möbelwert): Etapio gestaltet, bewertet nicht.
- Nicht enthalten: ein von der KI umgestaltetes Bild des Raums (kostet je Bild, Entscheidung des Inhabers).

## Datenblatt
Raumfoto(s), bei „Stil aus einem Foto“ das Vorbild-Bild, Vorhaben, Raumart, Stil, Budget, Wohnsituation (Miete), Gegenstand bei „Ein Teil ändern“,
Wunsch, Korrekturen, Sprache und Land gehen beim Anfordern eines Vorschlags an den Proxy und von dort an die KI. Eine zufällige Gerätekennung geht nur an den Proxy (Begrenzung je Minute). Wir speichern davon nichts;
der KI-Dienst kann Anfragen kurz vorhalten.
Farbe testen, Möbel stellen, Einkauf und Ausgaben übertragen nichts. Genaue Liste im Code: `AppRecipe.scanContext`, Test `testOnlyListedValuesAreSent`.

## Neue Gestaltung zum Testen
„Start“ mit Raum in Arbeit gibt es zusätzlich als „Lot“ (`Sources/Views/Lot.swift`): das ganze Zimmer mit nur der Stelle des nächsten Schritts: Eine kleine Fahne sagt, was dort geschieht („Couchtisch ersetzen“, „Wand streichen“, „Neu hier: Pflanze“; wenn der Vorschlag es nicht sicher sagt, nur „Couchtisch“ oder „Nächster Schritt“), eine feine Linie führt zu ihm, ohne ihn zu verdecken. Davon getrennt darunter die Schrittleiste: ein gleich breites Feld je Schritt, darunter in Worten „2 von 5 erledigt“.
Nennt ein langer Schritt mehreres, steht das Erste als Titel und das Zweite als „Dazu gehört: …“ darunter. Zeigt das Foto einen alten Stand, öffnet das Schild „Vor dem Start“ mit Kamera das neue Foto (auch im Raum; in sehr großer Schrift eine eigene Zeile). Darunter steht das Geld in zwei Ebenen, beide in Textfarbe (kräftig der Betrag, darunter wofür): links, was dieser Schritt kostet, rechts, was nach allen Schritten (zum höheren Preis gerechnet) vom Budget übrig ist. Reicht es nicht, steht im selben Kasten darunter in Rot eine Aussage („Alle Schritte: mind. 30 € über dem Budget von 400 €“), die den Raum mit allen Schritten und Preisen öffnet; der Weg dorthin steht blau mit Pfeil darunter. Der Name öffnet das Blatt mit Maßen, Suche und Beispielstück;
die Preise der anderen Schritte stehen dort nach Antippen ihres Felds und im Fahrplan, „… von … bezahlt“ steht im Raum. Vor dem ersten Foto zeigt das Beispielzimmer alle Schritte als Preisschild (`Sources/Views/PreisMarken.swift`, `Sources/PreisAnordnung.swift`).
Umschalten: Profil, letzte Zeile, nur in Testversionen
(`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
Ebenfalls nur in der neuen Gestaltung (`Sources/Views/NeueZustaende.swift`): Kein Vorschlag aus dem Foto zeigt das Foto, den Grund und was hilft; der leere Fahrplan zeigt sich am Beispielzimmer.

## Eigene Bilder
Beispielzimmer (vorher und nach jedem der fünf Schritte), Schlafzimmer, Küche und die 16 Stil-Räume: Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026.
`marke/szenen/beispielzimmer.py` setzt die Schritte aufeinander: Jedes Bild übernimmt alles Unveränderte aus dem vorigen, darum springt nichts, und das Zimmer zeigt nur, was
die fünf Schritte nennen. `marke/szenen/beispielzimmer_fein.py` bessert danach einmalig Licht auf dem Boden, Lampenkabel, Palme und Flecken an der Wand nach.
Die Rohbilder liegen nicht im Repo. Die 16 Stil-Räume zeigen dasselbe Ausgangszimmer in jedem Stil;
Zuletzt färbt `marke/szenen/beispielzimmer_stil.py` die Kissen ab Schritt 2 zum Stil um und legt das fertige Zimmer als Bild zum Stil Japandi ab, damit Stilwahl und Ergebnis zusammenpassen (erst nach `stilbilder.py` aufrufen).
`marke/szenen/stilbilder.py` entfernt kleine Bildfehler und schreibt sie groß (1440 × 1080) und als Kachel (372 × 279). Die beiden Prüfbilder in `Tests/Bilder`
sind älter, selbst modelliert und mit Blender gerechnet; sie sind nicht in der App. In der App und im Store als Beispiel beschriften, nie als Kundenfoto.
