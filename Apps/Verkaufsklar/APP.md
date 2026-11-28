# Verkaufsklar (Arbeitsname)

**Zweck:** Gegenstand fotografieren und fertige Inserate für Vinted, Kleinanzeigen und eBay bekommen: Titel,
Beschreibung, Kategorie, Zustand, Preis. Danach führt die App Schritt für Schritt bis „verkauft und verschickt“.

**Zielgruppe:** Menschen in Deutschland und Österreich, die gebrauchte Dinge aller Art privat verkaufen
(Technik, Möbel, Spielzeug, Haushalt, Kleidung) und keine Lust haben, Inserate zu schreiben.

**Unterschied zu Wiederwert:** Wiederwert beantwortet „Was ist mein Kleidungsstück wert?“. Verkaufsklar ist für
alles, was man verkaufen will, und liefert das fertige Inserat je Plattform plus Hilfe beim Verkaufen selbst
(Foto-Check, Antworten an Käufer, Preis senken, andere Inserate löschen, Übergabe).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.verkaufsklar` |
| Proxy-ID | `listing` (`proxy/src/recipes/listing.ts`) |
| Abos | `verkaufsklar.premium.yearly` (Vorschlag 24,99 €, 3 Tage gratis), `verkaufsklar.premium.monthly` (5,99 €) (kein Wochenabo) |
| Gratis | 3 Inserate |
| Aufbau | schwebende Menüleiste, Fragebogen mit Abschnitten, Zeilen, mittig, direkt zur Kamera, Bezahlseite als Vergleichs-Tabelle, Analyse mit Scan-Strahl, runder Kamerarahmen, Fahrplan als Punkte-Leiste, Karten mit Rand, Kapsel-Knöpfe mit Verlauf, weißer Hintergrund, Serifen-Schrift |
| Farben | Tintenblau `#2348D6`, Türkis `#00A6C8` |

## Eigener Nutzen
- Bis zu vier Fotos: Vorderseite, Rückseite, Etikett/Typenschild, Mängel.
- Drei fertige Inserate, je Plattform passend geschrieben (Titel-Länge, Aufbau, Zustands-Wort, Kategorie, Suchwörter).
  Texte lassen sich ändern; Zeichenzähler je Plattform.
- Vorschau „So sieht dein Inserat aus“, Foto-Check mit Punkten und Hinweisen, welches Foto fehlt.
- Preis-Empfehlung mit Spielraum zum Handeln und Untergrenze; Eignung und Verkaufsdauer je Plattform.
- Einstellen ohne Abtippen: Fotos teilen („Bilder sichern“), Text liegt in der Zwischenablage, Plattform öffnen.
  Keine Anmeldung bei den Plattformen, kein automatisches Einstellen (gibt es offiziell nicht).
- Verkaufs-Fahrplan: Einstellen → Verkaufen → Übergeben. Mehrere Plattformen gleichzeitig; nach dem Verkauf
  erinnert die App daran, die übrigen Inserate zu löschen.
- Erinnerung, wenn ein Inserat länger als üblich online ist, mit Vorschlag für einen neuen Preis.
- Antwort-Vorlagen für typische Käufer-Nachrichten (noch da?, Preisvorschlag, Versand, Abholung, Bezahlung),
  auf Wunsch mit Name und Preis des Inserats, dazu passende Fragen und Antworten je Gegenstand und Tipps gegen Betrug.
- Start „Heute“: Verkaufsbrett (fertig, online, verkauft), Aufgaben in sinnvoller Reihenfolge, Tagestipp, Abzeichen.

## Besonderheiten
- Hinweis in der App: unabhängig, nicht mit Vinted, Kleinanzeigen oder eBay verbunden. Preise und Texte sind Vorschläge.
- Fotos liegen als Dateien im App-Speicher auf dem iPhone (nicht im Backup), werden beim Löschen mitgelöscht.
- Braucht zusätzlich die Erlaubnis „Fotos hinzufügen“, damit „Bilder sichern“ im Teilen-Menü geht.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Offene Punkte (Niels)
- Name „Verkaufsklar“ ist ein Arbeitsname; vor dem Start im App Store prüfen, ob er frei ist.
- Wie bei jeder App: App-ID, App in App Store Connect und die drei Abos anlegen (siehe `docs/EINRICHTUNG.md`).
- Datenschutzseite `docs/verkaufsklar/privacy.html`: Name und Anschrift eintragen.

## Später möglich
- Weitere Länder mit eigenen Plattformen (z. B. Leboncoin, Wallapop) über `Marketplaces` im Kern.
- Mehrere Gegenstände als Paket in einem Inserat.

## Wünsche an den Kern
- `ScanFlowView`: Fotos nachträglich zu einem gespeicherten Ergebnis hinzufügen, ohne neue Auswertung
  (für „fehlendes Foto nachholen“ aus dem Foto-Check).
- `Reminders`: einmalige Erinnerung nach X Tagen (die App macht das gerade selbst in `SaleReminders`).
- `Marketplaces.vinted.searchURLTemplate` & Co.: eine zweite Vorlage „Inserat aufgeben“ je Marktplatz
  (die App hält die Adressen gerade selbst in `Platforms.sellURL`).

## Datenblatt (Messlatte 3.0, Punkt 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die folgenden Angaben übertragen. Stand: 2026-11-28, Code-Stand Zweig `claude/project-thread-e4wcma`. Noch nicht am gebauten Stand geprüft (kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine Ortsangaben), deshalb A17 höchstens „teilweise“.

| Angabe | Wann | An wen | Wofür |
| --- | --- | --- | --- |
| Fotos (1 bis 4, als JPEG neu gespeichert, ohne Ortsangaben) | bei „Auswerten“, erst nach der Zustimmung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) | Auswertung |
| Sprache und Land des iPhones (z. B. „de“, „DE“) | mit jeder Auswertung | Vermittler → KI-Dienst | Sprache der Antwort, Währung und Marktplätze |
| Optionaler Text des Nutzers zum Foto | nur wenn eingetippt | Vermittler → KI-Dienst | Auswertung |
| Korrekturen des Nutzers (`user_correction`) | nur bei „neu bewerten“ | Vermittler → KI-Dienst | neue Auswertung derselben Fotos |
| Bevorzugte Marktplätze, Übergabe (Abholung/Versand) und Textlänge (`preferred_markets`, `handover`, `tone`) | mit jeder Auswertung | Vermittler → KI-Dienst | Texte je Plattform. Färbt Zustand und Preis nicht |
| Antworten aus „Kurz nachgefragt“ (Zustand, Funktion, Mängel) | nur bei „Texte anpassen“ | Vermittler → KI-Dienst | Texte neu schreiben |
| Gemeinsamer App-Schlüssel, App-Kennung und eine zufällige Gerätekennung (`X-Device-Id`, Kern `DeviceID`) | mit jeder Auswertung | Vermittler | Zugang, Wahl des Rezepts, Missbrauchsgrenze. Laut Kern-Strang: zufällig, ohne Personenbezug, vom Vermittler nicht gespeichert; nur Schlüssel der Cloudflare-Begrenzung (Zähler ca. 1 Minute) |

Nicht übertragen: Name, Konto, gespeicherte Teile/Inserate/Karten, Verkaufspreise, Kaufpreise, Standort.

