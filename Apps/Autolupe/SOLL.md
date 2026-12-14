# Soll-Konzept: Autolupe (Projekt „fahrzeugcheck“)

Stand 14.12.2026 · Grundlage `LEITBILD.md` (Leitbild carVertical, US: CARFAX), Annahmen in `koordination/entscheidungen/fahrzeugcheck.md` (cznay1).
Regel Leitbild-Verfahren Schritt 3: bewährte Abläufe übernehmen, eigenes Aussehen, eigener Name, eigene Texte, nie Bilder/Logos/Texte des Leitbilds.

## 1. Ein Satz
Vor dem Gebrauchtwagen stehen, einmal mit der App ums Auto gehen, 12 Stellen fotografieren – und in zwei Minuten einen ehrlichen
Prüfbericht haben: was auffällt, wie sicher das ist, was man den Verkäufer fragen muss und wie viel man dafür nachverhandeln kann.

## 2. Menüleiste (Leitbild: Start mit Fahrgestellnummer · Meine Berichte · Konto)
| Platz | Autolupe | Leitbild | Inhalt |
|---|---|---|---|
| 1 | **Garage** (Start) | Startseite mit Fahrgestellnummer-Feld | aktuelles Auto mit Prüf-Zeitleiste, „Fahrgestellnummer prüfen“ (Kamera oder Eintippen, offline entschlüsselt), gemerkte Autos |
| 2 | **Berichte** | Meine Berichte | alle Prüfberichte, Vergleich von 2–3 Autos nebeneinander, PDF teilen |
| Knopf | **Besichtigung starten** (beschriftet, über der Leiste) | – | geführter Rundgang mit 12 Foto-Stationen |
| 3 | **Checklisten** | – (eigen) | Probefahrt, Unterlagen, Kaufvertrag, Fragen an den Verkäufer; zum Abhaken |
| 4 | **Profil** | Mein Konto | Sprache, Abo, Datenschutz, Einheiten (km/Meilen), Land |

## 3. Kernabläufe (Tipps: Leitbild → Autolupe)
| Ablauf | Leitbild | Autolupe (Ziel) |
|---|---|---|
| Fahrgestellnummer prüfen | 6–8 + 17 Zeichen tippen, Kauf | 2 (Foto der Nummer) oder Tippen; Ergebnis gratis, offline |
| Fahrzeug bewerten | Bericht kaufen (24,99–38,99 €) | Rundgang: 1 Tipp je Station (12), Stationen überspringbar |
| Bericht ansehen/teilen | 2–3 | 1 (Bericht öffnet sich) / 2 (Teilen als PDF) |
| zwei Autos vergleichen | nicht vorhanden | 3 |

## 4. Übernommen / weggelassen / eigener Nutzen
- **Übernommen:** Fahrgestellnummer als Einstieg, Bericht mit klaren Abschnitten (Kilometer, Schäden, Ausstattung), Markt-Spanne als Verhandlungshilfe,
  PDF zum Teilen, Liste „Meine Berichte“.
- **Weggelassen:** Konto, eingekaufte Historien-Daten (Hürde Geld/Vertrag), Webversion, Guthaben-System. Keine Bilder, Farben, Texte, Namen des Leitbilds.
- **Eigener Nutzen (Apple 4.3):** prüft das Auto vor Ort statt der Vergangenheit aus Datenbanken: Foto-Rundgang mit KI (Lack-/Spaltmaß-Unterschiede,
  Rost, Reifenprofil, Warnleuchten, Kilometerstand-Plausibilität zu Baujahr und Verschleiß), Fahrgestellnummer offline entschlüsselt (Hersteller, Baujahr,
  Werk, Prüfziffer) und gegen das Inserat abgeglichen, Verhandlungsliste mit Spannen, Vergleich mehrerer Autos, Checklisten. Ohne Konto, Daten auf dem iPhone.
  Freie amtliche Abfragen (NHTSA-Rückrufe, RDW, MOT, KBA-Rückrufe) nur als Link.

