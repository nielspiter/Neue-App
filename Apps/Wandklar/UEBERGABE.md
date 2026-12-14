# Wandklar – Übergabe (Stand 14.12.2026)

Zweig: `claude/wandklar-leitbild` (von `claude/project-thread-hebc7k`). Chat: „1 App-Programmierung › Kartenwert (Konto 2)“
(Wandklar wurde vor Kartenwert fertig gemacht, Anweisung des Inhabers 14.12.). Startsatz für einen Nachfolger:
„Lies Apps/Wandklar/UEBERGABE.md auf deinem Zweig claude/wandklar-leitbild und mach weiter.“

## Stand: FERTIG bis zur Auswahl des Inhabers

Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `cznay1`) Schritte 1–4 erledigt:

1. Branchenführer: **Mold Finder AI** (US-Store 4,8 Sterne bei 114 Bewertungen; einziger Schimmel-Foto-Prüfer mit nennenswert Bewertungen).
2. Leitbild beschrieben: `Apps/Wandklar/LEITBILD.md` (Menü, Startseite, Kernablauf, Befund in vier Blöcken, Verlauf, PDF, Bezahlseite, Lob/Ärger).
3. Soll: `Apps/Wandklar/LEITBILD.md` Abschnitt 3 (gleich wie Leitbild / anders und eigen); älteres Soll-Konzept `Apps/Wandklar/SOLL.md`.
4. **Entwurfsseite veröffentlicht (privat):** https://claude.ai/artifact/8VE8YvKPJKwNScyCvBhSwM
   „Wandklar – Entwürfe je Bildschirm“: 7 Bildschirme × (Satz A + Satz B, je 3) = 42 Entwürfe, Auswahlseite mit Platz 1–4
   und je einem Satz Begründung. Öffnet direkt auf der Auswahl. Angelegt 14.12.2026 aus Konto 2.
   Hinweis: Die Seite ist privat; andere (z. B. Konto 1) sehen sie erst, wenn der Inhaber sie über „Teilen“ freigibt.

## Was als Nächstes kommt

- **Wartet auf den Inhaber:** Wahl je Bildschirm (Platz 1–4 oder eigener Wunsch). Ohne Wahl wird nicht gebaut.
- Wandklar ruht laut Rangliste (Ersatzliste, `docs/LEITBILD_VERFAHREN.md`). Bau erst, wenn die Steuerung Wandklar wieder einplant.
- Bau dann nach Schritt 5 des Verfahrens: Menüleiste Prüfen · Verlauf · [Kamera] · Lüften · Profil (Aufbau-Variante „Wandklar“,
  `docs/VARIANTEN.md`), offline prüfen (kernimport, Quelltext-Wächter, `scripts/check_strings.py`), ein Prüflauf nur mit Ja des Inhabers.

## Dateien

| Datei | Inhalt |
|---|---|
| `LEITBILD.md` | Leitbild, Soll, Stand der Entwurfsseite |
| `SOLL.md`, `APP.md` | älteres Soll-Konzept und Steckbrief |
| `entwuerfe/project/` | die veröffentlichten Dateien der Entwurfsseite (`canvas.json` + eine `.dc.html` je Bildschirm + `Auswahl.dc.html`) |
| `entwuerfe/brief.md` | Entwurfs-Auftrag (feste Farben, Schrift, Pflicht-Hinweise, Beispieldaten) |
| `entwuerfe/setA.html`, `setB.html`, `rank.json` | Satz A, Satz B, Rangliste |
| `entwuerfe/gen_a.py`, `build.py` | Bauskripte (Pfade zeigen auf einen alten Scratch-Ordner; vor Gebrauch anpassen) |

Seite ändern: Datei unter `entwuerfe/project/` bearbeiten und mit dem Artifact-Werkzeug an dieselbe Adresse veröffentlichen
(`url` wie oben, `root` = `Apps/Wandklar/entwuerfe`, nur geänderte Dateien schicken).

## Verlauf

- 2026-12-13 Konto 1: Leitbild, Soll, 42 Entwürfe, Rangliste (Commit 83d56a46); Veröffentlichung im Chat angehalten.
- 2026-12-14 Konto 2: Übernommen; Entwurfsseite veröffentlicht, Übergabe angelegt, gemeldet.
