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
| Aufbau | klassische Leiste mit vier gleich breiten Feldern ohne Kamera-Knopf (`.classic`), Fragebogen mit Balken, Zeilen, linksbündig, kurze Begrüßung mit Beispielzimmer → sofort erstes Foto, ruhige Bezahlseite mit dem eigenen Zimmer (`.calm`), Analyse ruhig, ohne Kamerarahmen, Profil mit Abo-Karte zuerst |
| Farben | Weiß und kühles Grau, eine Akzentfarbe Ultramarin `#2B3BE8`; Schrift Schibsted Grotesk (OFL, `Resources/Fonts`) |
| Bereiche | Start (ein Raum groß, ein Schritt, ein Knopf) · Räume · Fahrplan (Schritte und Einkauf) · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache (Wie das iPhone + 8) |

## Eigener Nutzen (Apple 4.2 und 4.3)
- **Die Schritte im eigenen Foto** (Markenzeichen): Nummern liegen dort im Raumfoto, wo etwas geschieht. Die KI schätzt die Stelle (`spot` im Proxy-Rezept), der Nutzer kann sie verschieben oder selbst setzen. Listen und Einkauf zeigen den Ausschnitt aus dem eigenen Foto.
- **Etappenband**: ein Feld je Schritt, breit nach Kosten, blau wenn erledigt, am Ende das Nachher-Foto.
- **Geschafft**: fertiger Raum groß als Vorhang aus echtem Vorher und Nachher. Eine berechnete Farbprobe heißt überall „Farbprobe“, nie „Nachher“.
- **Farbe testen**: Wand im eigenen Foto antippen, neue Farbe sehen, Licht und Schatten bleiben; Farbbedarf in Litern; Farbton und Liter gehen als Notiz in den Schritt und auf die Einkaufsliste. Läuft ohne Netz und ohne KI (`WallPaint.swift`).
- **Möbel stellen**: Raum von oben im Maßstab, Abstände in cm, Überschneidungen und blockierte Tür in Rot (`RoomPlan.swift`).
- **Einkauf und Ausgaben**: aus den Schritten aller Räume, mit echtem Preis gegen das Budget.
- Vorschlag nur für diesen Raum: nennt, was bleibt; Raumart, Wunsch und Korrektur möglich; anderer Stil mit demselben Foto.
- Räume auch ohne Vorschlag anlegen. Nachher-Foto mit durchscheinendem altem Foto.
- Abgrenzung: Habgut (Hausrat für die Versicherung, gezeichneter Grundriss als Bild): Etapio zeigt das Zimmer nur im eigenen Foto; der Raum von oben ist hier bloß Werkzeug. Leichtraum (Ausmisten), Wandklar (Schimmel), Fundwert (Möbelwert): Etapio gestaltet, bewertet nicht.
- Nicht enthalten: ein von der KI umgestaltetes Bild des Raums (kostet je Bild, Entscheidung des Inhabers).

## Datenblatt
Raumfoto(s), bei „Stil aus einem Foto“ das Vorbild-Bild, Vorhaben, Raumart, Stil, Budget, Wohnsituation (Miete), Gegenstand bei „Ein Teil ändern“,
Wunsch, Korrekturen, Sprache und Land gehen beim Anfordern eines Vorschlags an den Proxy und von dort an die KI. Wir speichern davon nichts.
Farbe testen, Möbel stellen, Einkauf und Ausgaben übertragen nichts. Genaue Liste im Code: `AppRecipe.scanContext`, Test `testOnlyListedValuesAreSent`.

## Eigene Bilder
16 Stil-Räume und das Beispiel vorher/nachher sind selbst gezeichnet: `marke/szenen/gen_szenen.py` + `render.js`.
