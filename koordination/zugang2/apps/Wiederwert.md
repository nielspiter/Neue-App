# Wiederwert (gebrauchte Sachen verkaufen)

Sammelzweig: `claude/project-thread-e4wcma` (Wiederwert-Strang führt zusammen). Aufträge: Kürzel WW. App ist in der CI pausiert → Wegwerf-Lauf.

## Eigene Regeln
- Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage`, kein Lesen des Schlüssels `newSurface` (Regel Strang 6.12. 09:59).
- Store-Text (Entscheidung Niels 6.12.2026): kein Satz zu Training/Vorhalten durch den KI-Dienst, kein „von uns nichts gespeichert / keine Kopie“; „ein iPhone-Backup kann ihn enthalten“ bleibt.
- „Entwurf“ statt „fertiges Inserat“.

## Stand (6.12.2026, 14:05 UTC)
- Fertig: Leitfaden 30 Fragen (PR 169, gemergt), ehrliche Texte (170 gemergt, Nachtrag 181), Inserat-Randfälle (173 gemergt), Store-Texte (182), Gesamtlauf 3405fb80 grün 258/258 (Ergebnis-PR 183).
- In Arbeit: Datenblatt gegen Übertragung (PR 184, Nachbesserung nach Endprüfung), großer Stapel 500 Teile.
- Gemeldet an Zugang 1: „Angebot prüfen“ – Modus erreicht die KI nicht (Rezept resale.ts).
- Offene Rechtsfragen für Niels: App-Texte und Prüfhinweise für Apple enthalten noch Training/„speichert nichts“; IP-Adresse bei Cloudflare/eBay; Bildschirmfotos fremder Inserate an OpenAI.
