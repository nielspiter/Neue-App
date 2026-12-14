# Soll-Konzept: Lichtung (Handy-Speicher aufräumen – ehrlich und mit Begründung)

Stand: 14.12.2026 · Leitbild: Cleanup (Codeway), Abgleich Swipewipe/Slidebox (`LEITBILD.md`) · Code-Stand: noch kein Code · Punktzahl: keine · Vermerk: Vorsprung ungeprüft

## 1. Anspruch
Wer sein iPhone-Speicher-Problem lösen will, ohne sich ein Wochenabo andrehen zu lassen, öffnet Lichtung und sieht in echten Megabyte, was weg kann –
und bei **jedem** Vorschlag warum: „Bordkarte VIE→BER vom 3.11. – Flug vorbei“, „Bild 3 von 7: einziges mit offenen Augen und scharf“.
Gelöscht wird nur, was man bestätigt; Lichtung erklärt „Zuletzt gelöscht“ (30 Tage) statt den Speicher künstlich voll zu reden.
Stärkste Alternativen: Cleanup (bequem, aber Bezahlsperre/Wochenabo), Swipewipe (Wisch-Spaß, aber ohne Verständnis), Fotos-App „Duplikate“ (gratis, aber nur exakt gleiche Bilder).

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
| --- | --- | --- | --- | --- | --- |
| iPhone-Nutzer 25–65 mit vollem Speicher / großer Mediathek, abo-misstrauisch | „Speicher fast voll“, vor Update/Urlaub, Monatsende | Erst großes Aufräumen, dann monatlich | Cleanup, Swipewipe, Fotos-App | Jahresabo oder Einmalkauf, fair | stark (Kategorie ca. 40 Mio. $/Monat; 58 % der schlechten Cleanup-Bewertungen betreffen Probezeit/Bezahlsperre) |

Zurückstellen, wenn im Test weniger als 30 % der Nutzer im ersten Durchgang mindestens 500 MB freigeben.

## 3. Eigener Nutzen gegen Apple 4.3 (Kategorie „voll“)
Begründung für die Prüfnotiz – Lichtung ist kein weiterer „Cleaner“, sondern ein **Foto-Versteher**:
1. **Abgelaufene Screenshots:** Texterkennung auf dem Gerät findet Bordkarten, Tickets, Paket-/Abholcodes, Einmal-Codes, Gutscheine, Reservierungen
   mit Datum und markiert sie als „abgelaufen seit …“ – das kann weder die Fotos-App noch der Marktführer.
2. **Begründung bei jedem Vorschlag:** Bestes Bild je Serie mit sichtbarem Grund (Schärfe, Augen offen, Gesicht erkannt) statt stummer Vorauswahl
   (Schwäche des Leitbilds: wählt geschlossene Augen).
3. **Ehrliche Megabyte-Bilanz:** echte Dateigrößen, Hinweis „frei erst nach Leeren von ‚Zuletzt gelöscht‘“ mit Weg dorthin; keine Angst-Warnungen,
   kein „Virus“, kein „Beschleunigen“ (Apple 2.3.1).
4. **Monats-Lichtung:** kurzer Wisch-Durchgang durch den neuen Monat (Swipewipe-Prinzip), aber mit Vorsortierung: Abgelaufenes und Serien zuerst.
Risiko bleibt mittel → Hürde in koordination/HUERDEN.md.

## 4. Freigabetest
- Kein Vorschlag ohne Begründung; Schätzungen als „vermutlich“ gekennzeichnet (Trust-Bausteine des Kerns: Sicherheitsstufe, Begründung).
- Megabyte-Zahl = Summe der echten Dateigrößen (PHAssetResource), Abweichung < 5 %.
- Sperrfehler: Löschen ohne iOS-Rückfrage-Ablauf; Vorschlag „abgelaufen“ ohne erkanntes Datum; Bild verlässt das Gerät; Angst-Text („Ihr iPhone ist voll/infiziert“).

## 5. Konkurrenz
| App | Stärke | Schwäche | Beleg |
| --- | --- | --- | --- |
| Cleanup | alles an einem Ort, bequem | Bezahlsperre, Wochenabo, stumme Vorauswahl | LEITBILD.md |
| Swipewipe | Wisch-Ritual nach Monaten, Zähler | kein Verständnis der Bilder | LEITBILD.md |
| Slidebox | Einmalkauf, Alben beim Wischen | wenig Automatik | LEITBILD.md |
| Fotos-App (iOS) | gratis „Duplikate“ | nur exakt Gleiches, keine Screenshots | LEITBILD.md |

## 6. Pflicht
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| P1 | Menü: Lichtung (Start) · Abgelaufen · [Durchgang] · Serien · Ich | Bildschirmfoto Leiste |
| P2 | Start zeigt freizugebende MB je Bereich (Abgelaufen, Serien, Duplikate, Große Videos, Screenshots alt) | Bildschirmfoto |
| P3 | Erstes Löschen in höchstens 4 Tipps ab Start (Bereich · prüfen · Löschen · iOS-Bestätigung) | Zählung |
| P4 | Duplikate + ähnliche Serien mit bestem Bild und Grund | Test mit Beispielbildern |
| P5 | Große Videos nach Größe, mit Länge und MB | Bildschirmfoto |
| P6 | Monats-Durchgang: wischen behalten/weg, Zähler „noch x“, gesammelt löschen | Test |
| P7 | Bilanz nach dem Löschen mit „Zuletzt gelöscht“-Erklärung | Bildschirmfoto |
| P8 | Ehrliche Bezahlseite: Jahr + Einmalkauf, kein Wochenabo, Durchsicht immer gratis | Bildschirmfoto |
| P9 | Fotozugriff: auch „begrenzter Zugriff“ funktioniert mit Hinweis | Test |
| P10 | 8 Sprachen mit Sprachauswahl im Profil (DE, EN, FR, ES, IT, PT, NL, PL), Datumsformate je Sprache für die Erkennung | check_strings, Test |

