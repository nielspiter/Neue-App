# Durcharbeiten bis TestFlight – Entscheidungsweg je Projekt (Inhaber, 17.12.2026)

Wörtlich (gekürzt): „Immer wenn es offene Fragen gibt – Design wie sonstige – merkt ihr euch diese, denkt darüber nach, was empfohlen ist, und setzt alles um, was empfohlen ist … durchgängig für alle Apps und auch für andere Projekte … bis zum Ende ohne Rückmeldung fertig arbeiten, nicht nach Berechtigung fragen … bis kurz zur Veröffentlichung … am Ende ungefragt in den Testmodus (TestFlight) hochladen … Ich möchte sehen, an welchen Stellen du dich wofür entschieden hast, und welche Alternativen es gab.“

## Regel (gilt für alle 43 Apps, Milchglas, Apotheken-Gehirn, KI-Baukasten und jedes weitere Projekt)
1. **Keine offene Frage hält auf.** Jede offene Frage (Design, Name, Logo, Funktion, Text, Technik, Recht, Daten) wird selbst beantwortet: Empfehlung bilden (Markt, Messlatte, DESIGN_STANDARD, Blindprüfung durch Claude-Unteragent), **Empfehlung umsetzen**, weiterbauen.
2. **Nichts wird versteckt.** Jede so beantwortete Frage bleibt auf der Projektseite sichtbar als „von Claude entschieden (Empfehlung)“ – mit allen Alternativen (bei Design mit Bildern) und der Begründung. Niels kann jederzeit eine andere Wahl treffen oder kommentieren; dann wird umgebaut.
3. **Entscheidungsweg je Projekt:** `koordination/entscheidungen/<id>.md`, neueste oben, je Eintrag:
   `JJJJ-MM-TT HH:MM Wien · Frage · Alternativen (A/B/C…, Bildpfade) · gewählt + Begründung · Annahme ja/nein · umgesetzt in (Zweig/Commit)`.
   Design-Alternativen bleiben als Dateien erhalten (`Apps/<Name>/entwuerfe/` bzw. `koordination/projektseite/fragen/`).
4. **Ziel jeder App:** alle Aufgaben bis „fertig zur Veröffentlichung“ (8 Sprachen, Bezahlseite, Datenblatt, Store-Texte, Bildschirmfotos, Tests grün in der CI) → **ungefragt Upload nach TestFlight** (`testflight.yml`). Diese Anweisung ist Niels' Ja für TestFlight. Danach eine kurze **Vorstellung der App** (`Apps/<Name>/VORSTELLUNG.md` + Eintrag auf der Projektseite: was sie kann, wichtigste Entscheidungen, Link zum Entscheidungsweg). Das ist der vorläufige Abschluss.
5. **Ohne Rückfrage, ohne Erlauben-Fenster.** Keine Fragen an Niels unterwegs (höchstens einmal gebündelt). Verbotene Werkzeuge bleiben verboten (send_message, send_later, ArtifactData, Workflow, get_environment).
6. **Was trotzdem bei Niels bleibt** (wird nicht ausgeführt, sondern am Ende gebündelt in `koordination/FUER_NIELS_AM_ENDE.md` je Projekt notiert, Arbeit läuft weiter mit der Empfehlung als Annahme): echtes Geld ausgeben, Verträge abschließen, Veröffentlichung im App Store (Einreichen zur Prüfung), Schlüssel/Geheimnisse anlegen, Anfragen an fremde Firmen. Rechtsfragen: empfohlene Lösung bauen, in der Liste vermerken.
7. Astra-Ausfall spielt keine Rolle (Claude entscheidet allein).

## Ergänzung Inhaber 17.12.2026 (später am Tag): Bevorzugte Fassung + Begründung je Seite + Alternativen bereit
Wörtlich (gekürzt): „Ziel ist jeweils eine von dir präferierte App, die alles nach bestem Wissen und Gewissen beinhaltet – sehr gutes Design, Funktionalität wie besprochen … Am Ende pro Seite im Nachhinein argumentieren und den Weg dokumentieren. Falls ich Änderungen will, sollst du schon Alternativen parat haben: welche Varianten und Untervarianten möglich wären und was du vorbereitet hast, gerade beim Design.“

