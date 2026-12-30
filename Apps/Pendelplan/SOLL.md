# Soll-Konzept: Pendelplan (App für getrennte Eltern, Projekt-id eltern)

Stand: 14.12.2026 · Leitbild: OurFamilyWizard (`LEITBILD.md`) · Code-Stand: noch kein Code · Punktzahl: keine · Vermerk: Vorsprung ungeprüft

## Spitzenplan (30.12.2026)

**Hauptsache:** Ein getrenntes Elternteil sieht sofort, bei wem die Kinder sind, was ansteht und wer wem was schuldet, alles nur auf dem eigenen iPhone.
**Gewolltes Gefühl:** ruhig und fair („ich habe den Überblick, ohne Streit“).
**Signaturmoment (vorhanden):** Die Termine aus dem Elternbrief wachsen als Fähnchen aus der eigenen Wochenstraße mit den zwei Häusern.

### Hauptseiten
| Seite | Zweck | Hauptaktion | Weiter |
|---|---|---|---|
| Heute | bei wem, nächste Übergabe | Foto aufnehmen | Tag, Offenes |
| Plan | Kalender und Tausch | Tag öffnen | Termin, Tausch |
| Ausgaben | offener Betrag und Richtung | Beleg fotografieren | Ausgabe |
| Kinder | Angaben zum Nachsehen | Angabe eintragen | Teilen |
| Ich | Bericht, Sicherung, Einstellungen | Bericht | Teilen |

### Verstöße (A-Regeln) und Abhilfe
- ✓ R1 (A): Termine, Tausch und Notizen wurden ohne Nachfrage und ohne Weg zurück gelöscht. Jetzt „Rückgängig“; bei Ausgaben ersetzt es die Nachfrage. Kinder löschen fragt weiter (viele Angaben).
- ✓ K6 (A): Wischen verwarf begonnene Eingaben (Ausgabe, Termin, Tausch, Kind, Notiz, Mitgabe-Liste, Plan-Assistent). Jetzt bleibt das Blatt.
- ✓ K6 (A): Das Kreuz nach der Foto-Auswertung verwarf das Ergebnis sofort. Jetzt fragt es einmal.
- ✓ Fehler: Ließ sich ein neues Belegfoto nicht speichern, ging das alte still verloren.
- ✓ Fehler: Nach einer beschädigten Datei räumte die nächste Ausgabe alle alten Belegfotos weg.
- ✓ Fehler: Region Saudi-Arabien zeigte in der Datumsauswahl islamische Daten.
- Übrige A-Regeln (F1, F4, S2, K1, K2, K3, K7, T2, T3, T5, B3, B6, D2, D3, D4, D15, D18, E2): kein Verstoß belegt; am Gerät zu bestätigen.

### Mögliche Probleme
| Problem | Vorbeugung | Prüfen |
|---|---|---|
| Brief falsch gelesen | unsichere Angaben als Frage mit Fotostelle, nichts ohne Knopf gesichert | schwierige Briefe |
| Kein Netz bei der Auswertung | Foto-Ablauf des Kerns bietet neuen Versuch | Flugmodus |
| iPhone verloren | verschlüsselte Sicherung (ohne Belegfotos, steht dabei) | sichern und einlesen |
| Erinnerung abgelehnt | Schalter bleibt aus und sagt es | ablehnen |
| Streit um Zahlen | Cent-genau, Richtung in Worten, „keine Rechtsberatung“ | Bericht gegen Handrechnung |
| Apple 4.3 | Nur-Gerät, deutsche Ferien und Wechselmodelle im Prüfertext | Einreichungstext |

### Am Gerät prüfen
Wischen an jedem Blatt, „Rückgängig“ über der Menüleiste und im Tagesblatt (auch größte Schrift), Datumsauswahl mit Region Saudi-Arabien.

### Entscheidet Niels
Soll die verschlüsselte Sicherung künftig auch die Belegfotos enthalten?

## 1. Anspruch
Ein Elternteil nach der Trennung hat **alles zum Kind an einem Ort, nur auf dem eigenen iPhone**: wer wann die Kinder hat (Wechselmodell-Vorlagen,
Ferien je Bundesland), welche Ausgaben angefallen sind und wer wie viel schuldet, was abgesprochen wurde, und die Kinder-Infos. Ein Foto von
Elternbrief, Kita-Aushang, Arztzettel oder Kassenbon wird von der KI zu Termin oder Ausgabe. Weitergeben nur, wenn man selbst will: als PDF,
Kalenderdatei oder Text. Stärkste Alternativen: OFW (stark, aber teuer, zwei Abos, nicht in DE), Elterntakt (deutsch, aber Server-Konto),
geteilter Google-Kalender + WhatsApp (gratis, aber unordentlich, kein Ausgaben-Saldo).

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
| --- | --- | --- | --- | --- | --- |
| Getrennte Eltern 28–50 (DE/AT/CH, später EU), oft der Elternteil, der mehr organisiert | Trennung, neuer Umgangsplan, Streit um Kosten, Termin beim Jugendamt/Anwalt | täglich kurz (Plan), wöchentlich (Ausgaben), selten groß (Bericht) | WhatsApp, geteilter Kalender, Excel, Zettel, Elterntakt | Abo Monat/Jahr, großzügiger Gratis-Teil | mittel (US-Markt 49 Mio. $; DE ohne Marktführer, Nachfrage ungeprüft) |

