# Entscheidungen Scanner & PDF (Projekt-id scanner, App „Hausakte“)

- 2026-12-18 08:30 Wien · Grundstil · A Klammer (entwuerfe/claude-v2/png/K-*), B Stapel (S-*), C Zeitband (Z-*), D Astra Fundlinie (entwuerfe/astra/) · **A Klammer** (blind 6/7 Platz 1, Astra-Stimme entfällt laut Inhaber 17.12.) · von Claude entschieden (Empfehlung) · umgesetzt 85c1b259
- 2026-12-18 08:30 Wien · KI-Auslesen je Dokument · A nicht bauen, alles auf dem Gerät; B „Mit KI auslesen“ über Proxy · **A** (Kernfunktion geht ohne, Ausweise nie an fremde Server; Regel Inhaber 14.12. 19:00) · Annahme ja · umgesetzt (kein Proxy-Rezept)
- 2026-12-18 08:30 Wien · Fristen erledigt · A Knopf „Erledigt“ + einklappbare Liste mit „Zurückholen“; B Frist löschen; C nichts · **A** (Entwurf K-5 sah ihn vor; Erinnerung entfällt automatisch) · umgesetzt 3d98024a
- 2026-12-18 08:30 Wien · „Kündigung vorbereiten“ · A weglassen (Briefklar macht Schreiben); B Kündigungsbrief erzeugen · **A** (Abgrenzung Apple 4.3 zwischen eigenen Apps) · Annahme ja
- 2026-12-18 08:30 Wien · Mappen auf dem Start · A Kacheln (K-1), B Liste aller 7 Mappen (Z-1) · **A als Standard, B fertig gebaut und umschaltbar** (Symbol neben „Mappen“) · umgesetzt c600160c
- 2026-12-18 08:30 Wien · Schild bei gesperrten Notfallmappen · A „VOLL“, B „Vollversion“, C Schloss-Symbol · **B** (keine Großbuchstaben-Etiketten laut DESIGN_STANDARD, eindeutig) · umgesetzt 3d98024a
- 2026-12-18 08:30 Wien · Schrift im Notfallmappen-PDF · A Systemschrift, B alte Hanken/Big Shoulders · **A** (DESIGN_STANDARD; Schriftdateien entfernt, App kleiner) · umgesetzt 3d98024a
- 2026-12-18 08:30 Wien · App-Store-Name · A „Folenda – Papiere & Fristen“, B „Folenda: Dokumente scannen“ · **A** (Nische statt Scanner-Kategorie, Apple 4.3) · Annahme ja · Apps/Hausakte/docs/store-texte.md

- 2026-12-14 · Inhaber · Startauftrag (SOLL.md 19:00): wie alle Apps abarbeiten; Apple 4.3: klare Nische nötig.
- 2026-12-14 · Annahme (Chat) · Leitbild CamScanner (US-Führer laut Branchenreport, größte Bewertungszahl). Grund: Rangliste key „scan“.
- 2026-12-14 · Annahme (Chat) · Nische „Hausakte“: Dokumente des Haushalts ablegen + Fristen + Notfallmappe; keine Brief-Erklärung (das macht Briefklar). Grund: Scanner ist im iPhone eingebaut, reine Scanner-App fiele unter 4.3.
- 2026-12-14 · Annahme (Chat) · Alles auf dem Gerät; Foto-KI nur nach Tippen je Dokument („Mit KI auslesen“). Grund: Regel Inhaber 19:00 (Daten nur, wenn Kernfunktion); Kernfunktion geht auch ohne.
- 2026-12-14 · Annahme (Chat) · Preis: gratis 15 Dokumente, 19,99 € einmalig oder 9,99 €/Jahr, kein Wochenabo; bis Kern Einmalkauf kann, nur Jahresabo.
- 2026-12-14 · Annahme (Chat) · Arbeitsname „Hausakte“, Ordner Apps/Hausakte, Zweig claude/scanner-leitbild.
- 2026-12-14 · Annahme (Chat) · „Hausakte“ fällt als Name durch (deutsch). Claude-Vorschlag Platz 1 „Clasio“ (Stamm ‚ordnen‘ in allen 8 Sprachen), Symbol Ordnerrücken; endgültig nach blinder Abstimmung mit Astra. Grund: SOLL.md 19:40/19:50.
- 2026-12-14 · Abstimmung (läuft) · Name Runde 2 blind: Claude-Seite Platz 1 „Folenda“ (Astra-Vorschlag), Astra-Stimme ausstehend. Bei Einigung wird Folenda ohne Rückfrage übernommen (SOLL.md 19:40 Nr. 4).
