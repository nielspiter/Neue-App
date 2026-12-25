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
| Abos | `spurenfrei.premium.yearly` (29,99 €, 7 Tage gratis; frühere Notiz 24,99 € war nie im Code), `spurenfrei.premium.monthly` (4,99 €); bewusst kein Wochenabo (Messlatte A4) |
| Gratis | 3 Prüfungen; Allergie-Karte, Produktliste und Rezeptur-Vergleich immer gratis |
| Aufbau | Meisterentwurf (25.12.2026, siehe `LEITBILD.md`): klassische Leiste mit vier Reitern (Prüfen, Produkte, Karte, Ich) ohne schwebenden Knopf, eigene Begrüßung und Bezahlseite, zwei eigene Frageseiten (`QuestionsView`), Schutzplan, dann Kamera; weißer Grund ohne Karten, schwarze Kapsel-Knöpfe, Systemschrift |
| Farben | Beere `#99168D` (dunkel `#A8249B`) nur für Treffer und die Allergiekarte, Knöpfe Schwarz (dunkel Weiß), Grund Weiß; kein Ampel-Grün: nichts soll nach „sicher“ aussehen |

## Eigener Nutzen
- Eigenes Allergenprofil: die 14 EU-Hauptallergene mit Beispielen und den Buchstaben A bis R (wie auf vielen
  Speisekarten in Österreich und Deutschland), dazu bis zu 12 eigene Einträge (z. B. „Kiwi“) und die Stärke der
  Reaktion (Unverträglichkeit, Allergie, schwere Allergie).
- Ergebnis: Was drin ist, steht groß auf der Beeren-Fläche, mit dem Wort von der Packung („Haselnüsse, gehört zu: Nüsse“). „Spuren
  möglich“ steht getrennt zwischen den Krümeln. Vermutungen tragen ein Fragezeichen und den Grund. Bei schwerer Allergie zählen Spuren
  als „nicht für dich“. Neu Hinzugekommenes steht direkt am Wort („neu seit 27. August“).
- Gelesene Liste Zeile für Zeile, eigene Treffer auf der Fläche mit Grund, Übersetzung darunter, Text berichtigen.
- Gerichte und Speisekarten: Gerichte mit den eigenen Allergenen zuerst, der Rest unter „Nichts erkannt“ mit „bitte nachfragen“.
- Weitere Allergene im Produkt (für andere einkaufen oder kochen), unter der gelesenen Liste.
- Allergie-Karte in neun Sprachen (DE, EN, FR, ES, IT, PT, NL, TR, EL), fest in der App, also ohne Internet;
  Vollbild für den Tisch: zum Gegenüber gedreht, heller Bildschirm, englische Zeile als Rückfall (Schutzfunktion, bleibt). Bei schwerer Allergie mit Satz zu Spuren und sauberen Geräten.
- Rezeptur-Wächter: Wird ein Produkt erneut geprüft, zeigt Spurenfrei, ob sich die Allergene geändert haben.
  Produkte, die älter als drei Monate geprüft sind, tragen in „Produkte“ den Knopf „Nachprüfen“.
- Mehrere Personen (ich plus bis zu fünf, z. B. Kind oder Partner), jede mit eigenem Profil und eigener Allergie-Karte;
  jede Prüfung wird für alle ausgewertet, oben wählt man, für wen man schaut.
- Merkliste „passt für mich“ (Stern), „Fehler melden“ und Hinweis auf Hersteller/Allergie-Praxis bei roten oder unklaren Ergebnissen.
- Produktliste in vier Gruppen (Enthält, Spuren möglich, Unklar, Nichts davon gefunden) mit Suche und Merkliste, jedes Produkt einmal mit
  seiner neuesten Prüfung, frühere darunter; alte Prüfungen werden mit dem aktuellen Profil neu bewertet, ohne neues Foto.

## Besonderheiten (Sicherheit)
- Nie „sicher“: das beste Urteil heißt „Nichts davon gefunden“, mit dem Satz „Das ist keine Garantie.“.
  Kein grünes Häkchen.
- „Nichts gefunden“ gibt es nur bei vollständig lesbarer Zutatenliste auf einer Packung. Bei Gerichten,
  Speisekarten oder abgeschnittenen Listen lautet das Urteil „Unklar“. Ohne ausgewählte Zutaten gibt es gar kein Urteil.
