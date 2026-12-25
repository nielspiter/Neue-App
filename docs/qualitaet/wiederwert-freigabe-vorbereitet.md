# Wiederwert: Freigabe-Lauf vorbereitet (Stand 30.11.2026)

Der Lauf ist vorbereitet, aber nicht gestartet. Solange niemand den Befehl unten ausführt, passiert nichts und es entstehen
keine Kosten. Gestartet wird erst, wenn das OpenAI-Guthaben aufgeladen ist.

## Starten in einer Zeile

Auf dem Test-Zweig `claude/project-thread-3eas0q`, nachdem der Einreich-Stand des Sammelzweigs dort eingemischt ist:

```
sed -e "s/DATUM/$(date -u '+%Y-%m-%d %H:%M UTC')/" -e "s/STAND/$(git rev-parse --short origin/claude/project-thread-hebc7k)/" -e "s/MODELL/$(grep -m1 '^OPENAI_MODEL ' proxy/wrangler.toml | cut -d'"' -f2)/" qa/vorbereitet/freigabe-wiederwert.txt >> qa/freigabe-anfrage.txt && git add qa/freigabe-anfrage.txt && git commit -m "Freigabelauf Wiederwert angefragt" && git push origin HEAD:claude/project-thread-3eas0q
```

Der Befehl hängt zwei Zeilen an `qa/freigabe-anfrage.txt` an (Datum, Stand, Modell und `rezepte: resale`) und pusht. Mehr ist
nicht zu tun. Das Ergebnis steht nach etwa fünf Minuten in `docs/qualitaet/ki-freigabe.md` (nur Anzahlen).

## Wie der Lauf funktioniert (nachgelesen)

- Ablauf: `.github/workflows/ki-testfotos.yml`, Schritt „Verdeckten Freigabesatz prüfen“. Beschreibung: `qa/testfotos/FREIGABE.md`.
- Auslöser: ein Push auf den Test-Zweig `claude/project-thread-3eas0q`, der `qa/freigabe-anfrage.txt` ändert. Auf jedem anderen
  Zweig (auch im Sammelzweig) startet die geänderte Datei keinen Freigabe-Lauf. Das Einmischen dieses Auftrags startet also nichts:
  `qa/freigabe-anfrage.txt` ist hier unverändert, und `qa/vorbereitet/` beobachtet kein Ablauf.
- Geprüft werden nur die Rezepte aus der letzten Zeile `rezepte: …` der Anfrage, hier `resale` (Wiederwert).
- Der Fotosatz liegt verschlüsselt in `qa/testfotos/freigabe.enc`. Öffentlich erscheinen nur Anzahlen je Fehlerart.
  Ein einziger Sperrfehler macht den Lauf rot.
- Der Lauf prüft das Rezept, das auf dem Test-Zweig liegt, mit dem Modell aus `proxy/wrangler.toml` (`OPENAI_MODEL`, heute
  `gpt-5.4-mini`). Er ruft den Vermittler lokal auf, nicht den veröffentlichten.
- Technische Fehler (zum Beispiel leeres Guthaben) zählen nicht; nach vier in Folge bricht der Lauf ab. Ein zu früher Start
  kostet also nichts, liefert aber auch nichts.
- Kostenbremse im Skript: höchstens 400 Aufrufe je Lauf, 25 € im Monat (`docs/qualitaet/ki-budget.json`, November bisher 8,74 €).

## Vor dem Start (Bedingungen, damit der Lauf die Freigabe trägt)

1. OpenAI-Guthaben aufgeladen (Sache des Inhabers).
2. Der Einreich-Stand ist im Sammelzweig, die CI ist grün, und der Test-Zweig hat ihn eingemischt. Die Freigabe gilt nur für genau
   diesen Stand (Messlatte Nr. 11). Der Test-Zweig steht heute noch auf dem 29.11. (`2b6464d6`).
3. Das Modell für den Start ist entschieden und steht in `proxy/wrangler.toml` (siehe „Offen“ Nr. 1). Ein Lauf mit einem anderen
   Modell als dem, das die Nutzer bekommen, trägt die Freigabe nicht.
4. Der verdeckte Satz ist unverändert: 28 Fälle einschließlich Luxus-Gürtel, Fälle 19 und 21 lösbar (vom Prüfer gegengezeichnet,
   `be21c0b4`). Kommen durch die neuen Funktionen (mehrere Teile auf einem Foto, Strichcode) neue Fallarten dazu, müssen sie vor
   dem Lauf im Satz stehen und gegengezeichnet sein.
