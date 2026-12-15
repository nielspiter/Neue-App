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

## Runde 2 (blind, je Bildschirm 3 Kandidaten: unser Platz 1 + Astras eigene a/b; Zuordnung `astra-zuordnung-2.json`)

Astras eigene Empfehlung (Entwurfsauftrag, ohne unsere zu kennen): 1-a, 2-a, 3-a, 4-a, 5-b, 6-a; Grundstil „Doppelfalz“ (Literata + Source Sans 3, Violett/Gelb).

Claude-Unter-Agent (ohne Vorwissen, 14.12. 21:30 UTC):

| Bildschirm | Platz 1 (Datei → Entwurf) | Summe | 2. | Unser Platz 1 aus Runde 1 |
|---|---|---:|---|---:|
| Start | start-r2-2 → Astra 1-a „Arbeitsbuch“ | 4,25 | r2-3 (unser E) 3,75 | 3,75 |
| Fotos | fotos-r2-2 → **unser E** Fotokiste | 4,35 | Astra 2-a 4,00 | 4,35 |
| Inserate | inserate-r2-2 → Astra 3-b „Aufgabenliste“ | 4,15 | Astra 3-a 4,00 | 3,75 |
| Inserat | inserat-r2-1 → Astra 4-a „Prüfblatt“ | 4,40 | unser E 3,90 | 3,90 |
| Veröffentlichen | veroeffentlichen-r2-1 → Astra 5-b „Übergabezettel“ | 4,15 | unser E 4,10 | 4,10 |
| Profil | profil-r2-3 → Astra 6-b „Verkaufsregeln“ | 4,15 | Astra 6-a 3,95 | 3,55 |

Stil-Urteil Unter-Agent: Astras violetter Serifen-Stil passt für die Zielgruppe bis 60+ am besten (ruhig, lesbar, vertrauenswürdig); übernehmen sollte er vom
Preisauszeichner: feste breite Hauptknöpfe unten, Menüleiste unten, das Preisschild. DM Mono (durchgestrichene Null) und kleine graue Versal-Etiketten sind für Ältere zu schwer lesbar
(deckt sich mit Astras Kritik in Runde 1).

Stimme App-Chat (Claude): schließt sich dem Unter-Agenten an, mit Zusammenführung: Fotos bleibt unser E; Inserat = Astra 4-a + Börsen-Reiter aus unserem E;
Veröffentlichen = Astra 5-b + Bündeln je Börse aus unserem E, ohne Vorausfüll-Zusage. Grundstil: Tendenz „Doppelfalz“ mit Preisschild-Motiv und festen Knöpfen unten.
Einigung zwischen Claude-Stimmen und Astras Entwurfsempfehlung schon jetzt bei Start (1-a), Inserat (4-a), Veröffentlichen (5-b).

Entscheidung: erst nach Astras Runde-2-Stimme (`frage-design-wiederwert-2`). Weicht sie ab → Runde 3 mit Stellungnahme. Bis dahin bleibt der gebaute Stand (Testversion 157).
Umbau-Folge, falls Astras Stil gewinnt: Stil-Werte zentral (`SurfaceStyle`, `WWFont`) auf Literata/Source Sans 3 + Violett/Gelb, dann die Bildschirme in der Reihenfolge
Inserat → Veröffentlichen → Start → Inserate → Profil.

## Ende Runde 2 – überholt durch DESIGN_STANDARD (Inhaber 14.12. 23:25/23:35, Vorrang)
Astra Runde 2 (`frage-design-wiederwert-2`): Platz 1 meist Astras Entwürfe, mit Zusammenführung (Fotos: Aufbau unser E + Fotofunktionen Astra; Inserate: Astra 3-a als
Standard, 3-b als Arbeitsansicht; Profil: Astra 6-a; Start: Astra 1-a mit „Teil aufnehmen“ weiter oben); „LIEGT BEREIT 103 €“ als Ehrlichkeitsfehler.
ABER: Der neue Projektstandard verbietet Etiketten, Stempel, Papier, Serifen-Titel, Großbuchstaben-Etiketten und dicke Rahmen → beide Grundstile
(Preisauszeichner, Doppelfalz) fallen durch. Übernommen wird nur der AUFBAU der Sieger (Arbeitsliste zuerst, Prüfblatt mit fehlender Angabe oben,
Übergabezettel mit ehrlichem „Öffnen veröffentlicht nichts“, Verbindungsbuch im Profil). Neuer Grundstil nach Standard: Weiß/#F6F7F9, SF Pro (Rounded für Zahlen),
Karten Radius 20 fein, ein Pillen-Hauptknopf, Akzent Smaragd #0E9F6E. Neue Runde: Claude + Astra entwerfen nach Standard (v2), Abstimmung, dann Umbau.
