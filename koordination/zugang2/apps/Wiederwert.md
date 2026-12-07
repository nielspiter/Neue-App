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
- Aussehen (Niels 06.12.2026 22:28 UTC, Wortlaut): „Suche hier eine Mischung aus dem, was quasi das Design ist von dieser App, als auch das, was in Cal AI umgesetzt wurde, zu machen. Also als wenn ein Designer optimale Elemente oder Dinge zuordnet, wo man sagt, mach einfach das bestehende Top-Modell noch ein bisschen mehr Richtung Cal AI und dann kommt vielleicht sogar ein optimales Ergebnis raus, was wir brauchen können.“
  Umsetzung: Grundlage ist das Aussehen von SellRaze (Anordnung, Ablauf); dazu gezielt Stil-Elemente, die bei GainPlate/Cal AI gut funktionieren (ruhige Karten mit Schatten, Kapsel-Hauptknopf, große runde Zahlen, viel Weißraum). Je Bildschirm entscheidet eine Design-Tabelle „SellRaze-Element / Cal-AI-Element / Wahl + Grund“. Keine Bilder, Texte, Logos oder Symbole von SellRaze oder Cal AI.
- Niels 06.12.2026 22:38 UTC, Wortlaut: „Also ich will alle diese Funktionen haben. Kannst du zu 100% die Sachen einbauen?“ Umsetzung: alle Lücken L1–L11 aus `docs/branche/zugang2/Wiederwert-sellraze-inventar.md` (PR 264) werden gebaut. Was ein Konto, einen eigenen Server oder Plattform-Logins braucht (9 Funktionen, z. B. direktes Einstellen, Versandetikett), bleibt ausgenommen, bis Niels das ausdrücklich ändert (Regel: Nutzerdaten nur lokal). Vor L1 (echte Vergleichspreise, neue Datenquelle) Bedingungen/Recht an Niels; L2 (Strichcode) braucht den Kern → Zugang 1.
- Niels 06.12.2026 22:38 UTC, Wortlaut: „Wenn etwas nur auf dem amerikanischen Markt sinnvoll ist, dann lasse das raus. Ansonsten bau das ein und sieh das noch vor.“ → Funktionen, die nur in den USA sinnvoll sind (z. B. US-Plattformen wie Poshmark/Mercari, US-Versanddienste, Dollar-Preise), entfallen; alles andere wird gebaut bzw. vorgesehen (für DACH: Vinted, Kleinanzeigen, eBay.de, willhaben).
- Nächster Schritt: Funktions-Inventar SellRaze vs. Wiederwert (wie GainPlate `calai-test`), dann Bau-Pakete. Pakete legt Zugang 1 an; Zugang 2 darf das Inventar als eigenes Paket (DA-Z2) anlegen.

## Stand (6.12.2026, 14:05 UTC)
- Fertig: Leitfaden 30 Fragen (PR 169, gemergt), ehrliche Texte (170 gemergt, Nachtrag 181), Inserat-Randfälle (173 gemergt), Store-Texte (182), Gesamtlauf 3405fb80 grün 258/258 (Ergebnis-PR 183).
- In Arbeit: Datenblatt gegen Übertragung (PR 184, Nachbesserung nach Endprüfung), großer Stapel 500 Teile.
- Gemeldet an Zugang 1: „Angebot prüfen“ – Modus erreicht die KI nicht (Rezept resale.ts).
- Offene Rechtsfragen für Niels: App-Texte und Prüfhinweise für Apple enthalten noch Training/„speichert nichts“; IP-Adresse bei Cloudflare/eBay; Bildschirmfotos fremder Inserate an OpenAI.

- 7.12.2026 ca. 01:55 UTC: Konkurrenz-Vergleich geliefert, PR 287 (Apps/Wiederwert/docs/konkurrenz-vergleich.md; SOLL.md unverändert). Maßstab SellRaze, dazu Kleinanzeigen, Vinted, eBay. Top-Schwäche SellRaze: Abo-Falle (101 von 238 kritischen Bewertungen). 8 Vorschläge (Gerätetest Übergabe, Einfügehilfe Feld für Feld, Monatszähler, „Abo verwalten“, „Ähnliches Teil“/Textbausteine, Sicherung als Datei, drei Preis-Knöpfe, willhaben). Offene Fragen an Niels: Abschnitt 8 (Einmal-Paket, willhaben jetzt/später, Gestaltung Stufe 2, Preis-Knöpfe vs. „kein Preisurteil“). Grafik-Seite als Artifact veröffentlicht. Videos: 32 neue (0,87 Mio. Tokens).
