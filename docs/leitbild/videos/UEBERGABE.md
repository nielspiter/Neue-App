# Übergabe: Hilfsmittel „Videos der Marktführer lesen“ (Projekt-id videos)

Stand 2026-12-14 ~15:30 Wien · Chat „1 App-Programmierung › Hilfsmittel: Videos der Marktführer lesen“ (Konto 1).

## Ergebnis dieser Runde

Alle Aufträge aus `auftraege.md` (15 Apps) sind ausgewertet: **107 Videos** (16 Apps) mit Gemini, je App eine `ZUSAMMENFASSUNG.md`
(Menüleiste als Tabelle, Startseite, Kernabläufe mit Tipps, Bezahlseite mit Preisen, Stärken/Beschwerden, Empfehlungen, Lücken).

| Ordner | App | Leitbild | Videos ausgewertet | Lesen |
|---|---|---|---|---|
| SchlafTagebuch | Schlaf-Tagebuch (Nachtbuch) | Sleep Cycle | 6/7 (Nr. 7 gesperrt) | `SchlafTagebuch/ZUSAMMENFASSUNG.md` |
| Bauchgefuehl | Schwangerschaft | Pregnancy+ | 11/11 | `Bauchgefuehl/ZUSAMMENFASSUNG.md` |
| BibelGlaube | Bibel & Glaube | YouVersion | 4/5 (Nr. 4 gesperrt) | `BibelGlaube/ZUSAMMENFASSUNG.md` |
| Blutdruck | Blutdruck-Tagebuch | SmartBP | 5/5 | `Blutdruck/ZUSAMMENFASSUNG.md` |
| Fundwert | Fundwert | AntiqSnap | 6/7 (Nr. 1 gesperrt) | `Fundwert/ZUSAMMENFASSUNG.md` |
| Haltungscheck | Trainings-Tagebuch | Hevy | 6/6 | `Haltungscheck/ZUSAMMENFASSUNG.md` |
| Handfest | Angebote & E-Rechnung | Invoice Simple | 6/6 (meist Web-Fassung; Nr. 6 iPhone-App, Nachsuche) | `Handfest/ZUSAMMENFASSUNG.md` |
| JagdKarte | Jagd-Karte | Jagdgefährte | 6/6 | `JagdKarte/ZUSAMMENFASSUNG.md` |
| Kartenwert | Kartenwert | CoinSnap | 6/6 | `Kartenwert/ZUSAMMENFASSUNG.md` |
| Mitschrift | Gesprächs-Mitschrift | Otter | 6/6 | `Mitschrift/ZUSAMMENFASSUNG.md` |
| Paketlotse | Paket-Verfolgung | pkge | 7/9 (Nr. 1, 9 gesperrt; 7, 8 Nachsuche) | `Paketlotse/ZUSAMMENFASSUNG.md` |
| Rezeptheft | Rezepte & Wochenplan | ReciMe | 7/7 | `Rezeptheft/ZUSAMMENFASSUNG.md` |
| Wegbuch | Fahrtenbuch | Driversnote | 9/9 | `Wegbuch/ZUSAMMENFASSUNG.md` |
| Wohnidee | Einrichten mit KI | Home AI (HubX) | 7/9 (Nr. 4, 9 gesperrt; 8 Nachsuche) | `Wohnidee/ZUSAMMENFASSUNG.md` |
| Zutatenklar | Zutatenklar | Yuka | 5/7 (Nr. 1, 7 gesperrt; 5, 6 Nachsuche) | `Zutatenklar/ZUSAMMENFASSUNG.md` |
| Zyklus | Zyklus & Baby | Flo | 10/10 | `Zyklus/ZUSAMMENFASSUNG.md` |

## Wichtige Hinweise für die App-Chats

- **Paket-Verfolgung:** Kein Video zeigt die pkge-App selbst (Nr. 1 gesperrt, Nr. 2/3 nur Standbilder, Nr. 4 Webseite). Die Bildschirme
  stammen von Parcel und Deliveries (Nachsuche Nr. 7, 8). Laut Suchergebnis heißt die iPhone-App von pkge im App Store „Posylka.net Delivery Tracking“
  (unbestätigt). Empfehlung: Leitbild für die Menüführung auf Parcel umstellen oder per App-Store-Bildern bestätigen.
- **Einrichten mit KI:** Video 1 („Home AI App Review“) zeigt in Wahrheit die Web-Plattform „AI HomeDesign“, nicht Home AI von HubX.
  Die echte HubX-App ist nur in Nachsuche Nr. 8 zu sehen.
- **Angebote & E-Rechnung:** Die meisten Videos zeigen die Web-Fassung von Invoice Simple, nicht die iPhone-App.
- **Schwangerschaft:** Nr. 5 zeigt keine App (Philips-Zukunftskonzept); Nr. 10 zeigt vor allem „Vivi Baby“ statt Nara.
- **Jagd-Karte:** Nr. 6 zeigt Google Maps/My Maps, nicht Jagdgefährte.
- Gesperrte Videos (Google antwortet „keine Berechtigung“, auch beim zweiten Versuch): Paketlotse 1 und 9, BibelGlaube 4, Zutatenklar 1 und 7, Fundwert 1, Wohnidee 4 und 9, SchlafTagebuch 7.
- Alles ist maschinell ausgewertet: Zeitmarken und wörtliche Texte vor der Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos, Texte oder Namen des Leitbilds übernehmen.

## Werkzeug und Kosten

- Modell `gemini-3.5-flash` über den Google-Endpunkt in OpenAI-Form (Schlüssel setzt der Proxy ein; `gemini-2.5-flash` ist abgeschaltet).
  Das Video geht als YouTube-Link an Google; hier wird nichts heruntergeladen.
- Skripte: `werkzeug/lauf.py` (je Video eine Datei `video-NN-<id>.md`, liest die Tabellen aus `auftraege.md`, überspringt Fertiges) und
  `werkzeug/zusammen.py` (je Ordner `ZUSAMMENFASSUNG.md`). Aufruf aus der Repo-Wurzel: `python3 -I docs/leitbild/videos/werkzeug/lauf.py . [Ordner …]`.
- Verbrauch bis jetzt: 3,39 Mio. Tokens ein, 0,35 Mio. aus (`kosten.csv`) ≈ **7,70 $** (≈ 7,10 €) nach Google-Preisliste 1,50 $/7,50 $ je Mio.;
  höchstens ≈ 11 $, falls der höhere Tarif 2 $/12 $ gilt. Ein 10-Minuten-Video kostet etwa 0,10–0,20 $.
- Guthaben: Laut LEITBILD_VERFAHREN ca. 70 € aufgeladen; Kontostand ist hier nicht abfragbar. Grenze für diesen Chat (Annahme): 55 € geschätzt.

## Nächste Schritte

1. Neue Blöcke in `auftraege.md` sofort auswerten (das Skript überspringt Fertiges, nur neue Videos kosten).
2. Den App-Chats per `koordination/meldungen/an-steuerung.md` Bescheid geben (erledigt).
3. Wenn Guthaben bleibt: je App 2–4 weitere Videos suchen, die die iPhone-App des Leitbilds wirklich zeigen (besonders pkge, Invoice Simple, Home AI, Yuka).
