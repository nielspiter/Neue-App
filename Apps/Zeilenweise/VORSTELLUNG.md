# ManuLinea – Vorstellung

**Alte Handschrift lesen, Zeile für Zeile.** Projekt „Übersetzer“ (Ordner `Apps/Zeilenweise`), Stand 18.12.2026.

<img src="../../docs/screenshots/Zeilenweise-4-ergebnis.jpg" width="230"> <img src="../../docs/screenshots/Zeilenweise-4b-wort.jpg" width="230"> <img src="../../docs/screenshots/Zeilenweise-5-mappe.jpg" width="230">

## Was die App kann
- **Foto einer alten Seite** (Brief, Postkarte, Feldpost, Kirchenbuch, Urkunde, Rezeptheft), bis 4 Seiten je Brief.
- **Zeile für Zeile lesen:** über jeder Zeile der Bildausschnitt des Originals, darunter die genaue Abschrift, die heutige Schreibweise und die Übersetzung
  in eine von 8 Sprachen. Jede Ebene kann man ein- und ausschalten.
- **Ehrlich, wo es unsicher ist:** unsichere Wörter sind gepunktet markiert; antippen zeigt den Ausschnitt groß und die möglichen Lesarten. Das
  Lesbarkeits-Lineal zeigt für jede Zeile: sicher, unsicher oder unlesbar.
- **Mappe nach Personen** mit herausgezogenen Namen und Daten (Taufe, Heirat, Tod) zum Kopieren für den Stammbaum.
- **Wörterbuch alter Begriffe** (Berufe, Maße, Krankheiten, Kirchenbuch-Kürzel), ohne Internet, mit Fundstellen aus den eigenen Seiten.
- Vorlesen, Kopieren, als PDF teilen. App in Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch.

## Warum es sie braucht
Apple Übersetzen und iTranslate lesen keine alte Schrift; Transkribus ist ein Archiv-Werkzeug ohne Übersetzung. Für Familienforscher, Erben und
Nachfahren deutscher Auswanderer gibt es auf dem iPhone nichts, das Kurrent und Sütterlin liest **und** erklärt. Das ist auch unser eigener Nutzen
gegenüber Apple (Regel 4.3).

## Wichtigste Entscheidungen
| Was | Entscheidung |
|---|---|
| Name / Logo | ManuLinea (Hand + Zeile) · Symbol: Handschriftzeile über zwei Abschrift-Blöcken auf UV-Orchidee |
| Aussehen | „UV-Licht“: weiß und leicht, eine Akzentfarbe UV-Orchidee – wie die UV-Lampe, unter der Archive verblasste Tinte lesen |
| Markenzeichen | Bildstreifen der Originalzeile über jeder Lesung · Lesbarkeits-Lineal |
| Preis | 3 Seiten gratis vor jeder Bezahlseite · 6,99 €/Monat oder 39,99 €/Jahr (bis 300 Seiten/Monat, 7 Tage gratis) · 100 Seiten einmalig 9,99 € · kein Wochenabo |
| Daten | Kein Konto. Das Foto geht mit Hinweis, Sprachen, Land und zufälliger Kennung – nach Zustimmung, verschlüsselt – zum Lesen an OpenAI. Wir speichern es nicht, OpenAI kann Anfragen kurz vorhalten; Mappe und Ergebnisse bleiben auf dem iPhone |

Alle Gründe und die vorbereiteten Alternativen je Bildschirm (mit Bildern): **[BEGRUENDUNG.md](BEGRUENDUNG.md)**.
Jede einzelne Entscheidung mit Datum: `koordination/entscheidungen/uebersetzer.md` (Zweig `claude/project-thread-cznay1`).
Store-Texte in 8 Sprachen: [STORE.md](STORE.md).

## Stand
- Bau und Tests in der CI grün; Bildschirmfotos aus der Testversion in `docs/screenshots/Zeilenweise-*.jpg`.
- **Testversion (TestFlight):** fertig gebaut, der Upload wartet nur auf den App-Eintrag bei Apple (Ihre Aufgabe, ca. 3 Minuten – Anleitung in
  `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt „uebersetzer“). Danach lädt der Chat sie sofort hoch.
- Noch offen vor dem Einreichen: Erkennungs-Probe mit echten Kurrent-/Latein-Seiten (braucht OpenAI-Guthaben), Markenprüfung „ManuLinea“,
  Anbieter-Angaben auf Datenschutz- und Hilfeseite, Abos bei Apple anlegen, Ihr Ja.
