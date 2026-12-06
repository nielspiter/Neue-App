# Apps der ersten Welle und Repo-Grundlagen (Stand der Notizen 27.11.–30.11.)

Gültige App-Liste immer nur docs/PORTFOLIO.md. Diese Notizen sind ältere Stände; vor Nutzung im Repo prüfen.

## Repo
- github.com/nielspiter/Neue-App. Heutiger Sammelzweig: claude/project-thread-hebc7k (früher t4magn, davor h8a36n). Regelwerke: cznay1.
- Kern Packages/PhotoCore (SwiftUI, iOS 17), Aufbau-Varianten je App (docs/VARIANTEN.md), bis 4 Fotos je Analyse, Preis-Baustein.
- proxy/: Cloudflare Worker, Rezepte werden automatisch gefunden (gen-registry), gemeinsamer Preis-Teil recipes/shared/price.ts. Probelauf proxy/scripts/smoke.mjs gegen alle Rezepte.
- Ohne Proxy-Adresse laufen Apps im Demo-Modus. Echte Auswertung erst in TestFlight-Builds (testflight.yml ermittelt die Proxy-Adresse selbst).
- Regel neue App: nur eigene Dateien (Apps/<Name>, proxy/src/recipes/<id>.ts, docs/<name>), Kern nicht ändern, Wünsche in Apps/<Name>/APP.md.
- Mac-Bauserver stauen sich bei vielen Pushes: Änderungen bündeln. Beim Hochladen nicht `git pull --rebase` über Bildschirmfoto-Commits, sondern fetch + merge.
- Niels' Wunsch (27.11.): Apps unterscheiden sich in Anordnung und Ablauf natürlich (kein erkennbarer Baukasten).

## App Store Connect (angelegt 28.11., je interne Gruppe „Niels“)
- Alle App-IDs com.nielspiter.<name>. TestFlight-Upload: testflight.yml archiviert unsigniert, signiert beim Export per Cloud-Signierung. Uploads von hebc7k starten. Max. 4 TestFlight-Läufe gleichzeitig. Store-Namen max. 30 Zeichen.
- Abos per Workflow asc-abos.yml + scripts/asc_preise.json (Preise docs/PREISE.md).
- Apple-IDs: Verkaufsklar 6840357774 (aufgegangen in Wiederwert), Bauchgefühl 6840423523, Fundwert 6840423641, Grünteller 6840424612, Haarbild 6840424434, Menüwahl 6840424487, Rasenrat 6840424752, Stilfaden 6840424831, Wandklar 6840424857, Fangbuch 6840426172, Spurenfrei 6840426429, Entdeckerfuchs 6840426582, Farbsaison 6840433514, Zutatenklar 6840433230, Lächelcheck 6840435310 (Alter 16+ beim Einreichen), Haltungscheck 6840440052, Ketoblick 6840441032, Habgut 6840442516, Leichtraum 6840445282.
- Offen: Familienfreigabe für Abos von Entdeckerfuchs und Spurenfrei (später). GitHub Pages für Datenschutzseiten (docs/<app>/privacy.html) war am 29.11. aus.

## Briefklar (Behördenbriefe, Proxy-ID letter)
- Brief fotografieren (bis 4 Seiten): Frist mit Countdown (berechnete Fristen „geschätzt“), Erklärung in einfachen Worten in wählbarer Sprache, Beträge/Aktenzeichen kopieren, Fahrplan, Antwortentwurf, lokale Erinnerungen.
- Grenze: keine Rechtsberatung; bei Gericht/Kündigung/Vollstreckung/hohen Beträgen Verweis auf Beratung; Beratungsstellen DE/AT/CH fest in der App.
- Vor Start: Rechtsdienstleistungsgesetz-Hinweis prüfen.

## Formwerk (Körperbau, Proxy-ID physique)
- Check-ins mit bis zu 3 Fotos, Körperfett nur als Spanne (abschaltbar), Muskelgruppen 1–10, Vorher-Nachher, 12-Wochen-Plan.
- Schutz: 18+, KI lehnt minderjährig wirkende Fotos ab, Körperbild-Frage (bei „belastet mich sehr“ keine Zahlen), kein Abnehm-Rat bei BMI < 18,5.
- Bildschirmfoto-Lehre: -shotScan löst die Kamerafrage aus, die auf allen späteren Fotos bleibt; Ergebnis-Foto zuletzt.

## Handfest (Handwerker-Kosten, Proxy-ID repair)
- Schaden fotografieren: Dringlichkeit, Sofort-Maßnahmen, Profi-Kosten als Spanne, selbst oder Profi, Angebots-Check, Vermieter-Meldung.
- Sicherheitsregel doppelt (Prompt und App, RepairAnalysis.diyAllowed): Strom, Gas, Statik, Asbest nie selbst.

## Kartenwert (Sammelkarten, Proxy-ID cards)
- Live-Preise über freie Datenbanken (Scryfall/TCGdex/YGOPRODeck, nur EUR), Preis-Herkunft je Karte, kein Preis ohne Beleg ab 20 €. Pausiert seit 30.11. Laut Rangliste ohne Kapital (4.12.) aber Rang 1.

## Rotstift (Korrekturhilfe, Proxy-ID correction)
- Note auf dem Gerät per Notenschlüssel, keine Kindernamen. Vom Fokus ausgenommen.
