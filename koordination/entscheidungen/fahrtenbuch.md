# Entscheidungen: fahrtenbuch

Zentral, unabhängig von Chats und Konten. Neueste oben. Format: `JJJJ-MM-TT HH:MM Wien · Entscheidung (wörtlich, wenn vom Inhaber) · Quelle (Chat/Seite/Datei)`.

- 2026-12-17 16:00 Wien · Grundstil und Bildschirme (DESIGN_STANDARD, 3 Blindtest-Runden) · Alternativen: A Runde 3 „Cal-AI-Aufbau“ (Karten, gerundete Zahlen, Wochenleiste; Bilder Apps/Wegbuch/entwuerfe/bilder/final/), B Runde 2 „ruhige Liste“, C Runde 1 „Buchfalz“ (Konto 2, 15.12.), dazu je Bildschirm 5 Entwürfe (entwuerfe/bilder/<bildschirm>-1…5.jpg, 1 = Marktführer) · gewählt A: leichtester Eindruck, Regel „bis 3 Runden, dann Platz 1“ (Claude-Blindtest dreimal „nein/KI“, Astra ohne Guthaben) · Annahme: ja · umgesetzt in Apps/Wegbuch (Zweig claude/fahrtenbuch-leitbild) @803b31b28/27a64f8be, Begründung Apps/Wegbuch/BEGRUENDUNG.md
- 2026-12-17 16:00 Wien · TestFlight · Alternativen: A sofort hochladen, B warten · gewählt A (ENTSCHEIDUNGSWEG 4), aber blockiert: App fehlt in App Store Connect → koordination/FUER_NIELS_AM_ENDE.md · Annahme: nein · Prüfläufe 1–4 grün (zuletzt 62 Tests)
- 2026-12-17 16:00 Wien · Finanzamt-Annahmen · ANNAHMEN.md am 14.12. nicht gespeichert (Befehlsfehler), heute mit 12 Annahmen nachgetragen (A12 neu: Standort-km nur Vorschlag) · Annahme: ja · Apps/Wegbuch/ANNAHMEN.md
- 2026-12-14 abends Wien · Annahme (Konto 2): Name „Wegbuch“ wird nach SOLL 19:50 durch einen internationalen Namen ersetzt; Claude-Vorschlag Platz 1 „Kilovia“, endgültig nach Astra-Abstimmung (ohne Rückfrage) · Apps/Wegbuch/marke/
- 2026-12-14 abends Wien · Annahme (Konto 2): Automatische Fahrterkennung jetzt gebaut (ab Werk aus, nur im Abo, Erklärschritt vor „Standort: immer“); nur Start/Ziel/Zeiten/km bleiben, Punkte werden gelöscht; Adressen über Apples Kartendienst (Entscheidung 4.12. „Adresssuche über Apple“) · Apps/Wegbuch/Sources/AutoTracker.swift
- 2026-12-14 abends Wien · Annahme (Konto 2): Automatisch erkannte Fahrten ohne Tachostand bleiben „unvollständig“, bis der Nutzer einen Tachostand einträgt; die App schlägt KEINE Tachostände aus GPS-km vor (Finanzamt erwartet abgelesene Stände, ANNAHMEN.md) – vor Veröffentlichung mit dem Steuerberater klären · HUERDEN.md
- 2026-12-14 13:50 Wien · Projektseite nur noch über Dateien `koordination/projektseite/` (Steuerung 05:00, kein ArtifactData aus Projekt-Chats) · koordination/auftraege.md
- 2026-12-14 04:30/04:40 Wien · Inhaber: jede App in DE, EN, FR, ES, IT, PT, NL, PL; Sprachauswahl im Profil („Wie das iPhone“ + 8 Sprachen), sofort wirksam · koordination/SOLL.md
- 2026-12-14 ~05:00 Wien · Leitbild ist Driversnote (meistbewertete reine Handy-Fahrtenbuch-App im deutschen Store); Abgleich MileIQ (Wisch-Einordnung) und Vimcar (7-Tage-Sperre). Übernommen wird der Ablauf Posteingang → einordnen → bestätigen → Bericht; nicht übernommen: Konto, Cloud, Teams, Bluetooth-Plakette · Chat „1 App-Programmierung › Fahrtenbuch“, Apps/Wegbuch/LEITBILD.md
- 2026-12-14 ~05:00 Wien · App-Ordner `Apps/Wegbuch` (Arbeitsname aus der Entscheidung vom 4.12.); Annahmen zum Finanzamt in `Apps/Wegbuch/ANNAHMEN.md` · Chat „1 App-Programmierung › Fahrtenbuch“
- 2026-12-14 04:00 Wien · Inhaber: „Kannst du nicht bei Fahrtenbuch auch mit Annahmen arbeiten?“ → Ja: Bau läuft sofort mit dokumentierten Annahmen zu den Anforderungen des Finanzamts (öffentliche Quellen, z. B. Vorgaben für ein ordnungsgemäßes Fahrtenbuch: zeitnah, vollständig, nachträglich nicht unbemerkt änderbar). Annahmen in Apps/<Name>/ANNAHMEN.md mit Quelle. Die Steuerberater-Prüfung kommt vor der Veröffentlichung, nicht vor dem Bau. · 0 Projektsteuerung
- 2026-12-14 03:35 Wien · Inhaber: App-Programmierung auf die 20 erfolgversprechendsten Apps ausdehnen; Fahrtenbuch Rang 22 (die dort genannte Regel „vor dem Bau Steuerberater“ ist durch 04:00 ersetzt) · koordination/SOLL.md
- 2026-12-04 · Name **Wegbuch** (Untertitel mit „Fahrtenbuch“), Ersatz Kilometerklar; vor den Store-Fotos auf Verwechslung prüfen (Claude, umkehrbar) · koordination/projektordner/fahrtenbuch/SOLL.md
- 2026-12-04 · Preis-Vorschlag Jahr 44,99 €, Monat 5,99 €, 7 Tage gratis, kein Wochenabo (Claude, umkehrbar; Geld entscheidet der Inhaber) · ebd.
- 2026-12-04 · Gratis: Buch von Hand bis 15 Fahrten im Monat, ohne Tacho-Foto und Auto-Erkennung (Claude, umkehrbar) · ebd.
- 2026-12-04 · Tacho-Foto: 1 je Tag im Test, 2 im Abo (Claude, umkehrbar) · ebd.
- 2026-12-04 · Nie „vom Finanzamt anerkannt“, „GoBD-konform“ oder „zertifiziert“ versprechen (Sperrpunkt X1) · ebd.
- 2026-12-04 · Daten bleiben auf dem iPhone; nur das freiwillige Tacho-Foto geht zur Auswertung, Adresssuche über Apple · ebd.

- 14.12.2026 17:00 Inhaber: Entwürfe – überall Platz 1 (Empfehlung) und empfohlenen Grundstil fertig bauen; Änderungen später (SOLL.md Nachtrag 17:00).