Zurückstellen, wenn der Test zeigt, dass ohne gemeinsame Ansicht beider Eltern niemand den Plan pflegt (Probe mit 5 Testeltern, Ziel ≥ 3 nutzen ≥ 2 Wochen).

## 3. Eigener Nutzen gegen Apple 4.3
1. **Nur auf dem Gerät, ohne Konto:** kein anderer Co-Parenting-Anbieter arbeitet ohne Server; nichts, was der andere Elternteil einsehen könnte, ohne dass man es schickt.
2. **Deutsche Lage eingebaut:** Wechselmodell 7/7, 2-2-3, 2-2-5-5, Residenzmodell (jedes 2. Wochenende), Nestmodell; Schulferien je Bundesland/Kanton; Feiertage.
3. **Betreuungsanteil in Tagen und Prozent** je Monat/Jahr als Beleg (wichtig für Unterhalt und Kindergeld im Wechselmodell) – mit Hinweis „keine Rechtsberatung“.
4. **Foto rein:** Elternbrief/Aushang → Termine; Kassenbon/Rechnung → Ausgabe mit Betrag, Datum, Kategorie (Kern-Bausteine `ScanFlowView`, Trust).
5. **Eigenes Buch statt Chat:** Absprachen, Übergaben, Tauschwünsche mit Datum und Antwort der Gegenseite festhalten; Bericht als PDF mit Prüfsumme.

## 4. Freigabetest
- 20 Beispielfotos (Elternbriefe, Kita-Pläne, Kassenbons, Arztrechnungen): Termine/Beträge ≥ 90 % richtig, jede Unsicherheit sichtbar markiert, nichts still erfunden.
- Plan-Rechner: 6 Modelle × 12 Monate gegen Hand-Rechnung, 0 Abweichungen bei Tagen/Prozent; Ferien je Bundesland 2027 gegen KMK-Liste.
- Sperrfehler: Daten verlassen das Gerät ohne Auslösen durch den Nutzer; Werbung mit „gerichtsfest“; falscher Saldo.

## 5. Konkurrenz
| App | Stärke | Schwäche | Beleg |
| --- | --- | --- | --- |
| OurFamilyWizard | Marktführer US, Vorlagen, Ausgaben, Nachweis | 150–300 $/Jahr je Elternteil, nicht in DE, Fehler | LEITBILD.md |
| TalkingParents | Nachrichten mit Nachweis | nur Abo, Play 2,6 ★ | LEITBILD.md |
| Elterntakt | deutsch, Vorlagen, Unterhaltsrechner | Server-Konto, Bezahlteil 6,99 €/Monat | LEITBILD.md |
| Getrennt – Gemeinsam | gratis, Freistaat Bayern | 1,8 ★, kaum Funktionen | LEITBILD.md |
| Google-Kalender + WhatsApp | gratis, vorhanden | kein Saldo, kein Anteil, Streit im Chat | – |

## 6. Pflicht
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| P1 | Menü: Heute · Plan · Ausgaben · Kinder · Ich (Buch/Berichte unter „Ich“ oder eigener Reiter je Variante) | Bildschirmfoto Leiste |
| P2 | Start zeigt: bei wem die Kinder heute sind, nächste Übergabe (Tag, Uhrzeit, Ort), offene Punkte (Ausgaben, Tausch) | Bildschirmfoto |
| P3 | Plan-Assistent: Modell wählen (6 Vorlagen + eigenes), Startdatum, wer beginnt, Übergabezeit → Vorschau mit Tagen/% → speichern, ≤ 8 Tipps | Zählung |
| P4 | Ferien/Feiertage je Bundesland bzw. Kanton/Land, Ferienaufteilung (Hälften, gerade/ungerade Jahre) | Test |
| P5 | Ausgabe in ≤ 4 Tipps per Foto (Kassenbon → Betrag, Datum, Kategorie vorausgefüllt), Aufteilung je Kategorie in %, Saldo „wer schuldet wem“ | Zählung |
| P6 | Ausgaben-Status: offen · bezahlt · abgelehnt (von Hand gesetzt, mit Datum) | Test |
| P7 | Änderung/Tausch eintragen mit Antwort der Gegenseite und Datum; Übergabe-Notiz (pünktlich/verspätet/ausgefallen) | Test |
| P8 | Kinder-Infos: Ärzte, Medikamente, Allergien, Schule/Kita, Größen, Kontakte | Test |
| P9 | Export: PDF-Bericht (Zeitraum, Bereiche wählbar, Prüfsumme), .ics-Plan, Text; nur über Teilen-Menü | Test |
| P10 | Ehrliche Bezahlseite: Gratis-Teil, Monat + Jahr, kein Zwang für den anderen Elternteil | Bildschirmfoto |
| P11 | Zustimmung zur KI-Auswertung vor dem ersten Foto (Kern); App-Sperre mit Face ID (sensible Daten) | Test |
| P12 | 8 Sprachen mit Sprachauswahl im Profil (DE, EN, FR, ES, IT, PT, NL, PL) | check_strings |