## 7. Vorsprung
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| V1 | **Ablauf-Erkennung** für Screenshots (Datum + Art) auf dem Gerät | Test mit 20 Beispiel-Screenshots, ≥ 80 % richtig |
| V2 | **Grund-Etikett** an jedem Vorschlag | Bildschirmfoto |
| V3 | **Lichtungs-Bilanz** pro Monat (wie viel frei, wie viel dazugekommen) | Bildschirmfoto |
| V4 | **Erinnerung** „Monats-Lichtung“ am Monatsersten (lokal) | Test |

## 8. Vermeiden
Bezahlseite vor dem ersten Nutzen, Wochenabo, Countdown-Rabatte, „Speicher voll“-/Virus-Angst, „Beschleunigen“, Fake-Scan-Animationen,
Kontakte/Kalender/E-Mail-Aufräumen (Fremdbereiche, mehr Risiko als Nutzen; später prüfen), Werbung, Tracking.

## 9. Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
Keine runden Schattenkarten, kein 2×2-Kachelraster mit Zahl und grauem Untertitel, kein Speicher-Ring als Hauptelement (Branchen-Klischee!),
keine Symbole im Farbkreis, kein „Guten Morgen“, keine Lila/Blau-Verläufe/Glas, keine Emoji/Funkel-Symbole, keine Schablonen-Seiten.
Stattdessen: Hauptelement ist eine **Megabyte-Bilanz** mit bewusster Ungleichheit (große Zahl, darunter Bereiche als Streifen nach Größe),
eigene Etiketten/Stempel für Gründe („ABGELAUFEN 3.11.“, „SCHÄRFSTES“), eigene Strichsymbole, echte Beispielinhalte (Bordkarte, Paketcode,
Konzertkarte), Tonfall: ruhig, ehrlich, ein bisschen trocken. Blindprüfung durch Unter-Agent und Astra.

## 10. Datenblatt
Nichts verlässt das iPhone. Auswertung (Texterkennung, Schärfe, Gesichter, Ähnlichkeit) mit Apples Bilderkennung auf dem Gerät.
Auf dem Gerät gespeichert: Merkliste „behalten“, Bilanz je Monat, Einstellungen. Kein Konto, keine Analyse-Dienste, kein Tracking.

## 11. Preis
Leitbild: 5,95–9,99 €/Woche, 29,99 $/Jahr. Wir (Annahme A1): Durchsicht, Megabyte und Begründungen immer gratis; Löschen gratis bis 150 Bilder/Monat;
„Lichtung Voll“ 19,99 €/Jahr (7 Tage gratis, Erinnerung vor Ablauf) oder 34,99 € einmalig. Kein Wochenabo.

## 12. Zweiter Schritt
Leitbild hat weder Konto noch Webversion → kein zweiter Schritt nötig. Später prüfen: Mac-Fassung (Fotos-Mediathek auf dem Mac).

## 13. Aufbau-Variante und Bildschirme für die Entwürfe
1 Lichtung (Start: MB-Bilanz, Bereiche nach Größe, „Abgelaufen“ oben) · 2 Abgelaufen (Liste der Screenshots mit Art, Datum, Grund) ·
3 Serie (Gruppe ähnlicher Bilder, bestes Bild mit Grund, Rest vorausgewählt) · 4 Durchgang (Wischen im Monat, Zähler) ·
5 Bilanz nach dem Löschen (MB, „Zuletzt gelöscht“-Hinweis) · 6 Große Videos · 7 Ich + Bezahlseite.

## 14. Hürden (koordination/HUERDEN.md)
H1 Apple 4.3 Kategorie voll · H2 Apple 2.3.1 Texte · H3 Markenprüfung „Lichtung“.

## 15. Marke und Gestaltung (SOLL.md Nachtrag 19:40/19:50)
Reihenfolge Name → Markenidee → Symbol → Grundstil → Bildschirm-Varianten, alles aus derselben Idee; jede Stufe Claude + Astra blind, bis zu 3 Runden, dann übernehmen.
- Name: „Lichtung“ ist deutsch → nur Arbeitsname. Claude-Liste: marke/namen-claude.md (1 Fewer, 2 Tria, 3 Ordo); Astra: frage-name-lichtung-1 (läuft).
- Markenidee (vorläufig, passt zu allen drei): „Weniger Fotos, die richtigen bleiben“ – der Bildredakteur am Kontaktbogen, der mit dem Rotstift ruhig auswählt.
  Gefühl: aufgeräumt, ehrlich, ohne Angst. Bildwelt: Kontaktbogen, Rotstift-Kreis, Haarlinien, Megabyte in Monoschrift.
- Symbol: Entwürfe in marke/symbole/ (Raster 3×3 mit rotem Kreis; Rahmen-Stapel mit Strich; ein helles Feld im Raster).
- Grundstil: Kontaktbogen (#F1F2F0, #D7261E, Monoschrift) bleibt, solange die Namenswahl ihn trägt.
- Sprachumschalter: in „Ich“ vorhanden (8 Sprachen + „Wie das iPhone“).
- Nach der Wahl: Anzeigename (InfoPlist 8 Sprachen), Texte mit App-Namen, Symbol, docs/lichtung/*, Bundle-Kennung bleibt.
