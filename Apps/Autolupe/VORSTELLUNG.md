# Rondaro: Autocheck mit Fotos (Vorstellung, Stand 18.12.2026)

**In einem Satz:** Vor dem Gebrauchtwagen stehen, einmal mit dem iPhone ums Auto gehen, 12 Stellen fotografieren – und in zwei Minuten
einen ehrlichen Prüfbericht haben: was auffällt, wie sicher das ist, was man den Verkäufer fragen sollte und wie viel man nachverhandeln kann.

![Start](../../docs/screenshots/Autolupe-2-garage.jpg)

## Was die App kann
- **Rundgang mit 12 Stationen** (Front, Kotflügel, Seiten, Heck, Reifen, Innenraum, Motorraum …): je Station eine Schablone, bis zu 4 Fotos, sofort ein Ergebnis mit Sicherheitsstufe und Begründung. Stationen lassen sich überspringen.
- **Prüfbericht:** Urteil zuerst, Befunde mit Frage an den Verkäufer, Verhandlungsspanne („geschätzt“) und realistischer Preis; als PDF teilen.
- **Fahrgestellnummer** per Kamera oder Tippen, ohne Internet entschlüsselt (Hersteller, Modelljahr, Werk, Prüfziffer) und mit dem Inserat abgeglichen; Rückruf-Suche beim KBA/NHTSA als Link.
- **Vergleich** von bis zu drei Autos nebeneinander.
- **Checklisten** für Probefahrt, Papiere, Kaufvertrag und Fragen – zum Abhaken je Auto.
- **Ohne Konto.** Autos und Berichte bleiben auf dem iPhone; nur die Fotos einer Station gehen zur Auswertung an die KI und werden dort nicht gespeichert.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Umschalter im Profil, km oder Meilen, Hell- und Dunkelmodus.
- **Gratis:** eine vollständige Besichtigung, Fahrgestellnummer, Checklisten, Vergleich. Danach Abo (Vorschlag 6,99 €/Monat oder 24,99 €/Jahr, 3 Tage gratis).

## Warum es die App braucht
Der Marktführer carVertical (und CARFAX in den USA) verkauft für 25–40 € je Auto Daten aus der Vergangenheit. In den Bewertungen klagen
Käufer über „teuer“ und „leere Berichte“. Rondaro prüft dagegen das Auto, das **heute vor einem steht** – das ist der eigene Nutzen
gegenüber Apple-Regel 4.3. Beides ergänzt sich.

## Die wichtigsten Entscheidungen (Begründung und Alternativen: [BEGRUENDUNG.md](BEGRUENDUNG.md))
| Frage | Entschieden | Nächstbeste Alternative |
|---|---|---|
| Name | Rondaro („ronda“ = Rundgang) – Einigung Claude + Astra | Panelo, Revisio |
| Aussehen | Weiß, Systemschrift, Mint nur für Bedienung, Korall nur für Mängel | Signal (Rot), Glasklar (Violett) – per Schalter fertig |
| Startseite | „Flanke“: Auto, große Befundzahl, Draufsicht, eine Hauptaktion | Prüfauftrag mit Datenblatt, Draufsicht groß |
| Bericht | Urteil zuerst | Prüfprotokoll-Tabelle |
| Geld | 1 Besichtigung gratis, dann Abo | Einmalkauf je Bericht |
| Daten | nur auf dem iPhone, kein Konto | iCloud-Abgleich (später) |

Entscheidungsweg mit allen Zeitpunkten: `koordination/entscheidungen/fahrzeugcheck.md` (Zweig `claude/project-thread-cznay1`).

## Stand
- App baut fehlerfrei in der Prüfung bei GitHub (Bau und Tests grün).
- **TestFlight:** Die App-ID bei Apple ist angelegt (18.12.). Es fehlt nur noch der App-Eintrag in App Store Connect, den nur Niels anlegen kann (ca. 3 Minuten, Anleitung in der Frage `fahrzeugcheck-appstore-eintrag` auf der Projektseite). Danach lädt der Chat die Testversion selbst hoch.
- Store-Texte in 8 Sprachen: `STORE.md`. Übersetzungen gegengelesen: `UEBERSETZUNG_GEPRUEFT.md`.
- Vor dem Einreichen (nur mit Niels' Ja): Markenprüfung „Rondaro“, Preise, Verantwortlicher im Datenschutz, Test mit echten Autos.
