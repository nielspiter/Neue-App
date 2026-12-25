# Spurenfrei: Meisterentwurf (25.12.2026)
**Nur diese App kann:** „enthält“ und „Spuren von“ auseinanderhalten und deine Allergene dem Gegenüber in seiner Sprache hinlegen. Der Gegenstand ist eine geschlossene Fläche, die zu Krümeln zerbricht: **fest = enthält, Krümel = Spuren, weiß = nichts davon gefunden.** Weiß ist nie ein Freispruch, die Garantie-Warnung steht dabei.
Verworfen: Wortpaare mit Trennlinie (`quelle/varianten.png`, rechts): erklärt Spuren nicht und braucht zwei Sprachen auf jeder Seite. Behalten wurde davon nur die gedrehte Karte. Ebenfalls verworfen: Schild, Ampel, Buchstabenkreise A bis R, freigestellte Lebensmittelfotos (keine vorhanden).

## Ein Satz je Seite
| Bild | Satz |
|---|---|
| 01 Einstieg | Drin ist etwas anderes als Spuren davon. |
| 02 Prüfen, 08 dunkel | Das meide ich: Packung prüfen oder Karte zeigen. |
| 03 Karte | Leg das iPhone hin, dein Gegenüber liest es richtig herum. |
| 04 Ergebnis | Nicht für dich, wegen Haselnüssen und Kiwi, dazu Spuren. |
| 05 Produkte | Von oben (enthält) nach unten (nichts gefunden) sortiert. |
| 06 Bezahlseite | Rezepte ändern sich, darum immer wieder prüfen. |
| 07 Prüfen groß | wie 02, Kameraknopf bleibt fest, Liste rollt darunter (Fortsetzung `quelle/z6`) |
| z1 Ich, z2 nichts gefunden, z3 gelesene Liste, z4 Karte aufrecht, z5 Gericht unklar | `quelle/` |

## Farbe (Vorschlag, noch nicht im Stilregister)
- Akzent **Beere `#99168D`** (dunkel `#A8249B`), nur für Allergene. Keine Knöpfe, keine Zierde in dieser Farbe. Der Farbwert steht nicht im STILREGISTER; nächste Nachbarn im Farbton sind `#A62BD0` (Margino) und `#B23A86` (Aspekta). Weiß darauf 7,4:1, dunkel 6,2:1.
- Rot, Orange, Gelb der heutigen Fassung entfallen, Grün gibt es weiter nicht. Unterschieden wird durch Form UND Wort, nie nur durch Farbe.
- Text `#14121A`, Nebentext `#676472` (5,8:1), Linie `#E9E8EE`, ruhige Knöpfe `#F4F3F7`; dunkel `#0B0B0F`, `#F5F4F8`, `#A6A3B0`, `#27252E`, `#1D1B23`. Hauptknopf Schwarz, dunkel Weiß.

## Maße
Rand 20, Knopf 56, Kopfknöpfe 44. Große Wörter 46/50 (Prüfen), 52/57 (Ergebnis), 38/43 (Karte), 72/78 (Einstieg), Inter-Werte, in der App SF Pro Display semibold. Spurenwörter 34/42. Titel 34/40, Zwischentitel 22/28, Text 17/23, Neben 15/20, Klein 13/18. Größte Schrift: Text 53, Karte-Knopf 48, Hauptknopf 84 hoch.
Fläche endet auf y 350 (Prüfen, Ergebnis), 324 (Produkte), 228 (Ich), 286 (Einstieg). Krümelzone 78 bis 200 hoch.

## Bewegung
Ergebnis: Die Fläche fährt in 0,35 s von oben ein, dann löst sich die Unterkante in 0,5 s; Spuren-Wörter erscheinen, wenn die Krümel sie erreichen. Keine Spuren im Produkt: die Kante bleibt glatt. Karte drehen: 180 Grad in 0,35 s. „Bewegung reduzieren“: alles sofort fertig.

## Regeln, die aus den Bildern nicht hervorgehen
- Krümelkante nur, wenn Spuren gemeint sind: im Ergebnis bei Spuren-Treffern; auf Prüfen, Ich und Karte bei „Schwere Allergie“. Sonst glatte Kante, z. B. bei Mia. In „Produkte“ nur, wenn es die Gruppe „Spuren möglich“ gibt; auf der Bezahlseite gehört sie zum Beispiel.
- Nur Spuren, nichts enthalten: Fläche 96 pt hoch mit „Lieber meiden“ (schwere Allergie) bzw. „Du entscheidest“, darunter Krümel und die Wörter in 52 pt.
- Liste nur teilweise gelesen: Titel „Unklar“, Treffer trotzdem zeigen, Hauptknopf „Besseres Foto machen“, nie „nichts gefunden“.
- Mehr Allergene: bis 4 je Zeile eines (46 pt), 5 bis 8 fortlaufend 28 pt, ab 9 fortlaufend 22 pt; nie kürzen, nie „+3“. Auf der Karte rollt der Text, Schrift mindestens 24 pt.
- Ohne Premium steht über dem Kameraknopf „Noch 2 Prüfungen gratis“. Die Karte ist immer gratis.

## Fehler aus note.md
„Älteste Gestaltung“: ersetzt. Kein Akzent im Register: Vorschlag oben. „Nicht gefunden statt frei von“: z2 und jede Zeile. Abgrenzung zu Listinta: dort Textmarker im Satz, hier Fläche und Bruch plus Karte in der Landessprache.

## Offen
- Die englische Rückfallzeile unter der Karte entfällt; Englisch ist über das Sprachfeld einen Tipp weiter. Das ist eine Änderung an einer Schutzfunktion und braucht die Zustimmung des Inhabers.
- „Nüsse“ statt „Schalenfrüchte (Nüsse)“ in großen Wörtern: Kurzname; im Profil bleibt der volle Name.
- Fotos: Alle fünf Beispielbilder der App sind gezeichnet und wurden bewusst nicht verwendet. Der Entwurf braucht keines. Für Kamera, Berichtigen und Store fehlt ein echtes Foto: Müslipackung ohne Marke, Rückseite, Tageslicht von links, 5 Grad schräg, 3000 px breit, Text wortgleich aus `DemoCheck.json` samt Spuren-Satz.
- Karte: Übersetzungen vor dem Start gegenlesen lassen (steht schon in APP.md). `trialDays: 7` und Probezeit beim Monatsabo müssen im Store so angelegt sein.
- Schrift im Entwurf ist Inter; Zeilenumbrüche mit SF Pro am Gerät prüfen.
