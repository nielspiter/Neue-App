# Soll-Konzept: Feinschnitt (Projekt-id „fotobearbeitung“)

Stand: 14.12.2026 · Messlatte-Fassung: 3.1 · Code-Stand: noch kein Code · Punktzahl: – · Vermerk: Vorsprung ungeprüft
Quellen: `Apps/Feinschnitt/LEITBILD.md` (CapCut), Branchenreport 4.12. (Markt „edit“).

## 1. Anspruch

Kurze Handy-Videos und Fotos schneiden und verschönern – **vollständig auf dem iPhone**, ohne Konto, ohne Hochladen, ohne Wasserzeichen und ohne Sperre beim Speichern. Besser als CapCut, wenn: gleiche Kernaufgabe (Clips zusammenschneiden, Musik, Text, speichern) mit höchstens so vielen Tipps, und keine einzige Datei verlässt das Gerät. Stärkste Alternativen: CapCut (gratis mit Sperren), Apple Fotos/iMovie (gratis, wenig Funktionen), Instagram „Edits“.

## 2. Bedarfsblatt

Wer zahlt: Menschen, die Reels/Familienvideos machen und CapCut wegen Datenschutz (Bytedance-Lizenz an Inhalten 06/2025), Preisverdopplung 2026 oder Export-Sperre meiden. Moment: beim Speichern in 1080p/4K ohne Abspann. Häufigkeit: wöchentlich. Alternative: CapCut Pro 19,99 $/Monat. Modell: **Einmalkauf „Feinschnitt Voll“ (Annahme 24,99 €) + optional Jahresabo 19,99 €** für künftige Werkzeuge; Gratis: unbegrenzt bearbeiten, Speichern bis 1080p ohne Wasserzeichen. Belegstärke: mittel (Klagen-Mengen unstar.app, Trustpilot). Zurückstellen, wenn Testnutzer CapCut trotz Datenschutz-Hinweis klar vorziehen.

## 3. Freigabetest

Keine KI-Auswertung eines Fotos im Sinne des Kerns; „KI“ nur als Werkzeug auf dem Gerät (Personen freistellen, Untertitel). Sperrfehler: irgendeine Datei/Abschrift verlässt das Gerät; Export bricht ab und verliert Arbeit; Wasserzeichen trotz Versprechen.

## 4. Konkurrenten

| App | Stärke | Schwäche | Beleg |
|---|---|---|---|
| CapCut | Funktionsfülle, Vorlagen, Trends | Paywall beim Export, Preis, Datenschutz, Abstürze | LEITBILD.md §4 |
| iMovie | gratis, lokal | kaum Hochformat-Werkzeuge, kein Untertitel | – |
| Lightroom | Fotofarbe auf Profi-Niveau | Abo, Video schwach | – |
| Instagram Edits | gratis | an Meta-Konto gebunden | appfigures 10/2025 |

## 5. Pflicht

| Nr. | Punkt | Test | Stand |
|---|---|---|---|
| P1 | Menüführung wie Leitbild: Start mit „+ Neues Projekt“, Kurzwege, Projektliste; Editor Vorschau/Zeitleiste/Werkzeugleiste | Bildschirmvergleich | offen |
| P2 | F1–F11 aus LEITBILD §5 | Funktionsprüfung | offen |
| P3 | Alles auf dem Gerät (AVFoundation, Core Image, Vision, Speech offline) | Netzwerk-Mitschnitt leer | offen |
| P4 | Automatisches Zwischenspeichern, nie Arbeit verlieren | Abbruch-Test | offen |
| P5 | 8 Sprachen (DE EN FR ES IT PT NL PL) mit Sprachauswahl im Profil | check_strings | offen |
| P6 | **Kein KI-Look** (SOLL.md 18:15 B): keine KI-Standardmuster (Lila-Verläufe, Glas-Karten, Emoji-Symbole, Einheits-Abrundung); Agentur-Merkmale (eigenes Schriftpaar, eigene Formensprache, 2 Markenzeichen auf dem Start); Blindprüfung „KI-Standard oder Agentur?“ durch Unter-Agent und Astra | Blindprüfung bestanden | offen |
| P7 | Eigenständig: Platz 1 je Bildschirm in ≥ 4 von 6 sichtbaren und ≥ 3 von 6 Aufbau-Punkten anders als CapCut | Bewertung A–F | offen |
| P8 | Ehrliche Bezahlseite: Preis vor dem Bearbeiten sichtbar, nie Sperre erst beim Speichern | Ablauftest | offen |

## 6. Vorsprung (eigener Nutzen gegen Apple 4.3)

| Nr. | Punkt | Test |
|---|---|---|
| V1 | „Bleibt auf deinem iPhone“: kein Konto, kein Upload, Flugmodus-tauglich – sichtbar als Siegel im Export | Flugmodus-Test |
| V2 | Speichern immer ohne Wasserzeichen und ohne Abspann, auch gratis (bis 1080p) | Export gratis |
| V3 | Untertitel auf dem Gerät in 8 Sprachen | Flugmodus-Untertitel |
| V4 | Einmalkauf statt Pflicht-Abo | Bezahlseite |

## 7. Vermeiden

| Nr. | Fehler (aus Bewertungen) | Test |
|---|---|---|
| X1 | Sperre/Bezahlwand erst beim Export | Ablauftest |
| X2 | Funktionen nachträglich hinter Bezahlung | Fassungsregel |
| X3 | Absturz beim Export (Speicher) | 4K-Langtest |
| X4 | Fremde Rechte an Nutzerinhalten | Nutzungsbedingungen |
| X5 | Musik-/Vorlagen-Bibliothek mit ungeklärten Lizenzen | keine Bibliothek |

## 8. Datenblatt

Nichts verlässt das iPhone. Fotos/Videos werden aus der Mediathek gelesen, Ergebnisse in die Mediathek geschrieben. Kein Proxy-Rezept nötig. Kauf über StoreKit (Apple).

## 9. Schritte nach dem Kern

2. Schritt (Regel 14.12. 04:15, da Leitbild Webversion + Konto-Abgleich hat): Projekte optional über die iCloud des Nutzers zwischen iPhone/iPad abgleichen, Anmeldung nur mit Apple-ID; Webversion nachrangig (widerspricht „alles auf dem Gerät“ nicht, wenn sie lokal im Browser rechnet).

## 10. Verlauf der Runden

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
|---|---|---|---|---|
| 0 | 14.12.2026 | Soll 1 | – | angelegt |
