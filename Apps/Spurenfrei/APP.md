# Spurenfrei

**Zweck:** Zutatenliste, Gericht oder Speisekarte fotografieren und sofort sehen, ob die eigenen Allergene drin sind,
mit „Spuren von“ getrennt markiert, und eine Allergie-Karte für das Restaurant in der Landessprache.

**Zielgruppe:** Menschen mit Lebensmittelallergien oder -unverträglichkeiten und Eltern allergischer Kinder, beim
Einkaufen, im Restaurant und im Urlaub (fremdsprachige Etiketten).

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Spurenfrei` / „Spurenfrei“ |
| Bundle-ID | `com.nielspiter.spurenfrei` |
| Proxy-ID | `allergy` (`proxy/src/recipes/allergy.ts`) |
| Abos | `spurenfrei.premium.yearly` (Vorschlag 24,99 €, 7 Tage gratis), `spurenfrei.premium.monthly` (4,99 €); bewusst kein Wochenabo (Messlatte A4) |
| Gratis | 3 Prüfungen; Allergie-Karte, Produktliste und Rezeptur-Vergleich immer gratis |
| Aufbau | Flache Leiste mit Namen ohne Kamera-Zusatzknopf (Kamera über den Sucher auf „Prüfen“), Fragebogen mit Zähler, Zeilen, Titel links, Bezahlseite „Spotlight“, Analyse mit Scan-Linie über dem Foto, Kamerarahmen mit vier Ecken, Fahrplan als Zeitleiste, Karten mit feiner Linie, Knöpfe abgerundet (Ecke 16, 56 hoch) einfarbig (hell Petrol #1F5A66, dunkel gedämpftes Petrol #78AEB8, seit Lauf 26), app-eigene Seiten auf warmem Leinen #F3ECE2 mit Papier-Bons #FFFCF6 (Zackenrand oben und unten), Kern-Seiten kühlgrau (grouped), gezeichnete Gesichter je Person, Stempel bei „Kein Treffer“, Schrift SF Pro, SF Mono nur für kleine Kopfzeilen, Titel fett (Stand Prüfrunde 27.12., Lauf 9, Design „Küchenbeleg“) |
| Farben | Aktion Petrol `#0E5A6E` (dunkel `#62B8CC`) flach, nur Knöpfe und Verweise; Papier Weiß auf Grau; sonst Farbe nur als Urteil: Rot `#C4161C` = Treffer (rosa Fläche `#FBD5D8` mit rotem Unterstrich), Spur bei schwerer Allergie rot gestrichelt unterstrichen, sonst Gelb `#F2B705` mit schwarzer Schrift, Blaugrau `#5B6B7D` = kein Treffer. Nie Grün, kein Verlauf |
| Markenzeichen | „Prüfbeleg“: jede Prüfung ist ein Bon auf weißem Papier mit Zackenkante, Kopf in Monoschrift, gelesene Zutatenliste als Fließtext mit Textmarker-Markierungen, darunter je Treffer eine Abgleich-Zeile mit Punktlinie („Nüsse ····· enthalten“); nicht gelesene Stellen schraffiert; Tippen auf eine Markierung zeigt die Stelle im Foto (Texterkennung auf dem iPhone) |

## Eigener Nutzen
- Eigenes Allergenprofil: die 14 EU-Hauptallergene mit Beispielen und den Buchstaben A bis R (wie auf vielen
  Speisekarten in Österreich und Deutschland), dazu bis zu 12 eigene Einträge (z. B. „Kiwi“) und die Stärke der
  Reaktion (Unverträglichkeit, Allergie, schwere Allergie).
- Prüfbericht: großes Urteil oben (enthält / Spuren / unklar / nichts gefunden), eigene Treffer mit Fundstelle,
  „Spuren von“ als eigener Abschnitt mit dem Originalsatz, „möglich“ getrennt. Bei schwerer Allergie werden Spuren
  als „meiden“ gewertet.
- Zutatenliste Zeile für Zeile mit Buchstaben der gefundenen Allergene, Markierung der eigenen Allergene und Übersetzung bei fremder Sprache.
- Gerichte und Speisekarten: Gerichte mit den eigenen Allergenen zuerst, der Rest mit „bitte nachfragen“.
- Weitere Allergene im Produkt (für andere einkaufen oder kochen), aufklappbar.
- Allergie-Karte in zehn Sprachen (DE, EN, FR, ES, IT, PT, NL, PL, TR, EL), fest in der App, also ohne Internet;
  Vollbild mit heller Anzeige, englische Zeile als Rückfall. Bei schwerer Allergie mit Satz zu Spuren und sauberen Geräten.
- Rezeptur-Wächter: Wird ein Produkt erneut geprüft, zeigt Spurenfrei, ob sich die Allergene geändert haben.
  Produkte, die älter als drei Monate geprüft sind, erscheinen unter „Erneut prüfen“.
- Mehrere Personen (ich plus bis zu fünf, z. B. Kind oder Partner), jede mit eigenem Profil und eigener Allergie-Karte;
  jede Prüfung wird für alle ausgewertet, oben wählt man, für wen man schaut.
