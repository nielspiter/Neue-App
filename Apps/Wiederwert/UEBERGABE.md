# Wiederwert: Übergabe (für jeden Chat beider Konten)

Stand: 14.12.2026 15:30 Wien · Chat „1 App-Programmierung › Wiederwert“ (Konto 1, session_01MbRKuDXfV4g4rgN44wMM37; Vorgänger session_01MbRKuEao39bWmQAHL4197r)
Startsatz für einen Nachfolger oder den gleichnamigen Chat in Konto 2: „Lies Apps/Wiederwert/UEBERGABE.md auf deinem Zweig und mach weiter.“

Vor jeder Arbeit lesen (alle auf `claude/project-thread-cznay1`, mit `git fetch origin claude/project-thread-cznay1; git show FETCH_HEAD:<pfad>`):
`koordination/auftraege.md`, `koordination/entscheidungen/wiederwert.md`, `koordination/SOLL.md` (Nachträge 14.12.),
`koordination/zugang1/wiederwert-uebergabe-2026-12-11.md` (Regeln und Restrisiken), `docs/LEITBILD_VERFAHREN.md`.
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-wiederwert (Fragen: #p-wiederwert-fragen).

## Ziel
Wiederwert wird nur fertig gemacht (Inhaber 13.12.), keine neue Großbaustelle: Testlinks für Bekannte, dann Veröffentlichung im App Store.

## Stand
- Arbeitszweig `claude/project-thread-e4wcma` (Sprachauswahl + 8 Sprachen + Aufräumen WW-0278 eingemischt; vorher `acb3b2eab` grün). Testversion 140 (11.12.) = Umbau nach dem Video „Mein Film 12“ vom 10.12.
- Die neue Oberfläche läuft nur in TestFlight (`Sources/NewSurface.swift`, `released = false`); App Store ab Werk alt.
- Testversion 147 (14.12.) = 140 + Sprachauswahl + 8 Sprachen. Rückmeldung des Inhabers zu 140/147 steht aus (Frage `wiederwert-testversion` auf der Projektseite).
- Offene Zweige (nicht eingemischt): `claude/konto1-ww-0273` (`371c63477`, Scharfschalten Stufe A, braucht Ja des Inhabers und geprüfte Kategoriepfade, liegt auf altem Stand);
  `claude/konto1-ww-0276` (`8f04aec3a`, zurückgestellt, nicht weiterbauen).

## Fenster der Börse in der App (WW-0083, 14.12.2026, Inhaber nach Test 147)
- Befund des Inhabers: „An willhaben übergeben“ öffnet willhaben, füllt aber nichts aus (so gebaut: Fotos in Fotos, Text kopiert).
- Neu: `Sources/MarketWindow.swift` (WKWebView mit dauerhafter Anmeldung auf diesem iPhone), Knopf auf „Veröffentlichen“
  (`Views/Video12OfferViews.swift`) „Im App-Fenster bei … einstellen (Test)“ für willhaben und Kleinanzeigen, nur TestFlight
  (`MarketWindow.available`). Der Nutzer meldet sich auf der echten Seite an; „Formular ausfüllen“ sucht Felder nach Name/Beschriftung
  und trägt Titel, Beschreibung, Preis und Fotos ein (Fotos über das Foto-Feld der Seite). Kategorie, Zustand usw. wählt der Nutzer,
  abschicken tut er selbst. Test `Tests/WW0083MarketWindowTests.swift`.
- Ungeprüft am Gerät: welche Felder auf den echten Formularen wirklich gefunden werden und ob die Börse Fotos über das Foto-Feld annimmt.
  Anmelden mit Google im Fenster sperrt Google selbst (dann E-Mail und Passwort der Börse nehmen). Nächster Schritt nach der Rückmeldung:
  Feldnamen je Börse fest eintragen, Kategorie und Zustand mit ausfüllen.
- Reiter „Angebot prüfen“: Archiv-Eintrag `bargainTab` (Video12Archive), ab Werk weg, im Archiv zurückholbar.

## Sprachauswahl (14.12.2026, SOLL.md 04:30/04:40)
- `Sources/L10n.swift`: `AppLanguage` (Schlüssel `appLanguage`, leer = wie das iPhone), `T()` liest das gewählte `<sprache>.lproj`;
  `WiederwertApp` zeichnet `RootView` bei Wechsel neu (`.id`) und setzt `\.locale`. Profilzeile „Sprache“ in `Views/OtherViews.swift`.
  Test `Tests/AppLanguageTests.swift`. `project.yml`: `CFBundleLocalizations` mit 8 Sprachen.
- Texte FR, ES, IT, PT, NL, PL vollständig (je 1.418), von einem zweiten Modell gegengelesen (32 Korrekturen). Die neuen Sprachen schreiben den
  Bereichsnamen aus („pile“, „pila“, „pilha“, „stapel“, „stos“) statt `{area…}`-Platzhaltern: bei einer Umbenennung dort mit ändern.
- Grenzen: Kern-Bildschirme (Bezahlseite, Fragebogen, Teile des Profils) folgen der Wahl erst mit der Kern-Aufgabe; Texte, die beim Start
  einmal gebaut werden (`AppRecipe.config`, Fragebogen), wechseln erst nach Neustart. App-Store-Texte je Sprache erst nach dem Namen.
- Prüflauf: Wegwerf-Zweig `claude/wiederwert-lauf` (nur `scripts/aktive_apps.txt` = Wiederwert), Lauf 49293331823. Lauf grün (Neustart nach fehlendem Mac-Rechner); TestFlight-Lauf 49302497365 hat Build **147** hochgeladen (14.12.2026 14:10 UTC).

## Wer baut
Konto 1 baut wieder (Nachtrag 03:50 „alle 20 Apps gleichzeitig“ geht der 60-%-Grenze vor), bis ca. 85 % Wochenverbrauch; dann Übergabe an Konto 2.

## Meilensteine bis zum App Store (Schätzungen „ca.“; Projektseite ist führend)
| Meilenstein | Datum | Status | Inhaber nötig |
|---|---|---|---|
| Testversion 140 nach „Mein Film 12“ | 11.12. | erledigt | – |
| Sprachauswahl + 8 Sprachen, Testversion 147 | 14.12. | erledigt | – |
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
