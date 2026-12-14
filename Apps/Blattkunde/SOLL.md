# Soll-Konzept: Blattkunde (Pflanzen bestimmen; Arbeitsname, Name wird mit Astra gewählt)

Stand: 14.12.2026 · Messlatte 3.2 · Code-Stand: Testversion gebaut (Teil 2, Prüflauf offen) · Punktzahl: – (Selbstnote folgt nach erster Testversion) · Vermerk: Vorsprung ungeprüft
Quellen: `Apps/Blattkunde/LEITBILD.md` (PictureThis, Websuche 14.12.), Rangliste 4.12. (Markt „Pflanzen & Natur bestimmen“).

## 1. Anspruch
Wer eine unbekannte Pflanze vor sich hat (Zimmer, Garten, Spaziergang), weiß nach einem Foto in unter 10 Sekunden, was es ist, **wie sicher** das ist,
ob sie für Kind, Hund oder Katze giftig ist und was sie braucht. Besser als PictureThis, wenn: bei Unsicherheit ehrlich „unsicher“ statt falscher Name,
Gift-Antwort ohne Scrollen, kein Abo-Druck vor dem ersten Ergebnis. Stärkste Alternative: Google Lens / Pl@ntNet (kostenlos), PictureThis (Abo).

## 2. Bedarfsblatt
Zahler: Zimmer-/Gartenpflanzen-Besitzer, Eltern, Hundehalter. Moment: neue Pflanze, kranke Pflanze, „ist das giftig?“. Häufigkeit: mehrmals im Monat (Saison).
Alternative: PictureThis 24,99–39,99 €/$ im Jahr, Google Lens gratis ohne Pflege. Modell: Jahresabo (~19,99 €) + Monatsabo, 3 Bestimmungen gratis; Belegstärke mittel
(Marktumsatz US 52,7 Mio $). Zurückstellen, wenn die KI-Bestimmung im Test unter 80 % Top-3-Treffer liegt.

## 3. Freigabetest
- Erkennbar: Art/Gattung aus Blatt, Blüte, Frucht, Rinde, Wuchs; Krankheitszeichen (Flecken, Welke, Schädlinge) mit Wahrscheinlichkeit.
- Schluss: Name mit Sicherheitsstufe und 2 Alternativen; Pflege-Steckbrief; Gift-Hinweis mit Quelle. Nie: „essbar/unbedenklich zum Verzehr“, keine Pilze, keine medizinische Anwendung.
- Sperrfehler: giftige Pflanze als „ungiftig“ ohne Unsicherheitshinweis; Essbarkeits-Aussage.
- Ziel: ≥ 85 % Top-1 bei 50 Testfotos häufiger Zimmer-/Gartenpflanzen; unter Sicherheitsstufe „mittel“ zwingend „noch ein Foto (Blüte/Blattunterseite)“.

## 4. Konkurrenten
| App oder Weg | Stärke | Schwäche | Beleg |
|---|---|---|---|
| PictureThis | Riesige Datenbank, Diagnose, Erinnerungen | Abo-Ärger, „immer eine Antwort“, aufdringliche Bezahlseite | LEITBILD §4–5 |
| Planta | Pflegeplan, Lichtmesser | Bestimmen schwächer, Abo | Rangliste |
| Pl@ntNet / Google Lens | kostenlos, gut | keine Pflege, kein Garten, keine Gift-Ampel | MSU-Vergleich |

