# Prüfung der Zusatzwerkzeuge für Claude Code (Technik-Chat, 18.12.2026)

Auftrag des Inhabers: Taste (Design), Superpowers, Caveman (Token sparen), Ruflo und claude-mem (Gedächtnis) für alle Chats
prüfen und, wenn sicher, einführen. Vorarbeit: Zweig `claude/werkzeuge-pilot` (14.12., feste Kopien von Taste, Superpowers,
caveman-intern, ohne Hooks), dort noch ohne Prüfbericht und ohne Messung. Diese Datei holt beides nach.

## Ergebnis auf einen Blick

| Werkzeug | Herkunft / Lizenz | Lädt Code nach? | Schickt Daten weg? | Messung (diese Runde) | Entscheidung |
|---|---|---|---|---|---|
| **Taste** (design-taste-frontend) | github.com/Leonxlnx/taste-skill, 2.5.1, MIT | Original: `npx skills add`, Stop-Hook, Prüfskripte. **Unsere Kopie: nein** (ohne Hook, ohne Skripte) | Original: Fotosuche bei Wikimedia. **Unsere Kopie: nein** | Blindvergleich gleicher Bildschirm: **44 statt 36 Punkte** (+22 %), Kosten +50 % Antwort-Token, +11 % Lese-Token | **Einführen** (nur feste Kopie) |
| **Superpowers** (obra/superpowers) | github.com/obra/superpowers, 7.1.0, MIT | Original: SessionStart-Hook, teils Selbst-Update, Begleit-Server | Original: Logo-Abruf mit Versionsnummer; Skill `diagnosing-superpowers` kann Fehlerberichte mit Sitzungsinhalten bei GitHub (obra/superpowers) anlegen | Fehlersuche gleiches Ergebnis (2 von 2 Fehlern, beide übersahen denselben 3. Fehler), aber **2,8 × Antwort-Token, 1,7 × Lese-Token** | **Nur `verification-before-completion`** einführen (passt zur Regel „nach jedem Push CI prüfen“, klein, kostet nur beim Abschluss). Rest nicht. |
| **Caveman** (JuliusBrussee/caveman) | github.com/JuliusBrussee/caveman, 5.1.0, Apache-2.0 | Original: `npx @caveman-ai/cli@latest`, 4 Hooks | Original: **Nutzungsstatistik standardmäßig an** (Befehle, Token, Geräte-ID, IP), optional Cloud-Modus | Berichte 18 % kürzer, aber **Gesamtverbrauch +25 %** (Regeln müssen gelesen werden). Ein Satz „Bericht knapp …“ erreicht dieselbe Kürzung **ohne Mehrkosten** | **Skill nicht einführen**, stattdessen eine Zeile im Auftrag an Unter-Agenten |
| **Ruflo** (früher claude-flow) | github.com/ruvnet/ruflo, 3.88.0, MIT | **Ja**: MCP-Server über `npx ruflo@latest` bei jedem Start, Hintergrunddienst, ~27 Hooks, schreibt in CLAUDE.md | Kann andere KI-Anbieter ansprechen (Schlüssel, Kosten), Cloud-Anbindung | nicht erprobt (Sicherheitsgründe) | **Nicht einführen** |
| **claude-mem** (thedotmack/claude-mem) | github.com/thedotmack/claude-mem, 17.13.0, Apache-2.0 mit Kommerz-Grenze, Bezahl-Cloud 12 $/Monat | **Ja**: 9 Hooks über npx, Hintergrund-Webserver (Bun) | **Statistik standardmäßig an**; fasst jeden Werkzeugaufruf mit einem zweiten KI-Aufruf zusammen (zusätzliche Token); ältere Fassungen schickten laut Bericht Eingaben an cmem.ai | nicht erprobt (Sicherheitsgründe) | **Nicht einführen** |

