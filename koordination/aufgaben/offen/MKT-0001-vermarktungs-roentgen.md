# MKT-0001 Vermarktungs-Röntgen (REM) für alle Apps einrichten

| Feld | Inhalt |
| --- | --- |
| Ziel | Verfahren aus `docs/branche/vermarktung/VERMARKTUNGSWEG_2026-12-18.md` (Abschnitt 4) für alle Apps nutzbar machen |
| Abnahmekriterien | (1) GitHub-Action `rem.yml` auf `hebc7k`: manuell startbar mit Eingabe „Adresse“ und „App“, führt `npx -y reverse-engineer-marketing <adresse> --no-ai --out …` aus (Node 22), lädt `evidence.json` + `report.md` als Ergebnis hoch und legt sie unter `docs/branche/vermarktung/<App>/<domain>-<Datum>/` auf `cznay1` ab; ohne Schlüssel, kostenlos. (2) Erster Lauf für calai.app und die Nr. 2/3 aus `docs/branche/01-essen-ziele.md`, Bericht von Claude aus `evidence.json`. (3) Blatt „Vermarktungsweg“ (vier Stufen) in `Apps/GainPlate/SOLL.md`. (4) Meldung an den Strang „Apps zum Branchenführer optimieren“: Schritt „Vermarktungs-Röntgen“ in Handbuch Teil C / `docs/SCHLEIFE.md` Schritt 1 aufnehmen (Handbuch-Regel). |
| Eingaben | Werkzeug https://github.com/dansugc/reverse-engineer-marketing (MIT), Beispielbericht `docs/branche/vermarktung/calai.app-rem-beispiel-2026-12-18.md` |
| Klasse und Modell | M (Sonnet für Action und Ablage, Opus für Auswertung und SOLL-Blatt) |
| Abhängigkeiten | keine. Scrape-Creators-Schlüssel (Anzeigen-Bibliotheken) kostet Geld: nur vorbereiten, Ja des Inhabers über `koordination/FUER_NIELS_AM_ENDE.md` |
| Bearbeiter und Prüfer | Zugang 2 baut, Zugang 1 nimmt ab |
| Ergebnis | |

Grenzen: nichts veröffentlichen, keine Anzeigen schalten, Schutzfilter Abschnitt 4.4 beachten. Danach je App beim nächsten „Markt lesen“ mitlaufen lassen, alle 30 Tage wiederholen.
