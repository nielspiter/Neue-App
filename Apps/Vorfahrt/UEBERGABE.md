# Übergabe Vorfahrt (Führerschein-Theorie) · Konto 2

Zweig: `claude/fuehrerschein-leitbild` (von `claude/project-thread-hebc7k`). Projektdatei: koordination/projektseite/projekte/fuehrerschein.json (cznay1).
Entscheidungen: koordination/entscheidungen/fuehrerschein.md (cznay1). Wecker „Wecker › Führerschein-Theorie (stündlich)“ besteht (Steuerung), keinen neuen anlegen.

## Stand 14.12.2026 ~21:30 Wien
- Erledigt: Leitbild v1, Soll v1, Entwürfe v1 (entwuerfe/: stile.json, auswahl.html, 30 Bilder, bewertung.md, quelle/build.py erzeugt alles neu),
  Abstimmung Runde 1 (entwuerfe/abstimmung.md: Claude + Claude blind; Frage V2 fiel als „Kopie“ durch → V3).
- Gebaut (Fassung 1, Platz 1, Stil „Leitlinie“ zentral in Sources/Views/Style.swift): Heute, Frage (V3), Ergebnis, Themen, Schild-Kamera, Ich;
  Lernkern Sources/Logic (Questions, Leitner, Exam = Prüfungsregeln/Prüfungsreife/Tagesetappe, Store = Lernstand als JSON auf dem Gerät).
  Fragen: tools/fragen.py → Resources/Fragen/fragen-de/en.json (46 eigene Übungsfragen). Texte: tools/texte.py → 8 Sprachen (174 Schlüssel).
  Proxy-Rezept proxy/src/recipes/fuehrerschein.ts (+ Test) – muss beim nächsten Proxy-Veröffentlichen mit.
- Prüflauf: Wegwerf-Zweig `claude/fuehrerschein-leitbild-lauf` (scripts/aktive_apps.txt = Vorfahrt; nie zusammenführen). Bei Fehlern: auf
  claude/fuehrerschein-leitbild beheben, dann Lauf-Zweig neu darauf setzen (git checkout -B …-lauf; aktive_apps.txt wieder setzen; push -f).
- Offen: Astra-Entwürfe (anfrage.txt Zeile frage-design-fuehrerschein-entwurf-1) → Runde 2–3; Fragen auf ≥ 120 (tools/fragen.py);
  TestFlight nach grünem Lauf (testflight.yml); helle Fassung für Sonnenlicht prüfen; App-Store-Texte; Videos (Gemini-Auftrag gestellt).

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Astra-Abstimmung | 16.12.2026 |
| Bau Fassung 1 (Platz 1, 8 Sprachen) | 21.12.2026 |
| Prüflauf + TestFlight | 23.12.2026 |
| Rückmeldung eingearbeitet | 08.01.2027 |
| Store-Texte, Hürden erledigt (Fragenkatalog-Lizenz) | 22.01.2027 |
| Veröffentlichung im App Store (nach Ihrem Ja) | 05.02.2027 |
