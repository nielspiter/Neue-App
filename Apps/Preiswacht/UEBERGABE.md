# Übergabe Preiswacht (Projekt preisalarme) – Konto 2

Stand 14.12.2026 ca. 21:00 Wien · Zweig `claude/preisalarme-leitbild` (von hebc7k) · Prüflauf-Zweig `claude/preisalarme-leitbild-lauf`
(nur `scripts/aktive_apps.txt` = Preiswacht, damit die CI nur diese App baut; nie einmischen).

## Stand
- Leitbild (idealo, Keepa) und Soll fertig (LEITBILD.md, SOLL.md mit „Kein KI-Look“, 4.3, Datenblatt, Hürden).
- Erste Fassung gebaut (noch nicht kompiliert gesehen – Prüflauf gestartet): Wache-Liste, Hinzufügen (Foto per KI / Link / Hand),
  Detail mit Preistreppe (Stufen-Diagramm), Wunschpreis, Messpunkte löschen, Nachkauf-Wache „Gekauft“ (Kassenbon), Profil mit
  Sprache (8), Alarme, Aussehen, Datenblatt. Hintergrundprüfung (BGAppRefresh, nur Plus). Proxy-Rezept `proxy/src/recipes/preiswacht.ts` + Test.
- Grundstil vorläufig „Pegellatte“ (Petrol #007C89, Tusche, Signalgelb nur Wunschpreis; Hubot Sans + Pathway Extreme + Victor Mono), alle Werte in
  `Sources/Views/Brand.swift`. Noch NICHT durch Entwürfe/Astra gewählt.

## Nächste Schritte (Teil 2, in dieser Reihenfolge)
1. Prüflauf 49332429589 (Zweig claude/preisalarme-leitbild-lauf, wartete auf Mac-Rechner) auswerten:
   gh api repos/nielspiter/Neue-App/actions/runs/49332429589/jobs. Fehler beheben (auf -leitbild UND -lauf; -lauf = -leitbild + aktive_apps.txt „Preiswacht“,
   neue Commits per cherry-pick/merge rüberholen, Push OHNE [skip ci] startet Lauf). Achtung: Lauf baut noch die alten Funnel-Schriften – egal für Kompilieren.
2. Platz 1 einbauen (entwuerfe/bewertung.md, vorab freigegeben): Wache V3 (nächster Treffer riesig + Treppe, Rest schmal), Hinzufügen V1 + „Link erkannt“-Kasten,
   Detail V1 + Zielband beschriften, Gekauft V3 (Summe groß oben, großer Knopf „Zurückholen“ → öffnet Shop/Teilen), Ich V4 (Datenblatt-Block oben),
   Willkommen V2 (geht über Fragebogen-Info des Kerns nur begrenzt: Text/Symbol anpassen), Menüleiste mit eigenen Symbolen.
3. Astra-Antwort lesen (docs/qualitaet/gegenlesen/frage-design-preiswacht-entwurf-1.md auf cznay1), Astra-HTML rendern nach entwuerfe/astra/,
   Abstimmung bis 3 Runden (Auftrag mit unseren Bildern an Astra), Ergebnis in entwuerfe/abstimmung.md, Platz 1 einbauen.
4. Übersetzungen + STORE.md gegenlesen lassen (zweites Modell), Langbeschreibungen FR–PL ergänzen.
5. Prüflauf grün → TestFlight (testflight.yml), Bildschirmfoto-Liste, Projektseite + Meldung.

## Aufgaben (Projektseite projekte/preisalarme.json)
| Nr | Aufgabe | Status |
|---|---|---|
| 1–9 | Leitbild, Videos-Auftrag, Soll | erledigt 14.12. |
| 10 | Aufbau-Variante: quiet · counter · rows · planThenMain · comparison · checklist · corners · stepper · panel | erledigt 14.12. |
| 15–20 | App-Ordner, Bau, 8 Sprachen | erste Fassung 14.12. |
| 11–13 | Entwürfe Runde 1 (30 Bildschirme, 5 Stile), blinde Bewertung | erledigt 14.12. |
| 14 | Astra-Abstimmung, Platz 1 einbauen | in Arbeit |
| 26 | Store-Texte 8 Sprachen (Grundfassung STORE.md) | in Arbeit |
| 21–29 | Gegenlesen, Prüflauf, TestFlight, Store, Hürden, Einreichen | offen |

## Meilensteine
Leitbild/Soll 14.12. (erledigt) · Erste Fassung 16.12. · Entwürfe+Astra 17.12. · TestFlight 18.12. · Hürden 8.1.2027 · App Store 20.1.2027 (Schätzungen).
