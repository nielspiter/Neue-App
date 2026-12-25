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
| Aufbau | klassische Leiste mit vier gleich breiten Feldern ohne Kamera-Knopf (`.classic`), Begrüßung in der App (`EinstiegView`: ein Zimmer in drei Etappen) → eine Frage unter dem Beispielzimmer (`FrageView`, zwei große Flächen) → sofort erstes Foto, eigene Bezahlseite (`EtapioPaywall`: Schlafzimmer mit drei Schritten und Preisen), Analyse ruhig, ohne Kamerarahmen, eigenes Profil mit Feldern für die Gratisvorschläge zuerst |
| Farben | Weiß und kühles Grau. Ultramarin `#2B3BE8` = erledigt (und der Knopf, der erledigt), Schwarz = jetzt dran, gewählt, Hauptknöpfe, Grau mit Zahl = kommt noch, ganz hell = bleibt übrig; Schrift Schibsted Grotesk (OFL, `Resources/Fonts`) |
| Bereiche | Start (ein Raum groß, ein Schritt, ein Knopf) · Räume · Fahrplan (Schritte und Einkauf) · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache (Wie das iPhone + 8) |

## Eigener Nutzen (Apple 4.2 und 4.3)
- **Die Schritte im eigenen Foto** (Markenzeichen): Nummern liegen dort im Raumfoto, wo etwas geschieht. Die KI schätzt die Stelle (`spot` im Proxy-Rezept), der Nutzer kann sie verschieben oder selbst setzen.
- **Beispielstück am Schritt** (`Musterstueck`): Tippt man im Vorschlag einen Schritt an, steht ein freigestelltes Beispielstück (Vorhang, Couchtisch, Papierleuchte, große Pflanze) an seiner Stelle im eigenen Foto; auf Start und im Schritt steht es neben dem Titel. Es kommt aus der App, nicht von der KI, ist immer als Beispiel beschriftet und erscheint nur, wenn der Schritt es eindeutig nennt; sonst bleibt es bei der Nummer.
- **Budgetstrecke**: Die volle Breite ist das Budget. Ein Feld je Schritt, breit nach Kosten, blau mit Haken wenn erledigt; ohne bezahlten Preis zählt der obere geschätzte. So ist das helle Ende genau das, was laut Zeile darunter mindestens übrig bleibt.
- **Maße und Suche je Schritt** (`SchrittBlatt`): oben die Stelle im eigenen Foto mit der Strecke (nicht in größter Schrift), darunter worauf es ankommt, Suchwörter zum Kopieren (die App öffnet keinen Shop), eigene Maße und Notizen.
- **Bezahlter Preis beim Abhaken** (`BezahltBlatt`): fragt einmal bei Schritten, die etwas kosten; das Feld darf leer bleiben. Die Strecke darunter rechnet beim Tippen mit, ebenso beim Bearbeiten eines Schritts (`BudgetVorschau`).
- **Neues Foto vom Stand**: ersetzt während der Arbeit das erste Foto; ohne es heißt das alte Foto „Vor dem Start“.
- **Geschafft**: fertiger Raum groß als Vorhang aus echtem Vorher und Nachher. Eine berechnete Farbprobe heißt überall „Farbprobe“, nie „Nachher“.
- **Farbe testen**: Wand im eigenen Foto antippen, neue Farbe sehen, Licht und Schatten bleiben; Farbbedarf in Litern; Farbton und Liter gehen als Notiz in den Schritt und auf die Einkaufsliste. Läuft ohne Netz und ohne KI (`WallPaint.swift`). Auch weiße Wände werden an Decke und Wandecken begrenzt (geprüft an den Beispielbildern; je nach Licht nicht immer mit einem Tipp); nachbessern mit weiteren Tipps, „Ausnehmen“ und dem Regler „Fläche im Foto“, der den gefärbten Anteil in Prozent zeigt. Dunklere oder sattere Gegenstände am Rand der Wand werden zurückgenommen.
- **Möbel stellen**: Raum von oben im Maßstab, Abstände in cm, Überschneidungen und blockierte Tür in Rot (`RoomPlan.swift`).
- **Vorschlag mit Farbprobe**: Ist die Wand farbig und die Farbe im Vorschlag eindeutig, zeigt der Vorschlag sofort Vorher und neue Wandfarbe im eigenen Foto (das Schild sagt, dass nur die Wand gefärbt ist). Titel „5 Schritte zu …“, weil das Bild den Stil nicht zeigt; bei weißen Wänden tippt der Nutzer selbst.
- **Einkauf und Ausgaben**: aus den Schritten aller Räume, geordnet nach Art der Anschaffung mit Maß oder Menge, mit echtem Preis gegen das Budget.
- Vorschlag nur für diesen Raum: nennt, was bleibt; Raumart, Wunsch und Korrektur möglich; anderer Stil mit demselben Foto.
- Räume auch ohne Vorschlag anlegen. Nachher-Foto mit durchscheinendem altem Foto.
- Abgrenzung: Habgut (Hausrat für die Versicherung, gezeichneter Grundriss als Bild): Etapio zeigt das Zimmer nur im eigenen Foto; der Raum von oben ist hier bloß Werkzeug. Leichtraum (Ausmisten), Wandklar (Schimmel), Fundwert (Möbelwert): Etapio gestaltet, bewertet nicht.
- Nicht enthalten: ein von der KI umgestaltetes Bild des Raums (kostet je Bild, Entscheidung des Inhabers).

## Datenblatt
Raumfoto(s), bei „Stil aus einem Foto“ das Vorbild-Bild, Vorhaben, Raumart, Stil, Budget, Wohnsituation (Miete), Gegenstand bei „Ein Teil ändern“,
Wunsch, Korrekturen, Sprache und Land gehen beim Anfordern eines Vorschlags an den Proxy und von dort an die KI. Wir speichern davon nichts.
Farbe testen, Möbel stellen, Einkauf und Ausgaben übertragen nichts. Genaue Liste im Code: `AppRecipe.scanContext`, Test `testOnlyListedValuesAreSent`.

## Eigene Bilder
16 Stil-Räume und das Beispiel (vorher, Zwischenstand, nachher, Schlafzimmer) sind selbst modelliert und mit Blender gerechnet, ohne fremde
Modelle, Fotos, Texturen oder KI: `marke/szenen/raum.py`, `szenen.py`, `post.py`, alles auf einmal mit `alle.sh`. Die Beispielstücke sind aus dem Nachher freigestellt (`freisteller.py`). Das Nachher zeigt nur,
was die fünf Schritte nennen. In der App und im Store als Beispiel beschriften, nie als Kundenfoto.
