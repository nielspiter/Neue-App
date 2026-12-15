
## Nachbesserung bei 40 Videos (14.12.2026, Regel SOLL.md 23:40 Nr. 2)
Grundlage: docs/leitbild/videos/Lichtung/ZUSAMMENFASSUNG.md (cznay1, 40 Auswertungen; Ziel 75, Lücke benannt). Bildschirm-Katalog für Lichtung noch nicht vorhanden.
- Gesammelt löschen mit EINER iOS-Rückfrage (Video-Empfehlung 1): **bestätigt mit 40 Videos** – Weg-Stapel im Durchgang.
- Bestes Bild sichtbar markiert (Empf. 4): **bestätigt** – wir zeigen zusätzlich den Grund (Augen offen, schärfer).
- „Zuletzt gelöscht“-Anleitung + „Fotos öffnen“ auf der Bilanz (Empf. 6): **bestätigt** – 4 Schritte + photos-redirect.
- Dauerhaft behalten (Empf. 3): **eingebaut** – im Durchgang Behaltenes wird lokal gespeichert und kommt nicht wieder (LibraryStore.passKept).
- Bezahlseite: Wettbewerber Wochenabo 7,99 $/9,99 € = Hauptbeschwerde → **bestätigt**: kein Wochenabo, Jahr 19,99 €/Monat 2,99 €, Durchsicht immer gratis.
- Schieberegler zum Löschen (Empf. 2): **verworfen** – iOS fragt ohnehin nach; ein zweiter Riegel bremst nur.
- Zeitersparnis „Minuten gespart“ (Empf. 5): **verworfen** – nicht ehrlich messbar (Apple 2.3.1); wir zeigen echte Megabyte und Zahl der Bilder.
- Videos/Live-Fotos verkleinern (Stärke 5): **vorgemerkt für Fassung 2** (eigene Aufgabe), nicht Teil der ersten Testversion.
- Kontakte/E-Mail aufräumen: **nicht übernommen** – nicht unsere Nische, Datenrisiko laut Videos (Kontakt-Vervielfachung).

## Fassung 2 nach Projektstandard Design (15.12.2026, Teil 3)
Anlass: koordination/DESIGN_STANDARD.md (14.12. 23:25, Vorrang). Fassung 1 („Kontaktbogen“: Papiergrau, Rot, Monospace, Stempel, eckig) → `alt/`.
- Astra-Entwürfe frage-design-lichtung-entwurf-1 (Grundstil „Prüfrand“, 14 Varianten) gerendert: `astra/` (Original) und `v2/astra/` (Aufbau im Projektstil, nur CSS-Werte getauscht, gleiche Menüleiste, damit blind).
- Claude neu: Markenidee „Saldo“ (Fund = Buchung mit Grund und MB, oben der Saldo, nach dem Löschen ein Auszug). 3 Grundstile G1 Karten / G2 Weiß / G3 Tönung, alle weiß/kühl-hell, SF Pro, Akzent **Azur #1D7CF2** (Tönung #EAF3FE); 7 Bildschirme × 2 Varianten: `v2/claude/`, Werkzeug `werkzeug/v2_*.py`.
- Blinde Tafeln `v2/tafeln/` (je 4 Kandidaten, zufällige Buchstaben; Schlüssel `v2/schluessel.json` nur hier).
- Runde 1, Claude-Unter-Agent (blind, §4): Platz 1 je Tafel → aufgelöst: Grundstil **G1 Saldo Karten** (8/10; Astra-Prüfrand-Original 3/10, „Retro/Stempel“), Start **c2 Kontoauszug** (8,5), Abgelaufen **c1** (8), Serie **c2 Raster „Welches bleibt?“** (8), Durchgang **c1** (8), Bilanz **c1 Auszug** (8), Videos **c1** (8), Ich **c1** (8).
  Übernehmen aus anderen: Start: Vorschaubilder der Abgelaufen-Karte + Satz „Dateigröße ≠ freier Speicher“ (Astra); Abgelaufen: iCloud-/iOS-Hinweis über dem Knopf (Astra); Serie: „Alle behalten“; Durchgang: „Vormerken – noch nichts gelöscht“, Abgelaufenes zuerst (Astra), Monats-Chips, Rückgängig; Bilanz: 6-Monats-Balken + „tatsächlich frei: nicht gemessen“ (Astra); Videos: nichts vorauswählen (Astra) + große Vorschau; Ich: Verlängerungstext, Abo verwalten, Datenschutz, Nutzungsbedingungen (Astra).
  Ehrlichkeit: Knöpfe mit MB brauchen den Satz zu „Zuletzt gelöscht“/iCloud; „−212 MB aufgeräumt“ nur als „gelöscht“, nie „frei“.
- Runde 1, Astra blind: angefragt als frage-prio-design-lichtung-v2-1 (8 Tafeln), Ergebnis offen. Bis dahin gilt das Claude-Ergebnis vorläufig (Regel 22:00); Stilwerte schon zentral in Sources/Style/Style.swift umgestellt.