## 5. Erster Stand (Testversion 1)
Garage, Fahrgestellnummer (Kamera + Tippen, offline), Rundgang 12 Stationen (bis 4 Fotos je Auswertung über den Kern), Prüfbericht mit Vertrauens-Bausteinen
(Spanne, Sicherheitsstufe, Begründung), Verhandlungsliste, Berichte + Vergleich, Checklisten, Profil mit Sprachauswahl, ehrliche Bezahlseite, 8 Sprachen.

## 6. Aufbau-Variante (`docs/VARIANTEN.md`, kleinster Abstand 8 von 15, auch zu Wegbuch geprüft)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Autolupe (Fahrzeug-Check) | classic | segments | tiles | mittig | straightToScan | calm | checklist | none | timeline | filled | rounded, solid | grouped | default, heavy |

## 7. Preis (Vorschlag, Geld entscheidet der Inhaber)
Monat 6,99 €, Jahr 24,99 €, 3 Tage gratis, kein Wochenabo. Gratis immer: eine vollständige Besichtigung, Fahrgestellnummer, Checklisten, gespeicherte Berichte.
Begründung: ein Bericht beim Leitbild kostet 24,99–38,99 € einmalig; Autokäufer prüfen meist 3–6 Autos in wenigen Wochen (Monatsabo passt).

## 8. Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
Keine gleich runden Karten mit weichem Schatten, kein 2×2-Kachelraster mit Zahl + grauem Untertitel, keine Symbole im farbigen Kreis, keine Begrüßung als Kopf,
kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji-/Funkel-Symbole, keine Creme-Grün-Welt, keine zentrierten Standard-Leerzustände.
Pflicht: bewusste Ungleichheit (Befund groß, Nebensachen klein), mind. 3 Schriftstufen, eigene Symbole (Auto-Draufsicht mit Stationen), Auswertung aus der Sache
erfunden (Draufsicht-Schadenkarte, Reifenprofil-Skala, Kilometer-Plausibilitätsstreifen), echte Beispielinhalte (z. B. VW Golf VII 1.4 TSI, 2016, 118.400 km,
WVWZZZAUZGW123456), Tonfall: sachlich wie ein erfahrener Kfz-Meister, der auf der Seite des Käufers steht.

## 9. Eigenständigkeit und Abstimmung (Nachträge 15:40–18:35)
5 eigene Grundstile mit eigenem Schriftpaar (Stilregister), je Bildschirm 5 Varianten inkl. Nachzeichnung carVertical, Astra entwirft mit (≥ 1 Grundstil,
2 Varianten je Bildschirm), Bewertung A25 B20 C15 D10 E20 F10, Mindestabstand ≥ 4/6 sichtbar und ≥ 3/6 im Aufbau, 2 Markenzeichen auf dem Start
(Vorschlag: Draufsicht-Schadenkarte des Autos und Fahrgestellnummer-Streifen mit entschlüsselten Feldern). Platz 1 wird ohne Rückfrage gebaut.
Bildschirme: 1 Garage · 2 Rundgang (Foto-Station) · 3 Prüfbericht · 4 Menüleiste · 5 Berichte/Vergleich · 6 Fahrgestellnummer · 7 Profil.

## 10. Hürden (koordination/HUERDEN.md)
Historien-Daten (Geld), Prüfbericht ist kein Gutachten (Recht), Fotos an die KI (Datenblatt), Markenprüfung „Autolupe“.

## 11. Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50)
1. Internationaler Name: „Autolupe“ fällt durch (Lupe ist deutsch). Claude-Vorschläge `marke/namen-claude.md` (Platz 1 **Revisio** – in allen 8 Sprachen das Wort
   für die Durchsicht), Astra schlägt unabhängig vor (`frage-name-autolupe-1`), blinde gemeinsame Wahl bis 3 Runden, dann übernommen. Untertitel je Sprache übersetzt.
2. Mehrsprachig von Anfang an: 8 Sprachen + Sprachumschalter im Profil, Store-Texte und Bildschirmfotos je Sprache.
3. Reihenfolge: Name → Markenidee (ein Satz) → Logo → Grundstile → Bildschirme, alles aus derselben Idee. Der Grundstil „Prüfbericht“ passt zu Revisio/Inspekto;
   nach der Namenswahl werden Logo und Stil darauf abgestimmt (Funktionen bleiben). Ergebnisse in `marke/`.
