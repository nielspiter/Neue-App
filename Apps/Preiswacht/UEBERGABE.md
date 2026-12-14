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

## Nächste Schritte (in dieser Reihenfolge)
1. Prüflauf auswerten (gh api repos/nielspiter/Neue-App/actions/runs?branch=claude/preisalarme-leitbild-lauf), Fehler beheben, auf beiden Zweigen.
2. Entwürfe nach SOLL.md 15:40/16:30/17:15/17:30/18:15B: 5 Grundstile (Vorschläge unten), je Bildschirm (Wache, Hinzufügen, Detail, Gekauft, Profil,
   Leiste, Willkommen) Marktführer-Nachzeichnung (idealo) + 4 eigene; Stilregister eintragen; Astra-Auftrag (qa/anfrage.txt, design-preiswacht-entwurf-auftrag.md);
   Abstimmung bis 3 Runden; Platz 1 sofort einbauen.
3. Store-Texte 8 Sprachen (STORE.md), Bildschirmfoto-Liste, Übersetzungen gegenlesen lassen.
4. Prüflauf + TestFlight (testflight.yml), Hürden (HUERDEN.md) vor Veröffentlichung.

Grundstil-Ideen (nicht im Stilregister belegt): Pegellatte (Petrol/Signalgelb, Funnel), Fallblatt-Anzeige (Tafelschwarz, Klappziffern, Sometype Mono/Geologica),
Wächteruhr (Graphit + Stempel-Magenta, Fragment Mono/Reddit Sans), Tiefenmesser (Tiefsee #062C43 + Leuchtkoralle, Krona One/Host Grotesk), Coupon-Schere (Kobalt, Strichlinien).

## Aufgaben (Projektseite projekte/preisalarme.json)
| Nr | Aufgabe | Status |
|---|---|---|
| 1–9 | Leitbild, Videos-Auftrag, Soll | erledigt 14.12. |
| 10 | Aufbau-Variante: quiet · counter · rows · planThenMain · comparison · checklist · corners · stepper · panel | erledigt 14.12. |
| 15–20 | App-Ordner, Bau, 8 Sprachen | erste Fassung 14.12. |
| 11–14 | Entwürfe + Astra | offen |
| 21–29 | Gegenlesen, Prüflauf, TestFlight, Store, Hürden, Einreichen | offen |

## Meilensteine
Leitbild/Soll 14.12. (erledigt) · Erste Fassung 16.12. · Entwürfe+Astra 17.12. · TestFlight 18.12. · Hürden 8.1.2027 · App Store 20.1.2027 (Schätzungen).
