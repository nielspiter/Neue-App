# Soll-Konzept: Wortfang (Sprachen lernen aus dem eigenen Alltag)

Stand: 14.12.2026 · Leitbild: Duolingo (`LEITBILD.md`), Abgleich Babbel · Code-Stand: noch kein Code · Punktzahl: keine · Vermerk: Vorsprung ungeprüft
Arbeitsname „Wortfang“ (Markenprüfung = Hürde, siehe koordination/HUERDEN.md).

## 1. Anspruch
Wer eine Sprache für den echten Alltag lernen will (Urlaub, Umzug, Partner, Beruf), fotografiert Dinge, Schilder und Speisekarten um sich herum und bekommt
daraus in Sekunden Wörter mit Beispielsatz und Aussprache, die Wortfang in kurzen täglichen Runden nach Plan wiederholt – ohne Strafpunkte, ohne Energie-Sperre.
Stärkste Alternativen: Duolingo (gratis, spielerisch, aber Lehrbuch-Wortschatz und Energie-Sperre), Babbel (gesprächsnah, teuer), Foto-Vokabel-Apps
(nur Wörterbuch mit Kamera, kein Lernweg).

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
|---|---|---|---|---|---|
| Erwachsene 25–55, DACH und Europa, mit konkretem Anlass (Reise, Umzug, Partner, Job) | vor/auf der Reise, beim Einkaufen, abends 5 Minuten | täglich | Duolingo Super (US 83,99 $/Jahr), Babbel (US 107,99 $/Jahr), Zettel | Abo Jahr/Monat | hoch für den Markt (Duolingo 12,5 Mio. Zahlende), Nische ungeprüft |
Zurückstellen, wenn nach 4 Wochen Test weniger als 25 % der Testnutzer an 4 von 7 Tagen eine Runde machen.

## 3. Eigener Nutzen gegen Apple 4.3 (Kategorie voll)
1. **Der eigene Alltag ist der Kurs:** Jedes Foto wird zu einer „Szene“ (z. B. „Meine Küche“, „Bäckerei Ecke Hauptstraße“) mit 3–8 Wörtern, Artikel,
   Beispielsatz und Aussprache. Kein anderer Branchenführer lernt aus den eigenen Fotos; die Foto-Vokabel-Apps haben keinen Lernweg.
2. **Wiederholung nach Plan ohne Strafe:** Wörter kommen nach festen Abständen wieder (1–3–7–14–30 Tage), Fehler verlängern nur die Übung, nie eine Sperre.
3. **Text-Fotos:** Speisekarte, Schild, Fahrplan → Übersetzung Zeile für Zeile + „diese 5 Wörter merken?“.
4. **Startpaket ohne Kamera:** 12 Alltagsszenen (Café, Bahnhof, Arzt …) je Sprache, damit die App vom ersten Tag an trägt.

## 4. Freigabetest (Foto-KI)
- KI erkennt Gegenstände/Text und liefert Wort + Artikel + Mehrzahl + Beispielsatz in Zielsprache; Sicherheitsstufe je Wort (Trust-Baustein); unsichere Wörter
  markiert „bitte prüfen“, Nutzer kann jedes Wort ändern oder löschen.
- Sperrfehler: falsches Geschlecht/Artikel bei häufigen Wörtern → Prüfliste mit 200 Alltagswörtern je Sprache vor Freigabe.

## 5. Konkurrenz
| App oder Weg | Stärke | Schwäche |
|---|---|---|
| Duolingo | spielerisch, Serie, gratis, riesig | Energie-Sperre, Lehrbuch-Sätze, Kurs-Umbauten, Abo-Druck |
| Babbel | gesprächsnah, Grammatik | teuer, wenig Spiel |
| LingoCam/CamLingo/SnapIt u. a. | Foto → Wort | kein Lernweg, keine Wiederholung, kleine Anbieter |

## 6. Pflicht (vom Leitbild übernommen, Ablauf vertraut)
| Nr. | Punkt | Woran ein Test es erkennt |
|---|---|---|
| P1 | Menüleiste 5 Reiter: Heute · Szenen · [Fangen (Kamera)] · Wörter · Ich | Bildschirmfoto |
| P2 | Tagesrunde in höchstens 2 Tipps ab Start, 3–5 Minuten, 10–15 Aufgaben (Bild→Wort, Hören→Wort, Satz legen, Sprechen nachsprechen, Paare) | Zählung |
| P3 | Serie (Tage in Folge) mit einem freien Tag je Woche ohne Bezahlen | Test |
| P4 | Foto → fertige Szene in höchstens 3 Tipps | Zählung |
| P5 | Einstieg: Zielsprache, Anlass, Niveau (Selbsteinschätzung), Minuten je Tag | Fragebogen |
| P6 | Ehrliche Bezahlseite: Jahr + Monat, 7 Tage Test, Abbuchungstag, „was gratis bleibt“ | Bildschirmfoto |
| P7 | Aussprache auf dem Gerät (iOS-Stimme), Sprechen-Aufgabe mit Spracherkennung auf dem Gerät | Test im Flugmodus |