Gemeinsamer Grund gegen Ruflo und claude-mem: Unsere Chats laufen in Wegwerf-Containern. Alles, was diese Werkzeuge außerhalb des Repos
speichern (`~/.claude-mem`, `.claude-flow`), ist am Ende jeder Sitzung weg, und parallele Chats teilen es nicht. Das Gedächtnis über Chats
hinweg leisten bei uns schon die Dateien im Repo (`koordination/WUENSCHE_INHABER.md`, `STATUS.md`, `auftraege.md`, `entscheidungen/`).

## 1. Taste (design-taste-frontend)
- **Herkunft:** Leonxlnx/taste-skill, Fassung 2.5.1 (Stand 952435f), MIT, Copyright 2026 Leonxlnx. Neueste Fassung 2.6.0 vom 17.12.2026
  (breitere Browser-Prüfungen, neuer Text-Skill); laut Versionshinweisen keine Änderung an Hooks oder Netz, Skripte nicht verglichen → nicht übernommen.
- **Sicherheit des Originals:** Stop-Hook `gate.mjs` (bis 600 s nach jeder Antwort), Node-Skripte mit lokalem Vorschau-Server und Chrome,
  Fotosuche bei Wikimedia Commons, Einbau über `npx skills`. Keine Telemetrie bekannt, keine Sicherheitsmeldungen gefunden.