- Hinweis überall: KI kann Fehler machen, keine medizinische Beratung, maßgeblich ist die Packung.
  Bei schwerer Allergie: Notfall-Medikamente, Notruf 112 (EU).
- Kein Mindestalter (keine Körperfotos). Das Allergenprofil verlässt das iPhone nie: Die KI liest nur den Text
  (Zutaten, Spuren-Satz, Übersetzung), der Abgleich läuft auf dem Gerät mit einer Allergen- und Decknamen-Liste
  (`Sources/Detector.swift`, Stand im Ergebnis sichtbar). KI-Vermutungen ohne Beleg im Text zählen bei Packungen
  höchstens als „möglich“.
- Gelesenen Text berichtigen: falsch gelesene Zutaten ändern, Spurenfrei prüft ohne neues Foto neu.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/spurenfrei/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).
- Übersetzungen der Allergie-Karte (FR, ES, IT, PT, NL, TR, EL) folgen den amtlichen EU-Bezeichnungen; vor dem Start
  einmal gegenlesen lassen, wenn sich die Gelegenheit ergibt.

## Fotos vor dem Store
Die App braucht für ihre Seiten keine Fotos. Nur für Store-Bilder, mit geprüfter Lizenz oder selbst aufgenommen:
- Hand mit einer Packung, Zutatenliste zum Betrachter, Tageslicht (Beispielname, keine echte Marke).
- iPhone mit gedrehter Karte auf einem Restauranttisch.
Die Beispielbilder in `Resources/Samples` sind selbst erzeugt und erscheinen nur bei Bildschirmfotos.

## Wünsche an den Kern
- Zutatenlisten schärfer hochladen (`sendsFineDetail`) ist noch aus; mit echten Packungen vergleichen, Kosten je Foto steigen.
- Ein Texteingabe-Schritt im Fragebogen (für eigene Allergene schon beim Einstieg).
- Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21), Abbuchungstag als Datum auf der Bezahlseite (A3),
  „so kündigst du“ im Profil (A6).
- Fundstelle im Foto markieren (braucht Textpositionen, z. B. über die Texterkennung des iPhones im Kern).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung wird übertragen, erst nach der Zustimmung (Kern) und nur beim
Tippen auf „Prüfen“:

| Feld | Wann | An wen | Zweck |
| --- | --- | --- | --- |
| Foto(s), verkleinert, ohne Standort- und Kameradaten (bis zu 3) | je Prüfung | Vermittler (Cloudflare Workers), dann KI-Dienst (derzeit OpenAI) | Text lesen |
| Sprache der App (z. B. „de“) | je Prüfung | wie oben | Übersetzung und Texte in deiner Sprache |
| Land/Region (aus den iPhone-Einstellungen) | je Prüfung | wie oben | Speisekarten-Kennzeichnung (z. B. Buchstaben A–R) |

Nicht übertragen: Allergenprofil, eigene Einträge, Stärke der Reaktion, Personen, Verlauf, Merkliste. Das Profil würde das
Urteil färben und ist Gesundheitsangabe; der Abgleich läuft auf dem Gerät. Am gebauten Stand noch zu prüfen: kein Aufruf
vor der Zustimmung und nach Ablehnung, keine Fotos in Fehlerprotokollen des Vermittlers.

## Store-Text (Entwurf)

Spurenfrei liest die echte Zutatenliste, nicht einen Barcode. Darum funktioniert es bei jedem Produkt, auch bei
Eigenmarken, Bäckerei-Etiketten und Packungen aus dem Urlaub, die keine Datenbank kennt. Du siehst den gelesenen Text,
jeden Treffer mit Grund (zum Beispiel „Molke gehört zu Milch“) und, ob die ganze Liste lesbar war. „Kann Spuren
enthalten“ steht getrennt. Dein Allergenprofil bleibt auf dem iPhone. Für mehrere Personen, mit Allergie-Karte in neun
Sprachen, ohne Abo nutzbar. Spurenfrei ersetzt nicht das eigene Lesen des Etiketts.

## Für den Inhaber (Apple-Einrichtung, gebündelt)
- Familienfreigabe für die beiden Abos in App Store Connect einschalten (Abo öffnen, „Familienfreigabe“ an).
- Probezeit 7 Tage als Einführungsangebot bei beiden Abos.