## 7. Vorsprung
| Nr. | Punkt |
|---|---|
| V1 | Eigene Fotos als Szenen (Abschnitt 3.1) |
| V2 | Keine Energie, keine Herzen, keine Werbung; gratis: Startpaket + 3 Fotos/Tag + Tagesrunde |
| V3 | Text-Fotos (Speisekarte, Schild) mit Merken-Knopf |
| V4 | „Reise-Modus“: vor einem Datum Szenen für den Zielort priorisieren |

## 8. Vermeiden
Energie/Herzen, Ranglisten mit Fremden (Daten verlassen das Handy), Werbung, Maskottchen-Schuld-Mitteilungen, Konto-Pflicht.

## 9. Datenblatt
Verlässt das Handy (Kernfunktion, Inhaber 14.12. 19:00): nur das aufgenommene Foto (verkleinert) + Ziel-/Muttersprache an den Proxy zur KI-Auswertung;
der Proxy speichert nichts. Alles andere (Wörter, Fortschritt, Serie, Fotos) nur auf dem iPhone. Aussprache und Spracherkennung auf dem Gerät.
Proxy-Rezept: `proxy/src/recipes/wortfang.ts`.

## 10. Sprachen
App-Oberfläche: DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil („Wie das iPhone“ + 8). Lernsprachen erste Fassung: dieselben 8 (jede außer der
Oberflächensprache), Startpaket je Lernsprache. App-Store-Texte in 8 Sprachen.

## 11. Zweiter Schritt (leitbild_info)
Duolingo hat Webversion und Konto-Abgleich → später: Abgleich über die iCloud des Nutzers (CloudKit privat) + „Mit Apple anmelden“ nur falls nötig; Webversion
als Lesezugriff auf eigene Szenen (nachrangig).

## 12. Kein KI-Look (Inhaber 14.12. 18:15 B, Pflicht)
Keine verbotenen Muster (runde Karten mit Schatten, 2×2-Kacheln, Symbol im Farbkreis, „Guten Morgen“, Fortschrittsring als Hauptelement, Verläufe, Emoji,
Funkel-Symbole). Stattdessen: eigenes Raster mit Ungleichheit, 3 Schriftstufen, eigene Symbole, ein zur Sache erfundenes Fortschrittsbild
(Idee: „Fangnetz“/Wortsammlung als Karteikasten-Fächer statt Ring), echte Beispielwörter. Blindprüfung Claude-Unter-Agent + Astra.

## 13. Aufbau-Variante (docs/VARIANTEN.md)
Menü floating · Fortschritt counter · Antworten tiles · Titel links · Bezahlseite calm · Analyse rings (Kombination noch frei; eigene 5er-Leiste wie Bibel).

## 14. Preis
Duolingo Super US 83,99 $/Jahr. Vorschlag: **49,99 €/Jahr, 8,99 €/Monat**, 7 Tage Test (deutlich unter Babbel, nahe Duolingo-DE). Am iPhone prüfen.

## 15. Hürden (merken, nicht anhalten)
Markenname „Wortfang“ prüfen; Fotos an KI-Anbieter (Datenblatt, Zustimmung); Qualität der KI-Übersetzung (Prüfliste je Sprache); Lizenz für Startpaket-Inhalte
(selbst erstellt → keine); App Store Connect Eintrag.

## 16. Marke und Gestaltung (Inhaber 14.12. 19:40/19:50, Pflicht)
1. Internationaler Name: „Wortfang“ fällt durch (nur Deutsch). Vorschlag Claude: **Etiqo** (Wurzel „Etikett“ in allen 8 Sprachen gleich, e-TI-ko), Prüfung in `marke/namen.md`;
   Astra schlägt unabhängig vor, Abstimmung bis 3 Runden, dann übernehmen. Untertitel im App Store je Sprache übersetzt, Name bleibt gleich.
2. Mehrsprachig von Anfang an: 8 Sprachen + Sprachumschalter (umgesetzt in L10n.swift).
3. Reihenfolge: Name → Markenidee („jedem Ding im Alltag ein Etikett in der neuen Sprache aufkleben“) → Logo (Prägeband-Etikett) → Grundstile (Prägeband passt
   bereits zur Markenidee) → Bildschirme. Ergebnis und verworfene Vorschläge in `marke/`.
4. Jede Stufe Claude + Astra, blind, bis zu 3 Runden; Zusatzkriterium „passt zu Name und Markenidee“.
