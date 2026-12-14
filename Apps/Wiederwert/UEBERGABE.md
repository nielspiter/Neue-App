# Wiederwert: Übergabe (für jeden Chat beider Konten)

Stand: 14.12.2026 02:20 Wien · Chat „1 App-Programmierung › Wiederwert“ (Konto 1, session_01MbRKuEao39bWmQAHL4197r)
Startsatz für einen Nachfolger oder den gleichnamigen Chat in Konto 2: „Lies Apps/Wiederwert/UEBERGABE.md auf deinem Zweig und mach weiter.“

Vor jeder Arbeit lesen (alle auf `claude/project-thread-cznay1`, mit `git fetch origin claude/project-thread-cznay1; git show FETCH_HEAD:<pfad>`):
`koordination/auftraege.md`, `koordination/entscheidungen/wiederwert.md`, `koordination/SOLL.md` (Nachträge 14.12.),
`koordination/zugang1/wiederwert-uebergabe-2026-12-11.md` (Regeln und Restrisiken), `docs/LEITBILD_VERFAHREN.md`.
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-wiederwert (Fragen: #p-wiederwert-fragen).

## Ziel
Wiederwert wird nur fertig gemacht (Inhaber 13.12.), keine neue Großbaustelle: Testlinks für Bekannte, dann Veröffentlichung im App Store.

## Stand
- Arbeitszweig `claude/project-thread-e4wcma` @ `acb3b2eab` (grün). Testversion 140 (11.12.) = Umbau nach dem Video „Mein Film 12“ vom 10.12.
- Die neue Oberfläche läuft nur in TestFlight (`Sources/NewSurface.swift`, `released = false`); App Store ab Werk alt.
- Rückmeldung des Inhabers zu 140 steht aus (Frage `wiederwert-testversion` auf der Projektseite).
- Offene Zweige (nicht eingemischt): `claude/konto1-ww-0278-aufraeumen` (`45a2f2b60`, nur Kommentar, mit nächstem Bündel einmischen);
  `claude/konto1-ww-0273` (`371c63477`, Scharfschalten Stufe A, braucht Ja des Inhabers und geprüfte Kategoriepfade, liegt auf altem Stand);
  `claude/konto1-ww-0276` (`8f04aec3a`, zurückgestellt, nicht weiterbauen).

## Wer baut
Verteilungsregel (SOLL.md Nachtrag 02:00): Konto 1 baut nur unter ca. 60 % Wochenverbrauch. Konto 1 lag am 14.12. bei ca. 66 %:
bis Mittwoch 16.12. 11:00 nur Pflege und Planung in Konto 1; Bauarbeit steht als Auftrag für Konto 2 in `docs/abstimmung/an-zweiten-zugang.md`.

## Meilensteine bis zum App Store (Schätzungen „ca.“; Projektseite ist führend)
| Meilenstein | Datum | Status | Inhaber nötig |
|---|---|---|---|
| Testversion 140 nach „Mein Film 12“ | 11.12. | erledigt | – |
| Kategoriepfade und Felder je Börse prüfen (öffentliche Seiten, ohne Anmeldung) | ca. 18.12. | offen (Konto 2) | – |
| Rückmeldung zu Testversion 140 | ca. 18.12. | wartet | ansehen |
| Rückmeldung einarbeiten, Testversion 141 | ca. 21.12. | offen | – |
| Name und Logo festlegen (mit Markenprüfung) | ca. 23.12. | offen | ja (Recht) |
| Neue Oberfläche für alle (Stufe A) | ca. 23.12. | offen | ja |
| Datenschutzerklärung mit Verantwortlichem fertig | ca. 30.12. | offen | ja (Recht) |
| Testlinks für Bekannte (Apple-Prüfung für Tester) | ca. 4.1.2027 | offen | ja (Apple) |
| Abo-Preis festlegen | ca. 8.1.2027 | offen | ja (Geld) |
| Freigabe nach Messlatte, Store-Texte und Bildschirmfotos | ca. 13.1.2027 | offen | – |
| Einreichen bei Apple | ca. 15.1.2027 | offen | ja (Apple) |
| Veröffentlichung im App Store (Deutschland) | ca. 22.1.2027 | offen | – |

## Offene Fragen (alle auf der Projektseite, bis zur Antwort gilt die Empfehlung)
`wiederwert-testversion`, `wiederwert-name`, `wiederwert-uebergabe-weg`, `wiederwert-ebay`, `wiederwert-formulare`,
`wiederwert-leiste`, `wiederwert-laender`, `wiederwert-datenschutz`, `wiederwert-preis`.

## Regeln (Kurzfassung, vollständig in der Übergabe vom 11.12.)
Nur `Apps/Wiederwert/`; kein Kern, keine CI-Dateien, keine Rechtstexte. Commits mit `[skip ci]` und Mitautor-Zeile. Prüfungen vor jedem Lauf:
`kernimport.py`, `quellwaechter.py`, `scripts/check_strings.py`. Kein Passwort-Login bei Börsen, kein automatisches Einstellen,
eBay nur hinter `BoerseSafety.connectingAvailable`. PR 222 und [ZURÜCKHALTEN] nie anfassen.