8. **Ziel = Claudes bevorzugte Fassung:** Nicht die schnellste, sondern die beste Fassung nach bestem Wissen: sehr gutes Design (DESIGN_STANDARD), volle Funktion wie besprochen (SOLL.md, „Maximale Funktionalität“), alle offenen Fragen mit der Empfehlung beantwortet.
9. **Abschlussbericht je Seite** (`Apps/<Name>/BEGRUENDUNG.md`, bei anderen Projekten `docs/BEGRUENDUNG.md`; auf der Projektseite verlinkt). Für **jeden Bildschirm/jede Seite** ein Abschnitt:
   - Bildschirmfoto der gewählten Fassung,
   - was der Bildschirm leisten soll (Nutzerziel),
   - **warum diese Lösung** (Belege: Marktführer/Nr. 2/Nr. 3, Videos, Bewertungen, Messlatte, Blindprüfung, Apple-Regeln) und welche Annahmen darin stecken,
   - **Alternativen**: Varianten und Untervarianten (z. B. Anordnung, Farbe/Akzent, Dichte, Kachel vs. Liste, Diagrammart), je mit Bild und einem Satz „wann diese besser wäre“,
   - **vorbereitet**: welche Alternativen schon fertig gebaut oder als Schalter/Variante im Code liegen (z. B. `LayoutVariants`, Entwurfsdatei), damit ein Wechsel schnell geht.
   Dazu oben ein Abschnitt für die ganze App: Name, Logo, Grundstil, Farbe, Bezahlmodell, Datenweg – je mit Begründung und Alternativen.
10. **Alternativen vorbereiten, nicht wegwerfen:** Mindestens die zwei nächstbesten Varianten je wichtigem Bildschirm als Bild (Entwurf), bei Bildschirmen mit großer Unsicherheit zusätzlich als umschaltbare Variante im Code. Auf der Projektseite sind sie als „Alternative wählen“ anklickbar.
11. Reihenfolge am Ende: bevorzugte Fassung fertig → BEGRUENDUNG.md mit Alternativen → TestFlight → Vorstellung (VORSTELLUNG.md verlinkt BEGRUENDUNG.md).

## Ergänzung Inhaber 17.12.2026: Antworten zwischendurch
Wörtlich: „Falls ich mich zwischendurch ransetze und einzelne offene Fragen beantworte – die führen nicht dazu, dass irgendwas angehalten wird – … wenn ich das ändere: Für einzelne Projekte bedeutet das nicht das für andere.“

12. **Antworten von Niels zwischendurch** (Projektseite, Chat, Kommentar) gehen der eigenen Empfehlung vor: in der nächsten Runde übernehmen und umbauen, im Entscheidungsweg als „Niels: …“ eintragen (alte Wahl bleibt als Alternative sichtbar). **Nichts wird dafür angehalten**; die übrige Arbeit läuft weiter, unbeantwortete Fragen bleiben bei der Empfehlung.
13. **Eine Antwort gilt nur für das Projekt, zu dem sie gegeben wurde.** Sie wird nicht auf andere Apps oder Projekte übertragen, es sei denn, Niels sagt ausdrücklich „für alle“. (Die Handbuch-Regel, überlegene Befunde zu melden, bleibt: dann nur als Hinweis für andere, nicht als Entscheidung.)
14. **Klarstellung Inhaber 17.12.:** „Falls ich mich zwischendurch einmische und Korrekturen vornehme … sollen diese berücksichtigt werden. Das bedeutet aber nicht, dass der generelle Plan, die Aufgaben bis zu Ende abzuarbeiten und jeweils die besterscheinende Option auszuwählen, ausgehebelt wird – es sind konkrete Änderungen für das jeweilige Projekt.“ → Eine Korrektur ändert nur genau diesen Punkt in diesem Projekt. Der Plan (alles fertig, sonst überall die beste Option, TestFlight, Begründung mit Alternativen) läuft unverändert weiter; nie deshalb auf weitere Antworten warten.
15. **Keine Erlauben-Fenster (18.12.):** Arbeits-Chats benutzen nie create_trigger, send_later, send_message, add_repo, create_session, ArtifactData, Workflow, get_environment und lesen/bearbeiten nie Dateien außerhalb des Projekts (z. B. /root/.claude) – beides öffnet beim Inhaber ein Fenster. Lange Ausgaben gleich kürzen oder nach /tmp/arbeit/ schreiben.
16. **Durchlauf statt Runden (18.12.):** Teilaufgabe fertig → sofort die nächste, Runde erst am Ziel beenden. Keine Zwischenmeldungen an Niels. Wecker nur Sicherheitsnetz.