## 5. Pflicht (Funktionen und Menüführung wie Leitbild, eigenes Aussehen)
| Nr. | Punkt | Test erkennt | Stand |
|---|---|---|---|
| P1 | Menüleiste mit mittiger Kamera: Entdecken · Diagnose · **Bestimmen** · Mein Garten · Profil | 5 Reiter, Kamera mittig | gebaut 14.12. (Prüflauf offen) |
| P2 | Bestimmen in 2 Tipps, bis zu 4 Fotos (ScanFlowView), Mediathek | Tipps gezählt | gebaut 14.12. (Prüflauf offen) |
| P3 | Ergebnis: Name (deutsch + botanisch), Sicherheitsstufe, 2 Alternativen, Steckbrief (Wasser, Licht, Boden, Temperatur, Düngen) | Abschnitte vorhanden | gebaut 14.12. (Prüflauf offen) |
| P4 | Gift-Ampel Mensch/Kind, Hund, Katze mit Quelle + Hinweis Giftnotruf/Tierarzt | erste Zeile des Ergebnisses | gebaut 14.12. (Prüflauf offen) |
| P5 | Diagnose mit 3–4 Fotos: Ursache, Wahrscheinlichkeit, Schritte | Ablauf durchspielbar | gebaut 14.12. (Prüflauf offen) |
| P6 | Mein Garten: Pflanzen speichern, Gieß-/Dünge-Erinnerungen (lokale Mitteilungen), Verlauf | Erinnerung kommt | gebaut 14.12. (Prüflauf offen) |
| P7 | Lichtmesser mit Kamera-Helligkeit (auf dem Gerät) | Wert ändert sich mit Licht | gebaut 14.12. (LightMeter.swift, Garten + Pflanze), Test LightMath |
| P8 | Ehrliche Bezahlseite nach dem ersten Ergebnis, 3 Gratis-Bestimmungen | keine Bezahlseite vor Kamera | gebaut 14.12. (Prüflauf offen) |
| P9 | 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) + Sprachauswahl im Profil | check_strings grün | DE/EN fertig, 6 Sprachen in Arbeit |
| P10 | Kein KI-Look (SOLL.md Nachtrag 18:15 B): max. 1 Standardmuster; eigene Schrift-Rangordnung (3 Stufen), eigene Symbole, Herbar-/Etiketten-Details mit Absicht, Blindprüfung „Agentur“ | Prüfer Claude-Unter-Agent + Astra | offen |
| P11 | Abgleich über die iCloud des Nutzers (Garten), keine eigenen Server | zweites Gerät zeigt Garten | offen (2. Schritt) |

## 6. Vorsprung
| Nr. | Punkt | Test erkennt |
|---|---|---|
| V1 | „Ich bin unsicher“-Weg: unter Stufe mittel gezielte Foto-Bitte (welcher Teil) statt geratener Name | Testfotos mit schlechtem Licht |
| V2 | Gift-Ampel für Kind/Hund/Katze ohne Scrollen, auch im Garten als Filter „giftig für meine Tiere“ | Fragebogen fragt Haushalt (Kinder, Hund, Katze) |
| V3 | Kündigung/Preis sichtbar, keine zweite Bezahlseite, kein Testabo-Zwang | Bezahlseite-Prüfung |
| V4 | Pflanzen-Etikett (Herbar-Karte) zum Teilen/Drucken, ganz lokal | Teilen-Blatt |

## 7. Vermeiden
| Nr. | Fehler | Test |
|---|---|---|
| X1 | Bezahlseite vor der ersten Nutzung (PictureThis) | erster Start |
| X2 | Immer eine Antwort, auch bei Unsinn-Fotos | Foto eines Stuhls → „keine Pflanze erkannt“ |
| X3 | Essbarkeit/Heilwirkung | Prompt + Schema verbieten |
| X4 | Konto-Zwang | ohne Anmeldung voll nutzbar |

## 8. Datenblatt
Verlässt das iPhone: nur die Fotos (max. 4, verkleinert) + Sprache, beim Bestimmen/Diagnose an den Proxy (proxy/src/recipes/pflanzen.ts) → KI-Anbieter; nichts gespeichert.
Garten, Erinnerungen, Fragebogen: nur auf dem Gerät (später iCloud des Nutzers).

## 9. Abgrenzung im Portfolio (Apple 4.3)
Rasenrat (Rasen-Zustand, ruht) und Entdeckerfuchs (Kinder-Sticker, zurückgestellt) haben andere Aufgaben; eigene Aufbau-Variante je docs/VARIANTEN.md (wird zugeteilt).

## 10. Verlauf der Runden
| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
|---|---|---|---|---|
| 0 | 14.12.2026 | Soll 1 | – | erste Fassung aus Leitbild |