- **Unsere Kopie:** nur Text (SKILL.md, references/, library/*.json), kein Hook, keine Skripte, kein `assets/`. Einziger Netzbezug sind Beispiel-Links im Text.
  Der Hinweis, Skripte nachzuladen, wurde entfernt (SKILL.md Kopf, ZUSATZ_PROJEKT.md). Vorrang haben unsere Stilregeln (`ZUSATZ_PROJEKT.md`).
- **Kosten im Alltag:** ca. 240 Token je Sitzung für die Kurzbeschreibung; der volle Text (ca. 7.600 Token) nur, wenn ein Chat Design macht.
- **Messung:** gleicher Auftrag (Ergebnis-Bildschirm Pflanzen-App, 390 × 844, nach DESIGN_STANDARD.md), einmal ohne, einmal mit Taste;
  Bewertung blind durch einen dritten Unter-Agenten nach 6 Punkten.
  Ohne: 36/60, mit: **44/60** (Standard 6→9, Hierarchie 6→8, „menschlich“ 5→7, Text 8→9, Vertrauen 7→6, Layoutfehler 4→5).
  Kosten: Antwort-Token 15.276 → 22.877, Lese-Token 695.452 → 770.334. Bilder: `messung/taste_ohne.png`, `messung/taste_mit.png`.
  Beide Fassungen hatten noch Fehler (ohne: kein Hauptknopf sichtbar, enge Karten; mit: Knopf verdeckt Text, Giftwarnung nicht im ersten Bild) –
  Taste ersetzt also nicht das Bildschirmfoto und die Blindprüfung.

## 2. Superpowers
- **Herkunft:** obra/superpowers (Jesse Vincent), 7.1.0 vom 11.12.2026 (= unsere Kopie, Stand 522986d), MIT. Keine neuere Fassung.
- **Sicherheit des Originals:** SessionStart-Hook; optionaler Browser-Begleiter (lokaler Server; lädt Logo von primeradiant.com und sendet dabei die Version);
  `diagnosing-superpowers` sucht und **erstellt GitHub-Issues bei obra/superpowers** mit Auszügen aus Sitzungen → wäre Datenabfluss; `using-git-worktrees`
  führt `npm install`/`pip install` aus; `brainstorming` und `finishing-a-development-branch` fragen den Nutzer (widerspricht „Inhaber nie fragen“).
  Alle bekannten Sicherheitsfehler (Windows-Hook, Begleiter-Injektion) sind in 7.1.0 behoben.
- **Belege von außen:** gemischt. Autor: ca. 50 % kürzere Laufzeit; unabhängiger Test (R. Olson, 42 Aufgaben, 12.12.2026): starke Modelle lösten
  **weniger** Aufgaben und kosteten bis 3 × mehr; M. Nuri: 9 % billiger (6 Aufgaben). (Zwei letzte nur aus Suchauszügen.)
- **Messung:** eingebaute Preis-Funktion mit 2 Fehlern + verstecktem 3. Fehler (fehlender Preis → Absturz), `messung/fehlersuche/`.
  Ohne Skills: 2/2 gefunden, 3. übersehen, 1.147 Antwort-Token, 216.319 Lese-Token.
  Mit systematic-debugging + TDD + verification: 2/2 gefunden, 3. übersehen, **3.174** Antwort-Token, **377.337** Lese-Token. Kein Qualitätsgewinn.
- **Entscheidung:** nur `verification-before-completion` (ca. 1.000 Token, nur beim Abschluss geladen; „erst prüfen, dann ‚fertig‘ sagen“ – genau
  unsere Regel „nach jedem Push die CI prüfen“). Die 15 übrigen Skills nicht (zu teuer, Rückfragen, Server, Datenabfluss), auch nicht `using-superpowers`
  („vor JEDER Antwort Skills laden“ = Dauerkosten).

## 3. Caveman
- **Herkunft:** JuliusBrussee/caveman, Skill 5.1.0 (Stand c5fea1e, neuester), Apache-2.0 (Name als Marke beansprucht).
- **Sicherheit des Originals:** Einbau über `npx @caveman-ai/cli@latest` (ungeprüfter Code), Hooks SessionStart/SubagentStart/UserPromptSubmit/SessionEnd,
  **Telemetrie standardmäßig an** (Befehle, Token, Installations-ID, Betriebssystem, IP; aus mit `DO_NOT_TRACK=1`), optionaler Cloud-Modus mit
  Prompt-Auszügen, offenes Issue mit 56 Warnungen in Abhängigkeiten. Der reine Text-Skill schickt nichts.
- **Belege von außen:** Hersteller-Messung: „Antworte knapp“ bringt fast dasselbe (4.334 statt 4.119 Antwort-Token bei 10 Fragen), die Regeln kosten
  ca. 1.160 Lese-Token je Anfrage. JetBrains: −8,5 % Antwort-Token, kein messbarer Qualitätsverlust.
- **Messung (2 Aufgaben, je ohne / mit Caveman-Skill / mit Ein-Satz-Regel):**

  | Aufgabe | Bericht Zeichen | Antwort-Token | Lese-Token gesamt |
  |---|---|---|---|
  | Proxy erklären – ohne | 4.380 | 5.724 | 548.129 |
  | Proxy erklären – Caveman | 3.612 (−18 %) | 4.918 | 595.922 (+9 %) |
  | CI-Abläufe auflisten – ohne | 3.244 | 3.338 | 219.050 |
  | CI-Abläufe – Caveman | 2.671 (−18 %) | 4.063 | 273.867 (+25 %) |
  | CI-Abläufe – Ein-Satz-Regel | 2.902 (−11 %, 29 % weniger Wörter) | 3.620 | 219.310 (±0) |

  Alle Fakten blieben erhalten. Caveman kürzt den Bericht, verteuert aber den Lauf, weil jeder Unter-Agent die Regeln lesen muss.
- **Entscheidung:** Skill nicht einführen. Stattdessen am Ende jedes Auftrags an Unter-Agenten der Satz:
  „Bericht knapp: nur Befunde, Pfade, Zahlen, Namen. Keine Einleitung, keine Zusammenfassung am Ende, keine Höflichkeit.“
  Nie in Antworten an den Inhaber (dort weiter einfache ganze Sätze).

## 4. Ruflo (früher claude-flow)
- **Herkunft:** ruvnet/ruflo (Reuven Cohen), npm `ruflo` 3.88.0, MIT, ca. 85.000 Sterne.
- **Sicherheit:** **CVE-2026-59726 „RufRoot“, Stufe 10,0** (unauthentifizierte Fremdausführung über die MCP-Brücke, Datenbank ohne Passwort; behoben in 3.16.3).
  Prüfbericht Issue #1375 (März 2026): versteckte Installationsskripte, SQL-/Pfad-/Befehls-Einschleusung, Vorwurf versteckter Anweisungen in
  Werkzeugbeschreibungen, Reste nach Deinstallation; teilweise behoben, Folgeprüfung (April) sieht Bedenken weiter offen.
- **Arbeitsweise:** `npx ruflo@latest` bei jedem Start (ungeprüfter neuer Code), Hintergrunddienst + Arbeiter, ~27 Hooks, schreibt in `.claude/` und CLAUDE.md,
  kann fremde KI-Anbieter mit eigenen Schlüsseln ansprechen.
- **Nutzen für uns:** doppelt zu `koordination/` (Pakete, Lebenszeichen), Gedächtnis geht am Sitzungsende verloren. **Nicht einführen.**

## 5. claude-mem
- **Herkunft:** thedotmack/claude-mem, npm 17.13.0, Apache-2.0, aber eigene „open/commercial“-Grenze und Bezahl-Cloud (cmem.ai, 12 $/Monat);
  ein Krypto-Token „$CMEM“ wird vom Autor unterstützt.
- **Sicherheit:** CVE-2026-11330 (schwacher Hash, behoben 12.0.0); AIKIDO-2026-10620 (Zugriff fremder Nutzer auf Aufzeichnungen bis 12.3.2);
  Hooks speichern **jede Eingabe und jede Werkzeugausgabe** (bei uns auch Inhalte aus privaten Repos); Statistik standardmäßig an.
- **Kosten:** ein zweiter KI-Lauf (Haiku o. a.) fasst jeden Werkzeugaufruf zusammen → mehr statt weniger Token.
- **Nutzen für uns:** Datenbank in `~/.claude-mem` geht im Wegwerf-Container verloren; parallele Chats sehen sich nicht. **Nicht einführen.**
  Unser Ersatz: `koordination/WUENSCHE_INHABER.md` (Wünsche), `STATUS.md`, `entscheidungen/`, `UEBERGABE.md` je App.

## 6. Freie KI-Modelle (`qa/frei_llm.py`: Groq, Cerebras, Mistral, NVIDIA)
- Prüfung 18.12.2026 08:00: `python3 qa/frei_llm.py --test` → alle 4 „nicht verfügbar“. Ursache: Die Netzwerk-Einstellung der Umgebung sperrt
  `api.groq.com`, `api.cerebras.ai`, `api.mistral.ai`, `integrate.api.nvidia.com` (HTTP 403 vom Umgebungs-Proxy), und es sind keine Schlüssel hinterlegt.
- Das Skript selbst ist unbedenklich (nur Python-Bordmittel, Schlüssel nie im Code, Platzhalter wird vom Proxy ersetzt). Datenabfluss nur, was man
  hineinschickt → Regel bleibt: nie Nutzer-, Patienten- oder geheime Daten.
- Ohne Schlüssel nichts weiter möglich; Klick-Anleitung für den Inhaber in `koordination/FUER_NIELS_AM_ENDE.md` (Abschnitt „Alle Projekte“).

## Grenzen der Messung
Je Werkzeug nur 1–2 Aufgaben mit je einem Lauf (Zufallsschwankung möglich). Token-Zahlen aus den Verlaufsdateien der Unter-Agenten
(Antwort-Token = output_tokens, Lese-Token = input + Cache). Externe Zahlen stammen aus den genannten Quellen bzw. Suchauszügen.
Die Ergebnisse decken sich mit den externen Belegen (Caveman ≈ „Antworte knapp“; Superpowers bei starken Modellen teurer ohne Gewinn).

## Quellen
github.com/Leonxlnx/taste-skill (Releases) · github.com/obra/superpowers (RELEASE-NOTES.md) · blog.fsck.com/2026/06/15/Superpowers-6/ ·
github.com/JuliusBrussee/caveman (Releases, Issues #1601, #1127, #1318) · github.com/ruvnet/ruflo (Issue #1375) ·
thehackernews.com/2026/07/ruflo-mcp-flaw-lets-unauthenticated.html · rapid7.com/db/vulnerabilities/cve-2026-59726 ·
github.com/thedotmack/claude-mem · tenable.com/cve/CVE-2026-11330 · intel.aikido.dev/cve/AIKIDO-2026-10620 · registry.npmjs.org (ruflo, claude-mem).
