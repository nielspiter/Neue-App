# Steckbrief der Pharmazie-Ideen P1 und P2 (15.12.2026)

Beantwortet nach `koordination/INNOVATIONS_CHECKLISTE.md`. Alle Kosten und Zeiten sind grobe Schätzungen ohne geöffnete Quelle.

## P1. Essen-und-Medikamente-Abgleich

- Worum geht es: Nutzer trägt seine Medikamente ein (oder scannt die Packung). Beim Essen fotografiert er die Mahlzeit; die App sagt, ob etwas davon mit seinen Medikamenten nicht gut zusammenpasst und was er tun kann (z. B. Abstand halten).
- Problem: Viele Wechselwirkungen mit Lebensmitteln sind kaum bekannt (Grapefruit und bestimmte Blutdrucksenker oder Cholesterinsenker, Milch und bestimmte Antibiotika, Vitamin-K-reiches Gemüse und Blutverdünner, Alkohol). Der Beipackzettel ist lang, die Beratung in der Apotheke kurz.
- Wer: ältere Menschen mit vielen Medikamenten, Angehörige, die pflegen, chronisch Kranke.
- Spezielle Fragen: Welche Wechselwirkungen sind wichtig genug für eine Warnung? Wie erkennt die App sicher das Medikament und die Zutaten? Wann reicht ein Hinweis, wann muss sie an Arzt oder Apotheke verweisen?
- Fehler und Unsicherheiten: Foto-Erkennung irrt (Zutat übersehen), falsches Medikament eingetragen, zu viele Warnungen (Nutzer stumpft ab) oder zu wenige (Gefahr). Haftung, wenn die App schweigt.
- Lösung: geprüfte Wechselwirkungsdaten statt freier KI-Antworten; KI nur zum Erkennen von Essen und Packung; klare Ampel mit Begründung und Quelle; Daten bleiben auf dem Handy.
- Wer profitiert: Patienten, Angehörige, Apotheken (weniger Rückfragen), Krankenkassen (weniger vermeidbare Probleme).
- Aufwand: Prototyp ohne Zulassung (nur Wissen, keine persönliche Warnung) etwa 2 bis 3 Monate; mit persönlicher Warnung ist es sehr wahrscheinlich ein Medizinprodukt, dann Zulassung mit benannter Stelle: eher 12 bis 24 Monate.
- Kosten: Prototyp mit Claude fast nur eigene Zeit und KI-Kosten; Lizenz für geprüfte Arzneimitteldaten mehrere tausend Euro im Jahr; Medizinprodukt-Zulassung grob 50.000 bis 150.000 Euro.
- Innovativ, weil: Pharmazie-Wissen plus Foto-KI; die meisten Kalorien-Apps kennen keine Medikamente.

## P2. KI-Beratungshilfe für die Apotheke

- Worum geht es: Ein Helfer für das Apothekenteam am Tresen. Es tippt Beschwerden und Medikamente ein, der Helfer zeigt passende Rückfragen, Warnzeichen (wann zum Arzt) und Beratungspunkte, mit Quelle.
- Problem: Wenig Zeit pro Kunde, Personalmangel, viele neue Kräfte (PTA, Aushilfen); Beratungsqualität schwankt; Wissen ändert sich ständig.
- Wer: Apotheken-Inhaber, PTA und Apotheker, indirekt die Kunden.
- Spezielle Fragen: Woher kommt geprüftes Wissen (Leitlinien, Fachinformationen)? Wie bindet man es an die Apotheken-Software an? Wie bleibt es aktuell?
- Fehler und Unsicherheiten: KI erfindet Antworten; Patientendaten dürfen nicht unkontrolliert zu fremden Servern; Mitarbeiter verlassen sich blind darauf.
- Lösung: KI antwortet nur aus geprüften Quellen und zeigt die Quelle; keine Namen von Kunden nötig; Apotheker entscheidet immer selbst. Erst als Bereich im Apotheken-Gehirn prüfen.
- Wer profitiert: Apotheken (schnellere, sicherere Beratung, Einarbeitung), Kunden (bessere Beratung).
- Aufwand: Prototyp 2 bis 4 Monate; Anbindung an Apotheken-Software und Praxistest in 2 bis 3 Apotheken weitere 3 bis 6 Monate.
- Kosten: Prototyp gering; Wissensdaten-Lizenz und Datenschutz-Prüfung mehrere tausend Euro; Verkauf als Monatsabo an Apotheken möglich.
- Innovativ, weil: Fachwissen aus der Pharmazie plus geprüfte Quellen; B2B mit klar zahlender Kundschaft.

## Empfehlung

P2 zuerst: weniger Zulassungsrisiko, zahlende Kunden (Apotheken), passt zum vorhandenen Apotheken-Gehirn und zu EXIST.
P1 als zweites, zuerst als reine Wissens-App ohne persönliche Warnung.