- Merkliste „passt für mich“ (Stern), „Fehler melden“ (Text mit Produkt, Urteil und gelesenem Text, ohne Foto; solange keine Support-Adresse eingetragen ist, über das Teilen-Menü, z. B. an den Hersteller) und Hinweis auf Hersteller/Allergie-Praxis bei roten oder unklaren Ergebnissen.
- Drei Arten auf dem Start: Zutatenliste (Sucher), Speisekarte, Gericht erfragen; jede mit eigenem Ablauf, die Art geht als Hinweis an die KI.
- Produktliste mit Suche und Filter (Alle, Meiden, Ohne Treffer, Merkliste); alte Prüfungen werden mit dem aktuellen Profil
  neu bewertet, ohne neues Foto.

## Besonderheiten (Sicherheit)
- Nie „sicher“: das beste Urteil heißt „Keine deiner Allergene gefunden“, mit dem Hinweis „keine Garantie“.
  Kein grünes Häkchen.
- „Nichts gefunden“ gibt es nur bei vollständig lesbarer Zutatenliste auf einer Packung. Bei Gerichten,
  Speisekarten oder abgeschnittenen Listen lautet das Urteil „unklar, bitte prüfen/nachfragen“.
- Hinweis überall: KI kann Fehler machen, keine medizinische Beratung, maßgeblich ist die Packung.
  Bei schwerer Allergie: Notfall-Medikamente, Notruf 112 (EU).
- Kein Mindestalter (keine Körperfotos). Das Allergenprofil verlässt das iPhone nie: Die KI liest nur den Text
  (Zutaten, Spuren-Satz, Übersetzung), der Abgleich läuft auf dem Gerät mit einer Allergen- und Decknamen-Liste
  (`Sources/Detector.swift`, Stand im Ergebnis sichtbar). KI-Vermutungen ohne Beleg im Text zählen bei Packungen
  höchstens als „möglich“.
- Gelesenen Text berichtigen: falsch gelesene Zutaten ändern, Spurenfrei prüft ohne neues Foto neu. Als „ganz gelesen“ gilt die Liste danach nur mit dem Häkchen „Ich habe die ganze Liste mit der Packung verglichen“; Vermutungen der KI bleiben als „möglich“. Geänderte Zeilen eines fremdsprachigen Etiketts haben keine Übersetzung: dann nie „nichts gefunden“.
- Ohne gewählte Allergene nie „Keine deiner Allergene gefunden“.

