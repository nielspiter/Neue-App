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
