# Metriva – Angebote und Rechnungen für Handwerker (Vorstellung, Stand 18.12.2026)

**Was Metriva ist:** Mit Metriva schreiben Handwerker Angebote und Rechnungen direkt auf dem iPhone, auch die E-Rechnung (XRechnung), die in Deutschland zwischen Firmen Pflicht wird. Wer möchte, macht ein Foto der Arbeit und bekommt Vorschläge für die Positionen mit Preisspanne. Diese Vorschläge zählen erst, wenn man sie bestätigt.

**Testversion:** 1.0.0 (18) bei TestFlight (Lauf 50191844204), 54 Prüfungen grün, 8 Sprachen.

## Was die App kann
- **Rechnungen und Angebote** mit Kunde, Leistungsdatum, Zahlungsziel, Positionen, Rabatt, Fotos und Unterschrift. Die Nummern werden nie doppelt vergeben.
- **Angebot in Rechnung umwandeln** mit einem Tipp. Abschlag frei von 10 bis 50 %, Teil- und Schlussrechnung richtig verrechnet.
- **E-Rechnung (XRechnung 3.0):** wird bei Firmenkunden vorgeschlagen. Mit dem Prüfprogramm Mustang getestet, alle 4 Beispiele gültig.
- **Prüfliste vor dem Senden:** zeigt, welche Pflichtangabe fehlt, und springt direkt dorthin.
- **Direkt per Mail senden** mit vorbelegter Adresse und PDF/XML im Anhang. Danach ist die Rechnung automatisch „gesendet“. Zahlungserinnerung ebenfalls per Mail.
- **Zahlcode (GiroCode) auf der Rechnung:** Der Kunde scannt ihn mit der Banking-App und überweist ohne Abtippen.
- **Übersicht:** Was ist offen, was ist überfällig, was wurde diesen Monat bezahlt. Eine Mitteilung erinnert bei Fälligkeit, wenn man sie einschaltet.
- **Stornieren** mit eigener Stornorechnung, auch als E-Rechnung.
- **CSV-Liste für den Steuerberater**, nach Jahr.
- **Kunden aus den Kontakten** übernehmen, ohne der App Zugriff auf alle Kontakte zu geben.
- **Kleinunternehmer** (§ 19 UStG): die ganze App rechnet dann ohne Mehrwertsteuer.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL), in der App umschaltbar. Große Schrift und Bedienung per VoiceOver werden unterstützt.
- **Daten bleiben auf dem iPhone.** Nur das Foto für „Aus Foto“ wird nach Zustimmung zur Auswertung geschickt und dort nicht gespeichert.

## Die wichtigsten Entscheidungen
| Frage | Entschieden | Kurz warum |
|---|---|---|
| Name | Metriva | In 8 Sprachen gut sprechbar, blind gewählt (19 von 20 Punkten) |
| Aussehen | Weiß mit feinen Karten, Akzent Limette | Projektstandard (leicht, modern), eigene Farbe im Portfolio |
| Start | Summe „Noch offen“ und Gruppen mit „Erinnern“ | „Wer schuldet mir noch?“ war die häufigste Frage in 46 Videos |
| Senden | Prüfliste und **ein** Hauptknopf | Kein Fehlversand. Ganz anders als beim Marktführer |
| KI | Nur Vorschlag mit Spanne, zählt erst nach Bestätigung | Ehrlich; mit Tests abgesichert |
| Bezahlen | 3 Angebote/Rechnungen und 3 Foto-Vorschläge frei, dann Abo (E-Rechnung, Umwandeln und Übersicht schon frei) | Ausprobieren mit echten Kunden, dann zahlen |
| ZUGFeRD | vorerst nicht | XRechnung reicht für die Pflicht. Kommt später, wenn Kunden es wünschen |

**Jeder Bildschirm mit Begründung und Alternativen (mit Bildern):** [BEGRUENDUNG.md](BEGRUENDUNG.md)
**Alle Entscheidungen mit Datum:** `koordination/entscheidungen/handfest.md` (Zweig `claude/project-thread-cznay1`)
**Stand der Freigabe:** [FREIGABE.md](FREIGABE.md). Einreichbar: noch nein. Es fehlen nur Schritte, die Niels selbst machen muss (siehe `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt handfest).

## Bilder
![Start](../../docs/screenshots/Handfest-3-rechnungen.jpg) ![Rechnung](../../docs/screenshots/Handfest-4-rechnung-schreiben.jpg) ![Senden](../../docs/screenshots/Handfest-5-senden.jpg) ![Aus Foto](../../docs/screenshots/Handfest-9-aus-foto.jpg)
