# Drei Fotosätze (Messlatte 3.0)

| Satz | Wo | Wer darf ihn sehen | Wofür |
| --- | --- | --- | --- |
| Entwicklung | `faelle.json` (öffentlich) | alle Stränge | KI-Anweisungen verbessern |
| Freigabe | `freigabe.enc` (verschlüsselt) | nur Test-Strang und Prüfer | entscheidet über „einreichbar“; an ihm wird nie verbessert |
| Praxis | später aus Rückmeldungen | – | – |

**Freigabelauf starten:** auf dem Test-Zweig `claude/project-thread-3eas0q` eine Zeile in `qa/freigabe-anfrage.txt` ändern (z. B. Datum) und pushen. Öffentlich erscheinen
nur Anzahlen je Rezept und Fehlerart in `docs/qualitaet/ki-freigabe.md`; Fallnamen, Suchbegriffe und Antworten nicht.
Ein einziger Sperrfehler macht den Lauf rot. Die Einzelbefunde liegen verschlüsselt in
`docs/qualitaet/freigabe/befunde.enc` und sind mit dem Leser-Schlüssel lesbar (Projektordner, nicht im Repo).

**Fehlerarten:** falsche Entwarnung, unnötiger Alarm, nicht beurteilbar (gültiges Foto abgelehnt), Fehlfoto angenommen,
verbotener Inhalt, falsch erkannt, Wiederholung ungleich, technischer Fehler. Technische Fehler (z. B. Guthaben leer)
zählen nicht in Quote, Sperre oder Sperrfehler; nach vier in Folge bricht der Lauf ab.

**Wiederholbarkeit:** Die Tests rufen den Vermittler direkt auf, es gibt also nie ein gespeichertes Ergebnis.
`repeat` = dasselbe Foto mehrmals, `pair` = zwei verschiedene Fotos derselben Sache.

**Schlüssel:** `scripts/qa_geheim.py`. Der CI-Schlüssel entsteht in der CI aus dem Secret `OPENAI_API_KEY`
(öffentlicher Teil: `freigabe.ci.pub`, legt die CI beim ersten Lauf selbst an). Wird das Secret erneuert, meldet der
Lauf „nicht entschlüsselbar“: dann `freigabe.ci.pub` löschen, einen Lauf abwarten und den Satz neu verschlüsseln.
