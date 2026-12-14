# Design-Abstimmung Wiederwert (Claude + Astra)

Stand 14.12.2026 · Grundlage: SOLL.md Nachträge 17:45, 18:15, 18:35 · Ergebnis Astra: `docs/qualitaet/gegenlesen/frage-design-wiederwert-1.md` (cznay1, 0,58 $)

## Runde 1 (blind, 35 Bilder, Zuordnung `astra-zuordnung.json`) – EINIGUNG auf allen 6 Bildschirmen und beim Grundstil

| Bildschirm | Claude Platz 1 (`bewertung.md`) | Astra Platz 1 (Datei → Entwurf) | Astra Summe | Einig |
|---|---|---|---:|---|
| Start | E Laufband und Etiketten | start-v3 → E | 3,60 (v1 3,90 scheitert an A < 4) | ja |
| Fotos | E Fotokiste und Börsen-Liste | fotos-v2 → E | 4,25 | ja |
| Inserate | Prüfliste: erst was fehlt | inserate-v2 → Prüfliste | 4,45 | ja |
| Inserat | E Etikett oben, Felder als Zeilen | inserat-v3 → E | 4,10 | ja |
| Veröffentlichen | Eine Börse nach der anderen | veroeffentlichen-v2 → geführte Reihe | 4,00 | ja |
| Profil | E Börsen zuerst, Rest als Register | profil-v2 → E | 3,75 | ja |
| Grundstil | Preisauszeichner | stil-1 → Preisauszeichner (Rang 1 von 5, „nicht KI-typisch“) | – | ja |

Sperrregel nach Astra: alle 6 bestanden (sichtbar 4/6, Aufbau 3–6/6; Inserate exakt an der Untergrenze 3/6).
Blindurteil Astra: „bewusst gestaltetes Marken- und Produktkonzept, kein typischer KI-Standardbaukasten, noch prototypisch“; Schablonentendenz (Inhalt oben, Luft, Knopf unten).

## Übernommene Verbesserungen (Stellungnahme Claude)
- Übernommen: „liegen bereit“ klang nach Guthaben → „Summe deiner Preise (noch nicht verkauft, kein Guthaben)“ (8 Sprachen).
- Übernommen: „gebraucht meist 45–70 €“ behauptet eine Verteilung → „Schätzung: 45–70 €“ (Preis-Etikett, 8 Sprachen).
- Schon so gebaut: geführte Reihe mit „Börse 1 von 2“ und Inseraten der Börse; „online“ setzt nur der Nutzer selbst („Ist online“-Knopf), nie die App.
- Schon so gebaut: Profil-Stempel nur bei echter Verbindung (eBay), andere „Übergabe an die App“.
- Später (Aufgabe): Inserate-Prüfliste mit ganzer antippbarer Zeile je fehlender Angabe und Etikett-Motiv (Astras „Hüllen-Test“); (Knopf „Angebot erstellen“ bleibt: Wort des Inhabers aus „Mein Film 12“, geht vor Astras „Entwürfe erstellen“);
  Profil einspaltig gruppiert statt zweispaltig; Lochung so zeichnen, dass sie nicht wie ein Auswahlknopf wirkt; ruhigere Null in den Preisziffern prüfen.
- Nicht übernommen: Laufband je Inserat statt je Teil – das Laufband zählt Teile nach ihrem weitesten Stand (`StackFilter`), Einzelheiten je Börse stehen am Teil.

## Weitere Runden
Keine Runde 2 für die eigenen Entwürfe nötig (Einigung). Offen: Astras eigene Entwürfe (`frage-design-wiederwert-entwurf-1`, SOLL 18:35) –
nach Eingang rendern (`entwuerfe/astra/`), alle Entwürfe gemeinsam bewerten; nur bei neuem Platz 1 umbauen.