## 7. Vorsprung (Markenzeichen auf dem Start)
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| V1 | **Pendel-Leiste**: 14 Tage als durchgehendes Band in zwei Farben (Zuhause A/B), Übergaben als Kerbe mit Uhrzeit – kein Monatsraster als Start | Bildschirmfoto |
| V2 | **Anteils-Waage**: Betreuungstage und Ausgaben-Saldo als eine waagrechte Waage (links ich, rechts der andere) statt Ring/Kacheln | Bildschirmfoto |
| V3 | **Brief zu Termin**: Foto eines Elternbriefs → Terminvorschläge zum Abhaken | Test |
| V4 | **Ruhiger Bericht**: PDF in sachlicher Sprache, ohne Vorwürfe, mit Prüfsumme je Seite | Test |

## 8. Vermeiden
Chat zwischen den Eltern, Server, iCloud-Teilen (Inhaber 13.12.), Konten, Werbung mit „gerichtsfest“/„Beweis“, Bewertung des anderen Elternteils,
GPS-Überwachung, Tonfall-Bewertung fremder Nachrichten, Wochenabo, Bezahlseite vor dem ersten Plan, Kinder-Fotos an die KI (nur Dokumente).

## 9. Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
Keine runden Karten mit weichem Schatten, kein 2×2-Kachelraster, keine Symbole in Farbkreisen, kein „Guten Morgen“-Kopf, kein Fortschrittsring,
keine Lila/Blau-Verläufe, kein Glas, keine Emoji/Funkel-Symbole. Naheliegende Klischees dieser Kategorie ausdrücklich meiden: Pastell-Familien-
Illustrationen, Herzchen, Regenbogen, zwei Häuschen-Symbole. Stattdessen: Fahrplan-/Zeitband-Logik (Pendel-Leiste), Zahlen groß und nüchtern,
bewusste Ungleichheit (heute groß, Rest klein), eigene Strichsymbole (Schlüssel, Rucksack, Waage), echte Beispielinhalte („Mi 16:30 Übergabe an der
Kita Sonnenblume, Leo + Mia“). Tonfall: ruhig, neutral, nie wertend. Blindprüfung durch Unter-Agent und Astra.

## 10. Datenblatt
Zur Foto-KI (Proxy, speichert nichts; Kernfunktion): nur Fotos von Dokumenten (Elternbrief, Aushang, Beleg) und die Sprache. Nur auf dem Gerät:
Plan, Übergaben, Ausgaben, Belegfotos, Kinder-Infos, Notizen, Berichte, Einstellungen. Keine Konten, keine Werbung, keine Analyse-Dienste.
Weitergabe nur durch den Nutzer selbst (Teilen-Menü). Kein iCloud-Abgleich (Inhaber 13.12.); Datensicherung als verschlüsselte Datei zum Selbst-Speichern.

## 11. Preis (Annahme A4)
Gratis: Plan mit allen Vorlagen, Heute-Ansicht, Kinder-Infos (Grundnutzen ohne Abo, ehrlich). Pendelplan Plus: 3,99 €/Monat oder 29,99 €/Jahr
(7 Tage gratis): Ausgaben + Saldo, Foto-KI (fair bis 100 Fotos/Monat), Ferien je Bundesland, PDF-Berichte, Buch. Nur ein Elternteil braucht die App.

## 12. Zweiter Schritt
Eltern-Übergabe als Datei: Elternteil A schickt seinen Plan/Ausgaben als Datei, B übernimmt sie in seine App (ohne Server). Unterhalts-Hilfe mit
Düsseldorfer Tabelle nur nach Rechtsprüfung. Keine Webversion.

## 13. Hürden (koordination/HUERDEN.md)
H1 Rechtsprüfung Familienrecht (Anteil/Unterhalt-Hinweise, Wortwahl „nachvollziehbar“) · H2 Datenschutz sensibler Kinder- und Gesundheitsdaten
(Face-ID-Sperre, nur Gerät, Datenblatt) · H3 Dokumentfotos an KI-Anbieter (Kernfunktion, Zustimmung) · H4 Nutzen ohne gemeinsame Ansicht ungeprüft
(Probe) · H5 Ferien-Daten je Bundesland/Kanton: Quelle und jährliche Pflege · H6 Apple 4.3 (Kategorie mit vielen Apps; Nutzen 3.1–3.5).