## Neue Gestaltung zum Testen
Startseite und Ergebnis gibt es zusätzlich ohne Leinen und Beleg (`Sources/Views/BoldStart.swift`, Regeln `Sources/FoodArt.swift`). Start: Kamera-Kreis, darum bis zu vier
gesuchte Lebensmittel mit Namen; ab fünf „+n“, ohne Allergene „Allergene wählen“. Ein Tipp auf Bild, Name oder „+n“ öffnet das Profil. Ergebnis (`Sources/Views/BoldResult.swift`):
Die Lebensmittel antworten, groß und je Stufe in einem eigenen Feld über die ganze Breite: oben „enthalten“ als Ganzes, darunter „Spur“ als Krümel (Erdnuss immer als ganze Nuss, ihre Krümel erkannte niemand), „möglich“ mit „?“. Ein einzelner Treffer
steht groß neben seinem Namen, ab drei je Stufe wird es ein Raster mit allen Namen. Unter dem Urteil steht genau ein großer Satz, alle übrigen Schutzsätze ruhig und im vollen Wortlaut in der Leiste über dem Produkt (`BoldWords`, `SafetyFoot`), immer ohne Rollen sichtbar. „Kein Treffer“ und „unklar“: dann Warnungen und Treffer anderer Personen, erst danach bei „unklar“ ein gestrichelter Kreis mit „?“, bei „Kein Treffer“ (`SearchedFoods`) ein neutrales Feld, mit Lupe „Gesucht und nicht gefunden“ und darunter die gesuchten Lebensmittel klein in ihren Farben, jedes auf grauer Scheibe mit Lupe
(ganz ohne Farbe waren sie am 2.1.2027 nicht zu erkennen; mehr als drei oder lange Namen: der ganze Satz darunter; kleine Zeilen mit dreimal „nicht gefunden“ verloren am 2.1.2027 0:3); nie grün, nie ein Haken. Unklar trägt „?“ und „Besseres Foto machen“.
Zutatenliste, Fundstellen, weitere Allergene, Suchwörter, „Text berichtigen“, Herstellerangaben und die langen Hinweise liegen hinter der Produktzeile über dem Hauptknopf.
Auf der Seite selbst bleiben: Urteil, Garantie-Hinweis, Treffer für andere Personen, geänderte Rezeptur, unvollständige Liste, fehlender Spurenhinweis, Gerichte der Speisekarte.
Kein Treffer für die gewählte Person, aber einer für eine andere: statt der Überschrift stehen alle in gleichen Zeilen (`PersonVerdicts`), wer es meiden muss zuerst und rot, zuletzt neutral „Kein Treffer, keine Garantie“.
„Keine Garantie“ steht genau einmal: bei „Kein Treffer“ in der Überschrift oder Zeile, sonst in der Leiste. Vor „Kein Treffer“ steht kein Zeichen, der Titel beginnt links bündig. Der Produktname steht fest oben unter der Personenwahl (auf dem SE bei Treffern und „unklar“ in der Leiste); „Merken“ und „Fertig“ sind Tasten, 44 Punkt hoch; ein Beispiel-Ergebnis ist daneben gekennzeichnet; „Weiterer Inhalt ↓“ erscheint nur, wenn wirklich etwas unter der Leiste liegt.
Auf dem kleinen iPhone zeigt „Zuletzt geprüft“ Urteil und Trefferzahl in einer Zeile. Alle Schutzsätze, 112 und der Gratis-Umfang sind gleich.
Die Bilder sind selbst gerechnet (`food_art.html`, `food_art.js`, `food_art.py`). Sellerie und eigene Einträge haben eine neutrale Scheibe, Kiwi ist gelb mit brauner Schale (kein Grün neben einem Urteil).
Bedienungshilfen-Schriftgrößen: bisheriger Aufbau. Umschalten: Profil, „Gestaltung zum Testen“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`).
Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/spurenfrei/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).
- Übersetzungen der Allergie-Karte (FR, ES, IT, PT, NL, TR, EL) folgen den amtlichen EU-Bezeichnungen; vor dem Start
  einmal gegenlesen lassen, wenn sich die Gelegenheit ergibt.

## Wünsche an den Kern
- Ein Texteingabe-Schritt im Fragebogen (für eigene Allergene schon beim Einstieg).
- Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21), Abbuchungstag als Datum auf der Bezahlseite (A3),
  „so kündigst du“ im Profil (A6).
- Fundstelle im Foto: in der App gelöst (Texterkennung des iPhones, Sheet „Stelle im Foto“); im Kern wäre sie für alle Apps nutzbar.
- Analyse-Moment hell (weißer Grund statt Schwarz mit Unschärfe), Prüfrunde 26.12. D3.

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung wird übertragen, erst nach der Zustimmung (Kern) und nur beim
Tippen auf „Prüfen“:

| Feld | Wann | An wen | Zweck |
| --- | --- | --- | --- |
| Foto(s), verkleinert, ohne Standort- und Kameradaten (höchstens 2: Hauptfoto und ein Zusatzfoto) | je Prüfung | Vermittler (Cloudflare Workers), dann KI-Dienst (derzeit OpenAI) | Text lesen |
| Erste Sprache des iPhones (z. B. „de“; aus den iPhone-Einstellungen, kann von der Sprache der App abweichen) | je Prüfung | wie oben | Übersetzung und Texte in deiner Sprache; zusätzlich liefert der Dienst je Zutat eine englische Fassung, gegen die die App abgleicht |
| Land/Region (aus den iPhone-Einstellungen) | je Prüfung | wie oben | Speisekarten-Kennzeichnung (z. B. Buchstaben A–R) |
| Gewählte Art: `label`, `dish` oder `menu` (Zutatenliste, Gericht, Speisekarte) | je Prüfung | wie oben | Hinweis an die KI, was das Foto zeigen soll |
| Geräte-Kennung `X-Device-Id` (zufällig, vom Kern erzeugt, kein Name, keine Apple-ID) | je Prüfung | nur Vermittler | Missbrauchsschutz (höchstens 30 Prüfungen pro Gerät und Minute) |

Nicht übertragen: Allergenprofil, eigene Einträge, Stärke der Reaktion, Personen, Verlauf, Merkliste, Freitext (es gibt kein Beschreibungsfeld mehr). Die Texterkennung für „Stelle im Foto“ läuft nur auf dem iPhone. Das Profil würde das
Urteil färben und ist Gesundheitsangabe; der Abgleich läuft auf dem Gerät. Am gebauten Stand noch zu prüfen: kein Aufruf
vor der Zustimmung und nach Ablehnung, keine Fotos in Fehlerprotokollen des Vermittlers.

## Store-Text (Entwurf)

Spurenfrei liest die echte Zutatenliste, nicht einen Barcode. Darum funktioniert es bei jedem Produkt, auch bei
Eigenmarken, Bäckerei-Etiketten und Packungen aus dem Urlaub, die keine Datenbank kennt. Du siehst den gelesenen Text,
jeden Treffer mit Grund (zum Beispiel „Molke gehört zu Milch“) und, ob die ganze Liste lesbar war. „Kann Spuren
enthalten“ steht getrennt. Dein Allergenprofil bleibt auf dem iPhone. Für mehrere Personen, mit Allergie-Karte in zehn
Sprachen, ohne Abo nutzbar. Spurenfrei ersetzt nicht das eigene Lesen des Etiketts.

## Für den Inhaber (Apple-Einrichtung, gebündelt)
- Familienfreigabe für die beiden Abos in App Store Connect einschalten (Abo öffnen, „Familienfreigabe“ an).
- Probezeit 7 Tage als Einführungsangebot bei beiden Abos.
