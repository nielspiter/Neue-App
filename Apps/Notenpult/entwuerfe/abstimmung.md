# Abstimmung Entwürfe v2 (leicht und modern) – NotaVolta

Alte Abstimmung (schwerer Stil Stichplatte): alt/abstimmung-v1.md.

## Runde 1 (14.12.2026 ~23:20 Wien)
| Bildschirm | Entwerfer (Claude) | Blinder Zweitprüfer (Claude) | Astra blind | Vorläufig |
|---|---|---|---|---|
| Grundstil | Volta | Volta 8,3 (Kammerton 7,4; Pianissimo 6,6 – KI-Look) | offen | Volta |
| 1 Pult | 2 | 2 (8,45) | offen | 2 |
| 2 Auswertung | 2 | 4 (8,7) | offen | 4 |
| 3 Üben | 3 | 3 (8,4) | offen | 3 |
| 4 Stücke | 2 | 2 (8,5) | offen | 2 |
| 5 Tagebuch | 3 | 2 (8,5) | offen | 2 |
| 6 Fortschritt | 2 | 2 (8,7) | offen | 2 |
| 7 Profil | 2 | 3 (8,35) | offen | 3 |

Querbefunde Zweitprüfer (behoben): einheitliche Farbe „wackelig“ (--warn), Darstellungsfehler 5-4, Daten 3-4, Menüleisten-Symbole einheitlich.
Weiß auf Tomatenrot nur ca. 3:1 → in der App Hauptknopf als dunkle Pille (accentFill = Tinte), Tomatenrot nur für Markierungen.
Astra: frage-prio-design-instrument-entwurf-2 (eigene Stile/Varianten) und frage-prio-abstimmung-instrument-v2-1 (blind P/Q/R, Schlüssel v2/blind-schluessel-astra.json).

## v2 Runde 1 – Astra blind (eingelesen 15.12. ~03:50 Wien von Teil 2, weil Teil 3 ohne Wecker stand)
Schlüssel v2/blind-schluessel-astra.json. Astra Platz 1: 1-2, 2-2, 3-3, 4-2, 5-2, 6-3, 7-4; Stil S2 = **Kammerton** (8,8; Volta 8,1, Pianissimo 7,6).
Claude Platz 1: 1-2, 2-4, 3-3, 4-2, 5-2, 6-2, 7-3; Stil Volta.
→ **Einig: 1, 3, 4, 5.** Uneinig: 2 (V2 vs V4), 6 (V3 vs V2), 7 (V4 vs V3), Grundstil (Kammerton vs Volta). Runde 2 nötig (bis 3 Runden).
Astra-Urteil: kein Stil schon unverwechselbar; Identität aus echtem Notenfoto + Takt-Streifen + Tempo-Treppe. Verbesserungen je Platz 1: astra-antworten/frage-prio-abstimmung-instrument-v2-1.md Abschnitt 3.
Astra-Entwürfe (Aqua Clara, Rubin, Nordlicht; 14 Varianten) mit lies_astra.py eingelesen; Rendern (node entwuerfe/rendere.js alle) noch offen. Logo Runde 2: astra-antworten/frage-logo-instrument-2.md.

## v2 Runde 2 – Claude prüft Astras Begründungen (15.12. ~08:00 Wien, Teil 2 vertretungsweise)
- Bildschirm 2: Astra V2 („meine Noten, meine Abschnitte, mein Übeplan“; Q-Bedienfeld verdeckt Ergebnis) – stimmt mit dem schon gebauten Kern (Rahmen auf dem Foto) überein → **Claude stimmt zu: 2-2.**
- Bildschirm 6: Astra V3 (echter Zeitplan mit Wochenzielen, Puffer, anpassbar; Q-Prognose suggeriert falsche Genauigkeit) → **Claude stimmt zu: 6-3**, mit Auflage: „erledigt“ nur bei Zieltempo, sonst „sauber bei 112 von 120“.
- Bildschirm 7: Astra V4 (vertraute Einstellungsliste, Sprachen ausgeschrieben; Profil braucht Vorhersehbarkeit) → **Claude stimmt zu: 7-4.**
- Grundstil: Astra Kammerton (klarere Zustandsfarben Blau/Gelb/Dunkelgrau, kräftigere Schrift, kein Orange wie der Marktführer) → **Claude stimmt zu: Kammerton.**
- Ehrlichkeits-Auflagen Astra: Tempo aus „Allegro“ als Schätzung kennzeichnen („geschätzt“), schwere Stellen als „vermutlich“ (SourceNote .estimated ist da; Wortwahl prüfen).
→ **EINIGUNG nach Runde 2: Stil Kammerton; 1-2, 2-2, 3-3, 4-2, 5-2, 6-3, 7-4.** Platz 1 sofort bauen (vorab freigegeben, SOLL 18:15).
Einbau (für Teil 3): `NotenpultStyle.kammerton` anlegen (Readex Pro, OFL, in Resources/Fonts; Farben aus v2/stile.json), `current = kammerton`, Bildschirme 6/7 nach v2/html/6-3, 7-4 angleichen, CI-Lauf, Logo-Farbe an Kammerton-Blau anpassen.
