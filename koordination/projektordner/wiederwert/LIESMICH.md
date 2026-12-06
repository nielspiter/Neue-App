# Wiederwert: Projektordner (Stand 6.12.2026, 17 Uhr UTC)

Kopie der Wiederwert-Dateien aus dem Projektordner der Claude-App. Ohne Schlüssel, ohne Privates.
Bewusst **nicht** kopiert: Bilder der neuen Oberfläche (`neue-fassung/bilder/`, `ergebnis-orientierung.jpg`).
Die neue Oberfläche darf nicht öffentlich zu sehen sein; Bilder nur über die `privat-`-Zeilen in
`Apps/Wiederwert/screenshots.txt` (verschlüsselt nach `qa/privat/Wiederwert.enc`, Test-Strang entschlüsselt).

## Was wo liegt

| Datei | Inhalt |
|---|---|
| `neue-fassung/abgleich-leitbild-6-12.md` | Abgleich der neuen Oberfläche mit dem Leitbild Kleinanzeigen, 26 Zeilen (ähnlich / anders / fehlt / absichtlich anders). Grundlage: nur Pressetexte und Hilfeseiten. |
| `neue-fassung/ansehen-build-119.md` | 10 Punkte, worauf Niels in TestFlight achten kann (gilt auch für Build 120–122). |
| `wiederwert-marktrunde-2026-12.md` | Marktrunde Dezember (Konkurrenz, Preise, Kleinanzeigen-KI). Auch in `docs/branche/` auf e4wcma. |
| `wiederwert-luecken-2026-12-03.md` | Lückenliste vom 3.12. (teils überholt durch WW-0002 bis WW-0044). |
| `vorrat-entwurf.md` | Früherer Aufgaben-Vorrat (überholt durch die WW-Pakete in `koordination/aufgaben/`). |
| `korb2/` | Vier fertige Patches für spätere Updates: a Eintippen ohne Foto (braucht Kern-Textmodus), b Neupreis als unsichere Angabe, c Rückfrage mit Zusatzfoto, d mehrere Teile auf einem Foto. Nicht eingespielt. |

Weitere Wiederwert-Dokumente stehen im Code-Zweig `claude/project-thread-e4wcma`: `Apps/Wiederwert/APP.md`, `SOLL.md`,
`STORE.md`, `docs/` (Konzept Eintippen, KI-Zustimmung), `docs/qualitaet/wiederwert-leitfaden-30-fragen*.md`.
Bauplan der nahen Fassung: `docs/branche/zugang2/Wiederwert-bauplan.md` auf cznay1.

## Stand

- Code: `claude/project-thread-e4wcma`, Kopf `fac613b7` (WW-0002 bis WW-0044 außer WW-0043 übernommen).
- TestFlight: Build 121 (6.12.), Build 122 läuft (Stand `068e6c2b`, 285 Tests grün). Neue Oberfläche in TestFlight
  automatisch an (`NewSurface.testDefault`, Sandbox-Beleg), im App Store aus.
- CI baut Wiederwert nicht (Pause, `scripts/aktive_apps.txt` nur GainPlate). Tests laufen über Wegwerf-Zweige von Zugang 2
  (PR-Kopf plus nur `aktive_apps.txt`), nie zusammenführen.
- Pakete vergibt der Strang „Apps · Alle · Steuerung“ an Zugang 2. PRs gehen nach e4wcma; ich prüfe (nur Apps/Wiederwert,
  hinter `NewSurface.isOn`, DE+EN, Wegwerf-Lauf grün) und führe zusammen.

## Offene Aufgaben

1. **WW-0043** (Profil in neuer Optik): PR abwarten, prüfen, übernehmen.
2. **WW-0045**: gemeinsamer Lauf auf `fac613b7`; bei Grün nächste TestFlight-Version (`testflight.yml`, app=Wiederwert, vorher hebc7k in e4wcma mischen).
3. **WW-0046 bis WW-0049** (Preis nicht übersehen, Ergebnis-Kopf, Seite nach der Übergabe, ein Wort fürs Fotografieren): PRs prüfen und übernehmen.
4. **PR 191 / WW-0033** (Vermittler gibt `mode=check_offer` weiter): in e4wcma, ausgerollt wird es erst mit dem Einmischen in hebc7k am Mi 9.12. (Koordinator-Entscheidung). Danach prüfen, dass „Proxy veröffentlichen“ grün ist.
5. **Kategorie-Pfade (WW-0016)**: vor der Freigabe die Kleinanzeigen- und Vinted-Pfade in `PlatformCategory.swift` an den echten Seiten prüfen (aus der Arbeitsumgebung gesperrt, also über Chrome).
6. **Datenschutz-Karte (DA-0032, PR 204)**: fünf Fragen vor dem Einreichen; Steuerung baut daraus eine Fragebogen-Karte.
7. **Preise 11.12.**: Jahr 39,99 € entschieden (Einspruch bis 8.12.), Monat 7,99 € Vorschlag (Einspruch bis 11.12.). Am 11.12. ohne Einspruch in App Store Connect ändern (Chrome-Profil „Apps“), dann Recipe.swift, APP.md, STORE.md. App Store Connect zeigt noch 30,99.
8. **Pause**: Wiederwert ist bis ca. 9.12. pausiert; danach Überarbeitung nach dem Cal-AI-Verfahren wie GainPlate.
9. Einreichen nur mit Niels' Ja.

## Geplante Wecker

- `trig_01SDuRmovRgJC9XzZsbrsR69`: 11.12. 9:00 Wien, Preise prüfen und umstellen (siehe Punkt 7).
- `trig_01TkBVfD2KQdmpeaDPMf2okU`: 6.12. 17:06 UTC, einmalig, TestFlight-Lauf 47675394713 prüfen.
- Sonst keine Wecker: Meldungen kommen vom Strang „Apps · Alle · Steuerung“.
