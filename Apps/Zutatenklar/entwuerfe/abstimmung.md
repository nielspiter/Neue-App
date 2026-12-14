# Zutatenklar: Design-Abstimmung Claude ⇄ Astra (SOLL.md Nachtrag 17:45)

| Runde | Datum | Wer | Ergebnis |
|---|---|---|---|
| 0 | 14.12.2026 | Claude (Bau-Chat) + Claude-Unter-Agent blind | Platz 1: Start „Etikett-Rahmen“, Ergebnis „Angestrichene Zutatenliste“, Verlauf „Antworten zuerst mit Zählleiste“, Profil „Prüfauftrag als Formular“; Stil „Zutatenverzeichnis“ (bewertung.md) |
| 1 | 14.12.2026 eingereicht | Astra GPT-6.3, blind | Auftrag `docs/qualitaet/gegenlesen/eingabe/design-zutatenklar-auftrag.md` (cznay1), Zeile `frage-design-zutatenklar-1`; Antwort kommt nach `docs/qualitaet/gegenlesen/frage-design-zutatenklar-1.md`. Zuordnung der Buchstaben: `astra-zuordnung.json` |

Gebaut wird bis zum Ergebnis mit Platz 1 aus Runde 0 (niemand wartet). Ergebnis der Abstimmung gilt als vorab freigegeben (SOLL.md 18:15 A).

## Ergebnis Runde 1 (Astra-Antwort 14.12.2026 15:22 UTC, `docs/qualitaet/gegenlesen/frage-design-zutatenklar-1.md` auf cznay1, Kosten 0,54 $)
Rückübersetzung über `astra-zuordnung.json`: Start C = start-etikett (4,10), Ergebnis B = erg-markiert (4,05), Verlauf C = verl-wartet (3,70), Profil C = prof-formular (4,10).
Graustufen-Gegenprobe: alle vier Paare „klar andere App“. **EINIGUNG in Runde 1** auf allen vier Bildschirmen (gleich wie Claude Runde 0). Keine Runde 2 nötig.
Sperren laut Astra: start-sucher (Abstand zu klein), verl-regal und prof-liste (Aufbau zu ähnlich) – keiner davon Platz 1.

Übernommene Verbesserungen (eingebaut 14.12. ca. 17:30 Wien):
- Start: innerer Strich-Rahmen entfernt, eine große Aktion „Zutatenliste fotografieren“, Unterzeile „Ohne Barcode. Auch bei Importware.“ (16 pt), „Rückseite flach halten“ gestrichen, „1–4 Fotos“ an der Aktion.
- Ergebnis: Ergebnis je Ernährungsweise untereinander (17 pt); Überschrift „Zutaten, wie gelesen“ statt „ganz gelesen“; Hauptknopf unten je nach Lage (Fragliches → „Hersteller fragen“), bei großer Schrift untereinander; Tippen auf markierte Zutat öffnet die Erklärung.
- Verlauf: Suche bleibt (Systemsuche), Kasten nur bei offener Anfrage, zeigt die gefragten Zutaten; Zeile ohne Datumsspalte (Name + Urteil groß, Datum darunter).
- Profil: ganze Zeile antippbar, Haken im Kästchen.

Stellungnahme (nicht übernommen, mit Grund):
- „Halal NEIN“ im Entwurfsbild war ein Fehler des Beispielbilds, nicht der App: die App stuft unbekannte Herkunft als „fraglich“ ein (Rules.swift) und nennt nie „ist halal“. Richtig erkannt, Beispieltexte künftig so.
- Navigation mit Kamera-Knopf in der Mitte: Leiste kommt aus dem gemeinsamen Kern (`TabShell`), Änderung nur dort; als Punkt für die Kern-Zuständigen vermerkt, App ändert den Kern nicht.
- „Üblich/Streng“ durch „Bei unbekannter Herkunft: als ungeklärt anzeigen / vorsorglich ausschließen“ ersetzen: sinnvoll, ändert aber die Einstufungsregeln (Rules.swift, Tests) – als eigene Aufgabe nach dem ersten Prüflauf.
- Arabisch/Hebräisch: gehören nicht zu den 8 Sprachen.
