# Auftrag je App: Konkurrenz erfassen ohne Niels' Filmen (gilt für alle Helfer)

Ziel: Für eine unserer Apps die 2–3 wichtigsten Vorbild-Apps (Marktführer + 1–2 Mitbewerber) so vollständig wie möglich
aus ÖFFENTLICHEN Quellen erfassen und Niels am Ende nur eine kurze Filmliste geben (ca. 5 Minuten, was öffentlich fehlt).

Grenzen: nichts installieren, kein Konto anlegen, nichts bezahlen, keine Sperren umgehen, keine APKs von Drittseiten,
nichts kostenpflichtiges auslösen (kein OpenRouter/OpenAI). Keine langen Zitate, eigene kurze Umschreibungen.

Vorhandenes Wissen (zuerst lesen, im Repo /home/user/neue-app):
- `git show origin/claude/project-thread-aa9p4i:docs/branche/funktionen/<App>.md` (Konkurrenten-Tabelle, Funktionsvergleich; nicht für alle Apps vorhanden)
- `git show origin/claude/project-thread-i2n12f:docs/branche/soll-tabellen/daten/<App>.txt` (Soll-Tabelle)
- Für neue Nischen (Fahrtenbuch, Jagd- und Revierkarte, Getrennte Eltern): /mnt/project-files/branchenreport/branchenreport.html (Script-Array M, grep nach Nische) – dort stehen US-Vorbilder.
- Beispiel für Qualität und Aufbau: /mnt/project-files/konkurrenz-erfassen/cal-ai-oeffentlich.md und fitness-karten-mci-ladder.md

Quellen (in dieser Reihenfolge):
1. Bestenlisten / Vergleichsseiten der Nische (DE und EN, 2025/2026) → weitere Konkurrenten, und Wahl der 2–3 Vorbilder (begründen).
2. Store-Text (apps.apple.com Seite per WebFetch), Website, Hilfe-Center/FAQ (oft sehr ergiebig: listet Menüs und Einstellungen), Versionshinweise.
3. Bildschirm-Sammlungen: screensdesign.com (frei, sehr ergiebig), mobbin (nur was frei sichtbar ist), andere.
4. Testberichte, Reddit.
5. YouTube (nur über den eingebauten Browser auf Niels' Mac; aus dem Container gesperrt): Tools `mcp__remote-devices__Claude_Browser__*`
   per ToolSearch query "mcp__remote-devices__Claude_Browser__" laden. Andere Helfer nutzen denselben Browser: öffne mit
   `tabs_create` einen EIGENEN Tab (preview_start gibt manchmal einen fremden Tab zurück) und gib bei JEDEM Aufruf dessen tabId mit.
   Fremde Tabs nie anfassen, eigenen Tab am Ende schließen. Evtl. ist ein YouTube-Konto angemeldet: nur lesen.
   Suche: navigate zu https://www.youtube.com/results?search_query=..., Titel/IDs per javascript_tool aus 'ytd-video-renderer'.
   Transkript: Watch-Seite öffnen, dann javascript_tool:
   `document.querySelector('video')?.pause(); document.querySelector('#expand')?.click(); await new Promise(r=>setTimeout(r,1000)); (document.querySelector('ytd-video-description-transcript-section-renderer button')||[...document.querySelectorAll('button')].find(b=>/Transkript|transcript/i.test(b.innerText||b.getAttribute('aria-label')||'')))?.click(); await new Promise(r=>setTimeout(r,4000)); [...document.querySelectorAll('transcript-segment-view-model, ytd-transcript-segment-renderer')].map(s=>s.innerText.replace(/\n/g,' ')).join(' ')`
   (falls leer: 3 s warten, erneut lesen; 2–3 Versuche normal. Manche Videos haben kein Transkript: dann das nächste Video nehmen, mindestens 3 Videos versuchen.) Standbilder sparsam (video.currentTime=…; pause; screenshot scale 0.5), max 8.
   Ist der Browser nicht erreichbar: ohne YouTube weiterarbeiten und das notieren.

Ergebnis-Datei: /mnt/project-files/konkurrenz-erfassen/apps/<nr>-<app>.md (Deutsch, einfache Sätze, Leser ist Einsteiger):
1. Kurzfazit (3–5 Sätze): Vorbilder, wie viel öffentlich erfasst (%), was Niels noch tun muss.
2. Konkurrenten der Nische (Tabelle: App | Plattform | Preis | Stärke | Schwäche | Quelle), auch neue, die wir nicht kannten.
3. Je Vorbild: Steckbrief (Hersteller, Preis DE/AT/US, Probezeit, Bewertungen), Menükarte (Baum der Reiter und Unterseiten,
   Unbekanntes als „(unbekannt)“), Funktionstabelle (Bereich | Funktion | Wo | Quelle | sicher?), Bezahlschranke.
4. Was öffentlich NICHT zu sehen war.
5. **Filmliste für Niels** (höchstens 8 Punkte, zusammen ca. 5 Minuten): je Punkt welche App, Weg in der App, warum. Dazu:
   Braucht es ein Testabo (Geld) oder geht es gratis/ohne Konto? Gibt es die App in AT? Wenn nichts zu filmen nötig ist, sag das.
6. Was Niels sonst liefern müsste (z. B. eigene Fotos, Fachprüfung), nur falls nötig.
7. Quellenliste mit Links und Kürzeln.
Datei ca. 10 s nach dem Schreiben erneut lesen (Netzlaufwerk). Nie den ganzen Ordner /mnt/project-files durchsuchen.
Rückmeldung an den Auftraggeber: max 10 Zeilen (Vorbilder, Erfassungsanteil, Länge der Filmliste, Testabo nötig ja/nein, Auffälliges).
