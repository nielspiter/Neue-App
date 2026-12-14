# Übergabe Lichtung (Projekt „speicher“, Konto 2)

Chat „1 App-Programmierung › Handy-Speicher aufräumen“ · Zweig `claude/speicher-leitbild` (von hebc7k) · Koordination auf `cznay1`
(koordination/projektseite/projekte/speicher.json, entscheidungen/speicher.md, HUERDEN.md).

## Stand 14.12.2026 21:20 Wien (Teil 1)
- Entwürfe v1: Apps/Lichtung/entwuerfe/ (lichtung-entwuerfe.json, auswahl.html, bilder/, bewertung.md, werkzeug/build.py+render.js zum Neu-Erzeugen).
  Zweitbewertung blind fertig (Mittel in bewertung.md). Platz 1: Stil Kontaktbogen; Start = V5 + MB-Maßstab aus V2, Ich = V5, sonst V2.
- Ablauf-Erkennung: Sources/Engine/ExpiryParser.swift + Tests/ExpiryParserTests.swift.
- Bau der Testversion: lief bei Übergabe als Unter-Agent von Teil 1 (Ergebnis siehe Abschnitt Bau unten bzw. git log / CI-Läufe des Zweigs).
- Offen: (1) Astra-Entwürfe abholen (docs/qualitaet/gegenlesen/ auf cznay1, Name frage-design-lichtung-entwurf-1), HTML rendern nach
  Apps/Lichtung/entwuerfe/astra/, (2) Astra-Bewertung aller Entwürfe blind (Auftrag design-lichtung-auftrag.md, ≤ 16 Bilder je Lauf, Zeile in anfrage.txt),
  bis 3 Runden, Ergebnis abstimmung.md, Platz 1 ggf. tauschen (Stil zentral in Sources/Style.swift), (3) CI grün machen, TestFlight (1×/Tag),
  (4) Übersetzungen gegenlesen lassen, (5) Lichtung in scripts/aktive_apps.txt + docs/VARIANTEN.md: bei der Steuerung beantragt (Meldung), nicht selbst ändern.

## Stand 14.12.2026 (Beginn)
- Erledigt: Branchenführer (Cleanup), Recherche (`LEITBILD-RECHERCHE.md`), `LEITBILD.md`, `SOLL.md`, `APP.md`.
- Läuft: Video-Auftrag (docs/leitbild/videos/auftraege.md, Ordner Lichtung), Astra-Entwurfsauftrag (anfrage.txt auf cznay1).
- Nächstes: eigene Entwürfe (5 Grundstile, 7 Bildschirme × 5 Varianten, HTML) → Apps/Lichtung/entwuerfe/, Stilregister, Entwurfs-Frage;
  dann gemeinsame Bewertung mit Astra, Platz 1 bauen (App-Ordner nach docs/NEUE_APP_HINZUFUEGEN.md, nur eigene Dateien).

## Meilensteine (Schätzung)
Soll 15.12. · Entwürfe+Astra 16.12. · Testversion 19.12. · 8 Sprachen+TestFlight 21.12. · Rückmeldung 30.12. · Texte/Hürden/Ja 8.1.2027 · App Store 15.1.2027
