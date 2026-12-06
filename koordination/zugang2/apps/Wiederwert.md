# Wiederwert (gebrauchte Sachen verkaufen)

Sammelzweig: `claude/project-thread-e4wcma` (Wiederwert-Strang führt zusammen). Aufträge: Kürzel WW. App ist in der CI pausiert → Wegwerf-Lauf.

## Eigene Regeln
- Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage`, kein Lesen des Schlüssels `newSurface` (Regel Strang 6.12. 09:59).
- Store-Text (Entscheidung Niels 6.12.2026): kein Satz zu Training/Vorhalten durch den KI-Dienst, kein „von uns nichts gespeichert / keine Kopie“; „ein iPhone-Backup kann ihn enthalten“ bleibt.
- „Entwurf“ statt „fertiges Inserat“.

## Zwischenziel „SellRaze zu 100 %“ (Entscheidung Niels, bestätigt 06.12.2026 22:27 UTC)
- Wortlaut Niels: „dann kannst du Widerwert auch noch zwar so als im Backup so bleiben lassen, aber dann doch noch den Branchenführer aus den USA irgendwie nachbauen in den Funktionen.“
- Bestätigt (Auswahl Niels): Vorbild ist **SellRaze** (größte US-App: Foto, Wert schätzen, Inserat schreiben/einstellen; 4,8 Sterne, rund 45.000 Bewertungen, Quelle `docs/branche/funktionen/Wiederwert_Konkurrenten.md`).
- Sicherung des heutigen Stands: Zweig `claude/wiederwert-sicherung-2026-12-06` = e4wcma `d11e8d22` (nicht löschen, nicht ändern).
- Wiederwert bekommt alle Funktionen von SellRaze. Ausgenommen ist, was einen eigenen Server oder ein Konto braucht (z. B. Konto, direktes Einstellen auf Plattformen mit dem Login des Nutzers).
- Grenzen bleiben: keine Texte, Bilder, Logos oder Symbole von SellRaze; eigener Name, eigenes Symbol, eigene Texte; Nutzerdaten nur lokal; ehrliche Bezahlseite.
- Offen (Niels hat bei der Frage „nur Funktionen oder auch Aussehen nah am Vorbild?“ keine der beiden Möglichkeiten gewählt): Aussehen bleibt bis zur Klärung wie heute (neue Oberfläche).
- Nächster Schritt: Funktions-Inventar SellRaze vs. Wiederwert (wie GainPlate `calai-test`), dann Bau-Pakete. Pakete legt Zugang 1 an; Zugang 2 darf das Inventar als eigenes Paket (DA-Z2) anlegen.

## Stand (6.12.2026, 14:05 UTC)
- Fertig: Leitfaden 30 Fragen (PR 169, gemergt), ehrliche Texte (170 gemergt, Nachtrag 181), Inserat-Randfälle (173 gemergt), Store-Texte (182), Gesamtlauf 3405fb80 grün 258/258 (Ergebnis-PR 183).
- In Arbeit: Datenblatt gegen Übertragung (PR 184, Nachbesserung nach Endprüfung), großer Stapel 500 Teile.
- Gemeldet an Zugang 1: „Angebot prüfen“ – Modus erreicht die KI nicht (Rezept resale.ts).
- Offene Rechtsfragen für Niels: App-Texte und Prüfhinweise für Apple enthalten noch Training/„speichert nichts“; IP-Adresse bei Cloudflare/eBay; Bildschirmfotos fremder Inserate an OpenAI.