## Offen (Mindestumfang Nachtrag 19:15)
Videos erst 6 von 15 beauftragt; App-Store-Bildschirmfotos und 40 Bewertungen fehlen (Seiten gesperrt, HUERDEN); Funktionsliste vollständig nach Video-Auswertung.

## Ergänzung Konto 2 (14.12.2026 abends): aus Entwürfen v1 (entwuerfe/v1, Bewertung bewertung.md)
| Nr. | Punkt | Test erkennt |
|---|---|---|
| V5 | „Erkannt an“: 2–4 Merkmale als nummerierte Pfeile auf dem Nutzerfoto/der Zeichnung | Ergebnis zeigt Merkmale |
| V6 | „Nicht verwechseln mit“: 1–2 Doppelgänger mit dem einen Unterschied (Ersatz für die bloßen 2 Alternativen) | Ergebnis-Abschnitt |
| V7 | Pflanzen-Doktor als Fallblatt: „das eine, das jetzt hilft“, Ursachen A–C mit Prüfhinweis, Nachkontrolle-Foto mit Datum (Erinnerung) | Fall mit Nachkontrolle |
| V8 | Gießstreifen der Woche (Start + Garten), auf kleinen iPhones „heute + nächster Termin“ | Wochenleiste |
| V9 | Herbar: jede Bestimmung als Beleg mit Nummer und Datum (auf dem Gerät), im Garten-Register | Reiter Herbar |
- Gift-Zeile und Grundpflege immer gratis (gegen die Klage „Grundinfos hinter Bezahlschranke“). Preise Annahme: 3,99 €/Monat, 24,99 €/Jahr, 3 Bestimmungen je Tag gratis, kein Wochenabo.
- Menüleiste nach Entwurf Platz 1: Start · Doktor · [Bestimmen, eckiger Knopf] · Garten · Profil (P1 bleibt im Sinn erfüllt: 5 Reiter, Bestimmen mittig).
- Grundstil Platz 1: Herbarbeleg (#E9ECEA Bogengrau, #5B37C8 Etikettenviolett, Ocker-Klebestreifen; Petrona / Geologica / Sometype Mono). Pilze werden nie bestimmt.

## Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50)
1. Internationaler Name (ein Name für alle Länder, ≤ 12 Zeichen, in DE/EN/FR/ES/IT/PT/NL/PL gut sprechbar, nichts Peinliches, Marke EU/USA frei, App-Store-Name frei).
   „Blattkunde“ ist Arbeitsname. Gewählt 14.12.2026: **Sepalio** (blinde gemeinsame Bewertung Claude + Astra, marke/abstimmung-name.md); Ersatz Botanomi, Folivo.
2. 8 Sprachen und Sprachumschalter (Profil → Sprache, sofort wirksam) von Anfang an; App-Store-Untertitel je Sprache, Name gleich.
3. Reihenfolge: Name → Markenidee → Symbol → Grundstile → Bildschirm-Varianten, alles aus derselben Markenidee (Markenidee Sepalio: „das übersehene Detail“).
4. Jede Stufe Claude + Astra unabhängig, blind gemeinsam bewertet, bis 3 Runden, dann ohne Rückfrage übernehmen; alles in marke/.

## Nachtrag 14.12.2026 23:50 · Projektstandard Design (koordination/DESIGN_STANDARD.md)
Grundstil „Herbarbeleg“ verworfen (Bogengrau, Ocker, Serifen, Stempel, Etiketten = Verbotsliste §3). Neu: Weiß/#F6F7F9, SF Pro, Karten Radius 20 mit feiner Linie,
Pillenknöpfe, Akzent Veilchen-Violett #6A4BE0 (Tönung #F0ECFD; Petrol-Türkis war 22 s früher von Fangbuch reserviert), Gift-Hinweis als helle Warnfläche. Markenzeichen: drei Sicherheits-Balken, nummerierte Merkmale.
Astra-Entwurf und Blindtest „menschlich, leicht“ folgen (bis 3 Runden).
