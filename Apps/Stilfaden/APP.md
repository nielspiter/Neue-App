# Stilfaden

**Zweck:** Outfit fotografieren und eine ehrliche Bewertung der Kleidung bekommen. Daraus wächst ein digitaler
Kleiderschrank, und jeden Morgen schlägt die App drei Kombinationen aus dem vor, was man schon besitzt.

**Zielgruppe:** Menschen, die morgens schneller entscheiden, mehr aus ihrem Schrank tragen und weniger
Fehlkäufe machen wollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.stilfaden` |
| Proxy-ID | `outfit` (`proxy/src/recipes/outfit.ts`) |
| Abos | `stilfaden.premium.yearly` (Vorschlag 29,99 €, 3 Tage gratis), `stilfaden.premium.monthly` (5,99 €), `stilfaden.premium.weekly` (2,49 €) |
| Gratis | 3 Checks (Outfit oder Einzelteil) |
| Aufbau | Leiste mit großem Mittelknopf, Fragebogen mit Abschnitten und mittig, Zeilen-Antworten, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Checks, Messlatte A1), Bezahlseite „Spotlight“, Analyse mit Ringen, Kamera ohne Rahmen, Fahrplan als Karten, Karten mit Schatten, Knöpfe als Kapsel einfarbig, getönter Hintergrund, Serifenschrift halbfett |
| Farben | Pflaume `#712D61`, Safran `#D99A2B` |
| Bildsprache | Nähte (gestrichelte Linien), Stoff-Farbtupfer, Bewertung als Faden mit Knoten |

## Eigener Nutzen
- **Outfit-Rückmeldung (ohne Note):** drei „Fäden“ Farben, Stimmigkeit, Anlass mit je einer Stufe (sehr stimmig /
  passt / ausbaufähig) und einem „weil …“. Was schon passt, kleine
  Tausch-Vorschläge („statt Sneaker → Braune Loafer“), Pflege-Tipp. Zusatzfoto für die Schuhe.
- **Kleiderschrank aus Fotos:** erkannte Teile (Kategorie, Farbe, Material, wie schick, wie warm, Anlässe) wandern mit
  einem Tipp in den Schrank. Einzelteile lassen sich auch allein fotografieren (Zusatzfoto: Etikett).
- **Kombis aus vorhandenen Teilen:** Die KI bekommt die Liste der eigenen Teile und kombiniert nur damit.
  Zusätzlich rechnet die App selbst (ohne Internet) jeden Morgen drei Vorschläge aus.
- **„Heute anziehen“ nach Anlass:** Anlass (Alltag, Arbeit, Verabredung, Sport, Feier, Draußen) und Wetter (kalt,
  mild, warm) wählen. Der Planer achtet auf Farb-Harmonie, wie schick, Wärme, nicht zweimal hintereinander dasselbe,
  und weckt bevorzugt „Schläfer“ (90 Tage nicht getragen). Fehlt etwas, steht es als Lücke da, nie als Kauftipp. „Trage ich heute“ zählt die Teile mit.
- **Kosten pro Tragen:** Kaufpreis eintragen, die App rechnet Kosten pro Tragen, das 30-mal-Ziel und „noch N-mal
  tragen bis höchstens 2 € pro Tragen“. Bilanz mit Schrankwert, Anteil genutzter Teile, Schläfern und Lieblingen.
- Jedes erkannte Teil mit Sicherheitsstufe; schon bekannte Teile erkennt die KI wieder und zählt sie nur als getragen.
- Erkannte Teile im Ergebnis korrigieren (Name, Art, Farbe, Material, „nicht im Bild“) und dasselbe Foto neu auswerten lassen; zählt nicht als neuer Check (höchstens 2-mal je Foto).
- Teile ohne Foto eintragen (kostet keinen Check), Doppelte zusammenlegen.
- Sicherung als Datei und Einlesen auf einem neuen iPhone (frei).
- Schrank jederzeit als Tabelle teilen (frei, auch ohne Abo).
- Fahrplan (erster Look, Schrank füllen, erste Kombi, Preise, Schläfer wecken, 7 Tage Serie), acht Abzeichen,
  Morgen-Erinnerung um 7:15.

## Besonderheiten
- **Nur Kleidung, nie der Körper:** Die KI-Anleitung verbietet jede Aussage über Körper, Gewicht, Figur, Gesicht oder
  Aussehen. Hinweis darauf im Plan und unter jedem Ergebnis. Daher kein Mindestalter nötig.
- Abgrenzung zu Wiederwert: Stilfaden hilft beim **Behalten und Tragen**, nicht beim Verkaufen. Keine Preise,
  keine Marktplätze, keine Inseratstexte.
- Keine Kaufempfehlungen für Marken oder Läden.
- Alles bleibt auf dem iPhone (Schrank, Looks, Fotos, Preise).

## Offene Punkte
- Name „Stilfaden“ auf Marken und App-Store-Verfügbarkeit prüfen (Niels).
- Name und Anschrift in `docs/stilfaden/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).
- Das Beispiel-Ergebnis (Demo-Modus) ist auf Deutsch.
- Später möglich: Wetter automatisch über WeatherKit, Teile aus einem Outfit-Foto einzeln ausschneiden.

## Wünsche an den Kern
- Soll-Konzept und Punktzahl: `SOLL.md`.
- `ScanFlowView`: Ergebnis-Ansicht erfährt nicht, mit welchem Modus der Ablauf gestartet wurde; die App merkt sich den
  Modus selbst (`scanMode` in `RootView`).
- `Chip`/`InfoPill` als auswählbare Variante (gewählt/nicht gewählt) für Filter; die App nutzt eigene `TagLabel`.
