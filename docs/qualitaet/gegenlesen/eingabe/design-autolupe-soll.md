# Soll-Konzept (Kurzfassung für den Design-Entwurf): Autolupe

Stand 14.12.2026 · Projekt „fahrzeugcheck“ · Leitbild: carVertical (Fahrzeughistorie per Fahrgestellnummer, Bericht kaufen).
Vollfassung: `Apps/Autolupe/SOLL.md` auf Zweig `claude/fahrzeugcheck-leitbild`.

## 1. Ein Satz
Vor dem Gebrauchtwagen stehen, einmal mit der App ums Auto gehen, 12 Stellen fotografieren – und in zwei Minuten einen ehrlichen
Prüfbericht haben: was auffällt, wie sicher das ist, was man den Verkäufer fragen muss und wie viel man nachverhandeln kann.

## 2. Menüleiste (klassische Leiste unten, Knopf beschriftet über der Leiste)
| Platz | Autolupe | Leitbild | Inhalt |
|---|---|---|---|
| 1 | Garage (Start) | Startseite mit FIN-Feld | aktuelles Auto mit Prüf-Zeitleiste, „Fahrgestellnummer prüfen“ (Kamera oder Tippen, offline entschlüsselt), gemerkte Autos |
| 2 | Berichte | Meine Berichte | alle Prüfberichte, Vergleich von 2–3 Autos nebeneinander, PDF teilen |
| Knopf | Besichtigung starten | – | geführter Rundgang mit 12 Foto-Stationen (bis 4 Fotos je Station), Stationen überspringbar |
| 3 | Checklisten | – | Probefahrt, Unterlagen, Kaufvertrag, Fragen an den Verkäufer; zum Abhaken |
| 4 | Profil | Mein Konto | Sprache, Abo, Datenschutz, Einheiten (km/Meilen), Land – ohne Konto |

## 3. Eigener Nutzen (Apple 4.3)
Prüft das Auto vor Ort statt der Vergangenheit aus Datenbanken: Foto-Rundgang mit KI (Lack-/Spaltmaß-Unterschiede, Rost, Reifenprofil,
Warnleuchten, Kilometerstand-Plausibilität zu Baujahr und Verschleiß), Fahrgestellnummer offline entschlüsselt (Hersteller, Baujahr,
Werk, Prüfzeichen) und gegen das Inserat abgeglichen, Verhandlungsliste mit Spannen, Vergleich mehrerer Autos, Checklisten.
Ohne Konto, Daten auf dem iPhone; zur Auswertung gehen nur die Fotos einer Station (nichts wird gespeichert). Keine eingekaufte
Unfall-/Kilometer-Historie. Freie amtliche Abfragen (KBA-Rückrufe nach Modell, NHTSA, RDW, MOT) nur als Link.
Der Prüfbericht ist kein Gutachten – Befunde immer mit Sicherheitsstufe (sicher / mittel sicher / unsicher) und Begründung.

## 4. Preis (ehrliche Bezahlseite)
Monat 6,99 €, Jahr 24,99 €, 3 Tage gratis, kein Wochenabo. Gratis immer: eine vollständige Besichtigung, Fahrgestellnummer,
Checklisten, gespeicherte Berichte.

## 5. Kein KI-Look (feste Anforderung)
Keine gleich runden Karten mit weichem Schatten, kein 2×2-Kachelraster mit Zahl + grauem Untertitel, keine Symbole im farbigen Kreis,
keine Begrüßung als Kopf, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji-/Funkel-Symbole, keine Creme-Grün-Welt,
keine zentrierten Standard-Leerzustände. Pflicht: bewusste Ungleichheit (Befund groß, Nebensachen klein), mind. 3 Schriftstufen,
eigene Symbole (Auto-Draufsicht mit Stationen), Auswertung aus der Sache erfunden (z. B. Draufsicht-Schadenkarte, Reifenprofil-Skala,
Kilometer-Plausibilitätsstreifen), echte Beispielinhalte, Tonfall: sachlich wie ein erfahrener Kfz-Meister auf der Seite des Käufers.

## 6. Beispielinhalte
VW Golf VII 1.4 TSI, EZ 03/2016, 118.400 km, Inserat 12.900 €, privat; Fahrgestellnummer WVWZZZAUZGW123456
(WVW Volkswagen Pkw · ZZZ Füllzeichen · AU Golf VII · Z Prüfzeichen, in Europa ohne Rechnung · G Modelljahr 2016 · W Werk Wolfsburg ·
123456 Seriennummer). Befunde: Lack Kotflügel vorn rechts weicht ab (mittel sicher, 200–300 €), Reifen vorn 3,0 mm (sicher, 200–300 €),
Spalt Haube rechts 2 mm breiter (unsicher, 0–100 €); Kilometer passen zum Alter (üblich 97–146 Tsd. km). Verhandlungsspanne 400–700 €.
Vergleichsautos: Opel Astra K 1.4 Turbo 2017, 96.000 km, 11.800 €; Škoda Octavia III 1.4 TSI 2016, 134.000 km, 11.400 €.