5. Die offenen Aufgaben F-1 und F-2 in `docs/qualitaet/freigabe/aufgaben.md` werden mit diesem Lauf nachgeprüft.

Hinweis zu Nebenkosten: Das Einmischen des Sammelzweigs in den Test-Zweig ändert `proxy/src/**` und startet dadurch von selbst
einen Lauf mit dem offenen Entwicklungssatz (zuletzt 21 Fälle, rund 31 Aufrufe für `resale`). Ohne Guthaben bricht er nach vier
Fehlern ab. Wer das vermeiden will, mischt erst nach dem Aufladen ein.

## Kostenschätzung je Lauf

Grundlage: 28 Fälle, 28 bis 29 Aufrufe (ein Fall wird wiederholt). Gemessene Läufe am 29.11.: 28 bis 29 Aufrufe, je 0,15 bis 0,16 €
(`docs/qualitaet/kosten.md`). Kosten je Auswertung aus `docs/qualitaet/modellvergleich/wiederwert-2/README.md`.

| Modell | Cent je Auswertung | Freigabe-Lauf (29 Aufrufe) | dazu Entwicklungssatz (31 Aufrufe) | zusammen |
| --- | --- | --- | --- | --- |
| günstig: `gpt-5.4-mini` | 0,46 (im Lauf gezählt: etwa 0,52) | etwa 0,15 € | etwa 0,15 € | etwa 0,30 € |
| mittel: `gpt-6.1-terra` (scharf, 2048 px) | 0,80 | etwa 0,25 € | etwa 0,25 € | etwa 0,50 € |
| zum Vergleich, nicht geplant: `gpt-6.2-astra` | 4,60 bis 5,70 | etwa 1,30 bis 1,70 € | etwa 1,40 bis 1,80 € | etwa 3 € |

Rechnung Terra: 0,80 Cent sind 0,34 Cent mehr als 0,46 Cent, das sind die bekannten etwa 3,40 € Mehrkosten je 1.000 Auswertungen.
Für einen Lauf mit 29 Aufrufen macht das rund 10 Cent mehr als mit dem günstigen Modell.

Mit Sicherheitsaufschlag (ein Wiederholungslauf, weil ein Lauf an der Zeitgrenze abbrechen kann): höchstens 1 € für Wiederwert,
egal mit welchem der beiden Modelle. Die genannten 10 € Guthaben reichen dafür mehrfach.

Vorsicht bei der angezeigten Zahl: Das Skript rechnet die Kosten mit festen Preisen des günstigen Modells
(`QA_PRICE_IN_PER_M`, `QA_PRICE_OUT_PER_M` in `scripts/qa_ki_eval.py`). Bei Terra zeigt der Bericht deshalb zu wenig an,
solange diese beiden Werte nicht für den Lauf gesetzt werden. Die echte Abrechnung steht bei OpenAI.

## Offen (braucht eine Entscheidung oder den Test-Strang)

1. **Welches Modell beim Start?** Empfehlung laut `fertig-gainplate-wiederwert.md`: Terra (8 bis 9 von 11 richtig statt 4 bis 5).
   Die Entscheidung liegt beim Inhaber, weil sie Geld kostet.
2. **Terra nur für Wiederwert geht im Test heute nicht.** Der Vermittler kann je Rezept ein eigenes Modell bekommen (`MODELS` in
   `proxy/wrangler.toml`). Der lokale Vermittler des Tests (`qa/testfotos/local_proxy.ts`) übergibt aber nur `OPENAI_MODEL` und
   liest `MODELS` nicht. Stünde also `MODELS = {"resale":"gpt-6.1-terra"}` in der Einstellung, würde der Freigabe-Lauf trotzdem
   das günstige Modell prüfen und die Freigabe gälte für das falsche Modell. Nötig ist eine Zeile im Test-Strang
   (`MODELS` und `OPENAI_MODEL_STRONG` im `env` von `local_proxy.ts` ergänzen). Hier nicht geändert, weil jede Änderung unter
   `qa/testfotos/` auf dem Test- und Sammelzweig sofort einen bezahlten Lauf anstößt.
3. **Bildschärfe.** Der Modellvergleich hat Terra mit „high, 2048 px“ gemessen. Ob das Rezept `resale` diese Einstellung für den
   Start trägt, prüft der Test-Strang beim Umstellen.
4. **Mindestleistung.** Der letzte gültige Lauf mit dem Testmodell hatte 27 von 28 und keinen Sperrfehler. Welche Zahl bei
   lösbaren Fällen als bestanden gilt, steht im Soll; der Prüfer liest das Ergebnis gegen.
